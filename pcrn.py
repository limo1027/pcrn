#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
PCRN — Pythonic and Characteristic: Readable and Nippy.
读音：/ˈpiːsərn/    版本：0.7.0
解释器 / AOT 编译器 / 缓存工具

用法（打包成 exe 后，假设可执行文件为 pcrn.exe）:
  pcrn                                         # 交互式 REPL
  pcrn test.pcrn                                # 解释执行（兼容旧用法）
  pcrn run test.pcrn                            # 解释执行
  pcrn compile test.pcrn                        # AOT 编译到 .asm
  pcrn compile test.pcrn --target exe           # AOT 编译到 .exe
  pcrn compile test.pcrn --target cpcrn        # 编译成原始机器码模块
  pcrn dump test.pcrnc                          # 反汇编缓存为文本
  pcrn load test.pcrnc.txt -o x.pcrnc            # 从文本重建缓存（调试用）

用法（用 Python 运行）:
  python pcrn.py                               # 交互式 REPL
  python pcrn.py test.pcrn                      # 解释执行（兼容旧用法）
  python pcrn.py run test.pcrn                  # 解释执行
  python pcrn.py compile test.pcrn --target exe # AOT 编译到 .exe
  python pcrn.py compile test.pcrn --target cpcrn # 编译成 .cpcrn 模块
  python pcrn.py dump test.pcrnc                # 反汇编缓存为文本
  python pcrn.py load test.pcrnc.txt -o x.pcrnc  # 从文本重建缓存（调试用）
