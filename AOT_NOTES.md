# pcrn 0.1.0 实现说明

本目录是 pcrn（Readable Native, Python and C）解释器 + AOT 原生编译器。

## 运行

```powershell
python pcrn.py run example/general_test.pcrn     # 解释执行
python pcrn.py run example/dll_test.pcrn         # dll_import 示例
python pcrn.py run example/ask_dialog.pcrn       # 是/否询问框
python pcrn.py run example/file_dialog.pcrn      # 文件选择框（纯 pcrn + struct）
python pcrn.py example/general_test.pcrn         # 同上（旧写法）
python pcrn.py                                  # REPL
python pcrn.py compile example/simple.pcrn --target asm
python pcrn.py compile example/simple.pcrn --target exe
python pcrn.py compile example/simple.pcrn --target dll
python pcrn.py compile example/fs.pcrn --target dll
python pcrn.py compile example/fs.pcrn --target dll --remove-output
python pcrn.py run example/fs_usage.pcrn
```

- `compile --target asm` 只生成汇编文本。
- `compile --target exe/dll/elf/so` 使用项目内的纯 Python 工具 `uasm.py`（汇编）与
  `link.py`（链接）完成。运行时全部是 MASM：`both.asm`（公共运算与值系统）、
  `windows.asm`（Win32 平台层）、`linux.asm`（Linux 系统调用平台层）；
  不再需要 C 编译器或预编译的 `runtime.obj`。
- `compile --target dll` 生成无 CRT 的 `.dll`，只导出 `public def` 的顶层函数
  （C ABI 包装符号 + PE 导出表）。
- `compile --target elf` / `--target so` 生成 Linux x86-64 ELF64 可执行文件与
  SysV AMD64 ABI 共享库；`.so` 导出同样只暴露 `public def` 的顶层函数。
- `compile --remove-output` 在成功链接后删除本次生成的中间文件
  （`.asm` / `.obj` / `.o` / `.pcrnc`），只保留最终 `.exe` / `.dll` / `.elf` / `.so`。
  `--target asm` 时保留 `.asm`，只清理编译缓存。
- AOT 运行时用于生成和 Python `repr` 一致的“最短 round-trip”浮点字符串：
  Windows 动态加载 `ucrtbase.dll`（Windows 自带）里的 `_gcvt` / `strtod` / `sqrt`，
  Linux 使用动态链接 libc 的 `gcvt` / `strtod` 与 libm 的 `sqrt`。
- `run --no-dll` / REPL 的 `--no-dll` 会禁用 `dll_import`。
- `.pcrnc` 缓存会检查源文件内容 hash，以及源文件、被 `import` 的模块与缓存的
  修改时间：任一源文件比缓存新就自动重编。
  `--used-cache` 强制使用现有缓存（即使 `.pcrn` 已更新）。
  `--no-cache` 完全跳过缓存；两者同时给出时以 `--no-cache` 为准。

## 测试

```powershell
python test/test.py        # 完整回归：test1..test22 一致性 + 崩溃/release + 生成器/async 负例 + 动态库
```

`test/test.py` 对每个 `testN.pcrn`：`compile --remove-output -o temp/testN.exe` →
跑 exe 取 stdout → `pcrn.py run` 同一份源码取 stdout → 两份输出逐行比对
（统一 CRLF/LF：解释器走 Python 文本流是 CRLF，AOT 直接写 LF）。
在 Linux（含 WSL）上脚本会自动改用 `--target elf` 和 `.elf` 可执行文件；
动态库测试保留在同一份回归中，改用 `--target so` / `.so`、`ctypes.CDLL`，
Linux 的 `str` 导出/导入按 UTF-8 `char*` 传递。
`test11` / `test12` 是**预期编译失败**的负例，脚本改为断言编译失败 +
报错信息里含约定文本。exe 和两份 stdout 都落在 `test/temp/`。

`test/pcrn` 脚本全部基于 `test/unittest.pcrn` 的 `check(name, cond)` / `finish()`，
输出统一是 `[PASS] …` + `通过: N 失败: 0` + `ALL TESTS PASSED`：

