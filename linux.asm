; linux.asm - pcrn runtime: Linux x86-64 内核接口与平台入口
;
; 平台无关的运行时在 both.asm；它们沿用 Windows x64 调用约定
; （rcx/rdx/r8/r9 传参）。本文件把这些调用转换到 Linux 系统调用约定，
; 只使用 Linux 内核提供的系统调用：
;   mmap(9) / munmap(11) / read(0) / write(1) / exit_group(231)。
; 浮点格式化通过动态链接的 libc（gcvt/strtod）与 libm（sqrt）完成，中间的
; pcrn_linux_* 跳板负责 Windows x64 与 SysV AMD64 的参数/寄存器转换。

includelib libc.so.6
includelib libm.so.6

EXTERN gcvt:PROC
EXTERN strtod:PROC
EXTERN sqrt:PROC
EXTERN dlopen:PROC
EXTERN dlsym:PROC
EXTERN main:PROC
EXTERN no_crt_alloc:PROC
EXTERN memcpy:PROC
EXTERN memset:PROC
EXTERN my_strcmp:PROC
EXTERN my_strdup:PROC
EXTERN runtime_raise_error:PROC
EXTERN runtime_shutdown:PROC
EXTERN dll_copy_name:PROC
EXTERN dll_find_layout:PROC
EXTERN dll_fill_struct:PROC
EXTERN dll_check_nonnull:PROC
EXTERN dll_read_struct:PROC
EXTERN dll_to_double:PROC
EXTERN dll_to_int:PROC
EXTERN dll_utf8_to_utf16:PROC
EXTERN g_gcvt:QWORD
EXTERN g_strtod:QWORD
EXTERN g_sqrt_fn:QWORD
EXTERN pcrn_xmm0_result:QWORD

.code

; ------------------------------------------------------------
; 内存：mmap / munmap
; ------------------------------------------------------------
; void* pcrn_os_alloc(int64_t size)
; 在映射起始处保存总长度（16 字节头），返回 base + 16 给运行时。
pcrn_os_alloc PROC
    test rcx, rcx
    jle Llinux_alloc_fail
    push rdi
    push rsi
    mov rsi, rcx
    add rsi, 16
    mov eax, 9                  ; __NR_mmap
    xor edi, edi                ; addr = NULL
    mov edx, 3                  ; PROT_READ | PROT_WRITE
    mov r10d, 22h               ; MAP_PRIVATE | MAP_ANONYMOUS
    mov r8, -1                  ; fd = -1
    xor r9d, r9d                ; offset = 0
    syscall
    cmp rax, -4096
    ja Llinux_alloc_pop_fail
    test rax, rax
    je Llinux_alloc_pop_fail
    mov qword ptr [rax], rsi
    add rax, 16
    pop rsi
    pop rdi
    ret
Llinux_alloc_pop_fail:
    pop rsi
    pop rdi
Llinux_alloc_fail:
    xor eax, eax
    ret
pcrn_os_alloc ENDP

; void pcrn_os_free(void* p)
pcrn_os_free PROC
    test rcx, rcx
    je Llinux_free_done
    push rdi
    push rsi
    sub rcx, 16
    mov rsi, qword ptr [rcx]
    mov rdi, rcx
    mov eax, 11                 ; __NR_munmap
    syscall
    pop rsi
    pop rdi
Llinux_free_done:
    ret
pcrn_os_free ENDP

; __declspec(noreturn) void pcrn_os_exit(int64_t code)
pcrn_os_exit PROC
    mov rdi, rcx
    mov eax, 231                ; __NR_exit_group
    syscall
    ret
pcrn_os_exit ENDP

; ------------------------------------------------------------
; 标准输入输出：read / write
; ------------------------------------------------------------
; void pcrn_os_write(int64_t stream, const char* s, int64_t len)
; stream = 0 写 fd 1，1 写 fd 2；循环处理短写与 EINTR。
pcrn_os_write PROC
    test r8, r8
    jle Llinux_write_done
    push rdi
    push rsi
    mov rsi, rdx                ; buffer
    mov r9, r8                  ; remaining
    mov edi, 1
    test rcx, rcx
    je Llinux_write_loop
    mov edi, 2
Llinux_write_loop:
    mov eax, 1                  ; __NR_write
    mov rdx, r9
    syscall
    test rax, rax
    js Llinux_write_error
    je Llinux_write_finish
    add rsi, rax
    sub r9, rax
    jg Llinux_write_loop
    jmp Llinux_write_finish
Llinux_write_error:
    cmp rax, -4                 ; EINTR
    je Llinux_write_loop
Llinux_write_finish:
    pop rsi
    pop rdi
Llinux_write_done:
    ret
pcrn_os_write ENDP

; int64_t pcrn_os_input_line(char* buf, int64_t cap, int64_t* eof)
; 从 stdin 读取一行，忽略 CR；EOF/错误时 *eof = 1。
pcrn_os_input_line PROC
    push rbx
    push rdi
    push rsi
    sub rsp, 8                  ; 单字节读缓冲
    mov r10, r8                 ; eof 指针
    mov r8, rcx                 ; buffer
    mov r9, rdx                 ; capacity
    xor ebx, ebx                ; count
Llinux_input_loop:
    cmp rbx, r9
    jge Llinux_input_done
    mov byte ptr [rsp], 0
    mov eax, 0                  ; __NR_read
    xor edi, edi                ; stdin
    mov rsi, rsp
    mov edx, 1
    syscall
    test rax, rax
    jle Llinux_input_eof
    mov al, byte ptr [rsp]
    cmp al, 10
    je Llinux_input_done
    cmp al, 13
    je Llinux_input_loop
    mov byte ptr [r8 + rbx], al
    inc rbx
    jmp Llinux_input_loop
Llinux_input_eof:
    test r10, r10
    je Llinux_input_done
    mov qword ptr [r10], 1
Llinux_input_done:
    mov rax, rbx
    add rsp, 8
    pop rsi
    pop rdi
    pop rbx
    ret
pcrn_os_input_line ENDP

; ------------------------------------------------------------
; ucrtbase 的 Linux 对应：libc 的 gcvt / strtod 与 libm 的 sqrt
; ------------------------------------------------------------
; 下面的跳板把 Windows x64 参数搬到 SysV AMD64 参数，并保存
; Windows 非易失的 rdi/rsi/xmm6-xmm15。
pcrn_linux_gcvt PROC
    push rdi
    push rsi
    sub rsp, 168
    movaps xmmword ptr [rsp], xmm6
    movaps xmmword ptr [rsp + 16], xmm7
    movaps xmmword ptr [rsp + 32], xmm8
    movaps xmmword ptr [rsp + 48], xmm9
    movaps xmmword ptr [rsp + 64], xmm10
    movaps xmmword ptr [rsp + 80], xmm11
    movaps xmmword ptr [rsp + 96], xmm12
    movaps xmmword ptr [rsp + 112], xmm13
    movaps xmmword ptr [rsp + 128], xmm14
    movaps xmmword ptr [rsp + 144], xmm15
    mov edi, edx                ; SysV: int ndigit
    mov rsi, r8                 ; SysV: char* buf（xmm0 已带 double）
    call gcvt
    movaps xmm6, xmmword ptr [rsp]
    movaps xmm7, xmmword ptr [rsp + 16]
    movaps xmm8, xmmword ptr [rsp + 32]
    movaps xmm9, xmmword ptr [rsp + 48]
    movaps xmm10, xmmword ptr [rsp + 64]
    movaps xmm11, xmmword ptr [rsp + 80]
    movaps xmm12, xmmword ptr [rsp + 96]
    movaps xmm13, xmmword ptr [rsp + 112]
    movaps xmm14, xmmword ptr [rsp + 128]
    movaps xmm15, xmmword ptr [rsp + 144]
    add rsp, 168
    pop rsi
    pop rdi
    ret
