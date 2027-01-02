<p align="center">
  <img src="icon.png" alt="PCRN icon" width="128" height="128">
</p>

<h1 align="center">PCRN</h1>

<p align="center">
  <b>Pythonic and Characteristic: Readable and Nippy.</b><br>
  <sub>读音 /ˈpiːsərn/ · 简单 · 兼容 · 极致</sub>
</p>

<p align="center">
  <img alt="Version" src="https://img.shields.io/badge/version-0.7.0-4B8BBE?style=for-the-badge">
  <img alt="Python" src="https://img.shields.io/badge/Python-3.x-3776AB?style=for-the-badge&logo=python&logoColor=white">
  <img alt="Platform" src="https://img.shields.io/badge/Windows%20%7C%20Linux%20x86--64-6f42c1?style=for-the-badge">
  <img alt="Runtime" src="https://img.shields.io/badge/runtime-no%20CRT-orange?style=for-the-badge">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-2ea44f?style=for-the-badge">
</p>

<p align="center">
  解释执行 + AOT 编译到无 CRT 原生 exe / dll / ELF 的一门动态语言
</p>

---

## 目录

- [✨ 简介](#intro)
- [🚀 快速开始](#quickstart)
- [🛠️ 工具链](#toolchain)
- [📖 语言速览](#language)
  - [变量与类型](#variables)
  - [控制流](#control-flow)
  - [函数](#functions)
  - [自定义中缀运算符](#operators)
  - [模块与包](#modules)
  - [类与对象](#classes)
  - [async / await](#async)
- [🔌 与原生代码互操作](#ffi)
  - [调用外部 DLL](#dll-call)
  - [导出 DLL](#dll-export)
  - [预编译模块 cpcrn](#cpcrn)
  - [外部语言执行 `@@`](#embed-lang)
- [🏗️ 架构](#architecture)
- [📦 关键模块](#key-modules)
- [🗃️ 编译缓存](#cache)
- [⚙️ AOT 工具链要求](#requirements)
- [💡 设计亮点](#highlights)
- [📄 许可](#license)

---

<a id="intro"></a>

## ✨ 简介

PCRN 是一门类 Python 语法的动态语言，具有以下特点：

- ⚡ **双模式执行**：同一套 IR，既能由 VM 解释执行，也能 AOT 编译为 x64 汇编，在 Windows 上链接成独立无 CRT 的 `.exe` / `.dll`，在 Linux x86-64 上链接成 ELF / `.so`。
- 🔌 **与原生世界互操作**：`dll_import` 调用 Win32 / 任意 DLL 或 Linux `.so`；`--target dll` / `so` 把 pcrn 编译成动态库供 C 宿主调用。
- 🧠 **动态类型 + 类型注解**：`a <- 7` 自动推断，`int x <- 9` 显式声明，静态检查器提供类型校验与警告。
- 🧩 **现代语言特性**：闭包、函数重载、多继承、泛型函数（编译期特化）、生成器、`async/await` 协程、`match-case`、`is` / `is not` 类型判断、自定义中缀运算符、`with` 上下文管理、`using` 成员引入、异常处理、结构体。
- 🎯 **三态空值语义**：`none`（显式空值）、`null`（空指针）、`unknown`（未定义变量的值）严格区分。
- 🗃️ **编译缓存**：`.pcrnc` 二进制缓存，源码 / 依赖变更自动重编，支持文本 `dump` / `load` 调试。

<a id="quickstart"></a>

## 🚀 快速开始

> **环境要求**：Python 3，REPL 依赖 `prompt_toolkit`（见 [requirements.txt](requirements.txt)）。

```powershell
pip install -r requirements.txt
```

### 运行方式

```powershell
# 用 Python 运行
python pcrn.py                # 交互式 REPL
python pcrn.py run test.pcrn  # 解释执行

# 打包成 exe 后
pcrn.exe                      # REPL
pcrn.exe run test.pcrn        # 解释执行
```

### 第一个程序

```pcrn
# hello.pcrn
def greet(name) -> str:
    return "Hello, ${name}!"
end
print(greet("pcrn"))

int n <- 10
total <- 0
for i in 1..=n:
    total <- total + i
end
print("sum =", total)
```

### AOT 编译

```powershell
python pcrn.py compile hello.pcrn --target exe   # 独立 exe（无 CRT）
python pcrn.py compile lib.pcrn --target dll     # 动态库，宿主可直接调用
python pcrn.py compile lib.pcrn --target cpcrn  # 预编译 pcrn 机器码模块
python pcrn.py compile hello.pcrn --target asm   # 只生成汇编
python pcrn.py compile hello.pcrn --target elf   # Linux x86-64 ELF 可执行文件
python pcrn.py compile lib.pcrn --target so      # Linux x86-64 .so 共享库
```

<a id="toolchain"></a>

## 🛠️ 工具链

> 下表中的子命令省略了 `python pcrn.py` / `pcrn.exe` 前缀。

| 子命令 | 说明 |
| --- | --- |
| `run test.pcrn` | 解释执行（也支持直接跑 `.pcrnc` 缓存） |
| `compile test.pcrn` | AOT 编译，`--target` 选择 `asm` / `exe` / `dll` / `elf` / `so` / `cpcrn` |
| `dump test.pcrnc` | 反汇编缓存为文本（`--flat` 拍平嵌套函数） |
| `load x.pcrnc.txt -o x.pcrnc` | 从文本重建缓存（调试用） |

**常用选项：**

| 选项 | 说明 |
| --- | --- |
| `--without-check` | 跳过静态检查 |
| `--no-cache` / `--used-cache` | 控制缓存行为 |
| `--remove-output` | 编译成功后清理中间文件 |
| `--release` | AOT release 构建：运行时报错不带 `[行 X, 列 Y]`（默认 debug 带），编译器不发出 `runtime_set_pos` 调用 |
| `--no-dll` | 禁用 `dll_import`（安全沙箱） |

<a id="language"></a>

## 📖 语言速览

完整语法见 [语法库.txt](语法库.txt)，综合示例见 [example/demo.pcrn](example/demo.pcrn)。

<a id="variables"></a>

### 变量与类型

```pcrn
a <- 7                      # 自动推断
int x <- 9                  # 显式声明
int a <- double b <- 9      # 链式声明，自动转换
const MAX <- 999            # 常量，修改抛 ConstChangingError
```

```pcrn
# 类型系统
int      # 任意精度整数（超大值自动转 BigInt）
i64/i32  # 固定位宽，溢出回绕
float    # 64 位双精度
double   # 128 位高精度（IEEE 754 binary128）
str / wstr / cstr / ptr
list / dict / tuple / range
```

<a id="control-flow"></a>

### 控制流

```pcrn
for i in 1..10:     # 不含 10
for i in 1..=10:    # 含 10
for i in 1..10+2:   # 步长 2
for 10:             # 循环 10 次

match x:                    # 默认不 fallthrough
case 1:  ...
case int if x > 0:  ...     # 类型模式 + 守卫
case 1, 2, 3:  ...          # 多值模式
case _:  ...
end
```

> [!TIP]
> 声明 `define const FALLTHROUGH` 后，所有 `match` 默认 fallthrough。

<a id="functions"></a>

### 函数

```pcrn
def f(int a, str *args, int key=1, **kw) -> int:
    return a + key
end

g(x) -> int <- x * 2       # 单行函数，自动 return

# 同名不同参自动重载
def area(int r) -> float:  ...
def area(int w, int h) -> int:  ...
```

<a id="operators"></a>

### 自定义中缀运算符

```pcrn
# def (左参) 运算符 (右参)
def (int a) @ (int b) -> int:
    return a * 10 + b
end

def (int a) ?: (int b) -> int <- (a)+(b)-(a)*(b)
def (int a) <!> (int b) [prio 9; right] -> int <- a * 10 + b

print(2 @ 3)              # 23
print(2 ?: 3)             # -1（?: 只是普通自定义运算符）
print(10 <!> 20 <!> 10)   # 310，右结合
```

> [!NOTE]
> - 自定义运算符只支持中缀调用 `a @ b`，不能重定义内建运算符。
> - 默认优先级为 8（与 `+ -` 同级），可用 `[prio N]` 指定任意整数优先级（越大越紧）。
> - 默认左结合，`[prio N; left]` / `[prio N; right]` 可显式指定结合性。
> - 运算符函数仅支持顶层定义，不能 `public` 导出；导入的源码模块中定义的运算符全局可用。
> - 详见 [语法库.txt](语法库.txt)。

<a id="modules"></a>

### 模块与包

```pcrn
import pkg                  # pkg/__init__.pcrn（或 __init__.cpcrn / __init__.py）
from pkg import helper      # 包 __init__ 里的成员
from pkg.sub import run     # 先执行 pkg/__init__，再导入 pkg/sub.pcrn
from math import *          # 通配符：顶层函数/类以原名引入，跳过 _ 开头与 private
```

<a id="classes"></a>

### 类与对象

```pcrn
class Point:
    def __init__(int x, int y) -> none:
        self.x <- x
        self.y <- y
    end
    def __str__() -> str:      # 魔术方法
        return "(${self.x}, ${self.y})"
    end
end

p <- Point(3, 4)
print(p)                        # (3, 4)
```

> [!NOTE]
> `self` 隐式存在，不占参数位置；支持多继承、`using` 基类成员引入、完整的魔术方法协议（`add` / `eq` / `getitem` / `enter` 等）。

<a id="async"></a>

### async / await

```pcrn
async def fetch(int x) -> int:
    return x * 2
end

c <- fetch(21)              # 返回惰性 coroutine，不执行函数体
print(type(c))              # coroutine
print(await c)              # 42

async def main() -> int:
    a <- await fetch(1)
    return a + (await fetch(2))
end
print(await main())         # 5
```

> [!IMPORTANT]
> `async def` 是语法糖：调用只创建 coroutine 实例并保存参数，`await` 以同步方式驱动它执行并返回结果。coroutine 一次性，重复 `await` 抛 `RuntimeError`；支持 `async` 方法、嵌套 `await`、递归、顶层 `await`，以及实现了 `__await__()` 的普通对象。

> [!WARNING]
> 当前没有事件循环 / 并发调度（无 `gather` / `sleep` / 任务），也暂不支持 `async generator`、`async` 泛型函数和 `public async` 的 C ABI 导出。`async` 只支持多行 `def` 形式（不支持单行函数与 `@` 装饰器）。

<a id="ffi"></a>

## 🔌 与原生代码互操作

<a id="dll-call"></a>

### 调用外部 DLL

```pcrn
struct POINT:
    i32 x
    i32 y
end

dll_import "user32.dll":
    def GetCursorPos(ptr POINT point) -> int
end

pt <- POINT()
GetCursorPos(pt)
print(pt.x, pt.y)
```

<a id="dll-export"></a>

### 导出 DLL（`--target dll`）

```pcrn
public def add(int a, int b) -> int:
    return a + b
end
```

C 宿主直接 `LoadLibrary` + `GetProcAddress("add")` 调用，参数 / 返回值按 C ABI 映射：

```c
HMODULE h = LoadLibraryA("test.dll");
int64_t (*add)(int64_t, int64_t) =
    (int64_t (*)(int64_t, int64_t))GetProcAddress(h, "add");
printf("%lld\n", add(1, 2));
```

<a id="cpcrn"></a>

### 预编译模块（`--target cpcrn`）

```powershell
python pcrn.py compile mathx.pcrn --target cpcrn --remove-output
# 生成 mathx.cpcrn：文件第 0 字节就是 x86-64 机器码，末尾附带清单，无 PE/ELF 头
```

```pcrn
# host.pcrn（无需 mathx.pcrn 源码）
import mathx
print(mathx_add(2, 3))                 # import 模块 -> 模块名_函数名

from mathx import add as plus
print(plus(2, 3))                      # from ... import ... as ...
```

```powershell
python pcrn.py run host.pcrn
python pcrn.py compile host.pcrn --target exe
```

> [!NOTE]
> - **导入解析**：在项目根、`lib/` 和源文件目录查找 `.pcrn` / `.cpcrn`；同一目录两者都存在时选择修改时间较新的一个（时间相同优先 `.cpcrn`）。
> - **加载方式**：解释器导入 `cpcrn` 时申请可执行内存（Windows `VirtualAlloc` / Linux `mmap`），复制机器码映像、解析系统导入并回填地址，再直接调用导出函数偏移；模块首次被调用时执行一次顶层初始化。
> - **不是系统动态库**：`cpcrn` 不是系统 DLL / `.so`，不经过 PE / ELF 加载器，文件第 0 字节即可执行代码。
> - **导出规则**：`cpcrn` 函数参数 / 返回值必须是 C ABI 类型（与 `--target dll` 相同）：`public def` 全部导出；未写 `public` / `private`、签名可映射且无重载 / 可变参数的顶层函数也默认导出；`private def` 不导出。不能导出类、全局变量或运算符函数；`--no-dll` 同样会禁用 `cpcrn` 原生调用。
> - **清单内容**：包含导出签名、目标平台与源码哈希，以及映像布局、导入和重定位信息；不同平台 / 架构的机器码不能互相加载。
> - **AOT 宿主**：AOT 编译时宿主已提前生成机器码：带内嵌源码的 cpcrn 模块会按内嵌源码内联编译进宿主，因此 AOT 宿主不需要在运行期装载原始映像；没有内嵌源码的原始模块只支持解释器加载。

<a id="embed-lang"></a>

### 外部语言执行（`@@` 语法糖）

```pcrn
import py

code <- """
def add(a, b):
    return a + b
"""

@@py_py(code)             # 脱糖为 py_py().__exec__(code)，__exec__ 返回 none
```

外部语言解析器也可以直接用汇编内联（AOT 编译期执行一次 `__asm__`）：

```pcrn
class asm_hi:
    def __asm__() -> str:
        return "mov qword ptr [rcx], 4\nxor rax, rax"
    end
end

@@asm_hi("anything")      # 编译期生成 func_asm_hi__asm__，@@ 直接 call
```

<a id="architecture"></a>

## 🏗️ 架构

```mermaid
flowchart LR
    subgraph frontend["前端"]
        A["token_parse<br/>词法分析"] --> B["ast_parse<br/>语法分析"]
        B --> C["checker<br/>静态检查"]
        C --> D["compiler<br/>AST → IR"]
    end
    D --> E["optimizer<br/>常量折叠 + DCE"]
    subgraph backend["执行后端"]
        E --> F["vm.py<br/>解释执行 IR"]
        F --> H["interpreter.py"]
        E --> G["asm.py<br/>IR → MASM x64"]
        G --> I["uasm.py + link.py"]
        I --> J["both.asm<br/>无 CRT 运行时"]
    end
```

<a id="key-modules"></a>

## 📦 关键模块

| 文件 | 职责 |
| --- | --- |
| `pcrn.py` | CLI 入口：REPL / `run` / `compile` / `dump` / `load` |
| `token_parse.py` | 词法分析：插值字符串、代码字符串、进制字面量 |
| `ast_parse.py` | 递归下降语法分析，生成 AST |
| `checker.py` | 静态检查：作用域 / 类型 / 常量 / 重载 / match 规则 |
| `compiler.py` | AST → 三地址码 IR，含 AOT 专属降级 |
| `optimizer.py` | 常量折叠、死代码消除 |
| `vm.py` | 字节码虚拟机：标签跳转、异常表、with 栈展开 |
| `interpreter.py` | 解释器：内置函数、运算、属性、调用分发 |
| `asm.py` | IR → MASM 汇编（无 CRT；Windows DLL 与 Linux `.so` 导出包装） |
| `both.asm` | 无 CRT 公共运行时：值系统、BigInt、字符串、容器、内建函数、异常 |
| `windows.asm` | Windows 平台层：VirtualAlloc / 控制台输入输出 / ucrtbase 浮点桥 / DLL 调用 |
| `linux.asm` | Linux 平台层：mmap / read / write / exit_group、libc / libm 浮点桥、dlopen / dlsym、SysV 动态调用、ELF 入口与 `.so` 导出 |
| `setjmp.asm` | setjmp / longjmp + `pcrn_invoke` 动态 DLL 调用（Windows 平台层使用） |
| `dl.py` | `.pcrnc` 二进制 / 文本缓存序列化，SHA-256 校验 |
| `dll_support.py` | 解释器侧 ctypes DLL / `.so` 支持、struct 布局 |
| `struct_layout.py` | struct 编译期布局计算（C 对齐规则） |
| `class_and_vars.py` | AST 节点定义 + I64 / I32 / NULL / UNKNOWN 等核心值类型 |
| `cpcrn_support.py` | cpcrn 清单读写、模块 / 包查找、原始机器码内存加载器、import 绑定 |
| `operator_loader.py` | 完整解析前收集 import 模块里的自定义运算符 |

<a id="cache"></a>

## 🗃️ 编译缓存（`.pcrnc`）

**缓存文件格式**：`magic(PCRN)` + IR 版本 + aot 标志 + 源码 SHA-256 + IR + 异常表。

**失效策略：**

- 源码内容 hash 不匹配 → 重编
- 源文件或被 `import` 的模块文件 mtime 比缓存新 → 重编
- 缓存损坏 / 版本不匹配 → 重编

**调试工作流：**

```powershell
python pcrn.py dump test.run.pcrnc -o ir.txt   # 导出 IR 文本
# 手动编辑 ir.txt
python pcrn.py load ir.txt -o test.run.pcrnc   # 重建缓存后 run
```

<a id="requirements"></a>

## ⚙️ AOT 工具链要求

| 目标 | 需要 |
| --- | --- |
| `--target asm` | 无（纯文本输出） |
| `exe` / `dll` / `elf` / `so` / `cpcrn` | `uasm.py` 汇编 + `link.py` 链接（纯 Python，无需外部可执行工具） |

> [!NOTE]
> Windows 运行时只依赖 `kernel32.dll`（浮点格式化按需加载 `ucrtbase.dll`），无 CRT、无 .NET。
>
> Linux 运行时通过 Linux 内核系统调用完成内存与输入输出，浮点桥动态链接 libc / libm。

<a id="highlights"></a>

## 💡 设计亮点

- **三态空值**：`none` 可作右值 / 返回值；`null` 表示未初始化 / 已释放（使用报错）；`unknown` 是未定义变量的值（参与运算报错，检查器给警告）——把“空”的三种含义严格分开。
- **值语义**：`a <- b` 深拷贝（每个变量独占一份数据）；`free(x)` 递归释放对象图并置 `null`；无 CoW / 无引用计数 / 无自动 GC。
- **AOT 与解释器行为对齐**：闭包变量提升为全局槽、`code()` 静态编译成隐藏函数、动态库导出（`.dll` / `.so`）首次调用时执行模块初始化。
- **原生标量特化**：AOT 为 `i64` / `i32` / `float` / `double` / `bool` 标量函数生成裸寄存器版本（`func_<name>__<type>`），同时保留通用函数用于函数值与动态库导出。
- **async/await**：编译器把 `async` 函数降级成内部 coroutine 类（`__init__` 存参数、`__await__` 同步执行函数体），解释器与 AOT 共用同一份 IR；`await` 脱糖为 `obj.__await__()` 调用。
- **浮点最短 round-trip 输出**：dtoa 依次尝试 1..17 位有效数字，`double_bits` 比对回环结果；Windows 加载 `ucrtbase` 的 `_gcvt` / `strtod`，Linux 使用 libc 的 `gcvt` / `strtod` 和 libm 的 `sqrt`，再不行退化到自写 fallback。
- **struct 双实现**：编译期 Python 布局计算（`struct_layout.py`）与运行时 C 布局解析（`both.asm` 的 `DllLayout`），两边遵循同一套 C 对齐规则。
- **DLL 调用细节正确**：浮点参数走 xmm 寄存器（`pcrn_invoke` 的 types 位标记）、浮点返回值从 `pcrn_xmm0_result` 读、结构体按尺寸决定走寄存器还是指针。

<a id="license"></a>

## 📄 许可

本项目基于 [MIT License](LICENSE) 开源。

---

<p align="center">
  <sub>更多文档：<a href="AOT_NOTES.md">AOT_NOTES.md</a> · <a href="语法库.txt">语法库.txt</a> · <a href="example/">example/</a></sub>
</p>
