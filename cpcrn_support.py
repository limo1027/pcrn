"""cpcrn (compiled pcrn) 模块支持。

cpcrn 文件不再是系统 PE/ELF 共享库，而是“原始 x86-64 可执行映像 + 元数据”：

    <机器码 | 对齐 | 已初始化数据前缀> <JSON 清单> <uint32 清单长度> <PCRNRAW2>

文件第 0 字节就是代码，没有 DOS/PE/ELF 头。运行时加载器按清单申请可执行内存
（VirtualAlloc / mmap），复制映像、解析外部导入、回填地址，然后直接调用
导出函数偏移。模块自己的运行时（值系统、异常、分配器）也在这个映像里，
因此不依赖宿主的 pcrn 运行时或系统动态库加载器。
"""

from dataclasses import dataclass
import ctypes
import json
import os
import pathlib
import struct

from class_and_vars import C_ABI_TYPES, DllFuncDecl
from version import PCRN_VERSION


MANIFEST_MAGIC = b'PCRNRAW2'
MANIFEST_FORMAT = 'pcrn-cpcrn-raw'
MANIFEST_VERSION = 2
MANIFEST_ABI = 'raw-c'
_IS_WINDOWS = os.name == 'nt'


class CpcrnError(Exception):
    """cpcrn 模块文件/清单/导入/加载错误。"""


@dataclass(frozen=True)
class ModuleRef:
    kind: str          # 'source' 或 'cpcrn'
    path: pathlib.Path
    manifest: object = None
    is_package: bool = False


def target_platform():
    return 'windows' if os.name == 'nt' else 'linux'


def _signature_entries(exports):
    entries = {}
    for name, params, ret in exports:
        plist = []
        for p in params:
            if isinstance(p, dict):
                pname, ptype = p.get('name'), p.get('type')
                modifier = p.get('modifier')
            else:
                pname, ptype = p[0], p[1]
                modifier = p[2] if len(p) > 2 else None
            item = {'name': pname, 'type': ptype}
            if modifier:
                item['modifier'] = modifier
            plist.append(item)
        entries[name] = (plist, ret)
    return entries


def build_manifest(raw_info, exports, source_hash='', source=None):
    """组合原始映像布局信息与 C ABI 签名，生成 cpcrn 清单。"""
    signatures = _signature_entries(exports)
    export_entries = []
    for raw in raw_info.get('exports', []):
        name = raw['name']
        if name not in signatures:
            raise CpcrnError(f'cpcrn export {name!r} has no ABI signature')
        params, ret = signatures[name]
        export_entries.append({
            'name': name,
            'params': params,
            'return_type': ret,
            'offset': int(raw['offset']),
        })
    manifest = {
        'format': MANIFEST_FORMAT,
        'version': MANIFEST_VERSION,
        'abi': MANIFEST_ABI,
        'platform': raw_info.get('platform') or target_platform(),
        'arch': raw_info.get('arch', 'x86_64'),
        'source_sha256': source_hash,
        'compiler_version': PCRN_VERSION,
        'image_size': int(raw_info['image_size']),
        'file_image_size': int(raw_info['file_image_size']),
        'code_size': int(raw_info['code_size']),
        'data_offset': int(raw_info['data_offset']),
        'data_size': int(raw_info['data_size']),
        'data_raw_size': int(raw_info['data_raw_size']),
        'import_slots': int(raw_info['import_slots']),
        'exports': export_entries,
        'imports': list(raw_info.get('imports', [])),
        'relocs': list(raw_info.get('relocs', [])),
    }
    if source is not None:
        manifest['source'] = source
    return manifest


def write_raw_module(path, image, manifest):
    """写出 cpcrn：机器码映像在文件开头，清单在文件末尾。"""
    payload = json.dumps(manifest, ensure_ascii=True,
                         separators=(',', ':')).encode('utf-8')
    path = pathlib.Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, 'wb') as f:
        f.write(image)
        f.write(payload)
        f.write(struct.pack('<I', len(payload)))
        f.write(MANIFEST_MAGIC)