| 文件 | 内容 | 项数 |
| --- | --- | --- |
| `test/test1.pcrn` | 主回归（语言各节，含 `code().run()`） | 65 |
| `test/test2.pcrn` | 边界回归（重载/with/闭包/range） | 9 |
| `test/test3.pcrn` | `__asm__` 最小 ABI（rcx 写返回值） | 3 |
| `test/test4.pcrn` | `__asm__` 参数 ABI（rcx/rdx/r8、16 字节步长、str tag） | 5 |
| `test/test5.pcrn` | `__asm__` 编译期求值（for 拼接 + print 副作用） | 3 |
| `test/test6.pcrn` | `__asm__` 综合（多实参/零实参/普通方法混用） | 6 |
| `test/test7.pcrn` | `__exec__` + `__asm__` 双模式（两条路径互斥） | 3 |
| `test/test8.pcrn` | 类方法默认参数（`__init__`/普通方法/`__str__`） | 6 |
| `test/test9.pcrn` | str 码点语义 / list·str 重复 / slice / chr·ord | 12 |
| `test/test10.pcrn` | 下标越界 / 缺 key / 不可下标异常 | 10 |
| `test/test11.pcrn` | 负例：`__asm__` 返回 int（有 `-> str` 注解） | 期望编译失败 |
| `test/test12.pcrn` | 负例：`__asm__` 返回 int（无注解，A3 兜底） | 期望编译失败 |
| `test/test13.pcrn` | 默认参数（字面量 / `None` / 表达式 / 类方法） | 10 |
| `test/test14.pcrn` | 自定义异常类型（raise / except / 基类链 / `as e`） | 16 |
| `test/test15.pcrn` | `is` / `is not`（isinstance 语义，内置类型 + 类链 + 异常） | 50 |
| `test/test16.pcrn` | 泛型函数（编译期特化成 `max2__int` / `max2__float`） | 30 |
| `test/test17.pcrn` | 负例：泛型函数拒绝 `any` 实参 | 期望编译失败 |
| `test/test18.pcrn` | 负例：实参类型不在泛型白名单里 | 期望编译失败 |
| `test/test19.pcrn` | 生成器（yield）/ 迭代协议 / StopIteration | 45 |
| `test/test20.pcrn` | 函数装饰器脱糖（返回、包装、替换、默认参数、生成器） | 13 |
| `test/test21.pcrn` | i32/i64/float/double/bool 原生标量特化与通用回退 | 13 |
| `test/test22.pcrn` | async/await（惰性 coroutine、嵌套、方法、异常、单次性） | 20 |

另外 `self_hosting/` 下是用 pcrn 重写工具链的移植（见 `self_hosting/README.md`），
`python self_hosting/test_token_parse.py` 会把 pcrn 版词法器与 Python 版逐
token 对比。

`test1` ～ `test10` 的测试类都同时写了 `__exec__`（解释执行走它）和
`__asm__`（AOT 走内联），所以同一份脚本两种模式都能跑、输出逐行相同；
`test5` / `test6` 的 `[compile-time] …` 只出现在 AOT **编译**输出里，
不属于运行输出，因此不影响比对。

`test11` / `test12` 是例外：它们只有 `__asm__`，因为要测的就是**编译期报错**
（`test11` 来自检查器的返回类型检查，`test12` 来自 `asm.py` 求值时的
「必须返回 str」）。里面的 `check` / `finish` 永远不会执行，只为保持格式统一。
`test12` 不能补 `__exec__`：补上之后 `run` 模式会回退到 `__exec__` 并成功运行，
它就不再是负例了。

回归不需要任何外部可执行工具；`uasm.py` / `link.py` 是项目内的纯 Python 模块，
运行时由 `both.asm` + `windows.asm`（或 Linux 目标下的 `linux.asm`）+ `setjmp.asm`
现场汇编。`compile --target elf` / `--target so` 可交叉生成 Linux x86-64
ELF 可执行文件与共享库。Linux 共享库导出遵循 SysV AMD64 ABI，`dll_import`
通过 `dlopen` / `dlsym` 调用 `.so` 中的导出函数。