pcrn_linux_gcvt ENDP

pcrn_linux_strtod PROC
    push rdi
    push rsi
    sub rsp, 168
    movaps xmmword ptr [rsp], xmm6
    movaps xmmword ptr [rsp + 16], xmm7
    movaps xmmword ptr [rsp + 32], xmm8
    movaps xmmword ptr [rsp + 48], xmm9
    movaps xmmword ptr [rsp + 64], xmm10
    movaps xmmword ptr [rsp + 80], xmm11
    movaps xmmword ptr [rsp + 96], xmm12
    movaps xmmword ptr [rsp + 112], xmm13
    movaps xmmword ptr [rsp + 128], xmm14
    movaps xmmword ptr [rsp + 144], xmm15
    mov rdi, rcx                ; SysV: const char* s
    mov rsi, rdx                ; SysV: char** endptr
    call strtod
    movaps xmm6, xmmword ptr [rsp]
    movaps xmm7, xmmword ptr [rsp + 16]
    movaps xmm8, xmmword ptr [rsp + 32]
    movaps xmm9, xmmword ptr [rsp + 48]
    movaps xmm10, xmmword ptr [rsp + 64]
    movaps xmm11, xmmword ptr [rsp + 80]
    movaps xmm12, xmmword ptr [rsp + 96]
    movaps xmm13, xmmword ptr [rsp + 112]
    movaps xmm14, xmmword ptr [rsp + 128]
    movaps xmm15, xmmword ptr [rsp + 144]
    add rsp, 168
    pop rsi
    pop rdi
    ret
pcrn_linux_strtod ENDP

pcrn_linux_sqrt PROC
    sub rsp, 168
    movaps xmmword ptr [rsp], xmm6
    movaps xmmword ptr [rsp + 16], xmm7
    movaps xmmword ptr [rsp + 32], xmm8
    movaps xmmword ptr [rsp + 48], xmm9
    movaps xmmword ptr [rsp + 64], xmm10
    movaps xmmword ptr [rsp + 80], xmm11
    movaps xmmword ptr [rsp + 96], xmm12
    movaps xmmword ptr [rsp + 112], xmm13
    movaps xmmword ptr [rsp + 128], xmm14
    movaps xmmword ptr [rsp + 144], xmm15
    call sqrt
    movaps xmm6, xmmword ptr [rsp]
    movaps xmm7, xmmword ptr [rsp + 16]
    movaps xmm8, xmmword ptr [rsp + 32]
    movaps xmm9, xmmword ptr [rsp + 48]
    movaps xmm10, xmmword ptr [rsp + 64]
    movaps xmm11, xmmword ptr [rsp + 80]
    movaps xmm12, xmmword ptr [rsp + 96]
    movaps xmm13, xmmword ptr [rsp + 112]
    movaps xmm14, xmmword ptr [rsp + 128]
    movaps xmm15, xmmword ptr [rsp + 144]
    add rsp, 168
    ret
pcrn_linux_sqrt ENDP

; int pcrn_os_load_ucrt(void)
; ELF 的 PT_INTERP 负责装载 libc；这里只登记三个函数指针。
pcrn_os_load_ucrt PROC
    lea rax, [rip + pcrn_linux_gcvt]
    mov qword ptr [rip + g_gcvt], rax
    lea rax, [rip + pcrn_linux_strtod]
    mov qword ptr [rip + g_strtod], rax
    lea rax, [rip + pcrn_linux_sqrt]
    mov qword ptr [rip + g_sqrt_fn], rax
    mov eax, 1
    ret
pcrn_os_load_ucrt ENDP

; ------------------------------------------------------------
; wchar_t（UTF-16）与 UTF-8 转换（struct 的 str/wstr 字段）
; ------------------------------------------------------------
; wchar_t* dll_utf8_to_utf16(const char* s)
dll_utf8_to_utf16 PROC
    push rbx
    push rsi
    push rdi
    push r12
    push r13
    sub rsp, 32
    test rcx, rcx
    jne Llinux_u8_have_src
    lea rcx, [rip + Llinux_empty]
Llinux_u8_have_src:
    mov rsi, rcx
    mov r12, rcx
    xor ebx, ebx
Llinux_u8_strlen:
    cmp byte ptr [r12], 0
    je Llinux_u8_alloc
    inc r12
    inc rbx
    jmp Llinux_u8_strlen
Llinux_u8_alloc:
    lea rcx, [rbx + 1]
    shl rcx, 1
    call no_crt_alloc
    test rax, rax
    je Llinux_u8_fail
    mov rdi, rax
    mov r13, rax
    mov r12, rsi
Llinux_u8_loop:
    movzx eax, byte ptr [r12]
    test eax, eax
    je Llinux_u8_end
    cmp eax, 80h
    jb Llinux_u8_ascii
    cmp eax, 0C2h
    jb Llinux_u8_invalid
    cmp eax, 0E0h
    jb Llinux_u8_two
    cmp eax, 0F0h
    jb Llinux_u8_three
    cmp eax, 0F5h
    jb Llinux_u8_four
Llinux_u8_invalid:
    mov eax, 0FFFDh
    mov r9d, 1
    jmp Llinux_u8_emit
Llinux_u8_two:
    movzx ecx, byte ptr [r12 + 1]
    and ecx, 3Fh
    and eax, 1Fh
    shl eax, 6
    or eax, ecx
    mov r9d, 2
    jmp Llinux_u8_emit
Llinux_u8_three:
    movzx ecx, byte ptr [r12 + 2]
    and ecx, 3Fh
    movzx r8d, byte ptr [r12 + 1]
    and r8d, 3Fh
    shl r8d, 6
    or ecx, r8d
    and eax, 0Fh
    shl eax, 12
    or eax, ecx
    mov r9d, 3
    jmp Llinux_u8_emit
Llinux_u8_four:
    movzx ecx, byte ptr [r12 + 3]
    and ecx, 3Fh
    movzx r8d, byte ptr [r12 + 2]
    and r8d, 3Fh
    shl r8d, 6
    or ecx, r8d
    movzx r8d, byte ptr [r12 + 1]
    and r8d, 3Fh
    shl r8d, 12
    or ecx, r8d
    and eax, 7
    shl eax, 18
    or eax, ecx
    mov r9d, 4
    jmp Llinux_u8_emit
Llinux_u8_ascii:
    mov word ptr [r13], ax
    add r13, 2
    inc r12
    jmp Llinux_u8_loop
Llinux_u8_emit:
    cmp eax, 0FFFFh
    ja Llinux_u8_surrogate
    mov word ptr [r13], ax
    add r13, 2
    jmp Llinux_u8_advance
Llinux_u8_surrogate:
    sub eax, 10000h
    mov ecx, eax
    shr ecx, 10
    add ecx, 0D800h
    mov word ptr [r13], cx
    and eax, 3FFh
    add eax, 0DC00h
    mov word ptr [r13 + 2], ax
    add r13, 4
Llinux_u8_advance:
    add r12, r9
    jmp Llinux_u8_loop
Llinux_u8_end:
    mov word ptr [r13], 0
    mov rax, rdi
    add rsp, 32
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
Llinux_u8_fail:
    xor eax, eax
    add rsp, 32
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
dll_utf8_to_utf16 ENDP

; char* dll_utf16_to_utf8(const wchar_t* w)
dll_utf16_to_utf8 PROC
    push rbx
    push rsi
    push rdi
    push r12
    push r13
    sub rsp, 32
    test rcx, rcx
    jne Llinux_u16_have_src
    lea rcx, [rip + Llinux_wide_empty]