def read_raw_module(path):
    """读取 (manifest, image_prefix)。文件损坏/版本不符/平台不符时抛错。"""
    path = pathlib.Path(path)
    try:
        data = path.read_bytes()
    except OSError as e:
        raise CpcrnError(f"cannot read cpcrn module '{path}': {e}")
    if len(data) < 12 or not data.endswith(MANIFEST_MAGIC):
        raise CpcrnError(
            f"'{path}' is not a raw cpcrn module (missing PCRNRAW2 footer)")
    size = struct.unpack('<I', data[-12:-8])[0]
    start = len(data) - 12 - size
    if start < 0:
        raise CpcrnError(f"'{path}' has a truncated cpcrn manifest")
    try:
        manifest = json.loads(data[start:len(data) - 12].decode('utf-8'))
    except (UnicodeDecodeError, ValueError) as e:
        raise CpcrnError(f"'{path}' has an invalid cpcrn manifest: {e}")
    _validate_manifest(path, manifest)
    image = data[:start]
    if len(image) != manifest['file_image_size']:
        raise CpcrnError(
            f"'{path}' image length mismatch: expected "
            f"{manifest['file_image_size']} bytes, got {len(image)}")
    return manifest, image


def read_manifest(path):
    return read_raw_module(path)[0]


def is_raw_module_file(path):
    try:
        with open(path, 'rb') as f:
            f.seek(0, os.SEEK_END)
            if f.tell() < 8:
                return False
            f.seek(-8, os.SEEK_END)
            return f.read(8) == MANIFEST_MAGIC
    except OSError:
        return False


def _validate_manifest(path, manifest):
    if not isinstance(manifest, dict):
        raise CpcrnError(f"'{path}' has an invalid cpcrn manifest")
    if manifest.get('format') != MANIFEST_FORMAT:
        raise CpcrnError(f"'{path}' has an unknown cpcrn manifest format")
    if manifest.get('version') != MANIFEST_VERSION:
        raise CpcrnError(
            f"'{path}' uses cpcrn manifest version {manifest.get('version')}; "
            f"this pcrn supports version {MANIFEST_VERSION}")
    if manifest.get('abi') != MANIFEST_ABI:
        raise CpcrnError(
            f"'{path}' uses unsupported cpcrn ABI {manifest.get('abi')!r}")
    if manifest.get('platform') != target_platform():
        raise CpcrnError(
            f"'{path}' was compiled for {manifest.get('platform')!r}, "
            f"but this host is {target_platform()!r}")
    if manifest.get('arch') not in (None, 'x86_64'):
        raise CpcrnError(
            f"'{path}' was compiled for unsupported architecture "
            f"{manifest.get('arch')!r}")
    if 'source' in manifest and not isinstance(manifest['source'], str):
        raise CpcrnError(f"'{path}' has invalid embedded source")
    int_fields = ('image_size', 'file_image_size', 'code_size',
                  'data_offset', 'data_size', 'data_raw_size', 'import_slots')
    for key in int_fields:
        value = manifest.get(key)
        if not isinstance(value, int) or value < 0:
            raise CpcrnError(f"'{path}' has invalid {key}")
    if manifest['file_image_size'] > manifest['image_size']:
        raise CpcrnError(f"'{path}' file image is larger than memory image")
    if manifest['code_size'] > manifest['file_image_size']:
        raise CpcrnError(f"'{path}' code size exceeds file image")
    if manifest['data_offset'] + manifest['data_size'] > manifest['image_size']:
        raise CpcrnError(f"'{path}' data range exceeds memory image")
    exports = manifest.get('exports')
    if not isinstance(exports, list):
        raise CpcrnError(f"'{path}' has an invalid cpcrn export table")
    seen = set()
    for exp in exports:
        if not isinstance(exp, dict):
            raise CpcrnError(f"'{path}' has an invalid cpcrn export entry")
        name = exp.get('name')
        if not isinstance(name, str) or not name or name in seen:
            raise CpcrnError(
                f"'{path}' has a missing or duplicate cpcrn export name")
        seen.add(name)
        if not isinstance(exp.get('offset'), int) \
                or not 0 <= exp['offset'] < manifest['code_size']:
            raise CpcrnError(
                f"cpcrn export '{name}' has an invalid code offset")
        ret = exp.get('return_type')
        if ret not in C_ABI_TYPES:
            raise CpcrnError(
                f"cpcrn export '{name}' has unsupported return type {ret!r}")
        params = exp.get('params')
        if not isinstance(params, list):
            raise CpcrnError(
                f"cpcrn export '{name}' has an invalid parameter list")
        pnames = set()
        for p in params:
            if not isinstance(p, dict):
                raise CpcrnError(
                    f"cpcrn export '{name}' has an invalid parameter entry")
            if p.get('type') not in C_ABI_TYPES:
                raise CpcrnError(
                    f"cpcrn export '{name}' has unsupported parameter type "
                    f"{p.get('type')!r}")
            if (not isinstance(p.get('name'), str) or not p.get('name')
                    or p.get('name') in pnames):
                raise CpcrnError(
                    f"cpcrn export '{name}' has an invalid parameter name")
            pnames.add(p.get('name'))
    imports = manifest.get('imports')
    if not isinstance(imports, list):
        raise CpcrnError(f"'{path}' has an invalid cpcrn import table")
    for imp in imports:
        if not isinstance(imp, dict) or not isinstance(imp.get('name'), str) \
                or not isinstance(imp.get('library'), str):
            raise CpcrnError(f"'{path}' has an invalid cpcrn import entry")
    relocs = manifest.get('relocs')
    if not isinstance(relocs, list):
        raise CpcrnError(f"'{path}' has an invalid cpcrn relocation table")
    for rel in relocs:
        if not isinstance(rel, dict) or rel.get('kind') not in (
                'base64', 'import64', 'addr32', 'import32'):
            raise CpcrnError(f"'{path}' has an invalid cpcrn relocation")
        off = rel.get('offset')
        if not isinstance(off, int) or off < 0 or off + 8 > manifest['image_size']:
            raise CpcrnError(f"'{path}' has an out-of-range relocation")
        if rel['kind'] in ('import64', 'import32'):
            idx = rel.get('import')
            if not isinstance(idx, int) or not 0 <= idx < len(imports):
                raise CpcrnError(f"'{path}' has an invalid import index")
        else:
            if not isinstance(rel.get('target'), int):
                raise CpcrnError(f"'{path}' has an invalid relocation target")