## AOT 架构

`token_parse → ast_parse → checker → compiler(IR) → asm.py(汇编) → uasm.py/link.py`
配合 `both.asm` 的动态值运行时（Value 标签 + BigInt + list/dict/class/instance +
异常 setjmp）。平台相关的系统调用和入口在 `windows.asm` / `linux.asm`。
解释器路径是同一份 IR 交 `vm.py` 执行。

### 函数局部变量 / 默认参数

- **局部变量**：函数体里被赋值的名字（除参数外）也是局部变量，和解释器一致
  （VM 的 `set_var`：赋值优先写当前作用域、不隐式改全局）。`asm.py` 在
  `_gen_value_function` 里预先扫描 `store`/`store_move`/`store_share`/`free_var`，给这些
  名字分配栈槽，并在进入函数时把同名全局槽的当前值拷进来（等价于「没赋值时
  读全局」）。想改全局就得显式写 `global.x <-`。
- **默认参数**：`compiler._clean_params` 里，默认值能折叠成常量就存常量
  （缓存友好），否则编译成表达式、在**定义处**求值一次并存入 `('tmp', 临时变量)`；
  `asm.py::_emit_defaults_array` / `vm.py::_resolve_defaults` 负责把它落到
  栈数组 / `PcrnFunction.defaults`。所以默认值可以是 `g + 1`、`f()` 之类，
  语义和 Python 一样「只算一次」。带默认参数的函数不做原生标量特化。

### 原生标量函数特化（i64 / i32 / float / double / bool）

- 原有的 `func_int` / `func_<name>__int` 是 `i64` 原生整数路径；新增加的
  `func_native` 支持 `i32`、`i64`、`float`、`double`、`bool`，生成
  `func_<name>__i32` / `__i64` / `__float` / `__double` / `__bool`
  （`i64` 的原生路径也用于旧 `func_int` 不覆盖的写法，例如返回 `bool`）。
- 条件：AOT 编译、参数类型全部相同且为上述类型之一、最多 4 个参数、无默认值/
  `*args`/`**kwargs`/装饰器/重载/泛型；返回类型与参数类型相同，或数值参数函数
  返回 `bool`（例如 `def is_pos(float x) -> bool`）。
- 支持 `+ - *`（`float`/`double` 还支持 `/`）、比较、`and/or/not`、一元负号、
  局部变量、`if/while`、`break/continue`、表达式赋值、`if ... else ...` 表达式
  以及递归调用自身。其他写法自动退回通用函数，不改变行为。
- ABI：`i32/i64/bool` 走 `rcx/rdx/r8/r9` 并返回 `rax`；`float/double` 走
  `xmm0-xmm3` 并返回 `xmm0`。`i32` 每次运算按 32 位回绕并符号扩展；`bool` 保持 0/1；
  `float/double` 在栈槽中保存 binary64 位型，运算使用 SSE。
- 直接调用点在编译期存在类型转换：参数先 `runtime_convert` 到目标类型，返回值再
  装箱为对应的 `Value` 标签（`i32=22`、`bool=19`、`float=1`、`double=21`）。
  函数体内部的原生递归调用直接传递裸寄存器值。
- 每个新特化函数同时保留通用 boxed `func_<name>` 版本，函数值、C 动态库导出和
  间接调用走通用版本；直接调用仍优先走原生版本。该特化仅 AOT 生效，
  VM/解释器保持通用 IR。

### 泛型函数（编译期特化）

`def T[int, float] max2(T a, T b) -> T:` 是模板，不进 `Program.body`，而是放在
`Program.generic_templates` 里（解析器在 `parse()` 顶层就把它摘出去了）。
调用点 `max2(3, 7)` 由 `compiler.compile_generic_call` 处理：