"""

import argparse
import os
import pathlib
import subprocess
import sys

import dl
import repl
from token_parse import split_token
from ast_parse import Parser
from class_and_vars import (ExprStmt, Call, Variable,
                            Assign, Swap, Binary, Program)
from checker import Checker, CheckError
from compiler import Compiler, CompileError
from errors import PcrnException, LexerError, ParseError
from interpreter import Interpreter
from asm import AsmGenerator
from optimizer import Optimizer
import uasm
import link
import cpcrn_support
import operator_loader
from version import (PCRN_VERSION, PCRN_EXPANSION,
                     PCRN_PRONUNCIATION)

ROOT_DIR = pathlib.Path(__file__).resolve().parent


def runtime_path(relative: str) -> pathlib.Path:
    """获取运行时资源路径。

    Nuitka 独立/单文件打包等打包模式下，运行时资源
    （asm / lib）随 exe 放在 sys.executable 同目录或 sys._MEIPASS；开发时
    基于脚本目录。打包目录必须是可写的（AOT 会缓存运行库 .obj）。
    """
    if getattr(sys, 'frozen', False) or '__compiled__' in globals():
        meipass = getattr(sys, '_MEIPASS', None)
        base = (pathlib.Path(meipass) if meipass
                else pathlib.Path(sys.executable).resolve().parent)
    else:
        base = pathlib.Path(__file__).resolve().parent
    return base / relative


ROOT_DIR = runtime_path(".")


# ============================================================
# 编译（带缓存）
# ============================================================
def collect_imported_files(content, seen=None, source_dir=None):
    """递归收集源码 import 的模块文件（只处理顶层 import）。

    包含实际被选中的 .cpcrn 原生模块文件：它变化时同样要让缓存失效。
    """
    if seen is None:
        seen = set()
    files = set()
    try:
        imports = operator_loader.scan_imports(split_token(content))
    except LexerError:
        return files
    for module, _alias, _names in imports:
        scan = [(p, True) for p in cpcrn_support.package_parents(module)]
        scan.append((module, False))
        for name, is_parent in scan:
            try:
                ref = cpcrn_support.find_module(name, source_dir)
            except cpcrn_support.CpcrnError:
                continue
            if ref is None or (is_parent and not ref.is_package):
                continue
            path = ref.path
            try:
                key = path.resolve()
            except OSError:
                key = path
            if key in seen:
                continue
            seen.add(key)
            files.add(path)
            # cpcrn 是二进制模块，不继续解析；源码模块递归展开 import。
            if ref.kind == 'source':
                try:
                    sub = path.read_text(encoding='utf-8')
                except OSError:
                    continue
                files |= collect_imported_files(sub, seen, source_dir)
    return files


def newer_imported_file(content, cache_mtime, source_dir=None):
    """返回比缓存更新的被 import 模块文件；没有则返回 None。"""
    for path in collect_imported_files(content, source_dir=source_dir):
        try:
            if path.stat().st_mtime > cache_mtime:
                return path
        except OSError:
            continue
    return None


def compile_with_cache(content, aot_mode, cache_path, no_cache=False,
                       verbose=False, without_check=False,
                       source_path=None, used_cache=False, release=False):
    """词法 -> 语法 -> 检查 -> 编译 -> 优化，带 .pcrnc 缓存。

    缓存策略：
      - .pcrn 内容 hash 必须匹配；
      - .pcrn（以及它 import 的模块）的修改时间比 .pcrnc 新时自动重编；
      - used_cache=True 时跳过上述检查，强制读现有缓存。
    release: AOT release 构建（运行时报错不带行列号），只影响 AOT。
    返回 (ir, exception_table)。
    """
    src_hash = dl.make_src_hash(content)
    src_bytes = content.encode('utf-8')
    source_path_without_file = source_path.parent
    if not no_cache and cache_path.exists():
        if used_cache:
            try:
                ir, exc, _, _ = dl.read_pcrnc(
                    cache_path, expected_aot_mode=aot_mode,
                    expected_release=bool(release) if aot_mode else False)
                if verbose:
                    print(f"[cache] forcing use of {cache_path}",
                          file=sys.stderr)
                return ir, exc
            except (dl.PcrncFormatError, OSError) as e:
                if verbose:
                    print(f"[cache] could not force cache use, recompiling: {e}",
                          file=sys.stderr)
        else:
            fresh = dl.is_valid(cache_path, src_bytes, aot_mode,
                                release=bool(release) if aot_mode else False)
            reason = None if fresh else "source content or cache format changed"
            cache_mtime = None
            try:
                cache_mtime = cache_path.stat().st_mtime
            except OSError:
                pass

            if fresh and source_path is not None and cache_mtime is not None:
                try:
                    if source_path.stat().st_mtime > cache_mtime:
                        fresh = False
                        reason = f"source file is newer than cache: {source_path}"
                except OSError:
                    pass

            if fresh and cache_mtime is not None:
                newer = newer_imported_file(
                    content, cache_mtime,
                    source_path.parent if source_path is not None else None)
                if newer is not None:
                    fresh = False
                    reason = f"imported module is newer than cache: {newer}"

            if fresh:
                try:
                    ir, exc, _, _ = dl.read_pcrnc(
                        cache_path, expected_aot_mode=aot_mode,
                        expected_release=(bool(release) if aot_mode else False))
                    if verbose:
                        print(f"[cache] hit {cache_path}",
                              file=sys.stderr)
                    return ir, exc
                except (dl.PcrncFormatError, OSError) as e:
                    if verbose:
                        print(f"[cache] corrupted, recompiling: {e}",
                              file=sys.stderr)
            elif verbose:
                print(f"[cache] invalidated ({reason}), recompiling: {cache_path}",
                      file=sys.stderr)

    try:
        tokens = split_token(content)
    except LexerError as e:
        print(f"Lexical error: {e}", file=sys.stderr)
        sys.exit(1)

    try:
        extras = operator_loader.collect_imported_operators(
            content, source_path_without_file)
        parser = Parser(tokens, extras)
        program = parser.parse()
    except (ParseError, LexerError,
            operator_loader.OperatorDiscoveryError) as e:
        print(f"Syntax error: {e}", file=sys.stderr)
        sys.exit(1)

    if not without_check:
        checker = Checker(source_path_without_file, aot_mode=aot_mode)
        try:
            warnings = checker.check(program)
            for w in warnings:
                print(w, file=sys.stderr)
        except CheckError as e:
            # 检查器提前失败时，也要把已经收集到的警告（例如 import
            # 模块解析失败）打印出来，否则真正的原因会被掩盖。
            for w in checker.warnings:
                print(w, file=sys.stderr)
            print(f"Static check error: {e}", file=sys.stderr)
            sys.exit(1)

    compiler = Compiler(aot_mode=aot_mode, release=release)
    try:
        ir, exception_table = compiler.compile_program(
            program, source_path_without_file)
    except (CompileError, ParseError, LexerError) as e:
        print(f"Compile error: {e}", file=sys.stderr)
        sys.exit(1)
    optimizer = Optimizer()
    ir = optimizer.optimize(ir)

    # 未做静态检查的 IR 不写入缓存，避免后续正常 run 命中后跳过检查。
    if not no_cache and not without_check:
        try:
            dl.save_pcrnc(cache_path, ir, exception_table,
                         aot_mode, src_hash,
                         release=bool(release) if aot_mode else False)
            if verbose:
                print(f"[cache] wrote {cache_path}", file=sys.stderr)
        except OSError as e:
            if verbose:
                print(f"[cache] write failed: {e}", file=sys.stderr)

    return ir, exception_table


def cache_path_for(source_path, aot_mode, output_path=None):
    """确定 .pcrnc 路径。

    - output_path 指定时，放 output_path 同目录
    - 否则放源文件同目录
    - 文件名后缀 .run.pcrnc / .aot.pcrnc 区分模式
    """
    mode_suffix = '.aot.pcrnc' if aot_mode else '.run.pcrnc'
    if output_path is not None:
        base = output_path.with_suffix('')
    elif source_path is not None:
        base = source_path.with_suffix('')
    else:
        base = pathlib.Path('a')
    return base.parent / (base.name + mode_suffix)


# ============================================================
# 解释执行
# ============================================================

def run_pcrn(content, source_path=None, without_check=False,
            no_cache=False, verbose=False, allow_dll=True,
            used_cache=False):
    """完整执行 pcrn 代码：编译（带缓存） -> VM 执行"""
    # 直接跑 .pcrnc：跳过词法/语法/检查/编译，只读缓存
    if source_path is not None and source_path.suffix == '.pcrnc':
        try:
            ir, exception_table, aot_mode, _ = dl.read_pcrnc(source_path)
        except dl.PcrncFormatError as e:
            print(f"Cache format error: {e}", file=sys.stderr)
            return None
        if aot_mode:
            print(f"Error: {source_path} is an AOT-mode cache and "
                  f"cannot be interpreted directly (use run to read .run.pcrnc)",
                  file=sys.stderr)
            return None
        interp = Interpreter(allow_dll=allow_dll)
        try:
            interp.run_bytecode(ir, exception_table)
        except PcrnException as e:
            print(f"Runtime error: {e.format_with_pos()}", file=sys.stderr)
            return None
        except Exception as e:
            print(f"Internal error: {type(e).__name__}: {e}", file=sys.stderr)
            return None
        return interp

    # .pcrn 源文件：走缓存编译
    if source_path is not None:
        cpath = cache_path_for(source_path, aot_mode=False)
    else:
        cpath = pathlib.Path('a.run.pcrnc')

    ir, exception_table = compile_with_cache(
        content, aot_mode=False, cache_path=cpath,
        no_cache=no_cache, verbose=verbose, without_check=without_check,
        source_path=source_path, used_cache=used_cache)

    interp = Interpreter(allow_dll=allow_dll)
    try:
        interp.run_bytecode(ir, exception_table)
    except PcrnException as e:
        print(f"Runtime error: {e.format_with_pos()}", file=sys.stderr)
        return None
    except Exception as e:
        print(f"Internal error: {type(e).__name__}: {e}", file=sys.stderr)
        return None

    return interp


# ============================================================
# REPL：表达式回显包装
# ============================================================

def try_wrap_print(content, extra_operators=None):
    """整段输入是一条表达式语句时，包装成 print(expr) 供 REPL 回显；
    否则返回 None 按普通语句执行。"""
    try:
        program = Parser(split_token(content), extra_operators).parse()
    except Exception:
        return None
    body = getattr(program, 'body', None)
    if not body or len(body) != 1:
        return None
    stmt = body[0]
    if not isinstance(stmt, ExprStmt):
        return None

    expr = stmt.expr

    # 1) 赋值/交换不回显（Assign/Swap 是 Expr，会被包进 ExprStmt）
    if isinstance(expr, (Assign, Swap)):
        return None

    # 2) 顶层裸比较 '=' 不回显：a = 1 被包成 print(a = 1) 时，
    #    调用参数解析会把 IDENTIFIER = 当成关键字参数导致报错。
    #    同时给用户一个赋值语法提示。
    if isinstance(expr, Binary) and expr.op == '=':
        # '=' 就是相等比较:直接回显比较结果,不改写、无提示
        call = Call(
            Variable('print', line=expr.line, col=expr.col),
            [expr],
            [], line=expr.line, col=expr.col)
        return Program([ExprStmt(call, line=expr.line, col=expr.col)])

    # 3) 自带输出的调用不包装，避免双重输出
    if isinstance(expr, Call):
        callee = expr.func
        if isinstance(callee, Variable) and callee.name in (
                'print', 'write', 'eprint', 'input', 'exit'):
            return None

    return f"print({content.strip()})"


# ============================================================
# REPL：执行闭包（编译留在 main，交互在 pcrn_repl）
# ============================================================

def make_repl_runner(args):
    """构造注入给 pcrn_repl 的执行闭包。

    - 同一个 Interpreter 贯穿整个会话（globals 持续累积）
    - 每条语句独立编译（不经缓存），错误以异常抛出由 REPL 呈现
    - 表达式语句自动包装为 print(...) 回显
    - 过滤指向会话中已定义全局名的"未定义变量"误报警告
    """
    interp = Interpreter(allow_dll=not getattr(args, 'no_dll', False))
    without_check = getattr(args, 'without_check', False)
    from vm import VM

    # 本会话已定义的全局名（初始为空，随执行累积）
    defined = set()
    # 本会话已定义/导入的自定义运算符（跨片段沿用优先级）
    session_operators = {}

    def _filter_warnings(warnings):
        """滤掉指向会话中已定义全局名的'未定义变量'误报"""
        out = []
        for w in warnings:
            if 'Use of undefined variable' in w:
                for name in defined:
                    if f"'{name}'" in w:
                        break
                else:
                    out.append(w)
                continue
            out.append(w)
        return out

    def run_fragment(source, source_path=None):
        try:
            imported_ops = operator_loader.collect_imported_operators(
                source, source_path.parent if source_path is not None else '.')
        except operator_loader.OperatorDiscoveryError:
            imported_ops = {}
        extras = dict(session_operators)
        for op, info in imported_ops.items():
            old = extras.get(op)
            if old is None:
                extras[op] = info
            elif old.get('prio') != info.get('prio') \
                    or old.get('assoc', 'left') != info.get('assoc', 'left'):
                raise ParseError(
                    f"Operator '{op}' has conflicting priority/associativity: "
                    f"{old.get('prio')}/{old.get('assoc', 'left')} vs "
                    f"{info.get('prio')}/{info.get('assoc', 'left')}", 0, 0)

        # 表达式自动回显:返回 None / 源码文本 / 现成 Program(AST)
        wrapped = try_wrap_print(source, extras)
        if wrapped is None or isinstance(wrapped, Program):
            src = source if wrapped is None else None
            program = wrapped
        else:
            src = wrapped
            program = None

        if program is None:
            tokens = split_token(src)           # LexerError 向上抛
            program = Parser(tokens, extras).parse()    # ParseError

        if not without_check:
            checker = Checker()
            try:
                warnings = checker.check(program)
            except CheckError:
                for w in checker.warnings:
                    print(w, file=sys.stderr)
                raise
            for w in _filter_warnings(warnings):
                print(w, file=sys.stderr)

        compiler = Compiler(aot_mode=False)
        ir, exception_table = compiler.compile_program(program, '.')
        ir = Optimizer().optimize(ir)

        vm = VM(ir, exception_table, interp.globals, interp)
        vm.run()
        session_operators.update(program.custom_operators)
        defined.update(interp.globals.keys())
        return interp

    return run_fragment


def run_repl(args):
    """启动 REPL：编译职责留在 main，交互职责交给 pcrn_repl。"""
    repl.main(run_fragment=make_repl_runner(args))


# ============================================================
# AOT 编译
# ============================================================

class ToolError(Exception):
    """内置汇编器/链接器执行失败。"""


def assemble_to_obj(asm_file, obj_file, format='coff', verbose=False):
    """用 uasm.py 把 .asm 汇编成 COFF .obj 或 ELF .o。"""
    try:
        text = pathlib.Path(asm_file).read_text(encoding='utf-8')
        result = uasm.assemble(text)
        data = uasm.build_obj(result, format)
        pathlib.Path(obj_file).write_bytes(data)
    except Exception as err:
        raise ToolError(
            f"uasm.py failed for {asm_file}: "
            f"{type(err).__name__}: {err}") from err
    if verbose:
        print(f"[asm] {asm_file} -> {obj_file} (uasm.py, {format})",
              file=sys.stderr)


def link_to_binary(objs, out_file, target, export_symbols=None,
                   verbose=False):
    """用 link.py 链接目标文件：Windows PE（exe/dll）或 Linux ELF。"""
    try:
        modules = [link.load_module(str(o)) for o in objs]
        if target == 'elf':
            merged = link.merge_objects(modules)
            data = link.build_elf(merged)
        elif target == 'so':
            pairs = list(export_symbols or [])
            wrappers = [wrapper for _, wrapper in pairs]
            merged = link.merge_objects(
                modules, exports=wrappers, dll=True)
            # Linux 共享库同样导出宿主可见的 public 函数名；
            # pcrn_export_<name> 是生成的 SysV ABI 包装符号。
            for export_name, wrapper in pairs:
                if wrapper in merged['symbols']:
                    merged['symbols'][export_name] = \
                        merged['symbols'][wrapper]
                elif wrapper in merged['data_labels']:
                    merged['data_labels'][export_name] = \
                        merged['data_labels'][wrapper]
            names = [name for name, _ in pairs]
            merged['exports'] = names
            data = link.build_elf(
                merged, shared=True, dll_name=pathlib.Path(out_file).name,
                exports=names)
        elif target == 'dll':
            pairs = list(export_symbols or [])
            wrappers = [wrapper for _, wrapper in pairs]
            merged = link.merge_objects(
                modules, exports=wrappers, dll=True)
            # asm 里导出名对应 pcrn_export_<name> 包装符号；
            # link.py 按导出名直接查符号，这里建立 导出名 -> 包装符号 别名。
            for export_name, wrapper in pairs:
                if wrapper in merged['symbols']:
                    merged['symbols'][export_name] = \
                        merged['symbols'][wrapper]
                elif wrapper in merged['data_labels']:
                    merged['data_labels'][export_name] = \
                        merged['data_labels'][wrapper]
            merged['exports'] = [name for name, _ in pairs]
            data = link.build_exe(
                merged, dll=True, dll_name=pathlib.Path(out_file).name)
        else:
            merged = link.merge_objects(modules)
            data = link.build_exe(merged)
        pathlib.Path(out_file).write_bytes(data)
    except Exception as err:
        raise ToolError(
            f"link.py failed for {out_file}: "
            f"{type(err).__name__}: {err}") from err
    if verbose:
        print(f"[link] {out_file} (link.py)", file=sys.stderr)


def compile_aot(content, source_path, args, remove_output=None):
    """AOT 编译 .pcrn -> .asm -> (可选) .exe

    remove_output=True 时在成功链接后删除本次生成的中间文件
    （.asm/.obj/.pcrnc），只保留最终 .exe/.dll。
    """
    if remove_output is None:
        remove_output = getattr(args, 'remove_output', False)
    cpath = cache_path_for(source_path, aot_mode=True,
                           output_path=args.output)
    release = bool(getattr(args, 'release', False))
    ir, exception_table = compile_with_cache(
        content, aot_mode=True, cache_path=cpath,
        no_cache=getattr(args, 'no_cache', False),
        verbose=getattr(args, 'verbose', False),
        source_path=source_path,
        used_cache=getattr(args, 'used_cache', False),
        release=release)

    target = args.target
    # cpcrn 是“带模块清单的原生共享库”：Windows 用 DLL 后端，Linux 用 so 后端。
    backend_target = target
    if target == 'cpcrn':
        backend_target = 'dll' if os.name == 'nt' else 'so'
    gen = AsmGenerator(ir, target=backend_target, asm=not args.no_asm,
                       cpcrn_mode=(target == 'cpcrn'))
    asm = gen.generate()

    if args.output:
        asm_file = args.output.with_suffix('.asm')
    elif source_path is not None:
        asm_file = source_path.with_suffix('.asm')
    else:
        asm_file = pathlib.Path('a.asm')
    asm_file.parent.mkdir(parents=True, exist_ok=True)
    asm_file.write_text(asm, encoding='utf-8')
    print(f"Generated assembly: {asm_file}")

    if target == 'asm':
        if remove_output:
            # .asm 是最终产物，保留；只清理编译缓存。
            try:
                if cpath.exists():
                    cpath.unlink()
            except OSError as e:
                print(
                    f"Warning: could not remove {cpath}: {e}", file=sys.stderr)
        return
    # ---------- 组装 + 链接 ----------
    # 使用纯 Python 的 uasm.py / link.py 汇编与链接，不依赖 MSVC。
    obj_file = asm_file.with_suffix('.obj')
    if backend_target in ('elf', 'so'):
        obj_file = asm_file.with_suffix('.o')
    verbose = getattr(args, 'verbose', False)

    # 1. 汇编用户代码
    try:
        obj_format = 'elf' if backend_target in ('elf', 'so') else 'coff'
        assemble_to_obj(asm_file, obj_file, format=obj_format,
                        verbose=verbose)
    except ToolError as e:
        print(f"Assemble error: {e}", file=sys.stderr)
        sys.exit(1)

    # 2. 汇编运行时。全部由项目内置 uasm.py 完成，不再依赖 C 编译器。
    #    both.asm 平台无关；windows.asm 提供 Win32 平台层，linux.asm 提供
    #    Linux 系统调用平台层。setjmp.asm 是两边共用的异常/动态调用桥。
    platform = 'linux' if backend_target in ('elf', 'so') else 'windows'
    runtime_objs = []
    for asm_path in [ROOT_DIR / 'both.asm', ROOT_DIR / (platform + '.asm'),
                     ROOT_DIR / 'setjmp.asm']:
        if not asm_path.exists():
            print(f"Assembler source not found: {asm_path}", file=sys.stderr)
            sys.exit(1)
        if asm_path.name == 'both.asm':
            obj_name = 'both.obj' if platform == 'windows' else 'both.linux.o'
        elif asm_path.name == 'setjmp.asm':
            obj_name = ('setjmp.obj' if platform == 'windows'
                        else 'setjmp.linux.o')
        else:
            obj_name = ('windows.obj' if platform == 'windows'
                        else 'linux.o')
        runtime_obj = ROOT_DIR / obj_name
        # 单文件打包后 uasm.py 在归档里，不一定作为源码文件解压到资源
        # 目录；只有源文件存在时才用它判断运行库对象是否过期。
        uasm_source = ROOT_DIR / 'uasm.py'
        uasm_is_newer = False
        if runtime_obj.exists() and uasm_source.exists():
            uasm_is_newer = (uasm_source.stat().st_mtime
                             > runtime_obj.stat().st_mtime)
        if (not runtime_obj.exists()
                or asm_path.stat().st_mtime > runtime_obj.stat().st_mtime
                or uasm_is_newer):
            try:
                assemble_to_obj(
                    asm_path, runtime_obj, format=obj_format,
                    verbose=verbose)
            except ToolError as e:
                print(f"Assemble error: {e}", file=sys.stderr)
                sys.exit(1)
        runtime_objs.append(runtime_obj)

    if target == 'dll':
        if args.output:
            out_file = args.output.with_suffix('.dll')
        elif source_path is not None:
            out_file = source_path.with_suffix('.dll')
        else:
            out_file = pathlib.Path('a.dll')
    elif target == 'elf':
        if args.output:
            out_file = args.output.with_suffix('.elf')
        elif source_path is not None:
            out_file = source_path.with_suffix('.elf')
        else:
            out_file = pathlib.Path('a.elf')
    elif target == 'so':
        if args.output:
            out_file = args.output.with_suffix('.so')
        elif source_path is not None:
            out_file = source_path.with_suffix('.so')
        else:
            out_file = pathlib.Path('a.so')
    elif target == 'cpcrn':
        if args.output:
            out_file = args.output.with_suffix('.cpcrn')
        elif source_path is not None:
            out_file = source_path.with_suffix('.cpcrn')
        else:
            out_file = pathlib.Path('a.cpcrn')
    else:
        if args.output:
            out_file = args.output.with_suffix('.exe')
        elif source_path is not None:
            out_file = source_path.with_suffix('.exe')
        else:
            out_file = pathlib.Path('a.exe')
    out_file.parent.mkdir(parents=True, exist_ok=True)

    if target == 'cpcrn':
        # cpcrn 不生成 PE/ELF：合并目标文件后展开成原始可执行映像 + 清单。
        try:
            modules = [link.load_module(str(o))
                       for o in [obj_file, *runtime_objs]]
            wrappers = [wrapper for _, wrapper in gen.export_symbols]
            merged = link.merge_objects(modules, exports=wrappers, dll=True)
            image, raw_info = link.build_raw_image(
                merged, export_pairs=gen.export_symbols,
                platform=cpcrn_support.target_platform())
            export_table = gen.module_export_funcs
            exports = [
                (name, [(p[0], p[1]) for p in params], ret)
                for name, params, ret in export_table
            ]
            manifest = cpcrn_support.build_manifest(
                raw_info, exports,
                source_hash=dl.make_src_hash(content).hex(),
                source=content)
            cpcrn_support.write_raw_module(out_file, image, manifest)
        except (OSError, ValueError, NotImplementedError,
                cpcrn_support.CpcrnError) as e:
            print(f"cpcrn module error: {e}", file=sys.stderr)
            sys.exit(1)
        if verbose:
            print(f"[cpcrn] {out_file}: {len(image)} bytes image, "
                  f"{raw_info['image_size']} bytes memory, "
                  f"{len(manifest['relocs'])} relocs", file=sys.stderr)
    else:
        # 4. 链接
        try:
            link_to_binary(
                [obj_file, *runtime_objs],
                out_file, backend_target, gen.export_symbols,
                verbose=verbose)
        except ToolError as e:
            print(f"Link error: {e}", file=sys.stderr)
            sys.exit(1)
    kind = {'dll': 'DLL', 'elf': 'ELF executable', 'so': 'shared library',
            'cpcrn': 'cpcrn module'}.get(target, 'executable')
    print(f"Generated {kind}: {out_file}")

    if remove_output:
        # 只删除本次编译的中间产物，保留最终 exe/dll。
        intermediates = [asm_file, obj_file, cpath]
        removed = []
        for path in dict.fromkeys(intermediates):
            try:
                if path.exists():
                    path.unlink()
                    removed.append(path)
            except OSError as e:
                print(
                    f"Warning: could not remove {path}: {e}", file=sys.stderr)
        if removed and getattr(args, 'verbose', False):
            for path in removed:
                print(f"Removed intermediate file: {path}", file=sys.stderr)


# ============================================================
# 命令行
# ============================================================

def prog_name():
    """根据运行方式确定 -h / usage 中显示的程序名。

     - 打包后的 exe（sys.frozen 或 __compiled__）：显示 exe 文件名
     - 用 python 运行：显示 python pcrn.py
    """
    if getattr(sys, 'frozen', False) or '__compiled__' in globals():
        return pathlib.Path(sys.argv[0]).stem or 'main'
    return 'python pcrn.py'


def build_parser():
    parser = argparse.ArgumentParser(
        prog=prog_name(),
        description=f'PCRN {PCRN_VERSION} — {PCRN_EXPANSION} '
                    f'({PCRN_PRONUNCIATION}) interpreter / AOT compiler / cache tool',
    )
    parser.add_argument('--version', action='version',
                        version=f'PCRN {PCRN_VERSION}')
    parser.add_argument('--no-dll', action='store_true',
                        help='Disable dll_import in the REPL (allowed by default)')
    sub = parser.add_subparsers(dest='cmd')

    # ---- run ----
    p_run = sub.add_parser('run', help='Interpret .pcrn (REPL if omitted)')
    p_run.add_argument('source', nargs='?', type=pathlib.Path,
                       help='Input .pcrn or .pcrnc file (REPL if omitted)')
    p_run.add_argument('--without-check', action='store_true',
                       help='Skip static checks')
    p_run.add_argument('--no-cache', action='store_true',
                       help='Skip .pcrnc cache')
    p_run.add_argument('--used-cache', action='store_true',
                       help='Force use of existing .pcrnc cache (even if .pcrn is newer)')
    p_run.add_argument('--verbose', action='store_true',
                       help='Print cache hit/miss messages')
    p_run.add_argument('--no-dll', action='store_true',
                       help='Disable dll_import (allowed by default)')

    # ---- compile ----
    p_compile = sub.add_parser('compile', help='AOT compile .pcrn')
    p_compile.add_argument('source', type=pathlib.Path)
    p_compile.add_argument('--target', choices=['asm', 'exe', 'dll', 'elf', 'so', 'cpcrn'],
                           default='exe',
                           help='Target: asm (generate .asm only) / exe (generate .exe)'
                                ' / dll (generate .dll) / elf (Linux x86-64 ELF executable)'
                                ' / so (Linux x86-64 shared library)'
                                ' / cpcrn (precompiled pcrn module)')
    p_compile.add_argument('-o', '--output', type=pathlib.Path,
                           help='Output file (.asm / .exe)')
    p_compile.add_argument('--no-asm', action='store_true',
                           help='Disable compile-time __asm__ functions')
    p_compile.add_argument('--no-crt', action='store_true',
                           help='Legacy flag (the MASM runtime always runs without the CRT)')
    p_compile.add_argument('--remove-output', action='store_true',
                           help='Remove intermediate artifacts after successful compilation '
                                '(.asm/.obj/.pcrnc), keeping the final .exe/.dll')
    p_compile.add_argument('--no-cache', action='store_true',
                           help='Skip .pcrnc cache')
    p_compile.add_argument('--used-cache', action='store_true',
                           help='Force use of existing .pcrnc cache (even if .pcrn is newer)')
    p_compile.add_argument('--verbose', action='store_true',
                           help='Print cache hit/miss messages')
    p_compile.add_argument('--release', action='store_true',
                           help='Release build (AOT only): runtime errors omit [Line X, Col Y]; '
                                'the compiler omits runtime_set_pos calls; '
                                'the default is debug, with line/column info in errors')

    # ---- dump ----
    p_dump = sub.add_parser('dump', help='Disassemble .pcrnc to text')
    p_dump.add_argument('cache', type=pathlib.Path)
    p_dump.add_argument('-o', '--output', type=pathlib.Path,
                        help='Output file (default stdout)')
    p_dump.add_argument('--flat', action='store_true',
                        help='Flatten nested func/method_func')
    p_dump.add_argument('--pretty', action='store_true',
                        help='Indented view (includes flat)')

    # ---- load ----
    p_load = sub.add_parser(
        'load', help='Rebuild .pcrnc from text (for debugging)')
    p_load.add_argument('text', type=pathlib.Path)
    p_load.add_argument('-o', '--output', type=pathlib.Path, required=True,
                        help='Path of output .pcrnc')
    p_load.add_argument('--aot', action='store_true',
                        help='Rebuild as an AOT-mode cache (default: interpreter mode)')
    p_load.add_argument('--flat', action='store_true',
                        help='Input is flat-format text')

    return parser


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)

    # 兼容旧用法：python pcrn.py test.pcrn -> python pcrn.py run test.pcrn
    if argv and argv[0] not in ('run', 'compile', 'dump', 'load') \
            and not argv[0].startswith('-'):
        argv.insert(0, 'run')

    parser = build_parser()
    args = parser.parse_args(argv)

    # ---- 无子命令：REPL ----
    if args.cmd is None:
        # 复制一份 run 的默认值，REPL 不需要 source
        args.without_check = False
        args.no_cache = False
        args.used_cache = False
        args.verbose = False
        args.no_dll = getattr(args, 'no_dll', False)
        run_repl(args)
        sys.exit(0)

    # ---- run ----
    if args.cmd == 'run':
        if args.source is None:
            run_repl(args)
            sys.exit(0)
        if not args.source.exists():
            print(f"Error: file not found: {args.source}", file=sys.stderr)
            sys.exit(1)

        if args.source.suffix == '.pcrnc':
            # .pcrnc 是二进制，不读 text
            interp = run_pcrn(None, source_path=args.source,
                             without_check=args.without_check,
                             no_cache=args.no_cache,
                             verbose=args.verbose,
                             allow_dll=not args.no_dll,
                             used_cache=args.used_cache)
        else:
            content = args.source.read_text(encoding='utf-8')
            interp = run_pcrn(content, source_path=args.source,
                             without_check=args.without_check,
                             no_cache=args.no_cache,
                             verbose=args.verbose,
                             allow_dll=not args.no_dll,
                             used_cache=args.used_cache)
        # 运行时错误（run_pcrn 返回 None）要给出非 0 退出码，
        # 和 AOT 程序崩溃时一致（脚本/CI 才能判断失败）。
        sys.exit(0 if interp is not None else 1)

    # ---- compile ----
    if args.cmd == 'compile':
        if not args.source.exists():
            print(f"Error: file not found: {args.source}", file=sys.stderr)
            sys.exit(1)
        content = args.source.read_text(encoding='utf-8')
        try:
            compile_aot(content, args.source, args)
        except subprocess.CalledProcessError as e:
            print(f"Toolchain error: {e}", file=sys.stderr)
            sys.exit(1)
        except (NotImplementedError, CompileError) as e:
            print(f"Compile error: {e}", file=sys.stderr)
            sys.exit(1)
        sys.exit(0)

    # ---- dump ----
    elif args.cmd == 'dump':
        if not args.cache.exists():
            print(f"Error: file not found: {args.cache}", file=sys.stderr)
            sys.exit(1)
        text = (dl.dump_pcrnc_pretty(str(args.cache)) if args.pretty
                else dl.dump_pcrnc_text(str(args.cache), flat=args.flat))
        if args.output is not None:
            pathlib.Path(args.output).write_text(text, encoding='utf-8')
            print(f"Wrote: {args.output}")
        else:
            print(text, end='')
        sys.exit(0)
    # ---- load ----
    if args.cmd == 'load':
        if not args.text.exists():
            print(f"Error: file not found: {args.text}", file=sys.stderr)
            sys.exit(1)
        try:
            text = args.text.read_text(encoding='utf-8')
            src_hash = dl.make_src_hash(text)
            dl.load_pcrnc_file(args.text, args.output, args.aot,
                              src_hash, flat=args.flat)
        except dl.PcrncFormatError as e:
            print(f"Text format error: {e}", file=sys.stderr)
            sys.exit(1)
        print(f"Rebuilt cache: {args.output}")
        sys.exit(0)

    parser.print_help()
    sys.exit(2)


if __name__ == '__main__':
    main()
