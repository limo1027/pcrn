#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""link.py — 迷你链接器：把 .asm / .obj / .o 链接成 Windows PE 或 Linux ELF

用法:
  python link.py <input.asm|input.obj|input.o> [...] -o <out.exe|out.elf|out.so>
                 [-e entry] [--format pe|elf] [--dll|--shared]
                 [--export name]... [--dll-name name] [--lib soname]...
  python link.py <input.asm> <out.exe>            (兼容旧用法)

支持: COFF (.obj) 与 ELF64 (.o) 解析、多目标混合合并、符号解析
      (GLOBAL/STATIC/PUBLIC)、AMD64 重定位 (REL32/REL32_1..5/ADDR64/
      ADDR32/ADDR32NB)、PE 导入/导出表；ELF 可执行文件/共享库、
      动态符号表与 GOT/GLOB_DAT 导入、R_X86_64_RELATIVE 重定位。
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

# ELF64 常量 (x86-64, little-endian)
ELF_MAGIC = b'\x7fELF'
ET_EXEC = 2
ET_DYN = 3
EM_X86_64 = 62
PT_LOAD = 1
PT_DYNAMIC = 2
PT_INTERP = 3
PT_GNU_STACK = 0x6474E551
PF_X = 1
PF_W = 2
PF_R = 4
SHT_NULL = 0
SHT_PROGBITS = 1
SHT_SYMTAB = 2
SHT_STRTAB = 3
SHT_RELA = 4
SHT_HASH = 5
SHT_DYNAMIC = 6
SHT_NOTE = 7
SHT_NOBITS = 8
SHT_DYNSYM = 11
SHF_WRITE = 0x1
SHF_ALLOC = 0x2
SHF_EXECINSTR = 0x4
STB_LOCAL = 0
STB_GLOBAL = 1
STB_WEAK = 2
STT_NOTYPE = 0
STT_OBJECT = 1
STT_FUNC = 2
R_X86_64_64 = 1
R_X86_64_PC32 = 2
R_X86_64_PLT32 = 4
R_X86_64_GLOB_DAT = 6
R_X86_64_RELATIVE = 8
R_X86_64_GOTPCREL = 9
R_X86_64_32 = 10
R_X86_64_32S = 11
R_X86_64_GOTPCRELX = 41
R_X86_64_REX_GOTPCRELX = 42
DT_NULL = 0
DT_NEEDED = 1
DT_HASH = 4
DT_STRTAB = 5
DT_SYMTAB = 6
DT_RELA = 7
DT_RELASZ = 8
DT_RELAENT = 9
DT_STRSZ = 10
DT_SYMENT = 11
DT_SONAME = 14
ELF_PAGE = 0x1000
ELF_BASE = 0x400000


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