1. 先编译实参，拿到每个实参的编译期类型（`get_type` / `_static_type` 兜底）；
2. 并进占位符 `T` 的具体类型（int+float → float；`any`/推理失败直接报错），
   再和白名单比对；
3. `_specialize_generic` 用 `copy.deepcopy` 克隆模板，`_substitute_types` 只替换
   AST 里的**类型字段**（`type_name` / `return_type` / params 的 `type` …），
   不碰字符串字面量，然后把函数改名成 `max2__int` 交给 `compile_func_def`；
4. 特化结果按 `(泛型名, 具体类型)` 缓存，先登记再编函数体，所以递归/互相调用
   都命中同一份特化，不会无限展开（超过 50 层报「泛型特化层级过深」）。

生成的特化函数落在**根**编译器（`_root()`）的顶层 IR 里，所以从任何函数体里
第一次用到时都会被定义在所有后续代码之前执行。`.pcrnc` 里存的就是特化后的普通
函数（`IR_VERSION` 因此 +1 到 5，新增 `pos` 指令后又到 6；标量特化到 7；
新增异步函数异常表 `exception_table` 指令后到 8），解释执行和 AOT
共用同一份特化结果；AOT 下
它们就是普通 `func`，走裸汇编。

另外把 AOT 的**函数入口参数转换**修对了：`asm.py` 在函数入口对声明了
`float`/`bool`/`int` 等类型的参数发 `runtime_convert`，且 out 与 src 是同一个
栈槽；`runtime_convert` 以前先改标签再读标签，导致 `f(float x)` 收到 int 时
拿到的是「整数位模式当 double 看」（`half(4)` 输出 `2e-323`）。现在
`runtime_convert` / `runtime_float` / `runtime_bool` 都先把源值拷一份再写结果。

### 运行时错误定位（行号 / 列号）

- 编译器在**每条语句**、以及每个**调用 / 下标表达式**前发一条 `('pos', 行, 列)`
  IR 指令（`compile_stmt` / `compile_expr` 的 Call、Subscript 分支）。
- 解释器：`VM` 执行 `pos` 时记下 `cur_line` / `cur_col`；`VM.run` 捕获
  `PcrnException` 时调用 `e.set_position(...)` 补上位置（异常构造时还不知道位置）。
  `PcrnException.__str__` 保持「类型: 消息」，位置只在 `format_with_pos()` 里出现，
  由 `pcrn.py` 打印崩溃行时使用——这样 pcrn 代码里的 `str(e)` 仍与 AOT 一致。
- AOT：`asm.py::gen_pos` 生成 `runtime_set_pos(line, col)` 调用；`both.asm` 记录
  `cur_line` / `cur_col`，`runtime_raise_error` 与 `report_unhandled` 打印
  `[行 X, 列 Y] `。`write_pos()` 用 `itoa10` 拼数字，中文部分按 UTF-8 字节数写。
- 输出形态（两端一致，前缀各按自己的风格）：
  - 解释器 `运行时错误: [行 2, 列 8] IndexError: list index out of range`
  - AOT `Unhandled Exception: [行 2, 列 8] IndexError: list index out of range`
- 顺带对齐的几处解释器/AOT 差异：
  - 下标越界 / 缺 key 的解释器消息去掉「下标访问错误: 」前缀，与 AOT 文本一致；
  - `AOT` 调用非可调用对象从「静默返回 none」改成 `TypeError: 对象不可调用`
    （和解释器一致，也暴露了 `list.clear()` 这类方法在 AOT 里缺失的问题）；
  - `list.clear()` 补进 AOT 运行时（`builtin_list_clear`）；
  - AOT 的除零错误消息补上 `除零错误`（原来只有类型名）；
  - `pcrn.py run` 遇到运行时错误退出码改为 1（原来看起来「成功」）；
  - `run` 命中缓存那条路径原来会 `traceback.print_exc()` 打印 Python 栈，已删。