def _module_search_dirs(source_dir=None):
    root = pathlib.Path(__file__).resolve().parent
    dirs = [root, root / 'lib']
    if source_dir is not None:
        dirs.append(pathlib.Path(source_dir))
    else:
        dirs.append(pathlib.Path('.'))
    unique = []
    seen = set()
    for d in dirs:
        try:
            key = d.resolve()
        except OSError:
            key = d
        if key not in seen:
            seen.add(key)
            unique.append(d)
    return unique


def _mtime(path):
    try:
        return path.stat().st_mtime
    except OSError:
        return None


def find_module(module_name, source_dir=None):
    """按导入名查找模块或包。

    每个搜索目录内先看 ``<name>/__init__.pcrn``（或 ``__init__.cpcrn`` /
    ``__init__.py``）目录包，再看扁平文件 ``<name>.pcrn`` /
    ``<name>.cpcrn``。点号与斜杠都表示路径分隔：``pkg.sub`` -> ``pkg/sub``。
    没有源码时必须存在唯一候选，再读取清单。
    """
    for base in _module_search_dirs(source_dir):
        rel = module_name.replace('\\', '/')
        pkg_rel = rel.replace('.', '/')
        # ---------- 目录包：<name>/__init__.* ----------
        pkg_dir = base / pkg_rel
        if pkg_dir.is_dir():
            source = pkg_dir / '__init__.pcrn'
            compiled = pkg_dir / '__init__.cpcrn'
            fallback = pkg_dir / '__init__.py'
            if source.exists() or compiled.exists():
                chosen = _choose_source_or_compiled(source, compiled)
                if chosen == 'cpcrn':
                    manifest = read_manifest(compiled)
                    return ModuleRef('cpcrn', compiled.resolve(), manifest,
                                     is_package=True)
                return ModuleRef('source', source.resolve(), None,
                                 is_package=True)
            if fallback.exists():
                # 兼容用户按 Python 习惯放 __init__.py；内容仍按 pcrn 解析。
                return ModuleRef('source', fallback.resolve(), None,
                                 is_package=True)
        # ---------- 扁平模块：<name>.pcrn / <name>.cpcrn ----------
        source = base / (pkg_rel + '.pcrn')
        compiled = base / (pkg_rel + '.cpcrn')
        if source.exists() or compiled.exists():
            chosen = _choose_source_or_compiled(source, compiled)
            if chosen == 'cpcrn':
                manifest = read_manifest(compiled)
                return ModuleRef('cpcrn', compiled.resolve(), manifest)
            return ModuleRef('source', source.resolve(), None)
    return None