Llinux_u16_have_src:
    mov rsi, rcx
    mov r12, rcx
    xor ebx, ebx
Llinux_u16_count:
    cmp word ptr [r12], 0
    je Llinux_u16_alloc
    add r12, 2
    inc rbx
    jmp Llinux_u16_count
Llinux_u16_alloc:
    lea rcx, [rbx + rbx * 2 + 1]
    call no_crt_alloc
    test rax, rax
    je Llinux_u16_fail
    mov rdi, rax
    mov r13, rax
    mov r12, rsi
Llinux_u16_loop:
    movzx eax, word ptr [r12]
    test eax, eax
    je Llinux_u16_end
    add r12, 2
    cmp eax, 0D800h
    jb Llinux_u16_encode
    cmp eax, 0DBFFh
    ja Llinux_u16_encode
    movzx ecx, word ptr [r12]
    cmp ecx, 0DC00h
    jb Llinux_u16_encode
    cmp ecx, 0DFFFh
    ja Llinux_u16_encode
    add r12, 2
    sub eax, 0D800h
    shl eax, 10
    sub ecx, 0DC00h
    add eax, ecx
    add eax, 10000h
Llinux_u16_encode:
    cmp eax, 7Fh
    ja Llinux_u16_two
    mov byte ptr [r13], al
    inc r13
    jmp Llinux_u16_loop
Llinux_u16_two:
    cmp eax, 7FFh
    ja Llinux_u16_three
    mov ecx, eax
    shr ecx, 6
    or ecx, 0C0h
    mov byte ptr [r13], cl
    and eax, 3Fh
    or eax, 80h
    mov byte ptr [r13 + 1], al
    add r13, 2
    jmp Llinux_u16_loop
Llinux_u16_three:
    cmp eax, 0FFFFh
    ja Llinux_u16_four
    mov ecx, eax
    shr ecx, 12
    or ecx, 0E0h
    mov byte ptr [r13], cl
    mov ecx, eax
    shr ecx, 6
    and ecx, 3Fh
    or ecx, 80h
    mov byte ptr [r13 + 1], cl
    and eax, 3Fh
    or eax, 80h
    mov byte ptr [r13 + 2], al
    add r13, 3
    jmp Llinux_u16_loop
Llinux_u16_four:
    mov ecx, eax
    shr ecx, 18
    or ecx, 0F0h
    mov byte ptr [r13], cl
    mov ecx, eax
    shr ecx, 12
    and ecx, 3Fh
    or ecx, 80h
    mov byte ptr [r13 + 1], cl
    mov ecx, eax
    shr ecx, 6
    and ecx, 3Fh
    or ecx, 80h
    mov byte ptr [r13 + 2], cl
    and eax, 3Fh
    or eax, 80h
    mov byte ptr [r13 + 3], al
    add r13, 4
    jmp Llinux_u16_loop
Llinux_u16_end:
    mov byte ptr [r13], 0
    mov rax, rdi
    add rsp, 32
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
Llinux_u16_fail:
    xor eax, eax
    add rsp, 32
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
dll_utf16_to_utf8 ENDP


; ------------------------------------------------------------
; ELF 进程入口
; ------------------------------------------------------------
; __declspec(noreturn) void startup(void)
; Linux 从 _start 式的裸入口进入：先对齐栈，再以 Windows x64 ABI 调 main。
startup PROC
    and rsp, -16
    sub rsp, 32
    call main
    mov rbx, rax
    call runtime_shutdown
    mov rcx, rbx
    call pcrn_os_exit
    add rsp, 32
    ret
startup ENDP

.data
Llinux_empty db 0
Llinux_wide_empty dw 0

.code

; ------------------------------------------------------------
; Linux 动态库装载 / 符号查找（dlopen / dlsym）
; ------------------------------------------------------------
; 入参沿用 both.asm 的 Windows x64 约定，调用 libc 前切换到 SysV。
pcrn_linux_dlopen PROC
    push rdi
    push rsi
    sub rsp, 168
    movaps xmmword ptr [rsp], xmm6
    movaps xmmword ptr [rsp + 16], xmm7
    movaps xmmword ptr [rsp + 32], xmm8
    movaps xmmword ptr [rsp + 48], xmm9
    movaps xmmword ptr [rsp + 64], xmm10
    movaps xmmword ptr [rsp + 80], xmm11
    movaps xmmword ptr [rsp + 96], xmm12
    movaps xmmword ptr [rsp + 112], xmm13
    movaps xmmword ptr [rsp + 128], xmm14
    movaps xmmword ptr [rsp + 144], xmm15
    mov rdi, rcx                ; SysV: const char* filename
    mov esi, 2                  ; RTLD_NOW
    call dlopen
    movaps xmm6, xmmword ptr [rsp]
    movaps xmm7, xmmword ptr [rsp + 16]
    movaps xmm8, xmmword ptr [rsp + 32]
    movaps xmm9, xmmword ptr [rsp + 48]
    movaps xmm10, xmmword ptr [rsp + 64]
    movaps xmm11, xmmword ptr [rsp + 80]
    movaps xmm12, xmmword ptr [rsp + 96]
    movaps xmm13, xmmword ptr [rsp + 112]
    movaps xmm14, xmmword ptr [rsp + 128]
    movaps xmm15, xmmword ptr [rsp + 144]
    add rsp, 168
    pop rsi
    pop rdi
    ret
pcrn_linux_dlopen ENDP

pcrn_linux_dlsym PROC
    push rdi
    push rsi
    sub rsp, 168
    movaps xmmword ptr [rsp], xmm6
    movaps xmmword ptr [rsp + 16], xmm7
    movaps xmmword ptr [rsp + 32], xmm8
    movaps xmmword ptr [rsp + 48], xmm9
    movaps xmmword ptr [rsp + 64], xmm10
    movaps xmmword ptr [rsp + 80], xmm11
    movaps xmmword ptr [rsp + 96], xmm12
    movaps xmmword ptr [rsp + 112], xmm13
    movaps xmmword ptr [rsp + 128], xmm14
    movaps xmmword ptr [rsp + 144], xmm15
    mov rdi, rcx                ; SysV: void* handle
    mov rsi, rdx                ; SysV: const char* symbol
    call dlsym
    movaps xmm6, xmmword ptr [rsp]
    movaps xmm7, xmmword ptr [rsp + 16]
    movaps xmm8, xmmword ptr [rsp + 32]
    movaps xmm9, xmmword ptr [rsp + 48]
    movaps xmm10, xmmword ptr [rsp + 64]
    movaps xmm11, xmmword ptr [rsp + 80]
    movaps xmm12, xmmword ptr [rsp + 96]
    movaps xmm13, xmmword ptr [rsp + 112]
    movaps xmm14, xmmword ptr [rsp + 128]
    movaps xmm15, xmmword ptr [rsp + 144]
    add rsp, 168
    pop rsi
    pop rdi
    ret
pcrn_linux_dlsym ENDP