- 回归：`test/test.py` 的 `CRASH_CASES` 会跑两个必崩的小程序，断言 AOT 和解释器
  的报错里都出现 `[行 2, 列 8]` / `[行 2, 列 11]`。
- **debug / release（仅 AOT）**：`compile --release` 时编译器（`Compiler.release`）
  的 `_emit_pos` 直接不发 `pos` 指令，于是既没有 `runtime_set_pos` 调用，
  运行时 `cur_line` 一直是 0、`write_pos()` 什么都不打印：
  - debug（默认）：`Unhandled Exception: [行 2, 列 8] IndexError: ...`
  - release：`Unhandled Exception: IndexError: ...`
  - `run`（解释执行）永远是 debug，`--release` 只挂在 `compile` 子命令上。
  - `.pcrnc` header 的 flags 用 bit1 记 release，`is_valid` / `read_pcrnc` 都会校验，
    同一个输出路径下 debug 与 release 缓存不会互相命中（会重编）。
  - 运行时 debug/release 共用同一份 `both.asm` 产物：release 下生成的程序
  不调用 `runtime_set_pos`，`cur_line` 保持 0，`write_pos()` 自然不输出
  行列信息；因此不需要单独编译 release 版运行时。

### async / await（惰性 coroutine）

- 解析：`async` 是 `def` 的前缀关键字；`await` 是一元表达式，编译时脱糖为
  `obj.__await__()` 方法调用。
- 检查器：async 函数的调用类型是 `coroutine`（其 `return` 注解写 await 后的
  结果类型）；允许在 async 函数体和顶层 await；拒绝普通函数/类体里的 await、
  await 非协程目标、async 函数里的 yield、async 泛型函数、`public async` 导出。
- 编译器 `_build_async_machine` 生成内部类 `__pcrn_async_<name>_<N>`：
  - `__init__` 只保存参数（方法还保存 owner 实例），并把局部变量初始化为 none；
  - `__await__` 恢复执行环境、把 `__done` 置 true、同步执行原函数体并返回结果；
  - `__coroutine__` 标记方法、`__str__` 返回 `<coroutine>`；
  - 原函数名变成 wrapper，调用时只构造 helper 实例（函数体延迟到 await）。
- coroutine 是一次性的：重复 await 抛 `RuntimeError`。普通类只要实现无参
  `__await__()` 方法，也可以被 await。
- 类型识别：解释器 `_builtin_type` / `is_type` 与 AOT 的 `runtime_type` /
  `runtime_is_type` 都通过 `__coroutine__` 标记识别 coroutine，因此
  `type(c)`、`c is coroutine`、`match case coroutine` 两端一致。
- 解释器异常表：此前函数/方法体的异常表只挂在顶层 VM，函数内的
  `try/except` 捕获不到异常。现在编译器把异常表以 `exception_table` IR 指令嵌进
  函数代码开头；async 的 `__await__` 同样附带（表内 pc 偏移已按前缀长度修正）。
  AOT 仍使用 setjmp，不需要这条指令。VM 遇到该指令时切换到该函数的异常表。
- 限制：没有事件循环/并发调度（无 gather / sleep / 任务）；不支持 async
  generator、async 泛型、`public async` 的 C ABI 导出；类方法上的 `@` 装饰
  仍不支持；async 只支持多行 `def` 形式（不能写成单行函数，也不能用 `@`
  装饰）。详见 `语法库.txt` 的 async 约束。

### struct / dll_import

- `struct` 在 pcrn 里就是普通 `dict`；AOT 在 `.data` 里生成布局描述，由
  `runtime_dll_register_layouts` 按 C 对齐规则计算字段偏移。
- `dll_import` 在 AOT 中不参与链接：调用点生成
  `path|函数|返回类型|参数:修饰符` 描述串，运行时 `LoadLibraryW` + `GetProcAddress`，
  用 `setjmp.asm` 的 `pcrn_invoke` 按 Windows x64 ABI（rcx/rdx/r8/r9 + xmm0-3，
  第 5 个起走栈）完成动态调用。`str` 做 UTF-8 与 UTF-16 转换，`cstr` 直接传
  UTF-8 指针，`ptr`/`out` 结构体在调用后写回 dict。