def _choose_source_or_compiled(source, compiled):
    if not compiled.exists():
        return 'source'
    if not source.exists():
        return 'cpcrn'
    sm = _mtime(source)
    cm = _mtime(compiled)
    if cm is not None and (sm is None or cm >= sm):
        return 'cpcrn'
    return 'source'


def import_prefix(module_name, alias=None):
    """import foo -> foo_；import pkg.sub -> pkg_sub_；别名覆盖模块名。"""
    base = alias or module_name
    for ch in ('.', '/', '\\'):
        base = base.replace(ch, '_')
    return base + '_'


def package_parents(module_name):
    """pkg.sub.deep -> ['pkg', 'pkg.sub']（点号/斜杠都当作分隔符）。"""
    norm = module_name.replace('\\', '/').replace('.', '/')
    parts = [p for p in norm.split('/') if p]
    return ['.'.join(parts[:i]) for i in range(1, len(parts))]


def make_import_decls(manifest, module_name, alias=None, names=None,
                      wildcard=False):
    """根据清单和 import 形式生成 DllFuncDecl 列表。

    返回 (decls, missing)。names 是 [(原名, 别名或 None), ...]（from-import）。
    可见名规则与源码 import 一致：import foo -> foo_<name>，
    import foo as f -> f_<name>，from foo import x as y -> y。
    """
    exports = {e['name']: e for e in manifest.get('exports', [])}
    decls = []
    missing = []
    if wildcard:
        for exp in manifest.get('exports', []):
            if exp['name'].startswith('_'):
                continue
            decls.append(_decl_for(exp, exp['name']))
    elif names:
        for orig, visible in names:
            exp = exports.get(orig)
            if exp is None:
                missing.append(orig)
                continue
            decls.append(_decl_for(exp, visible or orig))
    else:
        prefix = import_prefix(module_name, alias)
        for exp in manifest.get('exports', []):
            decls.append(_decl_for(exp, prefix + exp['name']))
    return decls, missing


def _decl_for(exp, visible):
    params = [
        {'name': p['name'], 'type': p['type'],
         'modifier': p.get('modifier')}
        for p in exp.get('params', [])
    ]
    return DllFuncDecl(
        name=visible,
        params=params,
        return_type=exp.get('return_type'),
        export_name=exp['name'],
    )


# ============================================================
# 解释器侧：原始机器码内存加载器
# ============================================================

_NATIVE_LIB_CACHE = {}
_MEM_COMMIT_RESERVE = 0x3000
_PAGE_EXECUTE_READWRITE = 0x40
_PROT_READ = 1
_PROT_WRITE = 2
_PROT_EXEC = 4
_MAP_PRIVATE = 0x02
_MAP_ANONYMOUS = 0x20


def _resolve_native_symbol(library_name, symbol,
                           libraries=None, missing=None):
    """把一个外部符号解析成当前进程内的实际地址。"""
    library_name = library_name or ('kernel32.dll' if _IS_WINDOWS
                                    else 'libc.so.6')
    key = (target_platform(), library_name)
    loaded = _NATIVE_LIB_CACHE.get(key)
    if loaded is None:
        try:
            if _IS_WINDOWS:
                loaded = ctypes.WinDLL(library_name)
            else:
                loaded = ctypes.CDLL(library_name)
        except OSError as e:
            if missing is not None:
                missing.append((library_name, symbol, str(e)))
                return None
            raise CpcrnError(
                f"cannot load native library '{library_name}': {e}")
        _NATIVE_LIB_CACHE[key] = loaded
    if libraries is None:
        libraries = {}
    if library_name not in libraries:
        libraries[library_name] = loaded
    try:
        fn = getattr(loaded, symbol)
    except AttributeError:
        if missing is not None:
            missing.append((library_name, symbol, 'symbol not found'))
            return None
        raise CpcrnError(
            f"native symbol '{symbol}' not found in '{library_name}'")
    return ctypes.cast(fn, ctypes.c_void_p).value or 0