; ------------------------------------------------------------
; SysV AMD64 动态调用分派
; ------------------------------------------------------------
; uint64_t pcrn_invoke_sysv(void* fn, uint64_t* slots, uint64_t types,
;                           int64_t nargs)
; types 每 2 位描述一个参数：0=整数/指针，1=float，2=double。
; 整数参数取 rdi/rsi/rdx/rcx/r8/r9，浮点参数独立取 xmm0..xmm7，
; 各类型超过寄存器数量的参数按出现顺序压到调用栈。
pcrn_invoke_sysv PROC
    push rbp
    mov rbp, rsp
    push rsi
    push rdi
    sub rsp, 480

    ; 0..127   : 超出寄存器的栈参数（最多 16 个 8 字节槽）
    ; 128..287 : 保存 Windows 非易失的 xmm6..xmm15
    ; 288..351 : 局部状态（fn/slots/types/nargs/各计数）
    ; 352..399 : 整数参数暂存（6 个）
    ; 400..463 : 浮点参数暂存（8 个）
    mov qword ptr [rsp + 288], rcx
    mov qword ptr [rsp + 296], rdx
    mov qword ptr [rsp + 304], r8
    mov qword ptr [rsp + 312], r9
    xor eax, eax
    mov dword ptr [rsp + 320], eax
    mov dword ptr [rsp + 324], eax
    mov dword ptr [rsp + 328], eax
    mov dword ptr [rsp + 332], eax
    mov qword ptr [rsp + 352], rax
    mov qword ptr [rsp + 360], rax
    mov qword ptr [rsp + 368], rax
    mov qword ptr [rsp + 376], rax
    mov qword ptr [rsp + 384], rax
    mov qword ptr [rsp + 392], rax
    mov qword ptr [rsp + 400], rax
    mov qword ptr [rsp + 408], rax
    mov qword ptr [rsp + 416], rax
    mov qword ptr [rsp + 424], rax
    mov qword ptr [rsp + 432], rax
    mov qword ptr [rsp + 440], rax
    mov qword ptr [rsp + 448], rax
    mov qword ptr [rsp + 456], rax

    movaps xmmword ptr [rsp + 128], xmm6
    movaps xmmword ptr [rsp + 144], xmm7
    movaps xmmword ptr [rsp + 160], xmm8
    movaps xmmword ptr [rsp + 176], xmm9
    movaps xmmword ptr [rsp + 192], xmm10
    movaps xmmword ptr [rsp + 208], xmm11
    movaps xmmword ptr [rsp + 224], xmm12
    movaps xmmword ptr [rsp + 240], xmm13
    movaps xmmword ptr [rsp + 256], xmm14
    movaps xmmword ptr [rsp + 272], xmm15

Llinux_invoke_loop:
    mov eax, dword ptr [rsp + 332]
    cmp rax, qword ptr [rsp + 312]
    jge Llinux_invoke_call
    mov r10, qword ptr [rsp + 296]
    mov r11, qword ptr [r10 + rax * 8]
    mov ecx, eax
    add ecx, ecx
    mov r10, qword ptr [rsp + 304]
    shr r10, cl
    and r10d, 3
    test r10d, r10d
    je Llinux_invoke_int

    ; float / double 参数
    mov edx, dword ptr [rsp + 324]
    cmp edx, 8
    jge Llinux_invoke_stack_arg
    mov qword ptr [rsp + rdx * 8 + 400], r11
    inc dword ptr [rsp + 324]
    jmp Llinux_invoke_next

Llinux_invoke_int:
    mov edx, dword ptr [rsp + 320]
    cmp edx, 6
    jge Llinux_invoke_stack_arg
    mov qword ptr [rsp + rdx * 8 + 352], r11
    inc dword ptr [rsp + 320]
    jmp Llinux_invoke_next

Llinux_invoke_stack_arg:
    mov edx, dword ptr [rsp + 328]
    mov qword ptr [rsp + rdx * 8], r11
    inc dword ptr [rsp + 328]

Llinux_invoke_next:
    inc dword ptr [rsp + 332]
    jmp Llinux_invoke_loop

Llinux_invoke_call:
    mov rdi, qword ptr [rsp + 352]
    mov rsi, qword ptr [rsp + 360]
    mov rdx, qword ptr [rsp + 368]
    mov rcx, qword ptr [rsp + 376]
    mov r8, qword ptr [rsp + 384]
    mov r9, qword ptr [rsp + 392]
    mov rax, qword ptr [rsp + 400]
    movq xmm0, rax
    mov rax, qword ptr [rsp + 408]
    movq xmm1, rax
    mov rax, qword ptr [rsp + 416]
    movq xmm2, rax
    mov rax, qword ptr [rsp + 424]
    movq xmm3, rax
    mov rax, qword ptr [rsp + 432]
    movq xmm4, rax
    mov rax, qword ptr [rsp + 440]
    movq xmm5, rax
    mov rax, qword ptr [rsp + 448]
    movq xmm6, rax
    mov rax, qword ptr [rsp + 456]
    movq xmm7, rax
    call qword ptr [rsp + 288]
    movsd qword ptr [rip + pcrn_xmm0_result], xmm0

    movaps xmm6, xmmword ptr [rsp + 128]
    movaps xmm7, xmmword ptr [rsp + 144]
    movaps xmm8, xmmword ptr [rsp + 160]
    movaps xmm9, xmmword ptr [rsp + 176]
    movaps xmm10, xmmword ptr [rsp + 192]
    movaps xmm11, xmmword ptr [rsp + 208]
    movaps xmm12, xmmword ptr [rsp + 224]
    movaps xmm13, xmmword ptr [rsp + 240]
    movaps xmm14, xmmword ptr [rsp + 256]
    movaps xmm15, xmmword ptr [rsp + 272]
    add rsp, 480
    pop rdi
    pop rsi
    pop rbp
    ret
pcrn_invoke_sysv ENDP


; ------------------------------------------------------------
; Linux 动态库调用（dlopen/dlsym + SysV AMD64 动态分派）
; ------------------------------------------------------------
; void runtime_dll_call(Value* dest, const char* spec, Value** args,
;                       int64_t nargs)
runtime_dll_call PROC
    sub rsp, 3400
    mov qword ptr [rsp + 3392], r9
    mov qword ptr [rsp + 3384], r8
    mov qword ptr [rsp + 3376], rdx
    mov qword ptr [rsp + 3368], rcx
    mov rax, qword ptr [rsp + 3376]
    mov qword ptr [rsp + 2936], rax
    lea rcx, [rsp + 3108]
    mov edx, 260
    lea r8, [rsp + 2936]
    mov r9d, 124
    mov dword ptr [rsp + 32], 124
    call dll_copy_name
    mov rax, qword ptr [rsp + 2936]
    movsx eax, byte ptr [rax]
    cmp eax, 124
    jne Llinux_dll_BB211_2
    mov rax, qword ptr [rsp + 2936]
    add rax, 1
    mov qword ptr [rsp + 2936], rax
Llinux_dll_BB211_2:
    lea rcx, [rsp + 2980]
    mov edx, 128
    lea r8, [rsp + 2936]
    mov r9d, 124
    mov dword ptr [rsp + 32], 124
    call dll_copy_name
    mov rax, qword ptr [rsp + 2936]
    movsx eax, byte ptr [rax]
    cmp eax, 124
    jne Llinux_dll_BB211_4
    mov rax, qword ptr [rsp + 2936]
    add rax, 1
    mov qword ptr [rsp + 2936], rax
Llinux_dll_BB211_4:
    lea rcx, [rsp + 2948]
    mov edx, 32
    lea r8, [rsp + 2936]
    mov r9d, 124
    mov dword ptr [rsp + 32], 124
    call dll_copy_name
    mov rax, qword ptr [rsp + 2936]
    movsx eax, byte ptr [rax]
    cmp eax, 124
    jne Llinux_dll_BB211_6
    mov rax, qword ptr [rsp + 2936]
    add rax, 1
    mov qword ptr [rsp + 2936], rax
Llinux_dll_BB211_6:
    mov dword ptr [rsp + 2356], 0
Llinux_dll_BB211_7:
    mov rax, qword ptr [rsp + 2936]
    movsx ecx, byte ptr [rax]
    xor eax, eax
    cmp ecx, 0
    mov byte ptr [rsp + 87], al
    je Llinux_dll_BB211_9
    cmp dword ptr [rsp + 2356], 16
    setl al
    mov byte ptr [rsp + 87], al