- `--target dll` 为每个 `public def` 生成 `pcrn_export_<name>` 包装：把 C ABI
  参数转成 pcrn `Value`，调用原函数，再按返回类型转换（`str` 转 `wchar_t*`）。
  `.def` 把导出名映射到包装符号；`private def` 不导出。
- DLL 用 `/NOENTRY` 链接，没有 DllMain；导出包装在第一次被调用时执行一次 `main`，
  完成常量、全局变量、函数定义和 struct 布局注册，因此导出函数中的常量、全局变量
  与解释器行为一致。
- Linux 下 `dll_import` 改用 `dlopen` + `dlsym`，由 `linux.asm` 的
  `pcrn_invoke_sysv` 按 SysV AMD64 ABI（整数 rdi/rsi/rdx/rcx/r8/r9、浮点独立
  xmm0-xmm7、溢出参数按顺序走栈）动态调用；`str` 使用 UTF-8 `char*`。
  `--target so` 生成的 `pcrn_export_<name>` 包装按同一套 SysV ABI 转换参数/返回值，
  解释器侧的 `dll_support.py` 在 Linux 使用 `ctypes.CDLL`。
- `example/fs.pcrn` 是纯 pcrn 文件系统库（`CreateFileW`/`FindFirstFileW` 等）。
  `example/fs_usage.pcrn` 是它的使用测试脚本；`tests/test_fs.py` 会编译成 DLL
  并在解释器与 AOT 下逐字节比对输出。

### 值语义（AOT 运行时，与解释器对齐）

- `str` 的 `len()` / 下标 `s[i]` / `for c in s` / `list(s)` / `slice(s, a, b)`
  都按 UTF-8 **码点**计算（`utf8_len` / `utf8_at` / `push_str_chars`），
  不是字节偏移；`slice` 对 `str` 返回 `str`，对 list/tuple 返回 list。
  下标越界抛 `IndexError`（与解释器一致）。
- `list * int` / `str * int` 在 `runtime_mul` 里实现（`n <= 0` 得空结果），
  两侧顺序都支持（`2 * "ab"` 也行）；重复结果超过 1 GiB 时报
  `RuntimeError: 列表重复后过大`（防止长度溢出、失控分配）。
- 类方法的默认参数：`gen_class` 用 `asm.py::_emit_defaults_array`（与顶层函数
  共用同一套 Value 数组布局）铺好默认值，注册完方法后由
  `runtime_class_method_defaults` 拷进 `PcrnMethod.defaults`；`call_bound`
  在 `__init__`、普通方法、`__str__` 等所有方法调用点都会补齐默认值。
- 下标越界 / 缺 key 的异常与解释器一致：`list[i]`、`tuple[i]`、`str[i]`、
  `buffer[i]` 越界抛 `IndexError`（赋值用 `list assignment index out of range`），
  `dict[k]` 缺 key 抛 `KeyError`（消息带 key，如 `KeyError: 'missing'`），
  对不可下标的对象下标抛 `TypeError`；下标可以是 `int` / `i64` / `i32` / `bool`。
- 自定义异常类型（`class MyErr(Exception)`）：`runtime_raise_value` 收到
  `VAL_INSTANCE` 时把实例存进 `exc_value`、类型名取类名、消息取 `str(实例)`
  （走类的 `__str__`）；`runtime_exc_match` 沿「类名 → `PcrnClass.exc_bases`
  （内建异常基类名，由 `runtime_class_add_base` 记录）→ pcrn 基类链」匹配；
  `runtime_get_exc_value` 把实例原样交给 `except X as e`。未捕获时输出
  `Unhandled Exception: 类型: 消息`。
