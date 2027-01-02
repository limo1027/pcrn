#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""test.py —— pcrn 完整回归测试。

用法：python test/test.py

覆盖：
  1. test1.pcrn ~ test23.pcrn：AOT 编译成原生可执行文件（Windows exe /
     Linux ELF）与解释器输出逐字节一致，
     预期编译失败用例报错匹配，且不出现 uasm.py 回退；
  2. 未捕获运行时错误的行列号，以及 --release 行为；
  3. 生成器 / 迭代协议负例、async/await 负例、自定义运算符负例；
  4. 动态库导出（ctypes 调用）与 dll_import 端到端（解释器 + AOT）：
     Windows 使用 --target dll / .dll，Linux 使用 --target so / .so。
  5. cpcrn：无 PE/ELF 头的原始机器码映像、内存加载、模块清单；
  6. 包目录 __init__、子模块、import *（源码模块与 cpcrn 模块）。
"""

import ctypes
import os
import shutil
import subprocess
import sys

pcrn = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "pcrn.py")
HERE = os.path.dirname(os.path.abspath(__file__))
OUT_DIR = os.path.join(HERE, "temp")
DLL_DIR = os.path.join(OUT_DIR, "test_dll")
CPCRN_DIR = os.path.join(OUT_DIR, "test_cpcrn")
IMPORT_DIR = os.path.join(OUT_DIR, "test_imports")

TOTAL = 23
IS_WINDOWS = os.name == "nt"
AOT_TARGET = "exe" if IS_WINDOWS else "elf"
AOT_SUFFIX = ".exe" if IS_WINDOWS else ".elf"
LIB_TARGET = "dll" if IS_WINDOWS else "so"
LIB_SUFFIX = ".dll" if IS_WINDOWS else ".so"

# 预期编译失败的用例：编号 -> 报错里必须出现的文本
EXPECT_COMPILE_FAIL = {
    11: "expected str, got int",          # 检查器：__asm__ 返回类型
    12: "must return str",                # asm.py：编译期求值兜底
    17: "does not accept the type 'any'",  # 检查器：泛型函数拒绝 any 实参
    18: "does not support type 'str'",    # 检查器：实参类型不在泛型白名单
}

# 未捕获的运行时错误必须带「[行 X, 列 Y]」：AOT 和解释器都要有。
# (名字, 源码, 两端输出里都必须出现的片段)
CRASH_CASES = [
    ("index out of range",
     "x <- [1, 2, 3]\nprint(x[10])\n", "[Line 2, Col 8]"),
    ("index out of range inside function",
     "def boom(x) -> int:\n    y <- x[5]\n    return y\nend\n"
     "print(boom([1, 2]))\n", "[Line 2, Col 11]"),
]

# 生成器 / 迭代协议负例：(名字, 源码, 输出里必须出现的文本)
GENERATOR_NEGATIVE_CASES = [
    ("top-level yield",
     "yield 1\n",
     "yield can only be used inside a function body"),
    ("class-body yield",
     "class A:\n    yield 1\nend\n",
     "yield can only be used inside a function body"),
    ("generator annotated with another return type",
     "def f() -> int:\n    yield 1\nend\n",
     "has return type generator"),
    ("return with a value in a generator",
     "def f():\n    yield 1\n    return 2\nend\n",
     "return in a generator cannot have a value"),
    ("yield in a generic function",
     "def T[int] f(T x):\n    yield x\nend\n",
     "does not support yield"),
]

# async/await 负例：(名字, 源码, 输出里必须出现的文本)
ASYNC_NEGATIVE_CASES = [
    ("await in a plain function",
     "def f() -> int:\n    return await 1\nend\n",
     "await can only be used inside an async function"),
    ("await a non-coroutine",
     "def f(int x) -> int:\n    return x\nend\n"
     "async def g() -> int:\n    return await f(1)\nend\n",
     "await requires a coroutine"),
    ("yield in an async function",
     "async def g() -> int:\n    yield 1\n    return 1\nend\n",
     "cannot contain yield"),
    ("async generic function",
     "async def T[int, float] f(T x) -> T:\n    return x\nend\n",
     "async generic functions are not supported"),
    ("public async function",
     "public async def f() -> int:\n    return 1\nend\n",
     "async functions cannot be exported as C ABI functions"),
    ("await in class body",
     "class C:\n    x <- await 1\nend\n",
     "await can only be used inside an async function"),
]

# 自定义运算符负例：(名字, 源码, 输出里必须出现的文本)
CUSTOM_OPERATOR_NEGATIVE_CASES = [
    ("redefine built-in operator",
     "def (a) + (b):\n    return a\nend\n",
     "Cannot redefine built-in operator '+'"),
    ("conflicting priorities",
     "def (a) @ (b) [prio 9]:\n    return 1\nend\n"
     "def (a) @ (b) [prio 8]:\n    return 2\nend\n",
     "already defined with priority 9"),
    ("conflicting associativity",
     "def (a) @ (b) [prio 9; right]:\n    return 1\nend\n"
     "def (a) @ (b) [prio 9; left]:\n    return 2\nend\n",
     "already defined with associativity 'right'"),
    ("operator function inside a function",
     "def outer():\n"
     "    def (a) @ (b):\n        return a + b\n    end\n"
     "end\n",
     "only be defined at top level"),
    ("public operator function",
     "public def (a) @ (b) -> int:\n    return a\nend\n",
     "cannot be exported"),
]

LIB_SOURCE = '''public def add(int a, int b) -> int:
    return a + b
end

public def add32(i32 a, i32 b) -> i32:
    return a + b
end

public def addf(float a, float b) -> float:
    return a + b
end

public def addd(double a, double b) -> double:
    return a + b
end

public def sum5(int a, int b, int c, int d, int e) -> int:
    return a + b + c + d + e
end

public def greet(str name) -> str:
    return "Hello, " + name
end

public def truthy(int x) -> bool:
    return x != 0
end

private def hidden() -> int:
    return 42
end

const BASE <- 1000
boot <- 5

public def with_const(int x) -> int:
    return x + BASE
end

public def next_boot() -> int:
    global.boot <- global.boot + 1
    return global.boot
end

def (int a) @ (int b) -> int:
    return a * 100 + b
end

public def combine(int a, int b) -> int:
    return a @ b
end

def plain(int x) -> int:
    return x + 1
end
'''

HOST_SOURCE = '''dll_import "{dll}":
    def add(int a, int b) -> int
    def greet(str name) -> str
    def with_const(int x) -> int
end

print(add(2, 3))
print(greet("pcrn"))
print(with_const(1))
'''

CPCRN_HOST_SOURCE = '''import cplib
import cplib as c
from cplib import add as plus, greet, next_boot

print(cplib_add(2, 3))
print(c_add(1, 2))
print(plus(4, 5))
print(greet("pcrn"))
print(next_boot(), next_boot())
print(cplib_with_const(1))
print(cplib_combine(4, 5))
print(cplib_plain(41))
'''


# ============================================================
# 1~2. test1..test20 / 崩溃行列号 / release
# ============================================================

def run_core_tests(python, failures):
    """test1.pcrn ~ test20.pcrn：编译、运行、解释器逐字节比对。"""
    for i in range(1, TOTAL + 1):
        src = os.path.join(HERE, f"test{i}.pcrn")
        aot_bin = os.path.join(OUT_DIR, f"aot_{i}.bin")
        run_bin = os.path.join(OUT_DIR, f"run_{i}.bin")
        exe = os.path.join(OUT_DIR, f"test{i}{AOT_SUFFIX}")

        if not os.path.exists(src):
            print(f"[FAIL] test{i}: cannot find {src}")
            failures.append(f"test{i}")
            continue

        # 1. 编译（exe 产到 temp，源文件旁边不留产物）
        r = subprocess.run(
            [python, pcrn, "compile", src, "--target", AOT_TARGET,
             "--remove-output",
             "--output", exe, "--verbose"],
            capture_output=True, text=True, cwd=HERE)
        if "falling back" in r.stderr:
            failures.append(f"test{i}")
            print(f"[FAIL] test{i}: uasm went wrong.")
        want_fail = EXPECT_COMPILE_FAIL.get(i)
        if want_fail is not None:
            out = (r.stdout or "") + (r.stderr or "")
            if r.returncode == 0:
                print(
                    f"[FAIL] test{i}: expected compile failure, but it succeeded")
                failures.append(f"test{i}")
            elif want_fail not in out:
                print(
                    f"[FAIL] test{i}: error message does not contain {want_fail!r}")
                print(f"       got: {out.strip()[:200]}")
                failures.append(f"test{i}")
            else:
                print(f"[PASS] test{i} (expected compile failure)")
            continue

        if r.returncode != 0:
            print(f"[FAIL] compile test{i}: {r.stderr.strip()}")
            failures.append(f"test{i}")
            continue

        # 2. 跑 exe，输出重定向到 bin
        with open(aot_bin, "wb") as f:
            r = subprocess.run([exe], stdout=f)
        if r.returncode != 0:
            print(f"[FAIL] run exe test{i}: exit={r.returncode}")
            failures.append(f"test{i}")
            continue

        # 3. 解释器跑同一份源码
        with open(run_bin, "wb") as f:
            r = subprocess.run(
                [python, pcrn, "run", src, "--no-cache"],
                stdout=f, cwd=HERE)
        if r.returncode != 0:
            print(f"[FAIL] interpret test{i}: exit={r.returncode}")
            failures.append(f"test{i}")
            continue

        # 4. 逐行比对（统一换行：解释器走 Python 文本流输出 CRLF，AOT 直接写 LF）
        with open(aot_bin, "rb") as f:
            a = f.read().replace(b"\r\n", b"\n")
        with open(run_bin, "rb") as f:
            b = f.read().replace(b"\r\n", b"\n")
        if a != b:
            print(f"[FAIL] diff test{i}: aot={len(a)}B run={len(b)}B")
            n = min(len(a), len(b))
            for j in range(n):
                if a[j] != b[j]:
                    print(f"       first diff @ {j}: "
                          f"aot={a[max(0, j-20):j+20]!r} "
                          f"run={b[max(0, j-20):j+20]!r}")
                    break
            failures.append(f"test{i}")
            continue
        if b"ALL TESTS PASSED" not in a:
            print(f"[FAIL] test{i}: missing 'ALL TESTS PASSED' in output")
            failures.append(f"test{i}")
            continue
        if b"[FAIL]" in a:
            print(f"[FAIL] test{i}: output contains [FAIL]")
            failures.append(f"test{i}")
            continue
        print(f"[PASS] test{i}")


def check_crash_positions(python, failures):
    """跑几个「必定崩溃」的小程序，确认两端的报错都带行列号。"""
    for idx, (name, src, want) in enumerate(CRASH_CASES, 1):
        path = os.path.join(OUT_DIR, f"crash{idx}.pcrn")
        exe = os.path.join(OUT_DIR, f"crash{idx}{AOT_SUFFIX}")
        with open(path, "w", encoding="utf-8") as f:
            f.write(src)

        r = subprocess.run(
            [python, pcrn, "compile", path, "--target", AOT_TARGET,
             "--remove-output", "--output", exe],
            capture_output=True, text=True, cwd=HERE)
        if r.returncode != 0:
            print(f"[FAIL] crash position {name}: compile failed "
                  f"{(r.stdout + r.stderr).strip()[:160]}")
            failures.append(name)
            continue
        r = subprocess.run([exe], capture_output=True, text=True)
        aot_out = (r.stdout or "") + (r.stderr or "")

        r = subprocess.run([python, pcrn, "run", path, "--no-cache"],
                           capture_output=True, text=True, cwd=HERE)
        run_out = (r.stdout or "") + (r.stderr or "")

        ok = True
        for mode, out in (("AOT", aot_out), ("interpreter", run_out)):
            if want not in out:
                print(
                    f"[FAIL] {mode} crash position {name}: missing {want!r} in output")
                print(f"       got: {out.strip()[-200:]}")
                ok = False
        if ok:
            print(f"[PASS] crash position {name} ({want})")
        else:
            failures.append(name)


def check_release_mode(python, failures):
    """--release（仅 AOT）：崩溃报错不带行列号；正常程序输出与 debug 一致。"""
    name, src, _ = CRASH_CASES[0]
    path = os.path.join(OUT_DIR, "crash_release.pcrn")
    exe = os.path.join(OUT_DIR, f"crash_release{AOT_SUFFIX}")
    with open(path, "w", encoding="utf-8") as f:
        f.write(src)
    r = subprocess.run(
        [python, pcrn, "compile", path, "--target", AOT_TARGET,
         "--release", "--remove-output",
         "--output", exe], capture_output=True, text=True, cwd=HERE)
    if r.returncode != 0:
        print(f"[FAIL] release crash case failed to compile: "
              f"{(r.stdout + r.stderr).strip()[:160]}")
        failures.append("release compile")
        return
    r = subprocess.run([exe], capture_output=True, text=True)
    out = ((r.stdout or "") + (r.stderr or "")).strip()
    if "[Line" in out:
        print(f"[FAIL] release build still includes line/column: {out[-160:]}")
        failures.append("release line/column")
    elif "IndexError" not in out or r.returncode == 0:
        print(f"[FAIL] release build dropped error info/exit code: "
              f"rc={r.returncode} {out[-160:]}")
        failures.append("release error info")
    else:
        print(f"[PASS] release crash omits line/column ({out})")

    # 正常程序：release 构建的 stdout 必须和解释器（debug）逐字节一致
    run_bin = os.path.join(OUT_DIR, "run_2.bin")
    if not os.path.exists(run_bin):
        print("[FAIL] release: missing debug output for test2, skipping comparison")
        failures.append("release test2")
        return
    src = os.path.join(HERE, "test2.pcrn")
    exe = os.path.join(OUT_DIR, f"test2_release{AOT_SUFFIX}")
    r = subprocess.run(
        [python, pcrn, "compile", src, "--target", AOT_TARGET,
         "--release", "--remove-output",
         "--output", exe], capture_output=True, text=True, cwd=HERE)
    if r.returncode != 0:
        print(f"[FAIL] release compile of test2 failed: "
              f"{(r.stdout + r.stderr).strip()[:160]}")
        failures.append("release test2")
        return
    rel_bin = os.path.join(OUT_DIR, "test2_release.bin")
    with open(rel_bin, "wb") as f:
        subprocess.run([exe], stdout=f)
    with open(rel_bin, "rb") as f:
        a = f.read().replace(b"\r\n", b"\n")
    with open(run_bin, "rb") as f:
        b = f.read().replace(b"\r\n", b"\n")
    if a != b:
        print(f"[FAIL] release test2 output differs from debug "
              f"(aot={len(a)}B run={len(b)}B)")
        failures.append("release test2 output")
    else:
        print("[PASS] release normal program output matches debug")


# ============================================================
# 3. 生成器 / 迭代协议负例
# ============================================================

def check_generator_negative_cases(python, failures):
    for idx, (name, code, want) in enumerate(GENERATOR_NEGATIVE_CASES, 1):
        path = os.path.join(OUT_DIR, f"gen_neg_{idx}.pcrn")
        with open(path, "w", encoding="utf-8") as f:
            f.write(code)
        r = subprocess.run(
            [python, pcrn, "run", path, "--no-cache"],
            capture_output=True, text=True, cwd=HERE)
        out = (r.stdout or "") + (r.stderr or "")
        if r.returncode == 0:
            print(f"[FAIL] negative case {name}: expected failure, but it succeeded")
            failures.append(name)
        elif want not in out:
            print(f"[FAIL] negative case {name}: missing {want!r} in output")
            print(f"       got: {out.strip()[-200:]}")
            failures.append(name)
        else:
            print(f"[PASS] negative case {name}")


def check_async_negative_cases(python, failures):
    for idx, (name, code, want) in enumerate(ASYNC_NEGATIVE_CASES, 1):
        path = os.path.join(OUT_DIR, f"async_neg_{idx}.pcrn")
        with open(path, "w", encoding="utf-8") as f:
            f.write(code)
        r = subprocess.run(
            [python, pcrn, "run", path, "--no-cache"],
            capture_output=True, text=True, cwd=HERE)
        out = (r.stdout or "") + (r.stderr or "")
        if r.returncode == 0:
            print(f"[FAIL] async negative case {name}: expected failure, "
                  "but it succeeded")
            failures.append(name)
        elif want not in out:
            print(f"[FAIL] async negative case {name}: "
                  f"missing {want!r} in output")
            print(f"       got: {out.strip()[-200:]}")
            failures.append(name)
        else:
            print(f"[PASS] async negative case {name}")


def check_custom_operator_negative_cases(python, failures):
    for idx, (name, code, want) in enumerate(
            CUSTOM_OPERATOR_NEGATIVE_CASES, 1):
        path = os.path.join(OUT_DIR, f"op_neg_{idx}.pcrn")
        with open(path, "w", encoding="utf-8") as f:
            f.write(code)
        r = subprocess.run(
            [python, pcrn, "run", path, "--no-cache"],
            capture_output=True, text=True, cwd=HERE)
        out = (r.stdout or "") + (r.stderr or "")
        if r.returncode == 0:
            print(f"[FAIL] custom operator negative case {name}: "
                  "expected failure, but it succeeded")
            failures.append(name)
        elif want not in out:
            print(f"[FAIL] custom operator negative case {name}: "
                  f"missing {want!r} in output")
            print(f"       got: {out.strip()[-200:]}")
            failures.append(name)
        else:
            print(f"[PASS] custom operator negative case {name}")


# ============================================================
# 4. DLL 导出 + dll_import
# ============================================================

def run_checked(python, args, failures, name):
    r = subprocess.run(
        [python, pcrn, *args], capture_output=True, text=True, cwd=HERE)
    out = (r.stdout or "") + (r.stderr or "")
    if r.returncode != 0 or "falling back" in out:
        print(f"[FAIL] {name}: rc={r.returncode}")
        print("       " + out.strip()[-400:].replace("\n", "\n       "))
        failures.append(name)
        return None, out
    return r, out


def check_dll_compile(python, failures):
    shutil.rmtree(DLL_DIR, ignore_errors=True)
    os.makedirs(DLL_DIR, exist_ok=True)
    src = os.path.join(DLL_DIR, "lib.pcrn")
    with open(src, "w", encoding="utf-8") as f:
        f.write(LIB_SOURCE)
    base = os.path.join(DLL_DIR, "lib")
    r, out = run_checked(
        python,
        ["compile", src, "--target", LIB_TARGET, "--remove-output", "--verbose",
         "--no-cache", "-o", base],
        failures, "test_dll compile")
    if r is None:
        return None
    dll = base + LIB_SUFFIX
    if not os.path.exists(dll):
        print(f"[FAIL] test_dll: missing {dll}")
        failures.append("test_dll output")
        return None
    leftovers = [suffix for suffix in
                 (".asm", ".obj", ".o", ".def", ".lib", ".exp", ".aot.pcrnc")
                 if os.path.exists(base + suffix)]
    if leftovers:
        print(f"[FAIL] test_dll: intermediate files not removed: {leftovers}")
        failures.append("test_dll remove-output")
        return None
    print(f"[PASS] test_dll compile (--target {LIB_TARGET}, --remove-output)")
    return dll


def check_dll_exports(dll, failures):
    try:
        lib = ctypes.WinDLL(dll) if IS_WINDOWS else ctypes.CDLL(dll)
    except OSError as e:
        print(f"[FAIL] test_dll load: {e}")
        failures.append("test_dll load")
        return

    try:
        lib.add.restype = ctypes.c_int64
        lib.add.argtypes = [ctypes.c_int64, ctypes.c_int64]
        assert lib.add(2, 3) == 5

        lib.add32.restype = ctypes.c_int32
        lib.add32.argtypes = [ctypes.c_int32, ctypes.c_int32]
        assert lib.add32(2147483647, 2) == -2147483647

        lib.addf.restype = ctypes.c_float
        lib.addf.argtypes = [ctypes.c_float, ctypes.c_float]
        assert abs(lib.addf(1.5, 2.25) - 3.75) < 1e-5

        lib.addd.restype = ctypes.c_double
        lib.addd.argtypes = [ctypes.c_double, ctypes.c_double]
        assert abs(lib.addd(1.5, 2.25) - 3.75) < 1e-9

        lib.sum5.restype = ctypes.c_int64
        lib.sum5.argtypes = [ctypes.c_int64] * 5
        assert lib.sum5(1, 2, 3, 4, 5) == 15
    except Exception as e:
        print(f"[FAIL] test_dll scalar exports: {type(e).__name__}: {e}")
        failures.append("test_dll scalar exports")
    else:
        print("[PASS] test_dll scalar exports (int/i32/float/double/sum5)")

    try:
        if IS_WINDOWS:
            lib.greet.restype = ctypes.c_wchar_p
            lib.greet.argtypes = [ctypes.c_wchar_p]
            assert lib.greet("pcrn") == "Hello, pcrn"
        else:
            # Linux 原生 ABI 下 pcrn str 映射为 UTF-8 char*。
            lib.greet.restype = ctypes.c_char_p
            lib.greet.argtypes = [ctypes.c_char_p]
            assert lib.greet(b"pcrn") == b"Hello, pcrn"

        lib.truthy.restype = ctypes.c_int32
        lib.truthy.argtypes = [ctypes.c_int64]
        assert (lib.truthy(0), lib.truthy(7)) == (0, 1)
    except Exception as e:
        print(f"[FAIL] test_dll str/bool exports: {type(e).__name__}: {e}")
        failures.append("test_dll str/bool exports")
    else:
        print("[PASS] test_dll str/bool exports")

    try:
        lib.with_const.restype = ctypes.c_int64
        lib.with_const.argtypes = [ctypes.c_int64]
        assert lib.with_const(1) == 1001

        lib.next_boot.restype = ctypes.c_int64
        lib.next_boot.argtypes = []
        assert (lib.next_boot(), lib.next_boot()) == (6, 7)
    except Exception as e:
        print(f"[FAIL] test_dll top-level init/globals: "
              f"{type(e).__name__}: {e}")
        failures.append("test_dll top-level init")
    else:
        print("[PASS] test_dll top-level init/globals")

    try:
        getattr(lib, "hidden")
    except AttributeError:
        print("[PASS] test_dll private def not exported")
    except Exception as e:
        print(f"[FAIL] test_dll private def: {type(e).__name__}: {e}")
        failures.append("test_dll private def")
    else:
        print("[FAIL] test_dll private def: hidden should not be exported")
        failures.append("test_dll private def")


def check_dll_import(python, dll, failures):
    src = os.path.join(DLL_DIR, "host.pcrn")
    with open(src, "w", encoding="utf-8") as f:
        f.write(HOST_SOURCE.format(dll=dll.replace("\\", "/")))
    expected = "5\nHello, pcrn\n1001\n"

    r = subprocess.run(
        [python, pcrn, "run", src, "--no-cache"],
        capture_output=True, text=True, cwd=HERE)
    out = ((r.stdout or "") + (r.stderr or "")).replace("\r\n", "\n")
    if r.returncode != 0 or out != expected:
        print(f"[FAIL] test_dll interpreter dll_import: rc={r.returncode} "
              f"out={out!r}")
        failures.append("test_dll interpreter dll_import")
    else:
        print("[PASS] test_dll interpreter dll_import")

    base = os.path.join(DLL_DIR, "host")
    r, compile_out = run_checked(
        python,
        ["compile", src, "--target", AOT_TARGET, "--remove-output", "--verbose",
         "--no-cache", "-o", base],
        failures, "test_dll AOT dll_import compile")
    if r is None:
        return
    exe = base + AOT_SUFFIX
    r = subprocess.run([exe], capture_output=True, text=True, cwd=HERE)
    out = ((r.stdout or "") + (r.stderr or "")).replace("\r\n", "\n")
    if r.returncode != 0 or out != expected:
        print(f"[FAIL] test_dll AOT dll_import: rc={r.returncode} out={out!r}")
        failures.append("test_dll AOT dll_import")
    else:
        print("[PASS] test_dll AOT dll_import")


def run_dll_tests(python, failures):
    dll = check_dll_compile(python, failures)
    if dll is None:
        return
    check_dll_exports(dll, failures)
    check_dll_import(python, dll, failures)


# ============================================================
# 5. cpcrn：预编译模块（原生共享库 + 签名清单）
# ============================================================

def check_cpcrn_compile(python, failures):
    shutil.rmtree(CPCRN_DIR, ignore_errors=True)
    os.makedirs(CPCRN_DIR, exist_ok=True)
    src = os.path.join(CPCRN_DIR, "cplib.pcrn")
    with open(src, "w", encoding="utf-8") as f:
        f.write(LIB_SOURCE)
    base = os.path.join(CPCRN_DIR, "cplib")
    r, out = run_checked(
        python,
        ["compile", src, "--target", "cpcrn", "--remove-output", "--verbose",
         "--no-cache", "-o", base],
        failures, "test_cpcrn compile")
    if r is None:
        return None
    module = base + ".cpcrn"
    if not os.path.exists(module):
        print(f"[FAIL] test_cpcrn: missing {module}")
        failures.append("test_cpcrn output")
        return None
    with open(module, "rb") as f:
        blob = f.read()
    if blob.startswith(b"MZ") or blob.startswith(b"\x7fELF") \
            or not blob.endswith(b"PCRNRAW2"):
        print("[FAIL] test_cpcrn: module is not a headerless PCRNRAW2 image")
        failures.append("test_cpcrn raw format")
        return None
    leftovers = [suffix for suffix in
                 (".asm", ".obj", ".o", ".def", ".lib", ".exp", ".aot.pcrnc")
                 if os.path.exists(base + suffix)]
    if leftovers:
        print(f"[FAIL] test_cpcrn: intermediate files not removed: {leftovers}")
        failures.append("test_cpcrn remove-output")
        return None
    # 删除源码，确保接下来的 import 确实加载预编译模块而不是回退到 .pcrn。
    os.remove(src)
    print("[PASS] test_cpcrn compile (--target cpcrn, --remove-output)")
    return module, os.path.join(CPCRN_DIR, "host.pcrn")


def run_cpcrn_tests(python, failures):
    res = check_cpcrn_compile(python, failures)
    if res is None:
        return
    module, host = res
    with open(host, "w", encoding="utf-8") as f:
        f.write(CPCRN_HOST_SOURCE)
    expected = "5\n3\n9\nHello, pcrn\n6 7\n1001\n405\n42\n"

    r = subprocess.run(
        [python, pcrn, "run", host, "--no-cache"],
        capture_output=True, text=True, cwd=HERE)
    out = ((r.stdout or "") + (r.stderr or "")).replace("\r\n", "\n")
    if r.returncode != 0 or out != expected:
        print(f"[FAIL] test_cpcrn interpreter import: rc={r.returncode} "
              f"out={out!r}")
        failures.append("test_cpcrn interpreter import")
    else:
        print("[PASS] test_cpcrn interpreter import")

    base = os.path.join(CPCRN_DIR, "host")
    r, compile_out = run_checked(
        python,
        ["compile", host, "--target", AOT_TARGET, "--remove-output", "--verbose",
         "--no-cache", "-o", base],
        failures, "test_cpcrn AOT import compile")
    if r is not None:
        exe = base + AOT_SUFFIX
        r = subprocess.run([exe], capture_output=True, text=True, cwd=HERE)
        out = ((r.stdout or "") + (r.stderr or "")).replace("\r\n", "\n")
        if r.returncode != 0 or out != expected:
            print(f"[FAIL] test_cpcrn AOT import: rc={r.returncode} "
                  f"out={out!r}")
            failures.append("test_cpcrn AOT import")
        else:
            print("[PASS] test_cpcrn AOT import")

    # 清单只暴露 public def：private 的 hidden 不能通过 cpcrn 导入。
    missing = os.path.join(CPCRN_DIR, "missing.pcrn")
    with open(missing, "w", encoding="utf-8") as f:
        f.write("from cplib import hidden\nprint(hidden())\n")
    r = subprocess.run(
        [python, pcrn, "run", missing, "--no-cache"],
        capture_output=True, text=True, cwd=HERE)
    out = (r.stdout or "") + (r.stderr or "")
    if r.returncode == 0 or "does not export: hidden" not in out:
        print(f"[FAIL] test_cpcrn hides private defs: rc={r.returncode} "
              f"out={out!r}")
        failures.append("test_cpcrn private exports")
    else:
        print("[PASS] test_cpcrn hides private defs")


# ============================================================
# 6. 包（pkg/__init__）与 import *
# ============================================================

def run_import_feature_tests(python, failures):
    shutil.rmtree(IMPORT_DIR, ignore_errors=True)
    os.makedirs(os.path.join(IMPORT_DIR, "pkgdemo"), exist_ok=True)
    os.makedirs(os.path.join(IMPORT_DIR, "pkgpy"), exist_ok=True)

    def write(path, text):
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)

    write(os.path.join(IMPORT_DIR, "pkgdemo", "__init__.pcrn"),
          'print("PKG_INIT")\n'
          'def from_init(int x) -> int:\n    return x + 1\nend\n'
          'def helper(int x) -> int:\n    return x * 2\nend\n')
    write(os.path.join(IMPORT_DIR, "pkgdemo", "sub.pcrn"),
          'def subfn(int x) -> int:\n    return x + 10\nend\n')
    write(os.path.join(IMPORT_DIR, "pkgpy", "__init__.py"),
          'print("PYINIT")\n'
          'def foo(int x) -> int:\n    return x * 2\nend\n')
    write(os.path.join(IMPORT_DIR, "flatmod.pcrn"),
          'def flat(int x) -> int:\n    return x + 100\nend\n'
          'def another(str s) -> str:\n    return "[" + s + "]"\nend\n')

    cases = [
        ("package import runs __init__",
         "import pkgdemo\nprint(pkgdemo_from_init(1))\n",
         "PKG_INIT\n2\n"),
        ("package wildcard import",
         "from pkgdemo import *\nprint(from_init(2), helper(3))\n",
         "PKG_INIT\n3 6\n"),
        ("submodule import runs parent __init__",
         "from pkgdemo.sub import subfn\nprint(subfn(4))\n",
         "PKG_INIT\n14\n"),
        ("flat module wildcard import",
         'from flatmod import *\nprint(flat(5), another("x"))\n',
         "105 [x]\n"),
        ("__init__.py fallback",
         "import pkgpy\nprint(pkgpy_foo(2))\n",
         "PYINIT\n4\n"),
    ]

    # cpcrn 原始模块的 import *：不带前缀引入清单里的导出函数。
    wild_src = os.path.join(IMPORT_DIR, "wildcpcrn.pcrn")
    write(wild_src,
          'public def alpha(int x) -> int:\n    return x + 1\nend\n'
          'public def beta(str s) -> str:\n    return "B" + s\nend\n')
    r, _ = run_checked(
        python,
        ["compile", wild_src, "--target", "cpcrn", "--remove-output",
         "--no-cache", "-o", os.path.join(IMPORT_DIR, "wildcpcrn")],
        failures, "test_import cpcrn wildcard compile")
    if r is not None:
        os.remove(wild_src)
        cases.append((
            "cpcrn wildcard import",
            "from wildcpcrn import *\nprint(alpha(2), beta(\"x\"))\n",
            "3 Bx\n"))

    for idx, (name, source, expected) in enumerate(cases, 1):
        host = os.path.join(IMPORT_DIR, f"case_{idx}.pcrn")
        write(host, source)
        r = subprocess.run(
            [python, pcrn, "run", host, "--no-cache"],
            capture_output=True, text=True, cwd=HERE)
        out = (r.stdout or "") + (r.stderr or "")
        if r.returncode != 0 or out.replace("\r\n", "\n") != expected:
            print(f"[FAIL] import {name} (interpreter): rc={r.returncode} "
                  f"out={out!r}")
            failures.append(f"import {name} interpreter")
        else:
            print(f"[PASS] import {name} (interpreter)")

        base = os.path.join(IMPORT_DIR, f"case_{idx}")
        r, _ = run_checked(
            python,
            ["compile", host, "--target", AOT_TARGET, "--remove-output",
             "--no-cache", "-o", base],
            failures, f"import {name} AOT compile")
        if r is None:
            continue
        exe = base + AOT_SUFFIX
        r = subprocess.run([exe], capture_output=True, text=True, cwd=HERE)
        out = (r.stdout or "") + (r.stderr or "")
        if r.returncode != 0 or out.replace("\r\n", "\n") != expected:
            print(f"[FAIL] import {name} (AOT): rc={r.returncode} "
                  f"out={out!r}")
            failures.append(f"import {name} AOT")
        else:
            print(f"[PASS] import {name} (AOT)")


# ============================================================
# 入口
# ============================================================

def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    python = sys.executable
    failures = []

    run_core_tests(python, failures)
    check_crash_positions(python, failures)
    check_release_mode(python, failures)
    check_generator_negative_cases(python, failures)
    check_async_negative_cases(python, failures)
    check_custom_operator_negative_cases(python, failures)
    run_dll_tests(python, failures)
    run_cpcrn_tests(python, failures)
    run_import_feature_tests(python, failures)

    print()
    if failures:
        print(f"{len(failures)} FAILED: {failures}")
        sys.exit(1)
    print("ALL PASS")


if __name__ == "__main__":
    main()