Llinux_dll_BB211_9:
    mov al, byte ptr [rsp + 87]
    test al, 1
    jne Llinux_dll_BB211_10
    jmp Llinux_dll_BB211_23
Llinux_dll_BB211_10:
    movsxd rax, dword ptr [rsp + 2356]
    lea rcx, [rsp + 2424]
    shl rax, 5
    add rcx, rax
    mov edx, 32
    lea r8, [rsp + 2936]
    mov r9d, 58
    mov dword ptr [rsp + 32], 59
    call dll_copy_name
    movsxd rax, dword ptr [rsp + 2356]
    mov dword ptr [rsp + 4*rax + 2360], 0
    mov rax, qword ptr [rsp + 2936]
    movsx eax, byte ptr [rax]
    cmp eax, 58
    jne Llinux_dll_BB211_20
    mov rax, qword ptr [rsp + 2936]
    add rax, 1
    mov qword ptr [rsp + 2936], rax
    lea rcx, [rsp + 2340]
    mov edx, 16
    lea r8, [rsp + 2936]
    mov r9d, 59
    mov dword ptr [rsp + 32], 124
    call dll_copy_name
    lea rcx, [rsp + 2340]
    lea rdx, [rip + Llinux_dll_str_07]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_13
    movsxd rax, dword ptr [rsp + 2356]
    mov dword ptr [rsp + 4*rax + 2360], 1
    jmp Llinux_dll_BB211_19
Llinux_dll_BB211_13:
    lea rcx, [rsp + 2340]
    lea rdx, [rip + Llinux_dll_str_01]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_15
    movsxd rax, dword ptr [rsp + 2356]
    mov dword ptr [rsp + 4*rax + 2360], 2
    jmp Llinux_dll_BB211_18
Llinux_dll_BB211_15:
    lea rcx, [rsp + 2340]
    lea rdx, [rip + Llinux_dll_str_05]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_17
    movsxd rax, dword ptr [rsp + 2356]
    mov dword ptr [rsp + 4*rax + 2360], 3
Llinux_dll_BB211_17:
    jmp Llinux_dll_BB211_18
Llinux_dll_BB211_18:
    jmp Llinux_dll_BB211_19
Llinux_dll_BB211_19:
    jmp Llinux_dll_BB211_20
Llinux_dll_BB211_20:
    mov eax, dword ptr [rsp + 2356]
    add eax, 1
    mov dword ptr [rsp + 2356], eax
    mov rax, qword ptr [rsp + 2936]
    movsx eax, byte ptr [rax]
    cmp eax, 59
    jne Llinux_dll_BB211_22
    mov rax, qword ptr [rsp + 2936]
    add rax, 1
    mov qword ptr [rsp + 2936], rax
Llinux_dll_BB211_22:
    jmp Llinux_dll_BB211_7
Llinux_dll_BB211_23:
    mov rax, qword ptr [rsp + 3392]
    movsxd rcx, dword ptr [rsp + 2356]
    cmp rax, rcx
    je Llinux_dll_BB211_25
    lea rcx, [rip + Llinux_dll_str_15]
    call runtime_raise_error
Llinux_dll_BB211_25:
    lea rcx, [rsp + 3108]
    call pcrn_linux_dlopen
    mov qword ptr [rsp + 2328], rax
    lea rdx, [rsp + 2980]
    mov rcx, qword ptr [rsp + 2328]
    call pcrn_linux_dlsym
    mov qword ptr [rsp + 2320], rax
    cmp qword ptr [rsp + 2320], 0
    jne Llinux_dll_BB211_33
    lea rax, [rip + Llinux_dll_str_16]
    mov qword ptr [rsp + 2056], rax
    lea rax, [rsp + 2064]
    mov qword ptr [rsp + 2048], rax
Llinux_dll_BB211_27:
    mov rax, qword ptr [rsp + 2056]
    cmp byte ptr [rax], 0
    je Llinux_dll_BB211_29
    mov rax, qword ptr [rsp + 2056]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 2056], rcx
    mov cl, byte ptr [rax]
    mov rax, qword ptr [rsp + 2048]
    mov rdx, rax
    add rdx, 1
    mov qword ptr [rsp + 2048], rdx
    mov byte ptr [rax], cl
    jmp Llinux_dll_BB211_27
Llinux_dll_BB211_29:
    lea rax, [rsp + 2980]
    mov qword ptr [rsp + 2936], rax
Llinux_dll_BB211_30:
    mov rax, qword ptr [rsp + 2936]
    cmp byte ptr [rax], 0
    je Llinux_dll_BB211_32
    mov rax, qword ptr [rsp + 2936]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 2936], rcx
    mov cl, byte ptr [rax]
    mov rax, qword ptr [rsp + 2048]
    mov rdx, rax
    add rdx, 1
    mov qword ptr [rsp + 2048], rdx
    mov byte ptr [rax], cl
    jmp Llinux_dll_BB211_30
Llinux_dll_BB211_32:
    mov rax, qword ptr [rsp + 2048]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 2048], rcx
    mov byte ptr [rax], 39
    mov rax, qword ptr [rsp + 2048]
    mov byte ptr [rax], 0
    lea rcx, [rsp + 2064]
    call runtime_raise_error
    jmp Llinux_dll_BB211_167
Llinux_dll_BB211_33:
    mov qword ptr [rsp + 1784], 0
    mov dword ptr [rsp + 884], 0
    mov dword ptr [rsp + 364], 0
    mov dword ptr [rsp + 360], 0
Llinux_dll_BB211_34:
    mov eax, dword ptr [rsp + 360]
    cmp eax, dword ptr [rsp + 2356]
    jge Llinux_dll_BB211_124
    movsxd rcx, dword ptr [rsp + 360]
    lea rax, [rsp + 2424]
    shl rcx, 5
    add rax, rcx
    mov qword ptr [rsp + 352], rax
    movsxd rax, dword ptr [rsp + 360]
    mov eax, dword ptr [rsp + 4*rax + 2360]
    mov dword ptr [rsp + 348], eax
    mov rax, qword ptr [rsp + 3384]
    movsxd rcx, dword ptr [rsp + 360]
    mov rax, qword ptr [rax + 8*rcx]
    mov qword ptr [rsp + 336], rax
    mov rcx, qword ptr [rsp + 352]
    call dll_find_layout
    mov qword ptr [rsp + 328], rax
    cmp qword ptr [rsp + 328], 0
    jne Llinux_dll_BB211_53
    mov dword ptr [rsp + 324], 0
    mov dword ptr [rsp + 320], 0
Llinux_dll_BB211_37:
    movsxd rcx, dword ptr [rsp + 320]
    lea rax, [rip + Llinux_dll_base_types]
    cmp qword ptr [rax + 8*rcx], 0
    je Llinux_dll_BB211_42
    movsxd rcx, dword ptr [rsp + 320]
    lea rax, [rip + Llinux_dll_base_types]
    mov rdx, qword ptr [rax + 8*rcx]
    mov rcx, qword ptr [rsp + 352]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_40
    mov dword ptr [rsp + 324], 1
    jmp Llinux_dll_BB211_42
Llinux_dll_BB211_40:
    jmp Llinux_dll_BB211_41
Llinux_dll_BB211_41:
    mov eax, dword ptr [rsp + 320]
    add eax, 1
    mov dword ptr [rsp + 320], eax
    jmp Llinux_dll_BB211_37