- `is` / `is not` 类型判断（isinstance 语义）走 IR 指令 `is_type`
  （`compiler` 里 `IsCheck` → `('is_type', t, src, 类型名)`，`is not` 再套一条 `not`）。
  AOT 的 `runtime_is_type` 与解释器的 `Interpreter.is_type` 对齐：内置类型按 Value
  标签判断，类和异常实例沿继承链（`is_class_a` / `PcrnClass.has_base_named`）判断。
  和 `except` 的区别是：`is Exception` **没有**「匹配一切」的免费通道。
- 字符串热路径（`self_hosting/` 的移植把 pcrn 自己当用户跑了一遍才发现）：
  - `str_info()` 按指针缓存「字节数 / 码点数 / 是否 ASCII」，所以 `len(s)`、
    `s[i]` 都是 O(1)；纯 ASCII 时取单字符直接返回静态表里的 1 字节串（不分配）。
    没有这层缓存，AOT 里逐字符扫源码会退化成 O(n²)（`s[i]` 每次都从头按码点扫）。
  - `runtime_str()` 用 `format_value(cap=0)` 量长度再分配。原来写死 8192 字节，
    超长文本会被截断且**不补 NUL**，后面 `my_strlen`/`PUTS` 就直接跑飞。
  - `format_value` 和 `PUTS` 宏修了「缓冲满后 `_s` 不再前进」导致死循环的老 bug；
    `PUT` 现在一律累加计数（`cap = 0` 即「只量长度」）。
- `float(str)` 在 AOT 里也解析字符串（用 ucrtbase 的 `strtod`），此前直接返回 0.0。
- `eprint` 写完补换行（与解释器一致；`write` 仍然不换行）。
- `input()` 读到 EOF 返回 `none`（空行仍然是 `""`），解释器侧同步，
  这样 `while true: line <- input(); if line == none: break` 两边都能用。

## 已知差异（与解释器不完全一致的地方）

1. **double 精度**：解释器用 `decimal.Decimal`（34 位十进制，近似 binary128）；
   AOT 的 double 是 C `double`（binary64）。因此对 double 做运行期运算时，
   末位可能不同（例如 `0.1d + 0.2d` 解释器为 `0.3`，AOT 可能是
   `0.30000000000000004`）。常量表达式在编译期折叠时两边一致。
2. **任意精度整数**：AOT 已支持 BigInt 的 `+ - * /`、比较、幂（指数较小时）；
   `//` 和 `%` 在 BigInt 上会抛 `NotImplementedError`。普通数值的 `int` 仍是
   64 位；`int("...")` 支持十进制、`0x` / `0o` / `0b` 前缀、正负号和下划线。
   超出 int64 时生成 BigInt，`i64(...)` / `-> i64` 返回时再按 64 位回绕。
3. **动态 `code()`**：静态反引号代码块 / `code("字面量")` 会在 AOT 中编译成隐藏函数，
   `run()` 返回变量字典，行为与解释器一致；`code(变量)` 这种运行期字符串无法在
   AOT 编译，会抛 `NotImplementedError`。
4. **闭包 `last.x`**：AOT 用“函数名 + 变量名”的全局捕获槽实现，普通嵌套函数
   （文档示例）行为一致；递归函数中捕获同一变量会共享槽（解释器是每帧独立）。
5. **random / id / hash**：本身依赖实际随机种子，两边数值不保证相同。
6. **原生异常规则**：`return` 位于 try 体内时 `finally` 不会执行（解释器和 AOT
   行为一致，但和文档“finally 无论是否报错都执行”仍有差距）。