def parse_elf(blob):
    """解析 AMD64 ELF64 可重定位目标文件 (ET_REL)，返回模块描述 dict。

    返回结构与 parse_obj() 一致（便于共用 merge_objects）：
    ELF 的 RELA 重定 relocate 被转换成 COFF 风格的“加数写在节内容里”的形式，
    并使用 COFF 的重定位类型编号；这样多目标合并与后续 PE/ELF 写出都能复用。
    """
    if len(blob) < 64 or blob[:4] != ELF_MAGIC:
        raise ValueError('not an ELF file')
    if blob[4] != 2:
        raise NotImplementedError('only 64-bit ELF is supported')
    if blob[5] != 1:
        raise NotImplementedError('only little-endian ELF is supported')
    (e_type, e_machine, e_version, e_entry, e_phoff, e_shoff, e_flags,
     e_ehsize, e_phentsize, e_phnum, e_shentsize, e_shnum,
     e_shstrndx) = struct.unpack_from('<HHIQQQIHHHHHH', blob, 16)
    if e_type != 1:
        raise NotImplementedError(
            f'only relocatable ELF objects (ET_REL) are supported as input, '
            f'got e_type={e_type}')
    if e_machine != EM_X86_64:
        raise NotImplementedError(f'unsupported ELF machine: {e_machine}')
    if e_shoff == 0 or e_shnum == 0:
        raise ValueError('ELF object has no section header table')
    if e_shentsize and e_shentsize != 64:
        raise NotImplementedError(
            f'unsupported ELF section header size: {e_shentsize}')

    shdrs = []
    for i in range(e_shnum):
        shdrs.append(struct.unpack_from(
            '<IIQQQQIIQQ', blob, e_shoff + i * 64))

    def section_bytes(sh):
        _, typ, _, _, off, size, _, _, _, _ = sh
        if typ == SHT_NOBITS:
            return b'\x00' * size
        if size == 0 or off >= len(blob):
            return b''
        return blob[off:off + size]

    shstrtab = b''
    if 0 <= e_shstrndx < len(shdrs):
        shstrtab = bytes(section_bytes(shdrs[e_shstrndx]))

    def sh_name(sh):
        if not sh[0]:
            return ''
        return _cstr(shstrtab, sh[0])

    # ---------- 节分类 ----------
    skip_prefixes = ('.rela', '.rel', '.eh_frame', '.note', '.comment',
                     '.debug', '.gcc_except', '.llvm_addrsig', '.gnu',
                     '.tdata', '.tbss')
    sections = []
    libraries = []
    entry = None
    exports = []
    for idx in range(1, e_shnum):
        name, typ, flags, addr, offset, size, link, info, align, entsize = \
            shdrs[idx]
        name = sh_name(shdrs[idx])
        sec = {
            'name': name, 'vsize': size, 'raw_size': size,
            'raw_ptr': offset, 'rel_ptr': 0, 'nrel': 0,
            'chars': 0, 'data': bytearray(), 'relocs': [],
            'type': typ, 'flags': flags, 'link': link, 'info': info,
            'entsize': entsize, 'align': align,
        }
        if name == '.drectve':
            sec['kind'] = 'drectve'
            sec['data'] = bytearray(section_bytes(shdrs[idx]))
            txt = bytes(sec['data']).split(b'\0')[0].decode(
                'ascii', 'replace')
            for tok in txt.replace(',', ' ').split():
                low = tok.lower()
                if low.startswith('/defaultlib:') or \
                        low.startswith('-defaultlib:'):
                    libraries.append(tok.split(':', 1)[1])
                elif low.startswith('/entry:') or low.startswith('-entry:'):
                    entry = tok.split(':', 1)[1]
                elif low.startswith('/export:') or \
                        low.startswith('-export:'):
                    exports.append(tok.split(':', 1)[1])
        elif typ in (SHT_NULL, SHT_SYMTAB, SHT_STRTAB, SHT_RELA,
                     SHT_NOTE) or typ in (9, 17, 18) or \
                name in ('.symtab', '.strtab', '.shstrtab') or \
                name.startswith(skip_prefixes):
            sec['kind'] = 'skip'
        elif (flags & SHF_ALLOC) and (flags & SHF_EXECINSTR):
            sec['kind'] = 'code'
            sec['chars'] = 0x60000020
            sec['data'] = bytearray(section_bytes(shdrs[idx]))
        elif (flags & SHF_ALLOC) and typ == SHT_NOBITS:
            sec['kind'] = 'bss'
            sec['chars'] = 0x00000080
            sec['data'] = bytearray(b'\x00' * size)
        elif (flags & SHF_ALLOC) and typ in (SHT_PROGBITS, SHT_DYNAMIC,
                                             14, 15):
            # .data / .rodata / .init_array / .fini_array 等
            sec['kind'] = 'data'
            sec['chars'] = 0xC0000040
            sec['data'] = bytearray(section_bytes(shdrs[idx]))
        else:
            sec['kind'] = 'skip'
        sec['size'] = len(sec['data'])
        sections.append(sec)

    # ---------- 符号表 ----------
    symbols = []
    symtab_sh = None
    for sh in shdrs:
        if sh[1] == SHT_SYMTAB:
            symtab_sh = sh
            break
    if symtab_sh is not None:
        _, _, _, _, sym_off, sym_size, sym_link, _, _, sym_ent = symtab_sh
        strtab = b''
        if 0 <= sym_link < len(shdrs):
            strtab = bytes(section_bytes(shdrs[sym_link]))
        ent = sym_ent or 24
        count = sym_size // ent
        for i in range(count):
            st_name, st_info, st_other, st_shndx, st_value, st_size = \
                struct.unpack_from('<IBBHQQ', blob, sym_off + i * ent)
            name = _cstr(strtab, st_name) if st_name else ''
            bind = st_info >> 4
            typ = st_info & 0xF
            if st_shndx == 0:
                secnum = 0
                sclass = 2
            elif 1 <= st_shndx < e_shnum:
                secnum = st_shndx
                sclass = 2 if bind in (STB_GLOBAL, STB_WEAK) else 3
            elif st_shndx == 0xFFF1:      # SHN_ABS
                secnum = 0
                sclass = 3
            else:
                secnum = 0
                sclass = 2
            symbols.append({
                'name': name, 'value': st_value, 'secnum': secnum,
                'type': 0x20 if typ == STT_FUNC else 0,
                'sclass': sclass,
            })

    # ---------- RELA 重定位 → COFF 风格 ----------
    for idx in range(1, e_shnum):
        sh = shdrs[idx]
        typ = sh[1]
        if typ == 9:      # SHT_REL（无显式加数）
            target = sh[7]
            if 1 <= target < e_shnum and \
                    sections[target - 1]['kind'] in ('code', 'data'):
                raise NotImplementedError(
                    'ELF SHT_REL relocations are not supported; use RELA')
            continue
        if typ != SHT_RELA:
            continue
        target = sh[7]
        if not (1 <= target < e_shnum):
            continue
        sec = sections[target - 1]
        if sec['kind'] not in ('code', 'data'):
            continue
        rel_off, rel_size, rel_ent = sh[4], sh[5], sh[9] or 24
        for k in range(rel_size // rel_ent):
            r_offset, r_info, r_addend = struct.unpack_from(
                '<QQq', blob, rel_off + k * rel_ent)
            symidx = r_info >> 32
            rtype = r_info & 0xFFFFFFFF
            buf = sec['data']
            if rtype == 0:
                continue
            if rtype in (R_X86_64_PC32, R_X86_64_PLT32):
                if r_offset + 4 > len(buf):
                    raise ValueError('ELF relocation offset out of range')
                # COFF REL32: S + A_coff - (P + 4)；ELF PC32: S + A - P
                coff_type = IMAGE_REL_AMD64_REL32
                struct.pack_into('<i', buf, r_offset, r_addend + 4)
            elif rtype == R_X86_64_64:
                if r_offset + 8 > len(buf):
                    raise ValueError('ELF relocation offset out of range')
                coff_type = IMAGE_REL_AMD64_ADDR64
                struct.pack_into('<q', buf, r_offset, r_addend)
            elif rtype in (R_X86_64_32, R_X86_64_32S):
                if r_offset + 4 > len(buf):
                    raise ValueError('ELF relocation offset out of range')
                coff_type = IMAGE_REL_AMD64_ADDR32
                v = r_addend & 0xFFFFFFFF
                if v >= 0x80000000:
                    v -= 0x100000000
                struct.pack_into('<i', buf, r_offset, v)
            elif rtype in (R_X86_64_GOTPCREL, R_X86_64_GOTPCRELX,
                           R_X86_64_REX_GOTPCRELX):
                raise NotImplementedError(
                    'ELF GOTPCREL relocations are not supported; '
                    'use rip-relative external references')
            else:
                raise NotImplementedError(
                    f'unsupported ELF relocation type {rtype}')
            sec['relocs'].append((r_offset, symidx, coff_type))

    return {'sections': sections, 'symbols': symbols,
            'libraries': libraries, 'entry': entry, 'exports': exports,
            'format': 'elf'}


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
                            # 非 __imp_ 的绝对地址引用外部符号：ELF 后端会生成
                            # 运行期符号重定位；PE 后端会明确报“不支持”。
                            emit_import(imp_name, family + '_ext',
                                        sec['kind'], base + va, tail, addend)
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
# cpcrn raw executable image（无 PE/ELF 头）
# ============================================================

def _raw_import_library(asm, sym, platform):
    if platform == 'windows':
        try:
            return _library_for(asm, sym)
        except NotImplementedError:
            return 'kernel32.dll'
    # Linux 运行时/平台层的外部符号来自 libc 与 libm。
    if sym == 'sqrt':
        return 'libm.so.6'
    return 'libc.so.6'


def build_raw_image(asm, export_pairs=None, platform='windows'):
    """把 merge_objects() 的结果变成可直接映射进可执行内存的原始映像。

    - 返回值 (prefix, info)：prefix 是“代码 + 对齐 + 已初始化数据前缀”，
      文件从第 0 字节起就是机器码；info 描述内存大小、导入表、重定位和导出
      符号偏移，供 cpcrn 清单元数据与内存加载器使用。
    - 所有地址都按 image base = 0 预先计算；需要 image base 的绝对地址
      （addr64）和外部导入指针以重定位记录交给加载器回填。
    - 不生成 DOS/PE/ELF 头。代码段末尾追加 `jmp qword ptr [rip+slot]`
      跳板，导入槽放在完整 data 之后（BSS 尾部，加载时为零）。
    """
    code = bytearray(asm.get('code', b''))
    data = bytearray(asm.get('data', b''))
    data_raw_size = min(asm.get('data_raw_size', len(data)), len(data))
    data_labels = asm.get('data_labels', {})
    code_symbols = asm.get('symbols', {})
    code_labels = asm.get('labels', {})
    externs = list(asm.get('externs', []))
    relocs = list(asm.get('relocs', []))
    import_index = {sym: i for i, sym in enumerate(externs)}

    thunk_syms = []
    for sec, pos, sym, kind, tail, addend in relocs:
        if kind in ('rel32_thunk', 'rel32_iat') and sym not in import_index:
            raise NotImplementedError(f'unresolved external symbol: {sym}')
        if kind == 'rel32_thunk' and sym not in thunk_syms:
            thunk_syms.append(sym)

    # 跳板：jmp qword ptr [rip+disp32]
    thunk_offsets = {}
    for sym in thunk_syms:
        thunk_offsets[sym] = len(code)
        code.extend(b'\xFF\x25\x00\x00\x00\x00')

    # 导入槽放在 data 的完整内存布局（含 BSS）之后。
    slot_base = (len(data) + 7) & ~7
    data_start = (len(code) + 15) & ~15
    memory_size = data_start + slot_base + 8 * len(externs)

    def defined_offset(name):
        if name in data_labels:
            return data_start + data_labels[name]
        if name in code_symbols:
            return code_symbols[name]
        if name in code_labels:
            return code_labels[name]
        raise NotImplementedError(f'unresolved symbol in cpcrn image: {name}')

    def slot_offset(sym):
        return data_start + slot_base + 8 * import_index[sym]

    # 回填跳板目标（槽地址不依赖加载基址）
    for sym in thunk_syms:
        off = thunk_offsets[sym]
        disp = slot_offset(sym) - (off + 6)
        struct.pack_into('<i', code, off + 2, disp)

    raw_relocs = []
    for sec, pos, sym, kind, tail, addend in relocs:
        buf = code if sec == 'code' else data
        site = pos if sec == 'code' else data_start + pos
        if kind == 'rel32':
            target = defined_offset(sym)
            struct.pack_into('<i', buf, pos,
                             target - (site + 4 + tail) + addend)
        elif kind == 'rel32_thunk':
            target = thunk_offsets[sym]
            struct.pack_into('<i', buf, pos,
                             target - (site + 4 + tail) + addend)
        elif kind == 'rel32_iat':
            target = slot_offset(sym)
            struct.pack_into('<i', buf, pos,
                             target - (site + 4 + tail) + addend)
        elif kind == 'addr64':
            raw_relocs.append({
                'offset': site, 'kind': 'base64',
                'target': defined_offset(sym), 'addend': addend})
        elif kind == 'addr64_iat':
            raw_relocs.append({
                'offset': site, 'kind': 'base64',
                'target': slot_offset(sym), 'addend': addend})
        elif kind == 'addr64_ext':
            raw_relocs.append({
                'offset': site, 'kind': 'import64',
                'import': import_index[sym], 'addend': addend})
        elif kind == 'addr32nb':
            struct.pack_into('<I', buf, pos,
                             (defined_offset(sym) + addend) & 0xFFFFFFFF)
        elif kind == 'addr32nb_iat':
            struct.pack_into('<I', buf, pos,
                             (slot_offset(sym) + addend) & 0xFFFFFFFF)
        elif kind in ('addr32', 'addr32_iat'):
            target = (defined_offset(sym) if kind == 'addr32'
                      else slot_offset(sym))
            raw_relocs.append({
                'offset': site, 'kind': 'addr32',
                'target': target, 'addend': addend})
        elif kind in ('addr32_ext', 'addr32_iat_ext'):
            raw_relocs.append({
                'offset': site, 'kind': 'import32',
                'import': import_index[sym], 'addend': addend})
        else:
            raise NotImplementedError(
                f'unsupported relocation in cpcrn raw image: {kind}')

    # 每个外部符号一个指针槽；加载器解析后写入。
    for sym in externs:
        raw_relocs.append({
            'offset': slot_offset(sym), 'kind': 'import64',
            'import': import_index[sym], 'addend': 0})

    imports = [{
        'name': sym,
        'library': _raw_import_library(asm, sym, platform),
    } for sym in externs]

    exports = []
    for public, wrapper in (export_pairs or []):
        if wrapper in code_symbols:
            off = code_symbols[wrapper]
        elif wrapper in code_labels:
            off = code_labels[wrapper]
        else:
            raise NotImplementedError(
                f'cpcrn export symbol not found: {wrapper}')
        exports.append({'name': public, 'offset': off})

    prefix = (bytes(code) + b'\x00' * (data_start - len(code))
              + bytes(data[:data_raw_size]))
    info = {
        'platform': platform,
        'arch': 'x86_64',
        'image_size': memory_size,
        'file_image_size': len(prefix),
        'code_size': len(code),
        'data_offset': data_start,
        'data_size': len(data),
        'data_raw_size': data_raw_size,
        'import_slots': slot_base,
        'exports': exports,
        'imports': imports,
        'relocs': raw_relocs,
    }
    return prefix, info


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
# ELF64 写出
# ============================================================

def _elf_hash(name):
    """ELF SysV 哈希（.hash 节与 DT_HASH 使用）。"""
    h = 0
    for c in name.encode('ascii', 'replace'):
        h = ((h << 4) + c) & 0xFFFFFFFF
        g = h & 0xF0000000
        if g:
            h ^= g >> 24
        h &= ~g
    return h & 0xFFFFFFFF


def _elf_align(n, a):
    return (n + a - 1) & ~(a - 1)


def build_elf(asm: dict, entry_name=None, shared=False, dll_name='module.so',
              needed_libs=None, exports=None, interp=None) -> bytes:
    """把 merge_objects() 的结果写出成 x86-64 Linux ELF 文件。

    - shared=False: ET_EXEC 可执行文件（固定基址 0x400000）
    - shared=True:  ET_DYN 共享库（可导出符号，可重复被 dlopen/依赖加载）
    外部符号（asm['externs']）通过 GOT + R_X86_64_GLOB_DAT 动态解析，
    默认依赖 libc.so.6；数据里的绝对地址在共享库中生成 R_X86_64_RELATIVE。
    """
    import os

    code = bytearray(asm.get('code', b''))
    data = bytearray(asm.get('data', b''))
    data_raw_size = asm.get('data_raw_size', len(data))
    data_raw_size = min(data_raw_size, len(data))
    data_labels = asm.get('data_labels', {})
    code_symbols = asm.get('symbols', {})
    code_labels = asm.get('labels', {})
    externs = list(asm.get('externs', []))
    relocs = list(asm.get('relocs', []))

    base = 0 if shared else ELF_BASE
    text_rva = ELF_PAGE

    def defined_rva(name):
        if name in data_labels:
            return data_rva + data_labels[name]
        if name in code_symbols:
            return text_rva + code_symbols[name]
        if name in code_labels:
            return text_rva + code_labels[name]
        raise NotImplementedError(f'unresolved external symbol: {name}')

    # ---------- 导出符号 ----------
    if exports is not None:
        export_names = sorted(set(exports))
    elif shared:
        export_names = sorted(set(asm.get('exports', [])))
    else:
        export_names = []
    export_names = [n for n in export_names if n]
    export_set = set(export_names)
    export_infos = []
    for name in export_names:
        if name in data_labels:
            export_infos.append((name, 'data'))
        elif name in code_symbols or name in code_labels:
            export_infos.append((name, 'code'))
        else:
            raise NotImplementedError(f'export symbol not found: {name}')

    # ---------- 导入符号 / GOT / 跳板 ----------
    import_names = sorted(set(externs) - export_set)
    import_set = set(import_names)

    thunk_syms = []
    got_syms = []
    for sec, pos, sym, kind, tail, addend in relocs:
        if kind == 'rel32_thunk' or kind.endswith('_iat'):
            if sym not in import_set:
                raise NotImplementedError(
                    f'unresolved external symbol: {sym}')
            if sym not in got_syms:
                got_syms.append(sym)
            if kind == 'rel32_thunk' and sym not in thunk_syms:
                thunk_syms.append(sym)
        elif kind.endswith('_ext'):
            if sym not in import_set:
                raise NotImplementedError(
                    f'unresolved external symbol: {sym}')

    THUNK_SIZE = 6
    thunk_offsets = {}
    for sym in thunk_syms:
        thunk_offsets[sym] = len(code)
        code.extend(b'\xFF\x25\x00\x00\x00\x00')   # jmp qword ptr [rip+got]
    code_len = len(code)
    got_index = {sym: i for i, sym in enumerate(got_syms)}

    # ---------- 依赖库 / 解释器 ----------
    if needed_libs is None:
        libs = []
        for lib in asm.get('libraries', []):
            b = lib.rsplit('\\', 1)[-1].rsplit('/', 1)[-1].strip('<>')
            if '.so' in b and b.lower() not in [x.lower() for x in libs]:
                libs.append(b)
        if import_names and not libs:
            libs = ['libc.so.6']
    else:
        libs = [str(x) for x in needed_libs]
    interp_name = interp or '/lib64/ld-linux-x86-64.so.2'
    dynamic = bool(import_names) or shared or bool(export_infos)

    # ---------- 动态字符串 / 动态符号 / 哈希 ----------
    dynstr = bytearray(b'\x00')
    dyn_name_off = {}

    def dyn_name(name):
        if name not in dyn_name_off:
            dyn_name_off[name] = len(dynstr)
            dynstr.extend(name.encode('ascii', 'replace') + b'\x00')
        return dyn_name_off[name]

    for name, _ in export_infos:
        dyn_name(name)
    for name in import_names:
        dyn_name(name)
    for lib in libs:
        dyn_name(lib)
    if shared and dll_name:
        dyn_name(dll_name)

    nexports = len(export_infos)
    nimports = len(import_names)
    ndynsym = 1 + nexports + nimports
    dynsym_index = {}
    for i, (name, _) in enumerate(export_infos):
        dynsym_index[name] = 1 + i
    for i, name in enumerate(import_names):
        dynsym_index[name] = 1 + nexports + i

    hash_blob = b''
    if export_infos:
        nbucket = max(1, nexports)
        buckets = [0] * nbucket
        chains = [0] * ndynsym
        for i, (name, _) in enumerate(export_infos):
            idx = 1 + i
            b = _elf_hash(name) % nbucket
            chains[idx] = buckets[b]
            buckets[b] = idx
        hash_blob = struct.pack('<II', nbucket, ndynsym) + \
            struct.pack(f'<{nbucket}I', *buckets) + \
            struct.pack(f'<{ndynsym}I', *chains)

    # ---------- 统计运行期重定位 ----------
    ext_reloc_count = 0
    relative_count = 0
    for sec, pos, sym, kind, tail, addend in relocs:
        if kind.endswith('_ext'):
            if kind in ('addr32nb_ext',):
                raise NotImplementedError(
                    f'ELF does not support image-relative external '
                    f'relocation: {sym}')
            ext_reloc_count += 1
        elif kind in ('addr32', 'addr32_iat') and shared:
            raise NotImplementedError(
                'ELF shared library cannot use 32-bit absolute address '
                f'relocation to {sym}')
        elif shared and kind in ('addr64', 'addr64_iat'):
            relative_count += 1
    nrela = len(got_syms) + ext_reloc_count + relative_count

    # ---------- 动态段标签（先算数量，布局后回填地址） ----------
    tags = []
    if dynamic:
        for lib in libs:
            tags.append((DT_NEEDED, dyn_name_off[lib]))
        if hash_blob:
            tags.append((DT_HASH, 'hash'))
        tags.append((DT_STRTAB, 'dynstr'))
        tags.append((DT_SYMTAB, 'dynsym'))
        tags.append((DT_STRSZ, len(dynstr)))
        tags.append((DT_SYMENT, 24))
        if nrela:
            tags.append((DT_RELA, 'rela'))
            tags.append((DT_RELASZ, 24 * nrela))
            tags.append((DT_RELAENT, 24))
        if shared and dll_name:
            tags.append((DT_SONAME, dyn_name_off[dll_name]))
        tags.append((DT_NULL, 0))
    dynamic_size = 16 * len(tags)

    # ---------- 文件/内存布局 ----------
    text_off = ELF_PAGE
    ro_secs = []            # (name, size, align, content_name)
    if dynamic and not shared:
        ro_secs.append(('.interp', len(interp_name) + 1, 1, 'interp'))
    if dynamic:
        ro_secs.append(('.dynsym', 24 * ndynsym, 8, 'dynsym'))
        ro_secs.append(('.dynstr', len(dynstr), 1, 'dynstr'))
        if hash_blob:
            ro_secs.append(('.hash', len(hash_blob), 8, 'hash'))
        if nrela:
            ro_secs.append(('.rela.dyn', 24 * nrela, 8, 'rela'))

    ro_off = _elf_align(text_off + code_len, ELF_PAGE)
    ro_layout = {}
    cursor = 0
    for name, size, align, content_name in ro_secs:
        cursor = _elf_align(cursor, align)
        ro_layout[content_name] = {'off': cursor, 'size': size,
                                   'rva': ro_off + cursor}
        ro_layout[name] = ro_layout[content_name]
        cursor += size
    ro_len = cursor

    rw_off = _elf_align(ro_off + ro_len, ELF_PAGE)
    rw_cursor = 0
    dynamic_rel = None
    if dynamic:
        dynamic_rel = _elf_align(rw_cursor, 8)
        rw_cursor = dynamic_rel + dynamic_size
    got_rel = None
    if got_syms:
        got_rel = _elf_align(rw_cursor, 8)
        rw_cursor = got_rel + 8 * len(got_syms)
    data_rel = None
    data_rva = rw_off
    if data_raw_size:
        data_rel = _elf_align(rw_cursor, 8)
        data_rva = rw_off + data_rel
        rw_cursor = data_rel + data_raw_size
    bss_rel = None
    bss_size = 0
    bss_start_in_data = _elf_align(data_raw_size, 8)
    if len(data) > bss_start_in_data:
        bss_size = len(data) - bss_start_in_data
        bss_rel = _elf_align(rw_cursor, 8)
        rw_cursor = bss_rel + bss_size
    rw_filesz = (data_rel + data_raw_size) if data_raw_size else rw_cursor
    if bss_size and not data_raw_size:
        rw_filesz = rw_cursor - bss_size if rw_filesz == rw_cursor else rw_filesz
    rw_memsz = rw_cursor
    has_rw = bool(dynamic or got_syms or data_raw_size or bss_size)
    got_rva = (rw_off + got_rel) if got_rel is not None else None

    def got_slot_rva(sym):
        if sym not in got_index or got_rva is None:
            raise NotImplementedError(f'unresolved external symbol: {sym}')
        return got_rva + 8 * got_index[sym]

    # 回填跳板: FF 25 <disp32>
    for sym in thunk_syms:
        thunk_rva = text_rva + thunk_offsets[sym]
        disp = got_slot_rva(sym) - (thunk_rva + THUNK_SIZE)
        struct.pack_into('<i', code, thunk_offsets[sym] + 2, disp)

    # ---------- 回填重定位，并收集动态重定位 ----------
    dyn_relas = []          # (rtype, offset_rva, symidx, addend)
    for sym in got_syms:
        dyn_relas.append((R_X86_64_GLOB_DAT, got_slot_rva(sym),
                          dynsym_index[sym], 0))

    for sec, pos, sym, kind, tail, addend in relocs:
        buf = code if sec == 'code' else data
        site_rva = (text_rva + pos) if sec == 'code' else (data_rva + pos)

        if kind == 'rel32':
            target_rva = defined_rva(sym)
            val = target_rva - (site_rva + 4 + tail) + addend
            struct.pack_into('<i', buf, pos, val)
        elif kind == 'rel32_thunk':
            target_rva = text_rva + thunk_offsets[sym]
            val = target_rva - (site_rva + 4 + tail) + addend
            struct.pack_into('<i', buf, pos, val)
        elif kind == 'rel32_iat':
            target_rva = got_slot_rva(sym)
            val = target_rva - (site_rva + 4 + tail) + addend
            struct.pack_into('<i', buf, pos, val)
        elif kind in ('addr64', 'addr64_iat'):
            target_rva = (defined_rva(sym) if kind == 'addr64'
                          else got_slot_rva(sym))
            if shared:
                struct.pack_into('<Q', buf, pos, 0)
                dyn_relas.append((R_X86_64_RELATIVE, site_rva, 0,
                                  target_rva + addend))
            else:
                struct.pack_into('<Q', buf, pos,
                                 base + target_rva + addend)
        elif kind == 'addr64_ext':
            struct.pack_into('<Q', buf, pos, 0)
            dyn_relas.append((R_X86_64_64, site_rva,
                              dynsym_index[sym], addend))
        elif kind in ('addr32', 'addr32_iat'):
            target_rva = (defined_rva(sym) if kind == 'addr32'
                          else got_slot_rva(sym))
            struct.pack_into('<I', buf, pos,
                             (base + target_rva + addend) & 0xFFFFFFFF)
        elif kind == 'addr32_ext':
            struct.pack_into('<I', buf, pos, 0)
            dyn_relas.append((R_X86_64_32, site_rva,
                              dynsym_index[sym], addend))
        elif kind in ('addr32nb', 'addr32nb_iat'):
            target_rva = (defined_rva(sym) if kind == 'addr32nb'
                          else got_slot_rva(sym))
            struct.pack_into('<I', buf, pos,
                             (target_rva + addend) & 0xFFFFFFFF)
        else:
            raise NotImplementedError(f'unsupported relocation kind {kind}')

    # ---------- 动态符号表内容 ----------
    data_shndx = 2 if data_raw_size else 0
    bss_shndx = (3 if data_raw_size else 2) if bss_size else 0
    dynsym_blob = bytearray(24)     # null symbol
    for name, kind_ in export_infos:
        value = base + defined_rva(name)
        if kind_ == 'code':
            info = (STB_GLOBAL << 4) | STT_FUNC
            shndx = 1
        else:
            info = (STB_GLOBAL << 4) | STT_OBJECT
            shndx = data_shndx
        dynsym_blob.extend(struct.pack(
            '<IBBHQQ', dyn_name_off[name], info, 0, shndx, value, 0))
    for name in import_names:
        dynsym_blob.extend(struct.pack(
            '<IBBHQQ', dyn_name_off[name],
            (STB_GLOBAL << 4) | STT_NOTYPE, 0, 0, 0, 0))

    # ---------- 动态重定位节内容 ----------
    rela_blob = bytearray()
    for rtype, offset_rva, symidx, addend in dyn_relas:
        r_info = (symidx << 32) | rtype
        rela_blob.extend(struct.pack(
            '<QQq', base + offset_rva, r_info, addend))

    # ---------- 动态节内容 ----------
    dyn_blob = bytearray()
    for tag, val in tags:
        if isinstance(val, str):
            if val == 'hash':
                val = base + ro_layout['.hash']['rva']
            elif val == 'dynstr':
                val = base + ro_layout['.dynstr']['rva']
            elif val == 'dynsym':
                val = base + ro_layout['.dynsym']['rva']
            elif val == 'rela':
                val = base + ro_layout['.rela.dyn']['rva']
            else:
                val = 0
        dyn_blob.extend(struct.pack('<QQ', tag, val & 0xFFFFFFFFFFFFFFFF))

    # ---------- 调试用静态符号表 ----------
    static_strtab = bytearray(b'\x00')
    static_name_off = {}

    def static_name(name):
        if name not in static_name_off:
            static_name_off[name] = len(static_strtab)
            static_strtab.extend(name.encode('ascii', 'replace') + b'\x00')
        return static_name_off[name]

    static_syms = [(0, 0, 0, 0, 0, 0)]
    seen_static = set()

    def add_static(name, value, shndx, stype):
        if name in seen_static or shndx == 0:
            return
        seen_static.add(name)
        static_syms.append((static_name(name),
                            (STB_GLOBAL << 4) | stype, 0, shndx, value, 0))

    for name, off in code_symbols.items():
        add_static(name, base + text_rva + off, 1, STT_FUNC)
    for name, off in code_labels.items():
        add_static(name, base + text_rva + off, 1, STT_NOTYPE)
    for name, off in data_labels.items():
        if data_shndx and off < data_raw_size:
            shndx = data_shndx
            value = base + data_rva + off
        else:
            shndx = bss_shndx
            if bss_rel is None:
                continue
            value = base + rw_off + bss_rel + (off - bss_start_in_data)
        add_static(name, value, shndx, STT_OBJECT)
    symtab_blob = bytearray()
    for ent in static_syms:
        symtab_blob.extend(struct.pack('<IBBHQQ', *ent))

    # ---------- 节定义 ----------
    sec_defs = []

    def add_sec(name, stype, flags, rva, offset, size, content=b'',
                link_name=None, info=0, align=1, entsize=0):
        sec_defs.append({
            'name': name, 'type': stype, 'flags': flags, 'rva': rva,
            'offset': offset, 'size': size, 'content': bytes(content),
            'link_name': link_name, 'info': info, 'align': align,
            'entsize': entsize,
        })

    add_sec('.text', SHT_PROGBITS, SHF_ALLOC | SHF_EXECINSTR,
            text_rva, text_off, code_len, bytes(code), align=16)
    if data_raw_size:
        add_sec('.data', SHT_PROGBITS, SHF_ALLOC | SHF_WRITE,
                data_rva, rw_off + data_rel, data_raw_size,
                bytes(data[:data_raw_size]), align=8)
    if bss_size:
        add_sec('.bss', SHT_NOBITS, SHF_ALLOC | SHF_WRITE,
                rw_off + bss_rel, rw_off + bss_rel, bss_size, align=8)
    if dynamic and not shared:
        add_sec('.interp', SHT_PROGBITS, SHF_ALLOC,
                ro_off + ro_layout['.interp']['off'],
                ro_off + ro_layout['.interp']['off'],
                ro_layout['.interp']['size'],
                interp_name.encode('ascii', 'replace') + b'\x00', align=1)
    if dynamic:
        add_sec('.dynsym', SHT_DYNSYM, SHF_ALLOC,
                ro_off + ro_layout['.dynsym']['off'],
                ro_off + ro_layout['.dynsym']['off'],
                ro_layout['.dynsym']['size'], bytes(dynsym_blob),
                link_name='.dynstr', info=1, align=8, entsize=24)
        add_sec('.dynstr', SHT_STRTAB, SHF_ALLOC,
                ro_off + ro_layout['.dynstr']['off'],
                ro_off + ro_layout['.dynstr']['off'],
                ro_layout['.dynstr']['size'], bytes(dynstr), align=1)
        if hash_blob:
            add_sec('.hash', SHT_HASH, SHF_ALLOC,
                    ro_off + ro_layout['.hash']['off'],
                    ro_off + ro_layout['.hash']['off'],
                    len(hash_blob), hash_blob,
                    link_name='.dynsym', align=8, entsize=4)
        if nrela:
            add_sec('.rela.dyn', SHT_RELA, SHF_ALLOC,
                    ro_off + ro_layout['.rela.dyn']['off'],
                    ro_off + ro_layout['.rela.dyn']['off'],
                    len(rela_blob), bytes(rela_blob),
                    link_name='.dynsym', align=8, entsize=24)
        add_sec('.dynamic', SHT_DYNAMIC, SHF_ALLOC | SHF_WRITE,
                rw_off + dynamic_rel, rw_off + dynamic_rel,
                len(dyn_blob), bytes(dyn_blob),
                link_name='.dynstr', align=8, entsize=16)
    if got_syms:
        add_sec('.got', SHT_PROGBITS, SHF_ALLOC | SHF_WRITE,
                got_rva, rw_off + got_rel, 8 * len(got_syms),
                b'\x00' * (8 * len(got_syms)), align=8)
    add_sec('.symtab', SHT_SYMTAB, 0, None, 0, len(symtab_blob),
            bytes(symtab_blob), link_name='.strtab', info=1, align=8,
            entsize=24)
    add_sec('.strtab', SHT_STRTAB, 0, None, 0, len(static_strtab),
            bytes(static_strtab), align=1)

    # 节名字符串表 + 非映射节布局
    shstrtab = bytearray(b'\x00')
    name_off = {}
    all_defs = sec_defs + [{'name': '.shstrtab'}]
    for d in all_defs:
        name_off[d['name']] = len(shstrtab)
        shstrtab.extend(d['name'].encode('ascii') + b'\x00')
    sec_defs.append({
        'name': '.shstrtab', 'type': SHT_STRTAB, 'flags': 0, 'rva': None,
        'offset': 0, 'size': len(shstrtab), 'content': bytes(shstrtab),
        'link_name': None, 'info': 0, 'align': 1, 'entsize': 0,
    })
    name_to_idx = {d['name']: i + 1 for i, d in enumerate(sec_defs)}

    nonalloc_off = _elf_align(rw_off + rw_filesz, 8)
    cursor = nonalloc_off
    for d in sec_defs:
        if d['rva'] is None:
            cursor = _elf_align(cursor, d['align'] or 1)
            d['offset'] = cursor
            cursor += d['size']
    shoff = _elf_align(cursor, 8)
    shnum = len(sec_defs) + 1
    total = shoff + shnum * 64

    # ---------- 装配文件 ----------
    out = bytearray(total)
    e_ident = b'\x7fELF' + bytes([2, 1, 1, 0]) + b'\x00' * 8
    e_type = ET_DYN if shared else ET_EXEC
    entry_off = _resolve_entry(entry_name, asm, dll=shared)
    entry_vaddr = 0 if entry_off is None else base + text_rva + entry_off

    # 程序头
    phdrs = []

    def add_phdr(ptype, flags, off, vaddr, filesz, memsz, align):
        phdrs.append((ptype, flags, off, vaddr, vaddr, filesz, memsz,
                      align))

    if dynamic and not shared:
        add_phdr(PT_INTERP, PF_R,
                 ro_off + ro_layout['.interp']['off'],
                 base + ro_off + ro_layout['.interp']['off'],
                 ro_layout['.interp']['size'],
                 ro_layout['.interp']['size'], 1)
    add_phdr(PT_LOAD, PF_R | PF_X, 0, base,
             text_off + code_len, text_off + code_len, ELF_PAGE)
    if ro_len:
        add_phdr(PT_LOAD, PF_R, ro_off, base + ro_off, ro_len, ro_len,
                 ELF_PAGE)
    if has_rw:
        add_phdr(PT_LOAD, PF_R | PF_W, rw_off, base + rw_off,
                 rw_filesz, rw_memsz, ELF_PAGE)
    if dynamic:
        add_phdr(PT_DYNAMIC, PF_R | PF_W, rw_off + dynamic_rel,
                 base + rw_off + dynamic_rel, dynamic_size, dynamic_size, 8)
    add_phdr(PT_GNU_STACK, PF_R | PF_W, 0, 0, 0, 0, 16)
    # PT_PHDR：程序头表自身（位于首个 PT_LOAD 覆盖的头部区域）
    phdrs.insert(0, (4, PF_R, 64, base + 64, base + 64,
                     (len(phdrs) + 1) * 56, (len(phdrs) + 1) * 56, 8))

    struct.pack_into('<16sHHIQQQIHHHHHH', out, 0,
                     e_ident, e_type, EM_X86_64, 1, entry_vaddr,
                     64, shoff, 0, 64, 56, len(phdrs), 64, shnum,
                     name_to_idx['.shstrtab'])
    po = 64
    for ph in phdrs:
        struct.pack_into('<IIQQQQQQ', out, po, *ph)
        po += 56

    # 节内容写入
    for d in sec_defs:
        if d['content']:
            off = d['offset']
            out[off:off + len(d['content'])] = d['content']

    # 节头表
    so = shoff + 64
    for d in sec_defs:
        link = name_to_idx.get(d['link_name'], 0) if d['link_name'] else 0
        addr = 0 if d['rva'] is None else base + d['rva']
        struct.pack_into('<IIQQQQIIQQ', out, so,
                         name_off[d['name']], d['type'], d['flags'],
                         addr, d['offset'], d['size'], link, d['info'],
                         d['align'], d['entsize'])
        so += 64
    return bytes(out)


# ============================================================
# 命令行
# ============================================================

def load_module(path):
    """加载输入模块：.asm 先汇编，目标文件按文件头自动识别 COFF / ELF。"""
    if path.lower().endswith(('.obj', '.o')):
        blob = open(path, 'rb').read()
        if blob[:4] == ELF_MAGIC:
            return parse_elf(blob)
        return parse_obj(blob)
    from uasm import assemble, build_obj
    src = open(path, 'r', encoding='utf-8').read()
    return parse_obj(build_obj(assemble(src)))


def main(argv):
    import os
    inputs, out, entry = [], None, None
    dll_flag = False
    exports_cli = []
    dll_name = None
    fmt_opt = None
    needed_libs = []
    interp = None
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
        elif a == '--shared':
            dll_flag = True
            i += 1
        elif a == '--dll-name':
            dll_name = argv[i + 1]
            i += 2
        elif a in ('-f', '--format'):
            fmt_opt = argv[i + 1].lower()
            i += 2
        elif a in ('-l', '--lib', '--needed'):
            needed_libs.append(argv[i + 1])
            i += 2
        elif a == '--interp':
            interp = argv[i + 1]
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
        print('usage: python link.py <in.asm|in.obj|in.o> [...] '
              '-o <out.exe|out.dll|out.elf|out.so> '
              '[-e entry] [--format pe|elf] [--dll|--shared] '
              '[--export name]... [--dll-name name] [--lib soname]...')
        raise SystemExit(1)
    suffix = os.path.splitext(out)[1].lower()
    base_out = os.path.basename(out).lower()
    is_so = base_out.endswith('.so') or ('.so.' in base_out)
    if fmt_opt in (None, 'auto'):
        if suffix in ('.elf', '.out', '') or is_so:
            fmt = 'elf'
        else:
            fmt = 'pe'
    elif fmt_opt in ('elf', 'elf64'):
        fmt = 'elf'
    elif fmt_opt in ('pe', 'coff', 'exe', 'dll'):
        fmt = 'pe'
    else:
        raise SystemExit(f'unknown format: {fmt_opt}')
    if fmt == 'elf':
        is_dll = dll_flag or is_so or suffix == '.dll'
    else:
        is_dll = dll_flag or suffix == '.dll'
    if dll_name is None:
        dll_name = os.path.basename(out)
    modules = [load_module(p) for p in inputs]
    merged = merge_objects(modules, entry_name=entry, exports=exports_cli,
                           dll=is_dll)
    if fmt == 'elf':
        exe = build_elf(
            merged, entry_name=entry, shared=is_dll, dll_name=dll_name,
            needed_libs=needed_libs or None,
            exports=(exports_cli or None) if not is_dll else None,
            interp=interp)
    else:
        exe = build_exe(merged, entry_name=entry, dll=is_dll,
                        dll_name=dll_name)
    open(out, 'wb').write(exe)
    if fmt == 'elf':
        try:
            os.chmod(out, 0o755)
        except OSError:
            pass
    print(f'wrote {out} ({len(exe)} bytes, {fmt})')


if __name__ == '__main__':
    import sys
    main(sys.argv)