Llinux_dll_BB211_42:
    cmp dword ptr [rsp + 324], 0
    jne Llinux_dll_BB211_52
    lea rax, [rip + Llinux_dll_str_17]
    mov qword ptr [rsp + 184], rax
    lea rax, [rsp + 192]
    mov qword ptr [rsp + 176], rax
Llinux_dll_BB211_44:
    mov rax, qword ptr [rsp + 184]
    cmp byte ptr [rax], 0
    je Llinux_dll_BB211_46
    mov rax, qword ptr [rsp + 184]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 184], rcx
    mov cl, byte ptr [rax]
    mov rax, qword ptr [rsp + 176]
    mov rdx, rax
    add rdx, 1
    mov qword ptr [rsp + 176], rdx
    mov byte ptr [rax], cl
    jmp Llinux_dll_BB211_44
Llinux_dll_BB211_46:
    mov rax, qword ptr [rsp + 352]
    mov qword ptr [rsp + 168], rax
Llinux_dll_BB211_47:
    mov rax, qword ptr [rsp + 168]
    movsx ecx, byte ptr [rax]
    xor eax, eax
    cmp ecx, 0
    mov byte ptr [rsp + 86], al
    je Llinux_dll_BB211_49
    mov rax, qword ptr [rsp + 176]
    lea rcx, [rsp + 192]
    add rcx, 110
    cmp rax, rcx
    setb al
    mov byte ptr [rsp + 86], al
Llinux_dll_BB211_49:
    mov al, byte ptr [rsp + 86]
    test al, 1
    jne Llinux_dll_BB211_50
    jmp Llinux_dll_BB211_51
Llinux_dll_BB211_50:
    mov rax, qword ptr [rsp + 168]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 168], rcx
    mov cl, byte ptr [rax]
    mov rax, qword ptr [rsp + 176]
    mov rdx, rax
    add rdx, 1
    mov qword ptr [rsp + 176], rdx
    mov byte ptr [rax], cl
    jmp Llinux_dll_BB211_47
Llinux_dll_BB211_51:
    mov rax, qword ptr [rsp + 176]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 176], rcx
    mov byte ptr [rax], 39
    mov rax, qword ptr [rsp + 176]
    mov byte ptr [rax], 0
    lea rcx, [rsp + 192]
    call runtime_raise_error
    jmp Llinux_dll_BB211_167
Llinux_dll_BB211_52:
    jmp Llinux_dll_BB211_53
Llinux_dll_BB211_53:
    cmp qword ptr [rsp + 328], 0
    je Llinux_dll_BB211_83
    cmp dword ptr [rsp + 348], 3
    jne Llinux_dll_BB211_59
    mov rax, qword ptr [rsp + 328]
    cmp dword ptr [rax + 2500], 0
    jle Llinux_dll_BB211_57
    mov rax, qword ptr [rsp + 328]
    mov eax, dword ptr [rax + 2500]
    mov dword ptr [rsp + 80], eax
    jmp Llinux_dll_BB211_58
Llinux_dll_BB211_57:
    mov eax, 1
    mov dword ptr [rsp + 80], eax
    jmp Llinux_dll_BB211_58
Llinux_dll_BB211_58:
    mov eax, dword ptr [rsp + 80]
    movsxd rcx, eax
    call no_crt_alloc
    mov qword ptr [rsp + 160], rax
    mov rax, qword ptr [rsp + 328]
    movsxd r8, dword ptr [rax + 2500]
    mov rcx, qword ptr [rsp + 160]
    xor edx, edx
    call memset
    jmp Llinux_dll_BB211_63
Llinux_dll_BB211_59:
    mov rdx, qword ptr [rsp + 336]
    mov rcx, qword ptr [rsp + 328]
    call dll_fill_struct
    mov qword ptr [rsp + 160], rax
    cmp qword ptr [rsp + 160], 0
    je Llinux_dll_BB211_62
    mov rcx, qword ptr [rsp + 352]
    lea rdx, [rip + Llinux_dll_str_18]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_62
    mov r9, qword ptr [rsp + 352]
    mov rdx, qword ptr [rsp + 160]
    mov rcx, qword ptr [rsp + 328]
    lea r8, [rip + Llinux_dll_str_14]
    call dll_check_nonnull
Llinux_dll_BB211_62:
    jmp Llinux_dll_BB211_63
Llinux_dll_BB211_63:
    mov rcx, qword ptr [rsp + 160]
    mov eax, dword ptr [rsp + 364]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 364], edx
    cdqe
    mov qword ptr [rsp + 8*rax + 368], rcx
    cmp dword ptr [rsp + 348], 0
    jne Llinux_dll_BB211_78
    mov rax, qword ptr [rsp + 328]
    cmp dword ptr [rax + 2500], 1
    je Llinux_dll_BB211_68
    mov rax, qword ptr [rsp + 328]
    cmp dword ptr [rax + 2500], 2
    je Llinux_dll_BB211_68
    mov rax, qword ptr [rsp + 328]
    cmp dword ptr [rax + 2500], 4
    je Llinux_dll_BB211_68
    mov rax, qword ptr [rsp + 328]
    cmp dword ptr [rax + 2500], 8
    jne Llinux_dll_BB211_78
Llinux_dll_BB211_68:
    mov rax, qword ptr [rsp + 328]
    cmp dword ptr [rax + 2500], 1
    jne Llinux_dll_BB211_70
    mov rax, qword ptr [rsp + 160]
    movzx eax, byte ptr [rax]
    mov ecx, eax
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
    jmp Llinux_dll_BB211_77
Llinux_dll_BB211_70:
    mov rax, qword ptr [rsp + 328]
    cmp dword ptr [rax + 2500], 2
    jne Llinux_dll_BB211_72
    mov rax, qword ptr [rsp + 160]
    movzx eax, word ptr [rax]
    mov ecx, eax
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
    jmp Llinux_dll_BB211_76
Llinux_dll_BB211_72:
    mov rax, qword ptr [rsp + 328]
    cmp dword ptr [rax + 2500], 4
    jne Llinux_dll_BB211_74
    mov rax, qword ptr [rsp + 160]
    mov eax, dword ptr [rax]
    mov ecx, eax
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
    jmp Llinux_dll_BB211_75
Llinux_dll_BB211_74:
    mov rax, qword ptr [rsp + 160]
    mov rcx, qword ptr [rax]
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
Llinux_dll_BB211_75:
    jmp Llinux_dll_BB211_76
Llinux_dll_BB211_76:
    jmp Llinux_dll_BB211_77
Llinux_dll_BB211_77:
    jmp Llinux_dll_BB211_79
Llinux_dll_BB211_78:
    mov rcx, qword ptr [rsp + 160]
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
Llinux_dll_BB211_79:
    cmp dword ptr [rsp + 348], 1
    je Llinux_dll_BB211_81
    cmp dword ptr [rsp + 348], 3
    jne Llinux_dll_BB211_82
Llinux_dll_BB211_81:
    mov rcx, qword ptr [rsp + 160]
    movsxd rax, dword ptr [rsp + 884]
    mov qword ptr [rsp + 8*rax + 1528], rcx
    mov rcx, qword ptr [rsp + 336]
    movsxd rax, dword ptr [rsp + 884]
    mov qword ptr [rsp + 8*rax + 1272], rcx
    mov ecx, dword ptr [rsp + 348]
    movsxd rax, dword ptr [rsp + 884]
    mov dword ptr [rsp + 4*rax + 1144], ecx
    mov rcx, qword ptr [rsp + 328]
    movsxd rax, dword ptr [rsp + 884]
    mov qword ptr [rsp + 8*rax + 888], rcx
    mov eax, dword ptr [rsp + 884]
    add eax, 1
    mov dword ptr [rsp + 884], eax