7. **内存模型（pcrn 0.1.0）**：
   - `a <- b` 是深拷贝（嵌套 list/dict/struct/instance/str/buffer 一起复制）；
     list/dict/instance/struct 的元素/属性插入容器时同样深拷贝，每个变量/容器
     独占一份数据。
   - `ref` 已移除（`VAL_REF`/`PcrnRef`/`runtime_make_ref*` 都删除），检查器直接报错。
   - `new_buffer(n)` 创建裸字节缓冲区，`buf[i]` 读写单字节，`&buf` 取地址。
   - `free(x)` 物理释放 `x` 持有的堆内存并把变量槽置 `null`：list/tuple/dict/
     instance 递归释放元素/键/属性值；`str`/`wstr`/`buffer`/`struct`/`bigint`
     释放各自数据和头；标量是 no-op。对已 `null` 的变量再 `free` 是 no-op。
   - `free(a)` 只释放 `a` 的副本，`b <- a` 得到的 `b` 不受影响（不会 double-free）。
   - 无 GC、无引用计数、无 CoW；生命周期由程序员显式 `free` 或进程退出时
     `runtime_shutdown()` 统一释放。追踪表只是分配记录：`no_crt_free` 对未追踪
     指针也一律 `VirtualFree`（非法/已释放地址由系统返回 FALSE 不崩）。
8. **struct 真类型**：
   - `struct P: ... end` + `P()` 构造，字段 `.x` 读写，`sizeof(P)` 编译期常量；
   - 字段按 C 对齐布局，`&p` 得到连续内存地址，可直接传给 `P*` 的 dll_import；
   - `str` 字段是 UTF-8 `char*`，`wstr` 字段是 UTF-16 `wchar_t*`。
9. **指针与 wstr**：
   - `T*` 作为 dll_import 参数类型时按裸地址传递；
   - `w"..."` 是 UTF-16 字面量，`type()` 返回 `wstr`。
10. **@@ 外部语言执行**：

    ```pcrn
    import py

    code <- """
    def add(a, b):
        return a + b
    """

    @@py_py(code)             # 脱糖为 py_py().__exec__(code)
    ```

    `@@` 只是语法糖：解析成「实例化扁平类 + 调用 `__exec__`」的普通 AST，
    与手写 `py_py().__exec__(code)` 完全等价，因此解释器和 AOT 走同一份 IR。
    `__exec__` 返回 `none`：代码直接执行，副作用就是输出。
    检查器会校验目标类存在且实现了 `__exec__` 或 `__asm__`；没有 import 或
    类不存在时报错。外部语言的实际解析完全由 pcrn 代码自己完成，编译器不认识
    Python/Lua/JS 语法；实现方式可以是纯 pcrn 解析（可 AOT），或内部用动态
    `code()` 编译（解释器模式）。`example/py.pcrn` 是仓库里的最小示例。

11. **`__asm__` 编译期内联（仅 AOT）**：

    ```pcrn
    class asm_hi:
        def __asm__() -> str:
            print("[compile-time] 生成 asm_hi")   # 副作用在编译期体现
            s <- ""
            for i in 1..=3:
                s <- s + "nop\n"
            end
            return s + "mov qword ptr [rcx], 4\nxor rax, rax"
        end
    end

    @@asm_hi("anything")      # 不再实例化，直接 call func_asm_hi__asm__
    ```

    - `asm.py` 在编译期用解释器跑一遍 `__asm__` 的方法体（`Interpreter.run_ops`），
      返回值必须是 `str`，否则报 `编译错误: <类>.__asm__ 必须返回 str`。
    - 生成的 `func_<类名>__asm__ PROC` 遵循 PcrnFunc ABI：
      `rcx` = 结果 Value 指针，`rdx` = 参数 Value 数组（每项 16 字节，
      `args[0]` 是 `@@` 的第一个实参），`r8` = 参数个数；栈对齐 / shadow space
      由手写者负责（后端只生成 `push rbp / mov rbp,rsp / sub rsp,32` 外壳）。
    - 编译器把 `@@X(args...)` 编译成 IR `('asm_call', dest, 'X', args)`，
      `asm.py` 把它降成 `call func_X__asm__`；目标类的 `__asm__` 不进运行期
      方法表（它没有 pcrn 函数体）。
    - 解释执行（`run`）不会内联 `__asm__`：目标类同时实现了 `__exec__` 时回退到
      旧脱糖语义，否则报「只支持 AOT 编译」的编译错误（同一个类可以写
      `__exec__` + `__asm__` 双模式）。
    - 契约见 `语法库.txt` 第十节。
