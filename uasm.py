#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""masm_asm.py — 最小 MASM 子集汇编器

支持:
  指示符: .code / .data / PROC / ENDP / EXTERN / PUBLIC / label: / db / dq / END
  指令:   mov / add / sub / xor / cmp / test / push / pop / call / ret
          jmp / je / jne / jl / jle / jg / jge
  操作数: rax..r15 / eax..r15d / imm / [reg] / [reg+imm] / [rip+sym] / sym
  注释:   ;
"""
import re
import struct

# ---------- 寄存器表 ----------
REGS = {}
for i, n in enumerate(['rax', 'rcx', 'rdx', 'rbx', 'rsp', 'rbp', 'rsi', 'rdi']):
    REGS[n] = (i, 64)
for i, n in enumerate(['eax', 'ecx', 'edx', 'ebx', 'esp', 'ebp', 'esi', 'edi']):
    REGS[n] = (i, 32)
for i, n in enumerate(['ax', 'cx', 'dx', 'bx', 'sp', 'bp', 'si', 'di']):
    REGS[n] = (i, 16)
for i, n in enumerate(['al', 'cl', 'dl', 'bl', 'spl', 'bpl', 'sil', 'dil']):
    REGS[n] = (i, 8)
for i in range(8, 16):
    REGS[f'r{i}'] = (i, 64)
    REGS[f'r{i}d'] = (i, 32)
    REGS[f'r{i}w'] = (i, 16)
    REGS[f'r{i}b'] = (i, 8)

XMM = {f'xmm{i}': i for i in range(16)}
OP_RM_R = {
    'mov': 0x89, 'add': 0x01, 'sub': 0x29, 'xor': 0x31, 'cmp': 0x39,
    'test': 0x85, 'and': 0x21, 'or': 0x09,
}
OP_R_RM = {
    'mov': 0x8B, 'add': 0x03, 'sub': 0x2B, 'xor': 0x33, 'cmp': 0x3B,
    'and': 0x23, 'or': 0x0B,
}
OP_RM_IMM = {'add': 0, 'or': 1, 'and': 4, 'sub': 5, 'xor': 6, 'cmp': 7}
SHIFTS = {'rol': 0, 'ror': 1, 'shl': 4, 'shr': 5, 'sar': 7}
OP_PUSH = 0x50
OP_POP = 0x58
OP_CALL_REL = 0xE8
OP_RET = 0xC3
OP_JMP_REL = 0xE9
OP_JCC = {
    'je': 0x84, 'jz': 0x84, 'jne': 0x85, 'jnz': 0x85,
    'jl': 0x8C, 'jle': 0x8E, 'jg': 0x8F, 'jge': 0x8D,
    'jb': 0x82, 'jc': 0x82, 'jnae': 0x82,
    'jae': 0x83, 'jnb': 0x83, 'jnc': 0x83,
    'jbe': 0x86, 'jna': 0x86, 'ja': 0x87, 'jnbe': 0x87,
    'js': 0x88, 'jns': 0x89, 'jo': 0x80, 'jno': 0x81,
    'jp': 0x8A, 'jpe': 0x8A, 'jnp': 0x8B, 'jpo': 0x8B,
}
SETCC = {
    'seto': 0x90, 'setno': 0x91, 'setb': 0x92, 'setc': 0x92, 'setnae': 0x92,
    'setae': 0x93, 'setnb': 0x93, 'setnc': 0x93, 'sete': 0x94, 'setz': 0x94,
    'setne': 0x95, 'setnz': 0x95, 'setbe': 0x96, 'setna': 0x96,
    'seta': 0x97, 'setnbe': 0x97, 'sets': 0x98, 'setns': 0x99,
    'setp': 0x9A, 'setpe': 0x9A, 'setnp': 0x9B, 'setpo': 0x9B,
    'setl': 0x9C, 'setnge': 0x9C, 'setge': 0x9D, 'setnl': 0x9D,
    'setle': 0x9E, 'setng': 0x9E, 'setg': 0x9F, 'setnle': 0x9F,
}


def rex(w=0, r=0, x=0, b=0, force=False):
    if not (w or r or x or b or force):
        return b''
    return bytes([0x40 | (w << 3) | (r << 2) | (x << 1) | b])


def rex_needs_force(bits, r):
    """spl/bpl/sil/dil 必须带 REX 前缀才不会被当成 ah/ch/dh/bh。"""
    return bits == 8 and 4 <= (r & 7) <= 7


def modrm(mod, reg, rm):
    return (mod << 6) | ((reg & 7) << 3) | (rm & 7)


def imm32(v):
    return struct.pack('<i', v)


def imm64(v):
    return struct.pack('<q', v)


class Assembler:
    def __init__(self):
        self.code = bytearray()
        self.data = bytearray()
        self.symbols = {}
        self.externs = set()
        self.publics = set()
        self.relocs = []
        self.section = 'code'
        self.cur_proc = None
        self.labels = {}
        self.data_labels = {}
        self.equates = {}
        self.fixups = []
        self.libraries = []
        self.entry = None
        self._qword = False
        self._size = None

    def assemble(self, lines):
        self._pass_collect(lines)
        self.section = 'code'
        self._pass_encode(lines)
        self._resolve_fixups()

    def _pass_collect(self, lines):
        for raw in lines:
            line = raw.split(';')[0].strip()
            if not line:
                continue
            low = line.lower()
            if low.startswith('.code'):
                self.section = 'code'
                continue
            if low.startswith('.data'):
                self.section = 'data'
                continue
            if low.startswith('includelib'):
                lib = line.split(None, 1)[1].strip().strip('<>')
                self.libraries.append(lib)
                continue
            if re.match(r'^(END(?:\s+\w+)?|option\b|\.x64\b)', line, re.I):
                continue
            m = re.match(r'^(\w+)\s+PROC$', line, re.I)
            if m:
                self.cur_proc = m.group(1)
                self.section = 'code'
                continue
            m = re.match(r'^(\w+)\s+PROTO\b', line, re.I)
            if m:
                self.externs.add(m.group(1))
                continue
            m = re.match(r'^(\w+)\s+ENDP$', line, re.I)
            if m:
                self.cur_proc = None
                continue
            m = re.match(r'^EXTERN\s+(\w+)\s*:\s*(\w+)$', line, re.I)
            if m:
                self.externs.add(m.group(1))
                continue
            m = re.match(r'^PUBLIC\s+(\w+)$', line, re.I)
            if m:
                self.publics.add(m.group(1))
                continue
            m = re.match(r'^EXPORT\s+(\w+)$', line, re.I)
            if m:
                self.publics.add(m.group(1))
                continue

    def _pass_encode(self, lines):
        for raw in lines:
            line = raw.split(';')[0].strip()
            if not line:
                continue
            low = line.lower()
            if low.startswith('.code'):
                self.section = 'code'
                continue
            if low.startswith('.data'):
                self.section = 'data'
                continue
            m = re.match(r'^END(?:\s+(\w+))?$', line, re.I)
            if m:
                if m.group(1):
                    self.entry = m.group(1)
                continue
            if re.match(r'^(option\b|\.x64\b|includelib\b)', line, re.I):
                continue
            m = re.match(r'^(\w+)\s+PROC$', line, re.I)
            if m:
                self.symbols[m.group(1)] = len(self.code)
                self.cur_proc = m.group(1)
                self.section = 'code'
                continue
            m = re.match(r'^(\w+)\s+ENDP$', line, re.I)
            if m:
                self.cur_proc = None
                continue
            m = re.match(r'^EXTERN\s+(\w+)\s*:\s*(\w+)$', line, re.I)
            if m:
                self.externs.add(m.group(1))
                continue
            m = re.match(r'^(\w+)\s+PROTO\b', line, re.I)
            if m:
                self.externs.add(m.group(1))
                continue
            m = re.match(r'^PUBLIC\s+(\w+)$', line, re.I)
            if m:
                self.publics.add(m.group(1))
                continue
            m = re.match(r'^EXPORT\s+(\w+)$', line, re.I)
            if m:
                self.publics.add(m.group(1))
                continue
            m = re.match(r'^(\w+)\s+equ\s+(.+)$', line, re.I)
            if m:
                name, expr = m.group(1), m.group(2).strip()
                base = len(self.data) if self.section == 'data' else len(self.code)
                val = self._eval_expr(expr, base)
                if val is None:
                    raise NotImplementedError(f'equ {line}')
                self.equates[name] = val
                continue
            m = re.match(r'^(\w+):$', line)
            if m:
                name = m.group(1)
                if self.section == 'data':
                    self.data_labels[name] = len(self.data)
                else:
                    self.labels[name] = len(self.code)
                continue
            m = re.match(r'^(\w+)\s+(db|dw|dq)\s+(.+)$', line, re.I)
            if m:
                name, kind, val = m.group(1), m.group(2).lower(), m.group(3).strip()
                if self.section == 'data':
                    self.data_labels[name] = len(self.data)
                self._emit_data(kind, val)
                continue
            m = re.match(r'^(db|dw|dq)\s+(.+)$', line, re.I)
            if m:
                # 数据续行（没有标签）
                self._emit_data(m.group(1).lower(), m.group(2).strip())
                continue
            self._encode_line(line)

    def _emit_data(self, kind, val):
        for item in self._split_operands(val):
            item = item.strip()
            if not item:
                continue
            m = re.match(r'^(\d+)\s+dup\s*\((.*)\)$', item, re.I | re.S)
            if m:
                for _ in range(int(m.group(1))):
                    self._emit_data(kind, m.group(2))
                continue
            if kind == 'db':
                if len(item) >= 2 and item[0] in '"\'' and item[-1] == item[0]:
                    try:
                        self.data.extend(item[1:-1].encode('latin-1'))
                    except UnicodeEncodeError:
                        self.data.extend(item[1:-1].encode('utf-8'))
                else:
                    v = self._imm(item)
                    if v is None:
                        raise NotImplementedError(f'db {item}')
                    self.data.append(v & 0xFF)
            elif kind == 'dw':
                # 宽字符: 字符串里每个字符展开为一个 16 位码元（UTF-16LE）
                if len(item) >= 2 and item[0] in '"\'' and item[-1] == item[0]:
                    self.data.extend(item[1:-1].encode('utf-16-le'))
                else:
                    v = self._imm(item)
                    if v is None:
                        raise NotImplementedError(f'dw {item}')
                    self.data.extend(struct.pack('<H', v & 0xFFFF))
            else:
                v = self._imm(item)
                if v is None:
                    # 符号地址: 写 8 字节绝对地址 + ADDR64 重定位
                    msym = re.match(
                        r'^([A-Za-z_]\w*)\s*(?:([+-])\s*(.+))?$', item)
                    if not msym:
                        raise NotImplementedError(f'dq {item}')
                    base = msym.group(1)
                    addend = 0
                    if msym.group(3):
                        addend = self._parse_int(msym.group(3))
                        if addend is None:
                            raise NotImplementedError(f'dq {item}')
                        if msym.group(2) == '-':
                            addend = -addend
                    off = len(self.data)
                    self.data.extend(
                        struct.pack('<Q', addend & 0xFFFFFFFFFFFFFFFF))
                    self.relocs.append(('data', off, base, 'addr64', 0))
                else:
                    self.data.extend(
                        struct.pack('<Q', v & 0xFFFFFFFFFFFFFFFF))

    @staticmethod
    def _split_operands(text):
        items, cur, in_str, quote, depth = [], [], False, '', 0
        for ch in text:
            if in_str:
                cur.append(ch)
                if ch == quote:
                    in_str = False
            elif ch in '"\'':
                in_str, quote = True, ch
                cur.append(ch)
            elif ch == '(':
                depth += 1
                cur.append(ch)
            elif ch == ')':
                depth = max(0, depth - 1)
                cur.append(ch)
            elif ch == ',' and depth == 0:
                items.append(''.join(cur).strip())
                cur = []
            else:
                cur.append(ch)
        rest = ''.join(cur).strip()
        if rest:
            items.append(rest)
        return items

    def _resolve_fixups(self):
        for pos, sym, kind, size, base, tail in self.fixups:
            target = self._symbol_value(sym, base)
            if target is None:
                # 外部符号/数据符号 → 目标文件回填
                self.relocs.append(('code', pos, sym, kind, tail))
                continue
            rel = target - (pos + 4 + tail)
            self.code[pos:pos+4] = struct.pack('<i', rel)

    def _symbol_value(self, expr, base):
        """把符号表达式求成节内偏移；无法求值（外部符号、数据符号）返回 None。

        `$` 表示当前指令的起始地址（MASM 的位置计数器语义）。
        """
        return self._eval_expr(expr, base, allow_data=False)

    def _eval_expr(self, expr, base, allow_data=None):
        """对 `a`, `$`, `sym`, `sym + n`, `$ - msg` 之类的表达式求值。"""
        s = (expr or '').strip()
        if not s:
            return None
        if allow_data is None:
            allow_data = (self.section == 'data')
        terms = re.findall(r'[+-]?[^+-]+', s.replace(' ', ''))
        if not terms or ''.join(terms) != s.replace(' ', ''):
            return None
        total = 0
        for term in terms:
            sign = 1
            if term[0] in '+-':
                sign = -1 if term[0] == '-' else 1
                term = term[1:]
            if not term:
                return None
            val = self._term_value(term, base, allow_data)
            if val is None:
                return None
            total += sign * val
        return total

    def _term_value(self, body, base, allow_data):
        if body == '$':
            return base
        v = self._parse_int(body)
        if v is not None:
            return v
        if body in self.equates:
            return self.equates[body]
        if body in self.data_labels:
            return self.data_labels[body] if allow_data else None
        if body in self.labels:
            return self.labels[body]
        if body in self.symbols:
            return self.symbols[body]
        return None

    def _imm(self, text, base=0):
        """立即数：字面量、字符常量或 equ 常量表达式。"""
        t = (text or '').strip()
        if len(t) >= 2 and t[0] in '"\'' and t[-1] == t[0]:
            # 字符常数，如 'E'；多字符按小端紧凑打包
            s = t[1:-1]
            v = 0
            shift = 0
            for ch in s:
                v |= ord(ch) << shift
                shift += 8
            return v
        v = self._parse_int(text)
        if v is not None:
            return v
        return self._eval_expr(text, base, allow_data=False)

    @staticmethod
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

    def _encode_line(self, line):
        msz = re.search(r'\b(qword|dword|word|byte)\s+ptr\b', line, re.I)
        self._size = msz.group(1).lower() if msz else None
        self._qword = (self._size == 'qword')
        s = re.sub(r'\b(qword|dword|word|byte)\s+ptr\b',
                   '', line, flags=re.I).strip()
        s = re.sub(r'\s*,\s*', ',', s)
        m = re.match(r'^(\w+)\s*(.*)$', s)
        if not m:
            return
        op, rest = m.group(1).lower(), m.group(2).strip()

        if op in ('push', 'pop'):
            reg = rest.strip()
            if reg in REGS:
                r, _ = REGS[reg]
                base = OP_PUSH if op == 'push' else OP_POP
                self.code.extend(rex(b=(1 if r >= 8 else 0)) +
                                 bytes([base + (r & 7)]))
                return
            raise NotImplementedError(f'{op} {rest}')

        if op == 'ret':
            self.code.append(OP_RET)
            return

        if op == 'leave':
            self.code.append(0xC9)
            return

        if op == 'nop':
            self.code.append(0x90)
            return

        if op in ('inc', 'dec'):
            self._encode_incdec(op, rest.strip(), len(self.code))
            return

        if op in SETCC:
            reg = rest.strip()
            if reg not in REGS or REGS[reg][1] != 8:
                raise NotImplementedError(f'{op} {rest}')
            r, _ = REGS[reg]
            rex_b = rex(b=(1 if r >= 8 else 0), force=rex_needs_force(8, r))
            self.code.extend(
                rex_b + bytes([0x0F, SETCC[op], modrm(3, 0, r)]))
            return

        if op in ('not', 'neg', 'mul', 'div', 'idiv') or \
                (op == 'imul' and ',' not in rest):
            # 单操作数乘除/取负/取反: F7 /2..7
            self._encode_group3(op, rest.strip(), len(self.code))
            return

        if op in ('call', 'jmp') or op in OP_JCC:
            target = rest.strip()
            instr_start = len(self.code)
            if op in ('call', 'jmp') and target in REGS:
                # 间接调用/跳转寄存器: FF /2 = call, FF /4 = jmp
                r, _ = REGS[target]
                self.code.extend(rex(b=(1 if r >= 8 else 0)) +
                                 bytes([0xFF, modrm(3, 2 if op == 'call' else 4, r)]))
                return
            if op in ('call', 'jmp') and target.startswith('['):
                # 内存间接: call/jmp qword ptr [mem] → FF /2 或 FF /4
                inner = target[1:-1].strip()
                rex_b, tail, di, sym = self._modrm_mem(
                    inner, 2 if op == 'call' else 4)
                self.code.extend(rex_b + bytes([0xFF]) + tail)
                if sym is not None:
                    pos = instr_start + len(rex_b) + 1 + di
                    self.fixups.append((pos, sym, 'rip', 4, instr_start, 0))
                return
            if op == 'call':
                self.code.append(OP_CALL_REL)
            elif op == 'jmp':
                self.code.append(OP_JMP_REL)
            else:
                self.code.extend(bytes([0x0F, OP_JCC[op]]))
            pos = len(self.code)
            self.code.extend(b'\x00\x00\x00\x00')
            self.fixups.append((pos, target, op, 4, instr_start, 0))
            return

        if ',' in rest:
            dst, src = [x.strip() for x in rest.split(',', 1)]
            self._encode_two(op, dst, src)
            return

        raise NotImplementedError(f'{line}')

    def _encode_two(self, op, dst, src):
        dst_reg = dst in REGS
        src_reg = src in REGS
        instr_start = len(self.code)

        if op in ('movss', 'movsd'):
            self._encode_movsd(op, dst, src, instr_start)
            return

        if op in ('cvtss2sd', 'cvtsd2ss'):
            self._encode_cvt(op, dst, src, instr_start)
            return

        if op in SHIFTS:
            self._encode_shift(op, dst, src, instr_start)
            return

        if op == 'lea':
            # lea reg, sym / lea reg, [sym] → 统一按 RIP 相对寻址编码
            if not dst_reg:
                raise NotImplementedError(f'{op} {dst},{src}')
            dr, dw = REGS[dst]
            inner = src[1:-1].strip() if src.startswith('[') else f'rip+{src}'
            rex_b, tail, di, sym = self._modrm_mem(
                inner, dr, rex_w=(1 if dw == 64 else 0),
                rex_r=(1 if dr >= 8 else 0))
            self.code.extend(rex_b + bytes([0x8D]) + tail)
            if sym is not None:
                pos = instr_start + len(rex_b) + 1 + di
                self.fixups.append((pos, sym, 'rip', 4, instr_start, 0))
            return

        if op == 'movsxd':
            if not dst_reg:
                raise NotImplementedError(f'{op} {dst},{src}')
            dr, dw = REGS[dst]
            rex_w = 1 if dw == 64 else 0
            if src_reg:
                sr, _ = REGS[src]
                rex_b = rex(w=rex_w, r=(1 if dr >= 8 else 0),
                            b=(1 if sr >= 8 else 0))
                self.code.extend(rex_b + bytes([0x63, modrm(3, dr, sr)]))
                return
            if src.startswith('['):
                inner = src[1:-1].strip()
                rex_b, tail, di, sym = self._modrm_mem(
                    inner, dr, rex_w=rex_w, rex_r=(1 if dr >= 8 else 0))
                self.code.extend(rex_b + bytes([0x63]) + tail)
                if sym is not None:
                    pos = instr_start + len(rex_b) + 1 + di
                    self.fixups.append((pos, sym, 'rip', 4, instr_start, 0))
                return
            raise NotImplementedError(f'{op} {dst},{src}')

        if op == 'movzx':
            if not dst_reg:
                raise NotImplementedError(f'{op} {dst},{src}')
            dr, dw = REGS[dst]
            rex_w = 1 if dw == 64 else 0
            if src_reg:
                sr, sw = REGS[src]
                op2 = 0xB7 if sw == 16 else 0xB6
                rex_b = rex(w=rex_w, r=(1 if dr >= 8 else 0),
                            b=(1 if sr >= 8 else 0))
                self.code.extend(rex_b + bytes([0x0F, op2, modrm(3, dr, sr)]))
                return
            if src.startswith('['):
                inner = src[1:-1].strip()
                op2 = 0xB7 if self._size == 'word' else 0xB6
                rex_b, tail, di, sym = self._modrm_mem(
                    inner, dr, rex_w=rex_w, rex_r=(1 if dr >= 8 else 0))
                self.code.extend(rex_b + bytes([0x0F, op2]) + tail)
                if sym is not None:
                    pos = instr_start + len(rex_b) + 2 + di
                    self.fixups.append((pos, sym, 'rip', 4, instr_start, 0))
                return
            raise NotImplementedError(f'{op} {dst},{src}')

        if op == 'imul':
            if not dst_reg:
                raise NotImplementedError(f'{op} {dst},{src}')
            dr, dw = REGS[dst]
            w = 1 if dw == 64 else 0
            if src in REGS:
                sr, _ = REGS[src]
                rex_b = rex(w=w, r=(1 if dr >= 8 else 0), b=(1 if sr >= 8 else 0))
                self.code.extend(rex_b + bytes([0x0F, 0xAF, modrm(3, dr, sr)]))
                return
            if src.startswith('['):
                inner = src[1:-1].strip()
                rex_b, tail, di, sym = self._modrm_mem(
                    inner, dr, rex_w=w, rex_r=(1 if dr >= 8 else 0))
                self.code.extend(rex_b + bytes([0x0F, 0xAF]) + tail)
                if sym is not None:
                    pos = instr_start + len(rex_b) + 2 + di
                    self.fixups.append((pos, sym, 'rip', 4, instr_start, 0))
                return
            imm = self._imm(src)
            if imm is not None:
                # imul reg, imm: 等价于 imul reg, reg, imm
                rex_b = rex(w=w, b=(1 if dr >= 8 else 0))
                self.code.extend(
                    rex_b + bytes([0x69, modrm(3, dr, dr)]) + imm32(imm))
                return
            raise NotImplementedError(f'{op} {dst},{src}')

        if dst_reg and src_reg:
            dr, dw = REGS[dst]
            sr, sw = REGS[src]
            w = 1 if dw == 64 else 0
            base = OP_RM_R[op]
            prefix = b'\x66' if dw == 16 else b''
            force = rex_needs_force(dw, dr) or rex_needs_force(sw, sr)
            rex_b = rex(w=w, r=(1 if sr >= 8 else 0),
                        b=(1 if dr >= 8 else 0), force=force)
            self.code.extend(prefix + rex_b + bytes([base, modrm(3, sr, dr)]))
            return

        if dst.startswith('[') or src.startswith('['):
            self._encode_mem(op, dst, src, instr_start)
            return

        if dst_reg and not src_reg:
            dr, dw = REGS[dst]
            val = self._imm(src)
            if val is None:
                raise NotImplementedError(f'{op} {dst},{src}')
            w = 1 if dw == 64 else 0
            prefix = b'\x66' if dw == 16 else b''
            force = rex_needs_force(dw, dr)
            if op in OP_RM_IMM:
                digit = OP_RM_IMM[op]
                rex_b = rex(w=w, b=(1 if dr >= 8 else 0), force=force)
                if dw == 8:
                    data = bytes([0x80, modrm(3, digit, dr), val & 0xFF])
                elif dw == 16:
                    data = bytes([0x81, modrm(3, digit, dr)]) + \
                        struct.pack('<H', val & 0xFFFF)
                else:
                    data = bytes([0x81, modrm(3, digit, dr)]) + \
                        struct.pack('<I', val & 0xFFFFFFFF)
                self.code.extend(prefix + rex_b + data)
                return
            if op == 'mov':
                if dw == 64 and not (-0x80000000 <= val <= 0x7FFFFFFF):
                    # movabs r64, imm64
                    rex_b = rex(w=1, b=(1 if dr >= 8 else 0))
                    self.code.extend(
                        rex_b + bytes([0xB8 + (dr & 7)]) +
                        struct.pack('<Q', val & 0xFFFFFFFFFFFFFFFF))
                    return
                rex_b = rex(w=w, b=(1 if dr >= 8 else 0), force=force)
                if dw == 8:
                    opcode, immb = 0xC6, bytes([val & 0xFF])
                elif dw == 16:
                    opcode, immb = 0xC7, struct.pack('<H', val & 0xFFFF)
                elif dw == 32:
                    opcode, immb = 0xC7, struct.pack('<I', val & 0xFFFFFFFF)
                else:
                    opcode, immb = 0xC7, imm32(val)
                self.code.extend(
                    prefix + rex_b + bytes([opcode, modrm(3, 0, dr)]) + immb)
                return

        raise NotImplementedError(f'{op} {dst},{src}')

    def _encode_mem(self, op, dst, src, instr_start):
        mem_is_dst = dst.startswith('[')
        mem = dst if mem_is_dst else src
        other = src if mem_is_dst else dst
        inner = mem[1:-1].strip()

        if other not in REGS:
            # 内存 + 立即数: mov/add/sub/xor/cmp [mem], imm
            imm = self._imm(other)
            if imm is not None and (op == 'mov' or op in OP_RM_IMM):
                digit = 0 if op == 'mov' else OP_RM_IMM[op]
                size = self._size or 'dword'
                w = 1 if size == 'qword' else 0
                rex_b, tail, di, sym = self._modrm_mem(inner, digit, rex_w=w)
                prefix = b'\x66' if size == 'word' else b''
                if op == 'mov':
                    opcode = 0xC6 if size == 'byte' else 0xC7
                else:
                    opcode = 0x80 if size == 'byte' else 0x81
                if size == 'byte':
                    immbytes = struct.pack('<B', imm & 0xFF)
                elif size == 'word':
                    immbytes = struct.pack('<H', imm & 0xFFFF)
                else:
                    immbytes = struct.pack('<I', imm & 0xFFFFFFFF)
                if sym is not None:
                    pos = instr_start + len(prefix) + len(rex_b) + 1 + di
                    # 位移后面还跟着立即数，RIP 取值点在整条指令末尾
                    self.fixups.append(
                        (pos, sym, 'rip', 4, instr_start, len(immbytes)))
                self.code.extend(
                    prefix + rex_b + bytes([opcode]) + tail + immbytes)
                return
            raise NotImplementedError(f'{op} {dst},{src}')

        dr, dw = REGS[other]
        w = 1 if dw == 64 else 0
        prefix = b'\x66' if dw == 16 else b''
        base = OP_RM_R[op] if mem_is_dst else OP_R_RM[op]
        rex_b, tail, di, sym = self._modrm_mem(
            inner, dr, rex_w=w, rex_r=(1 if dr >= 8 else 0))
        if rex_needs_force(dw, dr) and not rex_b:
            rex_b = b'\x40'
        self.code.extend(prefix + rex_b + bytes([base]) + tail)
        if sym is not None:
            pos = instr_start + len(prefix) + len(rex_b) + 1 + di
            self.fixups.append((pos, sym, 'rip', 4, instr_start, 0))

    def _encode_group3(self, op, operand, instr_start):
        """单操作数形式: not/neg/mul/imul/div/idiv → F7 /2..7"""
        digit = {'not': 2, 'neg': 3, 'mul': 4, 'imul': 5,
                 'div': 6, 'idiv': 7}[op]
        if operand in REGS:
            r, bits = REGS[operand]
            prefix = b'\x66' if bits == 16 else b''
            rex_b = rex(w=(1 if bits == 64 else 0), b=(1 if r >= 8 else 0),
                        force=rex_needs_force(bits, r))
            opcode = 0xF6 if bits == 8 else 0xF7
            self.code.extend(
                prefix + rex_b + bytes([opcode, modrm(3, digit, r)]))
            return
        if operand.startswith('['):
            inner = operand[1:-1].strip()
            size = self._size or 'dword'
            w = 1 if size == 'qword' else 0
            prefix = b'\x66' if size == 'word' else b''
            opcode = 0xF6 if size == 'byte' else 0xF7
            rex_b, tail, di, sym = self._modrm_mem(inner, digit, rex_w=w)
            if sym is not None:
                pos = instr_start + len(prefix) + len(rex_b) + 1 + di
                self.fixups.append((pos, sym, 'rip', 4, instr_start, 0))
            self.code.extend(prefix + rex_b + bytes([opcode]) + tail)
            return
        raise NotImplementedError(f'{op} {operand}')

    def _encode_incdec(self, op, operand, instr_start):
        """inc/dec: FE /0,/1 (8 位) 或 FF /0,/1"""
        digit = 0 if op == 'inc' else 1
        if operand in REGS:
            r, bits = REGS[operand]
            prefix = b'\x66' if bits == 16 else b''
            rex_b = rex(w=(1 if bits == 64 else 0), b=(1 if r >= 8 else 0),
                        force=rex_needs_force(bits, r))
            opcode = 0xFE if bits == 8 else 0xFF
            self.code.extend(
                prefix + rex_b + bytes([opcode, modrm(3, digit, r)]))
            return
        if operand.startswith('['):
            inner = operand[1:-1].strip()
            size = self._size or 'dword'
            w = 1 if size == 'qword' else 0
            prefix = b'\x66' if size == 'word' else b''
            opcode = 0xFE if size == 'byte' else 0xFF
            rex_b, tail, di, sym = self._modrm_mem(inner, digit, rex_w=w)
            if sym is not None:
                pos = instr_start + len(prefix) + len(rex_b) + 1 + di
                self.fixups.append((pos, sym, 'rip', 4, instr_start, 0))
            self.code.extend(prefix + rex_b + bytes([opcode]) + tail)
            return
        raise NotImplementedError(f'{op} {operand}')

    def _encode_shift(self, op, dst, src, instr_start):
        """rol/ror/shl/shr/sar: 移位计数为 cl 或 imm8"""
        digit = SHIFTS[op]
        is_mem = dst.startswith('[')
        if is_mem:
            inner = dst[1:-1].strip()
            size = self._size or 'dword'
            w = 1 if size == 'qword' else 0
            prefix = b'\x66' if size == 'word' else b''
            is_byte = (size == 'byte')
        else:
            if dst not in REGS:
                raise NotImplementedError(f'{op} {dst},{src}')
            dr, bits = REGS[dst]
            w = 1 if bits == 64 else 0
            prefix = b'\x66' if bits == 16 else b''
            is_byte = (bits == 8)
        if src.strip().lower() == 'cl':
            opcode = 0xD2 if is_byte else 0xD3
            immbytes = b''
        else:
            imm = self._imm(src)
            if imm is None:
                raise NotImplementedError(f'{op} {dst},{src}')
            opcode = 0xC0 if is_byte else 0xC1
            immbytes = bytes([imm & 0xFF])
        if is_mem:
            rex_b, tail, di, sym = self._modrm_mem(inner, digit, rex_w=w)
            if sym is not None:
                pos = instr_start + len(prefix) + len(rex_b) + 1 + di
                self.fixups.append(
                    (pos, sym, 'rip', 4, instr_start, len(immbytes)))
            self.code.extend(prefix + rex_b + bytes([opcode]) + tail + immbytes)
        else:
            dr, bits = REGS[dst]
            rex_b = rex(w=(1 if bits == 64 else 0), b=(1 if dr >= 8 else 0),
                        force=rex_needs_force(bits, dr))
            self.code.extend(
                prefix + rex_b + bytes([opcode, modrm(3, digit, dr)]) + immbytes)

    def _encode_cvt(self, op, dst, src, instr_start):
        """cvtss2sd (F3 0F 5A) / cvtsd2ss (F2 0F 5A)"""
        prefix = b'\xF3' if op == 'cvtss2sd' else b'\xF2'
        if dst not in XMM:
            raise NotImplementedError(f'{op} {dst},{src}')
        dr = XMM[dst]
        if src in XMM:
            sr = XMM[src]
            rex_b = rex(r=(1 if dr >= 8 else 0), b=(1 if sr >= 8 else 0))
            self.code.extend(
                prefix + rex_b + bytes([0x0F, 0x5A, modrm(3, dr, sr)]))
            return
        if src.startswith('['):
            inner = src[1:-1].strip()
            rex_b, tail, di, sym = self._modrm_mem(
                inner, dr, rex_w=0, rex_r=(1 if dr >= 8 else 0))
            self.code.extend(prefix + rex_b + bytes([0x0F, 0x5A]) + tail)
            if sym is not None:
                pos = instr_start + len(prefix) + len(rex_b) + 2 + di
                self.fixups.append((pos, sym, 'rip', 4, instr_start, 0))
            return
        raise NotImplementedError(f'{op} {dst},{src}')

    def _encode_movsd(self, op, dst, src, instr_start):
        """movss (F3 0F 10/11) / movsd (F2 0F 10/11)"""
        prefix = b'\xF3' if op == 'movss' else b'\xF2'
        if dst in XMM:
            dr = XMM[dst]
            if src in XMM:
                sr = XMM[src]
                rex_b = rex(r=(1 if dr >= 8 else 0), b=(1 if sr >= 8 else 0))
                self.code.extend(
                    prefix + rex_b + bytes([0x0F, 0x10, modrm(3, dr, sr)]))
                return
            if src.startswith('['):
                inner = src[1:-1].strip()
                rex_b, tail, di, sym = self._modrm_mem(
                    inner, dr, rex_w=0, rex_r=(1 if dr >= 8 else 0))
                self.code.extend(prefix + rex_b + bytes([0x0F, 0x10]) + tail)
                if sym is not None:
                    pos = instr_start + len(prefix) + len(rex_b) + 2 + di
                    self.fixups.append((pos, sym, 'rip', 4, instr_start, 0))
                return
        if dst.startswith('[') and src in XMM:
            sr = XMM[src]
            inner = dst[1:-1].strip()
            rex_b, tail, di, sym = self._modrm_mem(
                inner, sr, rex_w=0, rex_r=(1 if sr >= 8 else 0))
            self.code.extend(prefix + rex_b + bytes([0x0F, 0x11]) + tail)
            if sym is not None:
                pos = instr_start + len(prefix) + len(rex_b) + 2 + di
                self.fixups.append((pos, sym, 'rip', 4, instr_start, 0))
            return
        raise NotImplementedError(f'{op} {dst},{src}')

    def _modrm_mem(self, inner, reg_field, rex_w=0, rex_r=0):
        """生成 [mem] 操作数的 REX + ModRM/SIB + 位移。

        支持 [rip+sym] / [base+disp] / [sym] / [base + index*scale + disp]。
        返回 (rex_bytes, tail_bytes, disp_index, sym)：
        tail 紧跟操作码；sym 非空时 tail[disp_index:disp_index+4] 是待回填的 disp32。
        """
        m = re.match(r'^rip\s*\+\s*(.+)$', inner, re.I)
        if m:
            rex_b = rex(w=rex_w, r=rex_r)
            tail = bytes([modrm(0, reg_field, 5)]) + b'\x00\x00\x00\x00'
            return rex_b, tail, 1, re.sub(r'\s+', '', m.group(1))

        s = re.sub(r'\s+', '', inner)
        terms = re.findall(r'[+-]?[^+-]+', s)
        if not terms or ''.join(terms) != s:
            raise NotImplementedError(f'mem [{inner}]')
        base = index = None
        scale = 1
        disp = 0
        symbol = None
        for term in terms:
            sign = 1
            if term[0] in '+-':
                sign = -1 if term[0] == '-' else 1
                term = term[1:]
            if not term:
                raise NotImplementedError(f'mem [{inner}]')
            mm = re.fullmatch(r'([A-Za-z]\w*)\*(1|2|4|8)', term)
            if mm and mm.group(1) in REGS:
                r, _ = REGS[mm.group(1)]
                index = r
                scale = int(mm.group(2))
                continue
            if term in REGS:
                r, _ = REGS[term]
                if base is None:
                    base = r
                elif index is None:
                    index = r
                else:
                    raise NotImplementedError(f'mem [{inner}]')
                continue
            if re.fullmatch(r'[A-Za-z_]\w*', term):
                if term in self.equates:
                    disp += sign * self.equates[term]
                elif symbol is None and sign == 1:
                    symbol = term
                else:
                    raise NotImplementedError(f'mem [{inner}]')
                continue
            v = self._parse_int(term)
            if v is None:
                raise NotImplementedError(f'mem [{inner}]')
            disp += sign * v

        if symbol is not None and base is None and index is None:
            if disp:
                symbol = f'{symbol}+{disp}' if disp > 0 else f'{symbol}{disp}'
            rex_b = rex(w=rex_w, r=rex_r)
            tail = bytes([modrm(0, reg_field, 5)]) + b'\x00\x00\x00\x00'
            return rex_b, tail, 1, symbol
        if symbol is not None:
            raise NotImplementedError(f'mem [{inner}]')
        if base is None and index is None:
            raise NotImplementedError(f'mem [{inner}]')
        if index is not None and (index & 7) == 4:
            raise NotImplementedError(f'index rsp/r12 not allowed: [{inner}]')

        rex_b = rex(w=rex_w, r=rex_r,
                    x=(1 if index is not None and index >= 8 else 0),
                    b=(1 if base is not None and base >= 8 else 0))
        if index is not None:
            scale_bits = {1: 0, 2: 1, 4: 2, 8: 3}[scale]
            if base is None:
                sib = bytes([(scale_bits << 6) | ((index & 7) << 3) | 5])
                tail = bytes([modrm(0, reg_field, 4)]) + sib + imm32(disp)
                return rex_b, tail, None, None
            low = base & 7
            sib = bytes([(scale_bits << 6) | ((index & 7) << 3) | low])
            if disp == 0 and low != 5:
                tail = bytes([modrm(0, reg_field, 4)]) + sib
            elif -128 <= disp <= 127:
                tail = bytes([modrm(1, reg_field, 4)]) + sib + \
                    struct.pack('<b', disp)
            else:
                tail = bytes([modrm(2, reg_field, 4)]) + sib + imm32(disp)
            return rex_b, tail, None, None

        low = base & 7
        sib = b'\x24' if low == 4 else b''
        if disp == 0 and low != 5:
            tail = bytes([modrm(0, reg_field, low)]) + sib
        elif -128 <= disp <= 127:
            tail = bytes([modrm(1, reg_field, low)]) + sib + struct.pack('<b', disp)
        else:
            tail = bytes([modrm(2, reg_field, low)]) + sib + imm32(disp)
        return rex_b, tail, None, None


def assemble(asm_text: str):
    lines = asm_text.splitlines()
    a = Assembler()
    a.assemble(lines)
    return {
        'code': bytes(a.code),
        'data': bytes(a.data),
        'symbols': a.symbols,
        'labels': a.labels,
        'data_labels': a.data_labels,
        'externs': sorted(a.externs),
        'publics': sorted(a.publics),
        'entry': a.entry,
        'libraries': list(a.libraries),
        'relocs': a.relocs,
    }


# COFF 重定位类型 (AMD64)
REL32 = 4                    # S + A - (P + 4)
REL32_1 = 5                  # S + A - (P + 5)
REL32_2 = 6
REL32_3 = 7
REL32_4 = 8
REL32_5 = 9


def build_obj(asm: dict) -> bytes:
    """把 assemble() 的结果写成 AMD64 COFF (.obj) 目标文件。

    - 定义符号: PROC 名作为 GLOBAL，其余标签/数据标签为 STATIC（PUBLIC 的除外）
    - 未解析引用: 生成 UNDEFINED 符号；rip 形式引用外部符号时生成
      `__imp_<name>`（和 MSVC/MASM 的约定一致，链接器据此走 IAT）
    - `.drectve` 记录 includelib 与 END <label> 指定的入口
    """
    code = bytearray(asm['code'])
    data = bytes(asm['data'])
    data_labels = asm.get('data_labels', {})
    code_symbols = asm.get('symbols', {})
    code_labels = asm.get('labels', {})
    publics = set(asm.get('publics', []))
    externs = set(asm.get('externs', []))
    libraries = asm.get('libraries', [])
    entry = asm.get('entry')

    syms = []                # (name, value, section, type, storage_class)
    sym_index = {}

    def add_symbol(name, value, sec, typ, sclass):
        if name in sym_index:
            return sym_index[name]
        idx = len(syms)
        syms.append((name, value, sec, typ, sclass))
        sym_index[name] = idx
        return idx

    # .text 恒为节 1
    for name, off in code_symbols.items():
        add_symbol(name, off, 1, 0x20, 2)       # 函数，GLOBAL
    for name, off in code_labels.items():
        add_symbol(name, off, 1, 0, 2 if name in publics else 3)
    has_data = len(data) > 0
    if has_data:
        for name, off in data_labels.items():
            add_symbol(name, off, 2, 0, 2 if name in publics else 3)

    # ---------- 重定位 ----------
    text_relocs = []         # (va, symidx, type)
    data_relocs = []
    for secname, pos, sym, kind, tail in asm.get('relocs', []):
        m = re.match(r'^([A-Za-z_]\w*)\s*(?:([+-])\s*(.+))?$', sym)
        if not m:
            raise NotImplementedError(f'obj reloc symbol: {sym}')
        base = m.group(1)
        addend = 0
        if m.group(3):
            addend = Assembler._parse_int(m.group(3))
            if addend is None:
                raise NotImplementedError(f'obj reloc addend: {sym}')
            if m.group(2) == '-':
                addend = -addend
        defined = base in code_symbols or base in code_labels or \
            base in data_labels
        if defined:
            out_name, undefined = base, False
        elif kind == 'rip' and base in externs:
            # rip 形式引用外部符号 → IAT 槽（约定 __imp_ 前缀）
            out_name, undefined = '__imp_' + base, True
        else:
            out_name, undefined = base, True
        if addend and kind != 'addr64':
            struct.pack_into('<i', code, pos, addend)
        idx = sym_index.get(out_name)
        if idx is None:
            if undefined:
                idx = add_symbol(out_name, 0, 0, 0, 2)
            else:
                raise NotImplementedError(f'obj missing symbol: {out_name}')
        if secname == 'data':
            # .data 里的 8 字节绝对地址引用
            data_relocs.append((pos, idx, 1))   # IMAGE_REL_AMD64_ADDR64
        else:
            text_relocs.append((pos, idx, REL32 + tail))

    # ---------- .drectve ----------
    parts = [f'/DEFAULTLIB:{lib}' for lib in libraries]
    if entry:
        parts.append(f'/ENTRY:{entry}')
    for nm in sorted(publics):
        parts.append(f'/EXPORT:{nm}')
    drectve = (' '.join(parts) + '\0').encode('ascii') if parts else b''

    sections = [('.text', bytes(code), 0x60000020, text_relocs)]
    if has_data:
        sections.append(('.data', data, 0xC0000040, data_relocs))
    if drectve:
        sections.append(('.drectve', drectve, 0x00100A00, []))

    # ---------- 布局 ----------
    nsec = len(sections)
    cursor = 20 + 40 * nsec
    raw_ptrs, rel_ptrs, rel_counts = [], [], []
    for name, blob, chars, rels in sections:
        raw_ptrs.append(cursor)
        cursor += len(blob)
        if rels:
            rel_ptrs.append(cursor)
            cursor += 10 * len(rels)
        else:
            rel_ptrs.append(0)
        rel_counts.append(len(rels))
    symtab_ptr = cursor
    nsyms = len(syms)
    cursor += 18 * nsyms
    strtab_pos = cursor

    strtab = bytearray(4)
    long_offsets = {}
    for name, value, sec, typ, sclass in syms:
        if len(name) > 8:
            long_offsets[name] = len(strtab)
            strtab.extend(name.encode('ascii') + b'\0')
    struct.pack_into('<I', strtab, 0, len(strtab))

    out = bytearray(cursor + len(strtab))
    struct.pack_into('<HHIIIHH', out, 0,
                     0x8664, nsec, 0, symtab_ptr, nsyms, 0, 0)
    off = 20
    for i, (name, blob, chars, rels) in enumerate(sections):
        struct.pack_into('<8sIIIIIIHHI', out, off,
                         name.encode('ascii')[:8].ljust(8, b'\0'),
                         0, 0, len(blob), raw_ptrs[i], rel_ptrs[i],
                         0, rel_counts[i], 0, chars)
        off += 40
        out[raw_ptrs[i]:raw_ptrs[i] + len(blob)] = blob
        if rels:
            ro = rel_ptrs[i]
            for va, si, ty in rels:
                struct.pack_into('<IIH', out, ro, va, si, ty)
                ro += 10
    so = symtab_ptr
    for name, value, sec, typ, sclass in syms:
        if len(name) > 8:
            nm = struct.pack('<II', 0, long_offsets[name])
        else:
            nm = name.encode('ascii').ljust(8, b'\0')
        struct.pack_into('<8sIhHBB', out, so, nm, value, sec, typ, sclass, 0)
        so += 18
    out[strtab_pos:strtab_pos + len(strtab)] = strtab
    return bytes(out)


if __name__ == '__main__':
    import sys
    if len(sys.argv) < 3:
        print('usage: python uasm.py <input.asm> <output.obj>')
        raise SystemExit(1)
    text = open(sys.argv[1], 'r', encoding='utf-8').read()
    obj = build_obj(assemble(text))
    open(sys.argv[2], 'wb').write(obj)
    print(f'wrote {sys.argv[2]} ({len(obj)} bytes)')
