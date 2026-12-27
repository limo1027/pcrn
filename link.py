#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""link.py — 迷你链接器：把 .asm / .obj 链接成 Windows PE (.exe)

用法:
  python link.py <input.asm|input.obj> [...] -o <out.exe> [-e entry]
  python link.py <input.asm> <out.exe>            (兼容旧用法)

支持: COFF (.obj) 解析与多目标合并、符号解析（GLOBAL/STATIC/PUBLIC）、
      AMD64 重定位 (REL32/REL32_1..5/ADDR64/ADDR32/ADDR32NB)、
      多 DLL 导入表、.text/.idata/.data 节、固定基址。
"""
import re
import struct

IMAGE_BASE = 0x400000
SECTION_ALIGN = 0x1000
FILE_ALIGN = 0x200
TEXT_RVA = 0x1000
TEXT_OFF = 0x200

# 常见 Win32 API → DLL 归属。源码里声明了 includelib 时，优先用这里匹配到的
# DLL；匹配不到且只声明了一个库时，就归到那个库。
API_DLL = {
    # kernel32
    'ExitProcess': 'kernel32.dll', 'ExitThread': 'kernel32.dll',
    'GetStdHandle': 'kernel32.dll', 'WriteFile': 'kernel32.dll',
    'WriteConsoleW': 'kernel32.dll', 'WriteConsoleA': 'kernel32.dll',
    'GetConsoleMode': 'kernel32.dll',
    'ReadFile': 'kernel32.dll', 'CloseHandle': 'kernel32.dll',
    'CreateFileW': 'kernel32.dll', 'CreateFileA': 'kernel32.dll',
    'GetModuleHandleW': 'kernel32.dll', 'GetProcAddress': 'kernel32.dll',
    'LoadLibraryW': 'kernel32.dll', 'LoadLibraryA': 'kernel32.dll',
    'FreeLibrary': 'kernel32.dll', 'VirtualAlloc': 'kernel32.dll',
    'VirtualFree': 'kernel32.dll', 'HeapAlloc': 'kernel32.dll',
    'GetProcessHeap': 'kernel32.dll', 'Sleep': 'kernel32.dll',
    'GetTickCount': 'kernel32.dll', 'GetTickCount64': 'kernel32.dll',
    'CreateThread': 'kernel32.dll', 'WaitForSingleObject': 'kernel32.dll',
    'LocalAlloc': 'kernel32.dll', 'LocalFree': 'kernel32.dll',
    'GlobalAlloc': 'kernel32.dll', 'GlobalFree': 'kernel32.dll',
    'GetLastError': 'kernel32.dll', 'SetLastError': 'kernel32.dll',
    'MultiByteToWideChar': 'kernel32.dll', 'WideCharToMultiByte': 'kernel32.dll',
    'lstrlenW': 'kernel32.dll', 'lstrcpyW': 'kernel32.dll',
    'lstrcmpW': 'kernel32.dll', 'QueryPerformanceCounter': 'kernel32.dll',
    'QueryPerformanceFrequency': 'kernel32.dll',
    # user32
    'MessageBoxW': 'user32.dll', 'MessageBoxA': 'user32.dll',
    'MessageBoxExW': 'user32.dll', 'CreateWindowExW': 'user32.dll',
    'RegisterClassExW': 'user32.dll', 'DefWindowProcW': 'user32.dll',
    'DispatchMessageW': 'user32.dll', 'GetMessageW': 'user32.dll',
    'TranslateMessage': 'user32.dll', 'PostQuitMessage': 'user32.dll',
    'ShowWindow': 'user32.dll', 'UpdateWindow': 'user32.dll',
    'LoadIconW': 'user32.dll', 'LoadCursorW': 'user32.dll',
    'GetSystemMetrics': 'user32.dll', 'DestroyWindow': 'user32.dll',
    'SetWindowTextW': 'user32.dll', 'GetWindowTextW': 'user32.dll',
    'SendMessageW': 'user32.dll', 'PostMessageW': 'user32.dll',
    'wsprintfW': 'user32.dll',
    # gdi32 / shell32
    'TextOutW': 'gdi32.dll', 'BeginPaint': 'gdi32.dll',
    'EndPaint': 'gdi32.dll', 'GetDC': 'gdi32.dll', 'ReleaseDC': 'gdi32.dll',
    'ShellExecuteW': 'shell32.dll',
}

# COFF reloc types (AMD64)
IMAGE_REL_AMD64_ADDR64 = 0x0001
IMAGE_REL_AMD64_ADDR32 = 0x0002
IMAGE_REL_AMD64_ADDR32NB = 0x0003
IMAGE_REL_AMD64_REL32 = 0x0004   # ... 0x0009 = REL32_5


def align(n, a):
    return (n + a - 1) & ~(a - 1)


def _parse_int(text):
    t = (text or '').strip().replace(' ', '')
    if not t:
        return None
    sign = 1
    if t[0] in '+-':
        sign = -1 if t[0] == '-' else 1
        t = t[1:]
    try:
        if re.fullmatch(r'[0-9a-fA-F]+[hH]', t):
            return sign * int(t[:-1], 16)
        return sign * int(t, 0)
    except ValueError:
        return None


def _cstr(blob, off):
    end = blob.find(b'\0', off)
    if end < 0:
        end = len(blob)
    return blob[off:end].decode('ascii', 'replace')


def _resolve_entry(entry_name, asm, dll=False):
    """决定入口点偏移：显式符号/END 标签 > 约定入口名 > PUBLIC > 第一个符号。

    DLL 模式下默认入口是 DllMain；如果都没有则返回 None（无入口）。
    """
    symbols = asm.get('symbols', {})
    labels = asm.get('labels', {})
    if not entry_name and not dll:
        entry_name = asm.get('entry')
    if entry_name:
        for table in (symbols, labels):
            if entry_name in table:
                return table[entry_name]
        raise ValueError(f'entry symbol not found: {entry_name}')
    if dll:
        for name in ('DllMain', '_DllMainCRTStartup', 'dllmain'):
            for table in (symbols, labels):
                if name in table:
                    return table[name]
        return None
    for name in ('startup', 'main', '_start', 'mainCRTStartup', 'WinMain'):
        for table in (symbols, labels):
            if name in table:
                return table[name]
    for name in asm.get('publics', []):
        for table in (symbols, labels):
            if name in table:
                return table[name]
    for table in (symbols, labels):
        for name, off in table.items():
            if '$' not in name:
                return off
    for table in (symbols, labels):
        if table:
            return next(iter(table.values()))
    return 0


def _declared_dlls(asm):
    out = []
    for lib in asm.get('libraries', []):
        base = lib.rsplit('\\', 1)[-1].rsplit('/', 1)[-1].strip('<>')
        if base.lower().endswith('.lib'):
            base = base[:-4] + '.dll'
        if base and base.lower() not in [d.lower() for d in out]:
            out.append(base)
    return out


def _library_for(asm, sym):
    """外部符号所属 DLL。"""
    libs = _declared_dlls(asm)
    known = API_DLL.get(sym)
    if known and (not libs or any(l.lower() == known for l in libs)):
        return known
    if len(libs) == 1:
        return libs[0]
    if known:
        return known
    if libs:
        raise NotImplementedError(
            f'cannot decide which DLL provides {sym}; declared: {libs}')
    raise NotImplementedError(
        f'unresolved symbol {sym}: no definition found and not a known API')


# ============================================================
# COFF (.obj) 解析
# ============================================================

def parse_obj(blob):
    """解析 AMD64 COFF 目标文件，返回模块描述 dict。"""
    if len(blob) < 20:
        raise ValueError('not a COFF object file')
    machine, nsec, _, symptr, nsyms, optsize, _ = struct.unpack_from(
        '<HHIIIHH', blob, 0)
    if machine != 0x8664:
        raise NotImplementedError(f'unsupported object machine: {machine:#x}')

    sections = []
    off = 20 + optsize
    for _ in range(nsec):
        name_raw = blob[off:off + 8]
        vsize, vaddr, rawsize, rawptr, relptr, lnptr, nrel, nln, schars = \
            struct.unpack_from('<IIIIIIHHI', blob, off + 8)
        off += 40
        name = name_raw.rstrip(b'\0').decode('ascii', 'replace')
        sections.append({
            'name': name, 'vsize': vsize, 'raw_size': rawsize,
            'raw_ptr': rawptr, 'rel_ptr': relptr, 'nrel': nrel,
            'chars': schars, 'data': b'', 'relocs': [],
        })

    # 符号表 + 字符串表
    symbols = [None] * nsyms
    strtab = b''
    if nsyms and symptr:
        strtab_pos = symptr + nsyms * 18
        if strtab_pos + 4 <= len(blob):
            strtab_size = struct.unpack_from('<I', blob, strtab_pos)[0]
            strtab = blob[strtab_pos:strtab_pos + strtab_size]
        i = 0
        while i < nsyms:
            base = symptr + i * 18
            e = blob[base:base + 18]
            name8 = e[:8]
            if name8[:4] == b'\0\0\0\0':
                str_off = struct.unpack_from('<I', name8, 4)[0]
                name = _cstr(strtab, str_off)
            else:
                name = name8.rstrip(b'\0').decode('ascii', 'replace')
            value, secnum, typ, sclass, naux = struct.unpack_from(
                '<IhHBB', e, 8)
            symbols[i] = {'name': name, 'value': value, 'secnum': secnum,
                          'type': typ, 'sclass': sclass}
            i += 1 + naux

    # 长节名 `/N`
    for sec in sections:
        if sec['name'].startswith('/'):
            try:
                sec['name'] = _cstr(strtab, int(sec['name'][1:]))
            except ValueError:
                pass

    # 节内容 + 重定位
    for sec in sections:
        if sec['chars'] & 0x20000000:
            sec['kind'] = 'code'
        elif sec['name'] == '.drectve':
            sec['kind'] = 'drectve'
        elif (sec['chars'] & 0x00000200) or (sec['chars'] & 0x00000800) \
                or (sec['chars'] & 0x02000000):
            # LNK_INFO / LNK_REMOVE / MEM_DISCARDABLE: 调试信息、签名等，
            # 不放进最终映像
            sec['kind'] = 'skip'
        elif sec['chars'] & 0x00000080:
            # 未初始化数据 (.bss): COFF 里 PointerToRawData 为 0，
            # 大小在 SizeOfRawData / VirtualSize 里
            sec['kind'] = 'bss'
        else:
            sec['kind'] = 'data'
        if sec['raw_ptr'] and sec['raw_size']:
            sec['data'] = blob[sec['raw_ptr']:sec['raw_ptr'] + sec['raw_size']]
        else:
            size = max(sec['vsize'], sec['raw_size'], 0)
            sec['data'] = b'\0' * size
        sec['size'] = len(sec['data'])
        rels = []
        for j in range(sec['nrel']):
            ro = sec['rel_ptr'] + j * 10
            va, symidx, rtype = struct.unpack_from('<IIH', blob, ro)
            rels.append((va, symidx, rtype))
        sec['relocs'] = rels

    # .drectve: /DEFAULTLIB:xxx /ENTRY:yyy /EXPORT:zzz
    libraries = []
    entry = None
    exports = []
    for sec in sections:
        if sec['kind'] != 'drectve':
            continue
        txt = sec['data'].split(b'\0')[0].decode('ascii', 'replace')
        for tok in txt.replace(',', ' ').split():
            low = tok.lower()
            if low.startswith('/defaultlib:') or low.startswith('-defaultlib:'):
                libraries.append(tok.split(':', 1)[1])
            elif low.startswith('/entry:') or low.startswith('-entry:'):
                entry = tok.split(':', 1)[1]
            elif low.startswith('/export:') or low.startswith('-export:'):
                exports.append(tok.split(':', 1)[1])

    return {'sections': sections, 'symbols': symbols,
            'libraries': libraries, 'entry': entry, 'exports': exports}


# ============================================================
# 多目标合并
# ============================================================

def merge_objects(modules, entry_name=None, exports=None, dll=False):
    """把多个已解析的 COFF 模块合并成 build_exe 可用的中间表示。

    只保留从入口可达的节（COMDAT 函数/数据按需拉取），
    因此导入表也只包含实际用到的 API。
    """
    libraries = []
    entry = None
    export_list = list(exports or [])
    for mod in modules:
        for lib in mod['libraries']:
            if lib not in libraries:
                libraries.append(lib)
        if mod.get('entry') and not entry:
            entry = mod['entry']
        for sym in mod.get('exports', []):
            if sym not in export_list:
                export_list.append(sym)

    # ---------- 符号归属: 符号表索引 -> 定义/未定义 ----------
    # sym_info[mi][si] = ('def', mi, sec, value, is_global, name)
    #                  或 ('undef', name)
    sym_info = []
    defs_by_name = {}     # name -> [(mi, sec, value, is_global)]
    global_defs = {}      # name -> (mi, sec, value)  (全局定义优先取第一个)
    for mi, mod in enumerate(modules):
        table = {}
        for si, sym in enumerate(mod['symbols']):
            if sym is None:
                continue
            name = sym['name']
            secnum = sym['secnum']
            if secnum > 0 and secnum <= len(mod['sections']):
                sec = mod['sections'][secnum - 1]
                if sec['kind'] not in ('code', 'data', 'bss'):
                    continue
                is_global = (sym['sclass'] == 2)
                table[si] = ('def', mi, sec, sym['value'], is_global, name)
                defs_by_name.setdefault(name, []).append(
                    (mi, sec, sym['value'], is_global))
                if is_global and name not in global_defs:
                    global_defs[name] = (mi, sec, sym['value'])
            else:
                table[si] = ('undef', name)
        sym_info.append(table)

    # ---------- 找出入口符号/导出符号作为 GC 根 ----------
    root_name = None
    root_def = None
    root_defs = []
    candidates = []
    if entry_name:
        candidates.append(entry_name)
    if dll:
        candidates += ['DllMain', '_DllMainCRTStartup', 'dllmain']
    else:
        if entry:
            candidates.append(entry)
        candidates += ['startup', 'main', '_start', 'mainCRTStartup', 'WinMain']
    for nm in candidates:
        if nm and nm in defs_by_name:
            root_name = nm
            mi, sec, value, _ = defs_by_name[nm][0]
            root_def = (mi, sec)
            root_defs.append((mi, sec))
            break
    if dll:
        # DLL 里被导出的符号也是根（它们可能没有任何函数引用的入口路径）
        for nm in export_list:
            for (mi, sec, value, is_global) in defs_by_name.get(nm, []):
                root_defs.append((mi, sec))

    # ---------- 按需收集节: 入口/导出出发沿重定位可达的节 ----------
    included = set()          # (mi, id(sec))
    queue = []

    def include(mi, sec):
        key = (mi, id(sec))
        if sec['kind'] in ('code', 'data', 'bss') and key not in included:
            included.add(key)
            queue.append((mi, sec))

    if root_defs:
        for d in root_defs:
            include(*d)
    else:
        # 没找到入口/导出: 保守保留全部可分配节
        for mi, mod in enumerate(modules):
            for sec in mod['sections']:
                include(mi, sec)

    while queue:
        mi, sec = queue.pop()
        mod = modules[mi]
        table = sym_info[mi]
        for va, symidx, rtype in sec['relocs']:
            if symidx >= len(mod['symbols']):
                continue
            info = table.get(symidx)
            if not info:
                continue
            if info[0] == 'def':
                include(info[1], info[2])
            else:
                name = info[1]
                resolved = None
                if name in global_defs:
                    resolved = name
                elif name.startswith('__imp_') and name[6:] in global_defs:
                    resolved = name[6:]
                if resolved is not None:
                    gmi, gsec, gval = global_defs[resolved]
                    include(gmi, gsec)

    # 重复全局定义检查（只看被包含的节）
    for name, occ in defs_by_name.items():
        seen = []
        for mi, sec, value, is_global in occ:
            if is_global and (mi, id(sec)) in included:
                loc = (mi, id(sec), value)
                if loc not in seen:
                    seen.append(loc)
        if len(seen) > 1:
            raise ValueError(f'duplicate symbol: {name}')

    # ---------- 合并节: code → 已初始化 data → bss ----------
    code = bytearray()
    data = bytearray()
    placements = [dict() for _ in modules]   # {节对象 id -> 已合并基址}

    for mi, mod in enumerate(modules):
        for sec in mod['sections']:
            if sec['kind'] != 'code' or (mi, id(sec)) not in included:
                continue
            while len(code) % 16:
                code.append(0)
            base = len(code)
            code.extend(sec['data'])
            placements[mi][id(sec)] = base
    for mi, mod in enumerate(modules):
        for sec in mod['sections']:
            if sec['kind'] != 'data' or (mi, id(sec)) not in included:
                continue
            while len(data) % 8:
                data.append(0)
            base = len(data)
            data.extend(sec['data'])
            placements[mi][id(sec)] = base
    data_raw_size = len(data)        # 文件里需要写出的 .data 字节数
    for mi, mod in enumerate(modules):
        for sec in mod['sections']:
            if sec['kind'] != 'bss' or (mi, id(sec)) not in included:
                continue
            while len(data) % 8:
                data.append(0)
            base = len(data)
            data.extend(b'\0' * sec['size'])
            placements[mi][id(sec)] = base

    # ---------- 符号表: 只为被包含节里的符号生成名字 ----------
    code_defs = {}      # qualified name -> offset (code)
    data_defs = {}      # qualified name -> offset (data)
    mod_symbols = []    # 每模块: symidx -> ('code'|'data'|'bss', qname) / ('undef', name)
    entry_qname = None
    for mi, mod in enumerate(modules):
        table = {}
        for si, info in sym_info[mi].items():
            if info is None:
                continue
            if info[0] == 'def':
                _, dmi, sec, value, is_global, name = info
                if (mi, id(sec)) not in included:
                    continue
                base = placements[mi][id(sec)]
                off = base + value
                is_code = (sec['kind'] == 'code')
                dst = code_defs if is_code else data_defs
                if is_global:
                    key = name
                else:
                    key = f'm{mi}${name}'
                    suffix = 1
                    while key in dst:
                        suffix += 1
                        key = f'm{mi}${name}${suffix}'
                dst[key] = off
                table[si] = (sec['kind'], key)
                if root_def is not None and root_def == (mi, sec) and \
                        name == root_name:
                    entry_qname = key
            else:
                table[si] = ('undef', info[1])
        mod_symbols.append(table)

    # ---------- 重定位 ----------
    externs = []        # 只记录实际用到的导入
    relocs = []         # (section, pos, sym, kind, tail, addend)

    def emit_import(name, kind, section, pos, tail, addend):
        if name not in externs:
            externs.append(name)
        relocs.append((section, pos, name, kind, tail, addend))

    for mi, mod in enumerate(modules):
        for sec in mod['sections']:
            if (mi, id(sec)) not in included:
                continue
            base = placements[mi][id(sec)]
            for va, symidx, rtype in sec['relocs']:
                if symidx >= len(mod['symbols']) or mod['symbols'][symidx] is None:
                    raise NotImplementedError(
                        f'invalid relocation symbol index {symidx}')
                if rtype in (0x0004, 0x0005, 0x0006, 0x0007, 0x0008, 0x0009):
                    tail = rtype - IMAGE_REL_AMD64_REL32
                    addend = struct.unpack_from('<i', sec['data'], va)[0]
                    family = 'rel32'
                elif rtype == IMAGE_REL_AMD64_ADDR64:
                    tail = 0
                    addend = struct.unpack_from('<q', sec['data'], va)[0]
                    family = 'addr64'
                elif rtype == IMAGE_REL_AMD64_ADDR32:
                    tail = 0
                    addend = struct.unpack_from('<i', sec['data'], va)[0]
                    family = 'addr32'
                elif rtype == IMAGE_REL_AMD64_ADDR32NB:
                    tail = 0
                    addend = struct.unpack_from('<i', sec['data'], va)[0]
                    family = 'addr32nb'
                else:
                    raise NotImplementedError(
                        f'unsupported COFF relocation type {rtype:#x}')

                sk = mod_symbols[mi].get(symidx)
                if sk is None:
                    continue
                qname = None
                if sk[0] == 'undef':
                    symbol_name = sk[1]
                    if symbol_name in global_defs:
                        qname = symbol_name
                    elif symbol_name.startswith('__imp_') and \
                            symbol_name[6:] in global_defs:
                        qname = symbol_name[6:]
                    else:
                        imp_name = symbol_name[6:] \
                            if symbol_name.startswith('__imp_') else symbol_name
                        is_imp_ptr = symbol_name.startswith('__imp_')
                        if family == 'rel32':
                            if is_imp_ptr:
                                emit_import(imp_name, 'rel32_iat',
                                            sec['kind'], base + va, tail, addend)
                            else:
                                emit_import(imp_name, 'rel32_thunk',
                                            sec['kind'], base + va, tail, addend)
                        elif is_imp_ptr:
                            emit_import(imp_name, family + '_iat',
                                        sec['kind'], base + va, tail, addend)
                        else:
                            raise NotImplementedError(
                                f'{family} relocation to import {imp_name}; '
                                f'only __imp_ form is supported')
                        continue
                else:
                    qname = sk[1]

                if qname not in code_defs and qname not in data_defs:
                    raise NotImplementedError(
                        f'unresolved symbol in relocation: {qname}')
                if family == 'rel32':
                    relocs.append((sec['kind'], base + va, qname,
                                   'rel32', tail, addend))
                else:
                    relocs.append((sec['kind'], base + va, qname,
                                   family, 0, addend))

    return {
        'code': bytes(code),
        'data': bytes(data),
        'data_raw_size': data_raw_size,
        'symbols': code_defs,
        'labels': {},
        'data_labels': data_defs,
        'externs': externs,
        'publics': [],
        'exports': export_list,
        'entry': entry_qname or entry,
        'libraries': libraries,
        'relocs': relocs,
    }

# ============================================================
# PE 写出
# ============================================================

def _build_export_blob(names, rva_of, base_rva, dll_name):
    """生成 IMAGE_EXPORT_DIRECTORY 及配套表。

    names 需已按字典序排好（PE 加载器按名字二分查找）。
    """
    n = len(names)
    funcs_off = 40
    names_off = funcs_off + 4 * n
    ords_off = names_off + 4 * n
    cursor = ords_off + 2 * n
    blob = bytearray(cursor)
    dll_name_off = cursor
    dn = dll_name.encode('ascii', 'replace') + b'\x00'
    blob.extend(dn)
    cursor += len(dn)
    name_rvas = []
    for nm in names:
        name_rvas.append(base_rva + cursor)
        nb = nm.encode('ascii', 'replace') + b'\x00'
        blob.extend(nb)
        cursor += len(nb)
    struct.pack_into('<IIHHIIIIIII', blob, 0,
                     0, 0, 0, 0,
                     base_rva + dll_name_off,     # Name
                     1, n, n,                     # Base, NumberOfFunctions/Names
                     base_rva + funcs_off,        # AddressOfFunctions
                     base_rva + names_off,        # AddressOfNames
                     base_rva + ords_off)         # AddressOfNameOrdinals
    for i, nm in enumerate(names):
        struct.pack_into('<I', blob, funcs_off + i * 4,
                         rva_of(nm) & 0xFFFFFFFF)
        struct.pack_into('<I', blob, names_off + i * 4, name_rvas[i])
        struct.pack_into('<H', blob, ords_off + i * 2, i)
    return bytes(blob)


def build_exe(asm: dict, entry_name=None, dll=False, dll_name='module.dll') -> bytes:
    code = bytearray(asm['code'])
    data = bytearray(asm.get('data', b''))
    data_labels = asm.get('data_labels', {})
    code_symbols = asm.get('symbols', {})
    code_labels = asm.get('labels', {})
    externs = asm.get('externs', [])
    relocs = asm.get('relocs', [])
    export_names = sorted(set(asm.get('exports', []))) if dll else []
    image_base = 0x180000000 if dll else IMAGE_BASE

    # ---------- 导入表 ----------
    imports = {}
    for sym in externs:
        imports[sym] = (_library_for(asm, sym), sym)
    import_index = {sym: i for i, sym in enumerate(imports)}

    by_dll = {}
    for sym, (libname, func) in imports.items():
        by_dll.setdefault(libname, []).append((sym, func))

    # ---------- 重定位分类 ----------
    thunk_kinds = {'rel32_thunk'}
    thunk_syms = []
    for sec, pos, sym, kind, tail, addend in relocs:
        if kind in thunk_kinds:
            if sym not in imports:
                raise NotImplementedError(
                    f'unresolved external symbol: {sym}')
            if sym not in thunk_syms:
                thunk_syms.append(sym)
        elif kind.endswith('_iat'):
            if sym not in imports:
                raise NotImplementedError(
                    f'unresolved external symbol: {sym}')

    # 跳板放在 .text 末尾: FF 25 <disp32>
    THUNK_SIZE = 6
    thunk_offsets = {}
    for i, sym in enumerate(thunk_syms):
        thunk_offsets[sym] = len(code) + i * THUNK_SIZE
    code_len = len(code) + len(thunk_syms) * THUNK_SIZE

    text_raw = align(code_len, FILE_ALIGN)
    idata_off = TEXT_OFF + text_raw

    meta_needed = bool(imports) or bool(export_names)
    idata = bytearray()
    iat_slot_rva = {}
    idt_rva = None
    idata_rva = TEXT_RVA + align(code_len, SECTION_ALIGN) if meta_needed else None

    if imports:
        # 布局: [IDT 项 × (nDLL+1)][每个 DLL: IAT | INT | DLL 名 | Hint/Name ...]
        dll_order = list(by_dll)
        idt_count = len(dll_order) + 1
        cursor = idt_count * 20
        iat_off = {}
        int_off = {}
        name_off = {}
        hint_off = {}
        for libname in dll_order:
            funcs = by_dll[libname]
            iat_off[libname] = cursor
            cursor += 8 * (len(funcs) + 1)
            int_off[libname] = cursor
            cursor += 8 * (len(funcs) + 1)
            name_off[libname] = cursor
            cursor += len(libname.encode('ascii')) + 1
            for sym, func in funcs:
                hint_off[sym] = cursor
                cursor += 2 + len(func.encode('ascii')) + 1

        idata = bytearray(cursor)
        idt_rva = idata_rva
        for j, libname in enumerate(dll_order):
            struct.pack_into('<IIIII', idata, j * 20,
                             idata_rva + int_off[libname], 0, 0,
                             idata_rva + name_off[libname],
                             idata_rva + iat_off[libname])
            dll_bytes = libname.encode('ascii') + b'\x00'
            idata[name_off[libname]:name_off[libname] + len(dll_bytes)] = dll_bytes
            for idx, (sym, func) in enumerate(by_dll[libname]):
                hn_rva = idata_rva + hint_off[sym]
                struct.pack_into('<Q', idata, iat_off[libname] + idx * 8, hn_rva)
                struct.pack_into('<Q', idata, int_off[libname] + idx * 8, hn_rva)
                iat_slot_rva[sym] = idata_rva + iat_off[libname] + idx * 8
                hb = struct.pack('<H', 0) + func.encode('ascii') + b'\x00'
                idata[hint_off[sym]:hint_off[sym] + len(hb)] = hb

    # 导出表先占位求长度（长度只与导出名/DLL 名有关，与 RVA 无关）
    export_rva = None
    export_size = 0
    exp_placeholder_len = 0
    if export_names:
        exp_placeholder_len = len(_build_export_blob(
            export_names, lambda n: 0, idata_rva + len(idata), dll_name))

    meta_len = len(idata) + exp_placeholder_len
    # .data 放在 .idata 之后（没有元数据节时紧跟 .text）
    if data:
        data_rva = ((idata_rva + align(meta_len, SECTION_ALIGN)) if meta_needed
                    else TEXT_RVA + align(code_len, SECTION_ALIGN))
        data_off = idata_off + (align(meta_len, FILE_ALIGN)
                                if meta_needed else 0)
    else:
        data_rva = data_off = 0

    def defined_rva(name):
        if name in data_labels:
            return data_rva + data_labels[name]
        if name in code_symbols:
            return TEXT_RVA + code_symbols[name]
        if name in code_labels:
            return TEXT_RVA + code_labels[name]
        raise NotImplementedError(f'unresolved external symbol: {name}')

    # ---------- 回填重定位 ----------
    for sec, pos, sym, kind, tail, addend in relocs:
        buf = code if sec == 'code' else data
        site_base = TEXT_RVA if sec == 'code' else data_rva
        if kind == 'rel32':
            target_rva = defined_rva(sym)
            val = target_rva - (site_base + pos + 4 + tail) + addend
            struct.pack_into('<i', buf, pos, val)
        elif kind == 'rel32_iat':
            target_rva = iat_slot_rva[sym]
            val = target_rva - (site_base + pos + 4 + tail) + addend
            struct.pack_into('<i', buf, pos, val)
        elif kind == 'rel32_thunk':
            target_rva = TEXT_RVA + thunk_offsets[sym]
            val = target_rva - (site_base + pos + 4 + tail) + addend
            struct.pack_into('<i', buf, pos, val)
        elif kind in ('addr64', 'addr64_iat'):
            target_rva = iat_slot_rva[sym] if kind.endswith('_iat') \
                else defined_rva(sym)
            struct.pack_into('<Q', buf, pos, image_base + target_rva + addend)
        elif kind in ('addr32', 'addr32_iat'):
            target_rva = iat_slot_rva[sym] if kind.endswith('_iat') \
                else defined_rva(sym)
            struct.pack_into('<I', buf, pos, (image_base + target_rva + addend) & 0xFFFFFFFF)
        elif kind in ('addr32nb', 'addr32nb_iat'):
            target_rva = iat_slot_rva[sym] if kind.endswith('_iat') \
                else defined_rva(sym)
            struct.pack_into('<I', buf, pos, (target_rva + addend) & 0xFFFFFFFF)
        else:
            raise NotImplementedError(f'unsupported relocation kind {kind}')

    # 追加导出表到元数据节（.idata/.edata）
    if export_names:
        export_rva = idata_rva + len(idata)
        blob = _build_export_blob(export_names, defined_rva,
                                  export_rva, dll_name)
        export_size = len(blob)
        idata.extend(blob)

    idata_raw = align(len(idata), FILE_ALIGN) if meta_needed else 0
    idata_padded = (bytes(idata) + b'\x00' * (idata_raw - len(idata))
                    if meta_needed else b'')

    # 追加跳板: jmp qword ptr [rip + iat_slot]
    for sym in thunk_syms:
        thunk_rva = TEXT_RVA + thunk_offsets[sym]
        disp = iat_slot_rva[sym] - (thunk_rva + THUNK_SIZE)
        code.extend(bytes([0xFF, 0x25]) + struct.pack('<i', disp))

    code_padded = bytes(code) + b'\x00' * (text_raw - len(code))

    data_file_len = min(len(data), asm.get('data_raw_size', len(data))) \
        if data else 0
    data_raw = align(data_file_len, FILE_ALIGN) if data else 0
    data_padded = (bytes(data[:data_file_len]) +
                   b'\x00' * (data_raw - data_file_len) if data else b'')

    entry_off = _resolve_entry(entry_name, asm, dll=dll)
    entry_rva = 0 if entry_off is None else TEXT_RVA + entry_off

    end_rva = TEXT_RVA + code_len
    if meta_needed:
        end_rva = idata_rva + len(idata)
    if data:
        end_rva = data_rva + len(data)
    size_of_image = align(end_rva, SECTION_ALIGN)

    # ---- DOS header ----
    dos = bytearray(64)
    dos[0:2] = b'MZ'
    struct.pack_into('<I', dos, 0x3C, 0x40)

    # ---- NT headers ----
    pe_sig = b'PE\x00\x00'
    n_sections = 1 + (1 if meta_needed else 0) + (1 if data else 0)
    coff_chars = 0x0022 | (0x2000 if dll else 0)
    coff = struct.pack('<HHIIIHH',
                       0x8664, n_sections, 0, 0, 0, 0xF0, coff_chars)

    opt = bytearray(0xF0)
    struct.pack_into('<H', opt, 0x00, 0x20B)
    struct.pack_into('<I', opt, 0x04, text_raw)
    struct.pack_into('<I', opt, 0x08, idata_raw + data_raw)
    struct.pack_into('<I', opt, 0x10, entry_rva)
    struct.pack_into('<I', opt, 0x14, TEXT_RVA)
    struct.pack_into('<Q', opt, 0x18, image_base)
    struct.pack_into('<I', opt, 0x20, SECTION_ALIGN)
    struct.pack_into('<I', opt, 0x24, FILE_ALIGN)
    struct.pack_into('<H', opt, 0x28, 6)
    struct.pack_into('<H', opt, 0x30, 6)
    struct.pack_into('<I', opt, 0x38, size_of_image)
    struct.pack_into('<I', opt, 0x3C, TEXT_OFF)
    struct.pack_into('<H', opt, 0x44, 3)
    struct.pack_into('<H', opt, 0x46, 0)
    struct.pack_into('<Q', opt, 0x48, 0x100000)
    struct.pack_into('<Q', opt, 0x50, 0x1000)
    struct.pack_into('<Q', opt, 0x58, 0x100000)
    struct.pack_into('<Q', opt, 0x60, 0x1000)
    struct.pack_into('<I', opt, 0x6C, 16)

    if export_names:
        # 导出表 DataDirectory (索引 0，偏移 0x70)
        struct.pack_into('<II', opt, 0x70, export_rva, export_size)
    if imports:
        # 导入表 DataDirectory (索引 1，偏移 0x78)
        struct.pack_into('<II', opt, 0x70 + 8, idt_rva,
                         20 * (len(by_dll) + 1))

    # 节表
    sections = struct.pack('<8sIIIIIIHHI',
                           b'.text\x00\x00\x00', len(code), TEXT_RVA,
                           text_raw, TEXT_OFF, 0, 0, 0, 0, 0x60000020)
    if meta_needed:
        meta_name = b'.idata\x00\x00' if imports else b'.edata\x00\x00'
        sections += struct.pack('<8sIIIIIIHHI',
                                meta_name, len(idata), idata_rva,
                                idata_raw, idata_off, 0, 0, 0, 0,
                                0xC0000040)
    if data:
        sections += struct.pack('<8sIIIIIIHHI',
                                b'.data\x00\x00\x00', len(data), data_rva,
                                data_raw, data_off, 0, 0, 0, 0,
                                0xC0000040)

    headers = bytes(dos) + pe_sig + coff + bytes(opt) + sections
    headers = headers.ljust(TEXT_OFF, b'\x00')

    return headers + code_padded + idata_padded + data_padded


# ============================================================
# 命令行
# ============================================================

def load_module(path):
    """按扩展名加载输入：.asm 先汇编成 COFF 再解析，其它当作 COFF (.obj)。"""
    if path.lower().endswith(('.obj', '.o')):
        return parse_obj(open(path, 'rb').read())
    from uasm import assemble, build_obj
    src = open(path, 'r', encoding='utf-8').read()
    return parse_obj(build_obj(assemble(src)))


def main(argv):
    import os
    inputs, out, entry = [], None, None
    dll_flag = False
    exports_cli = []
    dll_name = None
    i = 1
    while i < len(argv):
        a = argv[i]
        if a in ('-o', '--output'):
            out = argv[i + 1]
            i += 2
        elif a in ('-e', '--entry'):
            entry = argv[i + 1]
            i += 2
        elif a in ('--export', '--exports'):
            exports_cli.append(argv[i + 1])
            i += 2
        elif a == '--dll':
            dll_flag = True
            i += 1
        elif a == '--dll-name':
            dll_name = argv[i + 1]
            i += 2
        elif a.startswith('-'):
            raise SystemExit(f'unknown option: {a}')
        else:
            inputs.append(a)
            i += 1
    # 兼容旧用法: link.py src.asm out.exe|out.dll
    if out is None and len(inputs) == 2 and not \
            inputs[1].lower().endswith(('.obj', '.o', '.asm')):
        out = inputs[1]
        inputs = inputs[:1]
    if not inputs or out is None:
        print('usage: python link.py <in.asm|in.obj> [...] -o <out.exe|out.dll> '
              '[-e entry] [--dll] [--export name]... [--dll-name name]')
        raise SystemExit(1)
    is_dll = dll_flag or out.lower().endswith('.dll')
    if dll_name is None:
        dll_name = os.path.basename(out)
    modules = [load_module(p) for p in inputs]
    merged = merge_objects(modules, entry_name=entry, exports=exports_cli,
                           dll=is_dll)
    exe = build_exe(merged, entry_name=entry, dll=is_dll, dll_name=dll_name)
    open(out, 'wb').write(exe)
    print(f'wrote {out} ({len(exe)} bytes)')


if __name__ == '__main__':
    import sys
    main(sys.argv)