class RawFunction:
    """原始机器码导出函数的 ctypes 代理（restype 在 NativeFunction 里设置）。"""

    def __init__(self, address):
        self.address = address
        self.restype = None
        self.argtypes = None
        self._fn = None
        self._types = None

    def __call__(self, *args):
        restype = self.restype or ctypes.c_void_p
        if self._fn is None or self._types is None:
            if self.argtypes is not None:
                types = list(self.argtypes)
            else:
                types = [type(a) for a in args]
            factory = ctypes.WINFUNCTYPE if _IS_WINDOWS else ctypes.CFUNCTYPE
            self._fn = factory(restype, *types)(self.address)
            self._types = types
        return self._fn(*args)


class RawModule:
    """把 cpcrn 原始映像映射到可执行内存，并回填重定位/导入地址。"""

    def __init__(self, path):
        self.path = pathlib.Path(path)
        try:
            self.manifest, image = read_raw_module(self.path)
        except CpcrnError:
            raise
        self._base = self._allocate(self.manifest['image_size'])
        if not self._base:
            raise CpcrnError(
                f"cannot allocate {self.manifest['image_size']} bytes of "
                f"executable memory for '{self.path}'")
        if image:
            ctypes.memmove(self._base, image, len(image))
        self._imports = self._resolve_imports()
        self._apply_relocations()
        self._cache = {}

    @staticmethod
    def _allocate(size):
        if _IS_WINDOWS:
            k32 = ctypes.WinDLL('kernel32', use_last_error=True)
            k32.VirtualAlloc.restype = ctypes.c_void_p
            k32.VirtualAlloc.argtypes = [ctypes.c_void_p, ctypes.c_size_t,
                                         ctypes.c_uint32, ctypes.c_uint32]
            return k32.VirtualAlloc(None, size, _MEM_COMMIT_RESERVE,
                                    _PAGE_EXECUTE_READWRITE) or 0
        libc = ctypes.CDLL(None)
        libc.mmap.restype = ctypes.c_void_p
        libc.mmap.argtypes = [ctypes.c_void_p, ctypes.c_size_t, ctypes.c_int,
                              ctypes.c_int, ctypes.c_int, ctypes.c_long]
        addr = libc.mmap(None, size, _PROT_READ | _PROT_WRITE | _PROT_EXEC,
                         _MAP_PRIVATE | _MAP_ANONYMOUS, -1, 0)
        if addr in (None, ctypes.c_void_p(-1).value):
            return 0
        return addr

    def _resolve_imports(self):
        imports = self.manifest.get('imports', [])
        resolved = []
        for imp in imports:
            address = _resolve_native_symbol(imp.get('library'), imp['name'])
            resolved.append(address)
        return resolved

    def _apply_relocations(self):
        base = self._base
        for rel in self.manifest.get('relocs', []):
            site = base + rel['offset']
            kind = rel['kind']
            addend = rel.get('addend', 0)
            if kind == 'base64':
                value = base + rel['target'] + addend
                ctypes.c_uint64.from_address(site).value = \
                    value & 0xFFFFFFFFFFFFFFFF
            elif kind == 'import64':
                value = self._imports[rel['import']] + addend
                ctypes.c_uint64.from_address(site).value = \
                    value & 0xFFFFFFFFFFFFFFFF
            elif kind == 'addr32':
                value = base + rel['target'] + addend
                if not 0 <= value <= 0xFFFFFFFF:
                    raise CpcrnError(
                        'cpcrn addr32 relocation cannot reach target at the '
                        'allocated image base')
                ctypes.c_uint32.from_address(site).value = value
            elif kind == 'import32':
                value = self._imports[rel['import']] + addend
                if not 0 <= value <= 0xFFFFFFFF:
                    raise CpcrnError(
                        'cpcrn import32 relocation cannot reach the native '
                        'symbol address')
                ctypes.c_uint32.from_address(site).value = value

    def get(self, name):
        if name in self._cache:
            return self._cache[name]
        exp = None
        for item in self.manifest.get('exports', []):
            if item.get('name') == name:
                exp = item
                break
        if exp is None:
            return None
        fn = RawFunction(self._base + exp['offset'])
        self._cache[name] = fn
        return fn