Llinux_dll_BB211_82:
    mov eax, dword ptr [rsp + 360]
    shl eax
    mov eax, eax
    mov ecx, eax
    xor eax, eax
    shl rax, cl
    or rax, qword ptr [rsp + 1784]
    mov qword ptr [rsp + 1784], rax
    jmp Llinux_dll_BB211_122
Llinux_dll_BB211_83:
    mov rcx, qword ptr [rsp + 352]
    lea rdx, [rip + Llinux_dll_str_12]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_85
    mov rcx, qword ptr [rsp + 336]
    call dll_to_double
    cvtsd2ss xmm0, xmm0
    movss dword ptr [rsp + 156], xmm0
    lea rcx, [rsp + 152]
    lea rdx, [rsp + 156]
    mov r8d, 4
    call memcpy
    mov eax, dword ptr [rsp + 152]
    mov ecx, eax
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
    mov eax, dword ptr [rsp + 360]
    shl eax
    mov eax, eax
    mov ecx, eax
    mov eax, 1
    shl rax, cl
    or rax, qword ptr [rsp + 1784]
    mov qword ptr [rsp + 1784], rax
    jmp Llinux_dll_BB211_121
Llinux_dll_BB211_85:
    mov rcx, qword ptr [rsp + 352]
    lea rdx, [rip + Llinux_dll_str_13]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_87
    mov rcx, qword ptr [rsp + 336]
    call dll_to_double
    movsd qword ptr [rsp + 144], xmm0
    movsxd rax, dword ptr [rsp + 360]
    lea rcx, [rsp + 1792]
    shl rax, 3
    add rcx, rax
    lea rdx, [rsp + 144]
    mov r8d, 8
    call memcpy
    mov eax, dword ptr [rsp + 360]
    shl eax
    mov eax, eax
    mov ecx, eax
    mov eax, 2
    shl rax, cl
    or rax, qword ptr [rsp + 1784]
    mov qword ptr [rsp + 1784], rax
    jmp Llinux_dll_BB211_120
Llinux_dll_BB211_87:
    mov rcx, qword ptr [rsp + 352]
    lea rdx, [rip + Llinux_dll_str_06]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_93
    cmp qword ptr [rsp + 336], 0
    je Llinux_dll_BB211_91
    mov rax, qword ptr [rsp + 336]
    cmp qword ptr [rax], 2
    jne Llinux_dll_BB211_91
    mov rax, qword ptr [rsp + 336]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 72], rax
    jmp Llinux_dll_BB211_92
Llinux_dll_BB211_91:
    lea rax, [rip + Llinux_dll_str_00]
    mov qword ptr [rsp + 72], rax
    jmp Llinux_dll_BB211_92
Llinux_dll_BB211_92:
    mov rcx, qword ptr [rsp + 72]
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
    jmp Llinux_dll_BB211_119
Llinux_dll_BB211_93:
    mov rcx, qword ptr [rsp + 352]
    lea rdx, [rip + Llinux_dll_str_10]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_103
    cmp qword ptr [rsp + 336], 0
    je Llinux_dll_BB211_97
    mov rax, qword ptr [rsp + 336]
    cmp qword ptr [rax], 26
    jne Llinux_dll_BB211_97
    mov rax, qword ptr [rsp + 336]
    mov rcx, qword ptr [rax + 8]
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
    jmp Llinux_dll_BB211_102
Llinux_dll_BB211_97:
    cmp qword ptr [rsp + 336], 0
    je Llinux_dll_BB211_100
    mov rax, qword ptr [rsp + 336]
    cmp qword ptr [rax], 2
    jne Llinux_dll_BB211_100
    mov rax, qword ptr [rsp + 336]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 64], rax
    jmp Llinux_dll_BB211_101
Llinux_dll_BB211_100:
    lea rax, [rip + Llinux_dll_str_00]
    mov qword ptr [rsp + 64], rax
    jmp Llinux_dll_BB211_101
Llinux_dll_BB211_101:
    mov rcx, qword ptr [rsp + 64]
    call dll_utf8_to_utf16
    mov qword ptr [rsp + 136], rax
    mov rcx, qword ptr [rsp + 136]
    mov eax, dword ptr [rsp + 364]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 364], edx
    cdqe
    mov qword ptr [rsp + 8*rax + 368], rcx
    mov rcx, qword ptr [rsp + 136]
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
Llinux_dll_BB211_102:
    jmp Llinux_dll_BB211_118
Llinux_dll_BB211_103:
    mov rcx, qword ptr [rsp + 352]
    lea rdx, [rip + Llinux_dll_str_11]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_113
    cmp qword ptr [rsp + 336], 0
    je Llinux_dll_BB211_107
    mov rax, qword ptr [rsp + 336]
    cmp qword ptr [rax], 0
    jne Llinux_dll_BB211_107
    mov rax, qword ptr [rsp + 336]
    mov rcx, qword ptr [rax + 8]
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
    jmp Llinux_dll_BB211_112
Llinux_dll_BB211_107:
    cmp qword ptr [rsp + 336], 0
    je Llinux_dll_BB211_110
    mov rax, qword ptr [rsp + 336]
    cmp qword ptr [rax], 2
    jne Llinux_dll_BB211_110
    mov rax, qword ptr [rsp + 336]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 56], rax
    jmp Llinux_dll_BB211_111
Llinux_dll_BB211_110:
    lea rax, [rip + Llinux_dll_str_00]
    mov qword ptr [rsp + 56], rax
    jmp Llinux_dll_BB211_111
Llinux_dll_BB211_111:
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 128], rax
    mov rcx, qword ptr [rsp + 128]
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
Llinux_dll_BB211_112:
    jmp Llinux_dll_BB211_117
Llinux_dll_BB211_113:
    mov rcx, qword ptr [rsp + 352]
    lea rdx, [rip + Llinux_dll_str_07]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_115
    mov rcx, qword ptr [rsp + 336]
    call dll_to_int
    mov rcx, rax
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
    jmp Llinux_dll_BB211_116
Llinux_dll_BB211_115:
    mov rcx, qword ptr [rsp + 336]
    call dll_to_int
    mov rcx, rax
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
Llinux_dll_BB211_116:
    jmp Llinux_dll_BB211_117
Llinux_dll_BB211_117:
    jmp Llinux_dll_BB211_118
Llinux_dll_BB211_118:
    jmp Llinux_dll_BB211_119
Llinux_dll_BB211_119:
    jmp Llinux_dll_BB211_120
Llinux_dll_BB211_120:
    jmp Llinux_dll_BB211_121
Llinux_dll_BB211_121:
    jmp Llinux_dll_BB211_122
Llinux_dll_BB211_122:
    jmp Llinux_dll_BB211_123
Llinux_dll_BB211_123:
    mov eax, dword ptr [rsp + 360]
    add eax, 1
    mov dword ptr [rsp + 360], eax
    jmp Llinux_dll_BB211_34
Llinux_dll_BB211_124:
    movsxd r9, dword ptr [rsp + 2356]
    mov r8, qword ptr [rsp + 1784]
    lea rdx, [rsp + 1792]
    mov rcx, qword ptr [rsp + 2320]
    call pcrn_invoke_sysv
    mov qword ptr [rsp + 120], rax
    mov dword ptr [rsp + 116], 0
Llinux_dll_BB211_125:
    mov eax, dword ptr [rsp + 116]
    cmp eax, dword ptr [rsp + 884]
    jge Llinux_dll_BB211_131
    movsxd rax, dword ptr [rsp + 116]
    cmp qword ptr [rsp + 8*rax + 1272], 0
    je Llinux_dll_BB211_129
    movsxd rax, dword ptr [rsp + 116]
    mov rax, qword ptr [rsp + 8*rax + 1272]
    cmp qword ptr [rax], 6
    jne Llinux_dll_BB211_129
    movsxd rax, dword ptr [rsp + 116]
    mov r8, qword ptr [rsp + 8*rax + 1272]
    movsxd rax, dword ptr [rsp + 116]
    mov rdx, qword ptr [rsp + 8*rax + 1528]
    movsxd rax, dword ptr [rsp + 116]
    mov rcx, qword ptr [rsp + 8*rax + 888]
    call dll_read_struct
Llinux_dll_BB211_129:
    jmp Llinux_dll_BB211_130
Llinux_dll_BB211_130:
    mov eax, dword ptr [rsp + 116]
    add eax, 1
    mov dword ptr [rsp + 116], eax
    jmp Llinux_dll_BB211_125
Llinux_dll_BB211_131:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Llinux_dll_str_08]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_133
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], 0
    jmp Llinux_dll_BB211_167
Llinux_dll_BB211_133:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Llinux_dll_str_09]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_135
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 19
    mov rax, qword ptr [rsp + 120]
    cmp eax, 0
    setne al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], rcx
    jmp Llinux_dll_BB211_166
Llinux_dll_BB211_135:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Llinux_dll_str_03]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_137
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 22
    mov rax, qword ptr [rsp + 120]
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], rcx
    jmp Llinux_dll_BB211_165
Llinux_dll_BB211_137:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Llinux_dll_str_02]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_139
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 20
    mov rcx, qword ptr [rsp + 120]
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], rcx
    jmp Llinux_dll_BB211_164
Llinux_dll_BB211_139:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Llinux_dll_str_04]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_141
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 0
    mov rcx, qword ptr [rsp + 120]
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], rcx
    jmp Llinux_dll_BB211_163
Llinux_dll_BB211_141:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Llinux_dll_str_12]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_143
    mov rax, qword ptr [rip + pcrn_xmm0_result]
    mov dword ptr [rsp + 108], eax
    lea rcx, [rsp + 112]
    lea rdx, [rsp + 108]
    mov r8d, 4
    call memcpy
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 1
    movss xmm0, dword ptr [rsp + 112]
    cvtss2sd xmm0, xmm0
    mov rax, qword ptr [rsp + 3368]
    movsd qword ptr [rax + 8], xmm0
    jmp Llinux_dll_BB211_162
Llinux_dll_BB211_143:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Llinux_dll_str_13]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_145
    lea rcx, [rsp + 96]
    lea rdx, [rip + pcrn_xmm0_result]
    mov r8d, 8
    call memcpy
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 21
    movsd xmm0, qword ptr [rsp + 96]
    mov rax, qword ptr [rsp + 3368]
    movsd qword ptr [rax + 8], xmm0
    jmp Llinux_dll_BB211_161
Llinux_dll_BB211_145:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Llinux_dll_str_06]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_150
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 2
    cmp qword ptr [rsp + 120], 0
    je Llinux_dll_BB211_148
    mov rax, qword ptr [rsp + 120]
    mov qword ptr [rsp + 48], rax
    jmp Llinux_dll_BB211_149
Llinux_dll_BB211_148:
    lea rax, [rip + Llinux_dll_str_00]
    mov qword ptr [rsp + 48], rax
    jmp Llinux_dll_BB211_149
Llinux_dll_BB211_149:
    mov rcx, qword ptr [rsp + 48]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], rcx
    jmp Llinux_dll_BB211_160
Llinux_dll_BB211_150:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Llinux_dll_str_11]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_155
    mov rax, qword ptr [rsp + 120]
    mov qword ptr [rsp + 88], rax
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 2
    cmp qword ptr [rsp + 88], 0
    je Llinux_dll_BB211_153
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rsp + 40], rax
    jmp Llinux_dll_BB211_154
Llinux_dll_BB211_153:
    lea rax, [rip + Llinux_dll_str_00]
    mov qword ptr [rsp + 40], rax
    jmp Llinux_dll_BB211_154
Llinux_dll_BB211_154:
    mov rcx, qword ptr [rsp + 40]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], rcx
    jmp Llinux_dll_BB211_159
Llinux_dll_BB211_155:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Llinux_dll_str_07]
    call my_strcmp
    cmp eax, 0
    jne Llinux_dll_BB211_157
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 0
    mov rcx, qword ptr [rsp + 120]
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], rcx
    jmp Llinux_dll_BB211_158
Llinux_dll_BB211_157:
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], 0
Llinux_dll_BB211_158:
    jmp Llinux_dll_BB211_159
Llinux_dll_BB211_159:
    jmp Llinux_dll_BB211_160
Llinux_dll_BB211_160:
    jmp Llinux_dll_BB211_161
Llinux_dll_BB211_161:
    jmp Llinux_dll_BB211_162
Llinux_dll_BB211_162:
    jmp Llinux_dll_BB211_163
Llinux_dll_BB211_163:
    jmp Llinux_dll_BB211_164
Llinux_dll_BB211_164:
    jmp Llinux_dll_BB211_165
Llinux_dll_BB211_165:
    jmp Llinux_dll_BB211_166
Llinux_dll_BB211_166:
    jmp Llinux_dll_BB211_167
Llinux_dll_BB211_167:
    add rsp, 3400
    ret
    .def dll_fill_struct;
    .scl 3;
    .type 32;
    .endef
    .p2align 4
runtime_dll_call ENDP

.data
Llinux_dll_str_00:
    db 0
Llinux_dll_str_01:
    db 105,110,0
Llinux_dll_str_02:
    db 105,54,52,0
Llinux_dll_str_03:
    db 105,51,50,0
Llinux_dll_str_04:
    db 105,110,116,0
Llinux_dll_str_05:
    db 111,117,116,0
Llinux_dll_str_06:
    db 115,116,114,0
Llinux_dll_str_07:
    db 112,116,114,0
Llinux_dll_str_08:
    db 110,111,110,101,0
Llinux_dll_str_09:
    db 98,111,111,108,0
Llinux_dll_str_10:
    db 119,115,116,114,0
Llinux_dll_str_11:
    db 99,115,116,114,0
Llinux_dll_str_12:
    db 102,108,111,97,116,0
Llinux_dll_str_13:
    db 100,111,117,98,108,101,0
Llinux_dll_str_14:
    db 108,112,115,116,114,70,105,108,101,0
Llinux_dll_str_15:
    db 84,121,112,101,69,114,114,111,114,58,32,68,76,76,32,97,114,103,117,109,101,110,116,32,99,111,117,110,116,32,109,105
    db 115,109,97,116,99,104,0
Llinux_dll_str_16:
    db 65,116,116,114,105,98,117,116,101,69,114,114,111,114,58,32,68,76,76,32,102,117,110,99,116,105,111,110,32,110,111,116
    db 32,102,111,117,110,100,32,39,0
Llinux_dll_str_17:
    db 84,121,112,101,69,114,114,111,114,58,32,100,108,108,32,97,114,103,117,109,101,110,116,32,116,121,112,101,32,105,115,32
    db 110,111,116,32,97,32,114,101,103,105,115,116,101,114,101,100,32,115,116,114,117,99,116,58,32,39,0
Llinux_dll_str_18:
    db 79,80,69,78,70,73,76,69,78,65,77,69,87,0
ALIGN 16
Llinux_dll_base_types:
    dq Llinux_dll_str_09
    dq Llinux_dll_str_03
    dq Llinux_dll_str_02
    dq Llinux_dll_str_04
    dq Llinux_dll_str_12
    dq Llinux_dll_str_13
    dq Llinux_dll_str_06
    dq Llinux_dll_str_10
    dq Llinux_dll_str_11
    dq Llinux_dll_str_07
    dq 0
