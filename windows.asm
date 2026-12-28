; windows.asm - pcrn runtime: Win32 / ucrtbase platform layer
;
; 本文件只包含依赖 Windows 内核/系统 DLL 的代码：
;   - VirtualAlloc / VirtualFree、GetStdHandle / ReadFile / WriteFile、
;     WriteConsoleW / GetConsoleMode，以及 ExitProcess；
;   - ucrtbase 的 _gcvt / strtod / sqrt 动态导入；
;   - LoadLibraryW / GetProcAddress 与 dll_import 的调用桥。
; 平台无关的值系统、BigInt、字符串、容器和异常在 both.asm。
; 公共运行时按 Windows x64 ABI 调用平台层（rcx/rdx/r8/r9）。

EXTERN ExitProcess:PROC
EXTERN GetConsoleMode:PROC
EXTERN GetProcAddress:PROC
EXTERN GetStdHandle:PROC
EXTERN LoadLibraryA:PROC
EXTERN LoadLibraryW:PROC
EXTERN Lstr_0001:QWORD
EXTERN Lstr_0028:QWORD
EXTERN Lstr_0029:QWORD
EXTERN Lstr_0032:QWORD
EXTERN Lstr_0040:QWORD
EXTERN Lstr_0041:QWORD
EXTERN Lstr_0043:QWORD
EXTERN Lstr_0045:QWORD
EXTERN Lstr_0048:QWORD
EXTERN Lstr_0055:QWORD
EXTERN Lstr_0065:QWORD
EXTERN Lstr_0073:QWORD
EXTERN MultiByteToWideChar:PROC
EXTERN ReadFile:PROC
EXTERN VirtualAlloc:PROC
EXTERN VirtualFree:PROC
EXTERN WideCharToMultiByte:PROC
EXTERN WriteConsoleW:PROC
EXTERN WriteFile:PROC
EXTERN dll_check_nonnull:PROC
EXTERN dll_copy_name:PROC
EXTERN dll_fill_struct:PROC
EXTERN dll_find_layout:PROC
EXTERN dll_read_struct:PROC
EXTERN dll_to_double:PROC
EXTERN dll_to_int:PROC
EXTERN g_gcvt:QWORD
EXTERN g_sqrt_fn:QWORD
EXTERN g_strtod:QWORD
EXTERN main:PROC
EXTERN memcpy:PROC
EXTERN memset:PROC
EXTERN my_strcmp:PROC
EXTERN my_strdup:PROC
EXTERN no_crt_alloc:PROC
EXTERN pcrn_xmm0_result:QWORD
EXTERN runtime_raise_error:PROC
EXTERN runtime_shutdown:PROC

; ============================================================
; windows.asm — Win32 kernel32 / ucrtbase 平台层
;
; 这里只放真正依赖 Windows 的代码：
;   * VirtualAlloc / VirtualFree 内存管理
;   * 标准输入输出（控制台走 WriteConsoleW，重定向走 WriteFile）
;   * ucrtbase 的 _gcvt / strtod / sqrt 导入
;   * 进程入口与 ExitProcess
; 值系统、BigInt、字符串、容器、异常等公共代码在 both.asm。
; ============================================================

.code

; void* pcrn_os_alloc(int64_t size)
pcrn_os_alloc PROC
    mov rdx, rcx
    xor ecx, ecx
    mov r8d, 3000h          ; MEM_COMMIT | MEM_RESERVE
    mov r9d, 4              ; PAGE_READWRITE
    sub rsp, 40
    call VirtualAlloc
    add rsp, 40
    ret
pcrn_os_alloc ENDP

; void pcrn_os_free(void* p)
pcrn_os_free PROC
    test rcx, rcx
    je Lwin_free_done
    sub rsp, 40
    xor edx, edx
    mov r8d, 8000h          ; MEM_RELEASE
    call VirtualFree
    add rsp, 40
Lwin_free_done:
    ret
pcrn_os_free ENDP

; __declspec(noreturn) void pcrn_os_exit(int64_t code)
pcrn_os_exit PROC
    sub rsp, 40
    call ExitProcess
    add rsp, 40
    ret
pcrn_os_exit ENDP

; int pcrn_os_load_ucrt(void)
; 装载 ucrtbase.dll 并填充 both.asm 中的 dtoa 函数指针。
pcrn_os_load_ucrt PROC
    sub rsp, 40
    lea rcx, [rip + Lwin_ucrt_name]
    call LoadLibraryA
    test rax, rax
    je Lwin_ucrt_fail
    mov qword ptr [rsp + 32], rax

    mov rcx, rax
    lea rdx, [rip + Lwin_gcvt_name]
    call GetProcAddress
    mov qword ptr [rip + g_gcvt], rax

    mov rcx, qword ptr [rsp + 32]
    lea rdx, [rip + Lwin_strtod_name]
    call GetProcAddress
    mov qword ptr [rip + g_strtod], rax

    mov rcx, qword ptr [rsp + 32]
    lea rdx, [rip + Lwin_sqrt_name]
    call GetProcAddress
    mov qword ptr [rip + g_sqrt_fn], rax

    cmp qword ptr [rip + g_gcvt], 0
    je Lwin_ucrt_fail
    cmp qword ptr [rip + g_strtod], 0
    je Lwin_ucrt_fail
    mov eax, 1
    add rsp, 40
    ret
Lwin_ucrt_fail:
    xor eax, eax
    add rsp, 40
    ret
pcrn_os_load_ucrt ENDP

; void pcrn_os_write(int64_t stream, const char* s, int64_t len)
; stream = 0 写 stdout，1 写 stderr。终端使用 UTF-16 的 WriteConsoleW，
; 文件/管道保持 UTF-8 原始字节，与解释器输出逐字节一致。
pcrn_os_write PROC
    push rbx
    push rsi
    push rdi
    push r12
    push r13
    sub rsp, 64
    mov rbx, rdx                ; bytes
    mov rsi, r8                 ; length
    mov r12, rcx                ; stream
    test rsi, rsi
    jle Lwin_write_done

    mov ecx, -12                ; STD_ERROR_HANDLE
    cmp r12, 0
    jne Lwin_write_handle
    mov ecx, -11                ; STD_OUTPUT_HANDLE
Lwin_write_handle:
    call GetStdHandle
    mov r12, rax
    test rax, rax
    je Lwin_write_done

    mov rcx, r12
    lea rdx, [rsp + 52]         ; DWORD mode
    call GetConsoleMode
    test eax, eax
    je Lwin_write_file

    ; MultiByteToWideChar(CP_UTF8, 0, s, len, NULL, 0)
    mov ecx, 65001
    xor edx, edx
    mov r8, rbx
    mov r9d, esi
    mov qword ptr [rsp + 32], 0
    mov qword ptr [rsp + 40], 0
    call MultiByteToWideChar
    test eax, eax
    jle Lwin_write_file
    movsxd rdi, eax
    mov rcx, rdi
    shl rcx, 1
    call no_crt_alloc
    test rax, rax
    je Lwin_write_file
    mov r13, rax

    ; MultiByteToWideChar(CP_UTF8, 0, s, len, wide, wlen)
    mov ecx, 65001
    xor edx, edx
    mov r8, rbx
    mov r9d, esi
    mov qword ptr [rsp + 32], r13
    mov qword ptr [rsp + 40], rdi
    call MultiByteToWideChar

    ; WriteConsoleW(handle, wide, wlen, &written, NULL)
    mov rcx, r12
    mov rdx, r13
    mov r8, rdi
    lea r9, [rsp + 48]
    mov qword ptr [rsp + 32], 0
    call WriteConsoleW
    jmp Lwin_write_done

Lwin_write_file:
    ; WriteFile(handle, bytes, (DWORD)len, &written, NULL)
    mov rcx, r12
    mov rdx, rbx
    mov r8d, esi
    lea r9, [rsp + 48]
    mov qword ptr [rsp + 32], 0
    call WriteFile

Lwin_write_done:
    add rsp, 64
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
pcrn_os_write ENDP

; int64_t pcrn_os_input_line(char* buf, int64_t cap, int64_t* eof)
; 从 stdin 逐字节读取一行：忽略 CR，遇到 LF 或 EOF 停止；EOF 写入 *eof = 1。
pcrn_os_input_line PROC
    push rbx
    push rsi
    push rdi
    push r13
    push r14
    sub rsp, 48
    mov rbx, rcx                ; buffer
    mov rsi, rdx                ; capacity
    mov rdi, r8                 ; eof pointer
    xor r14d, r14d              ; count

    mov ecx, -10                ; STD_INPUT_HANDLE
    call GetStdHandle
    mov r13, rax

Lwin_input_loop:
    cmp r14, rsi
    jge Lwin_input_done
    mov byte ptr [rsp + 40], 0
    mov dword ptr [rsp + 44], 0
    mov rcx, r13
    lea rdx, [rsp + 40]
    mov r8d, 1
    lea r9, [rsp + 44]
    mov qword ptr [rsp + 32], 0
    call ReadFile
    test eax, eax
    je Lwin_input_eof
    cmp dword ptr [rsp + 44], 0
    je Lwin_input_eof
    mov al, byte ptr [rsp + 40]
    cmp al, 10
    je Lwin_input_done
    cmp al, 13
    je Lwin_input_loop
    mov byte ptr [rbx + r14], al
    inc r14
    jmp Lwin_input_loop

Lwin_input_eof:
    test rdi, rdi
    je Lwin_input_done
    mov qword ptr [rdi], 1

Lwin_input_done:
    mov rax, r14
    add rsp, 48
    pop r14
    pop r13
    pop rdi
    pop rsi
    pop rbx
    ret
pcrn_os_input_line ENDP

; __declspec(noreturn) void startup(void)
; PE 入口直接指向 startup：执行 pcrn 的 main，释放运行时内存后退出。
startup PROC
    sub rsp, 40
    call main
    mov dword ptr [rsp + 32], eax
    call runtime_shutdown
    mov ecx, dword ptr [rsp + 32]
    call pcrn_os_exit
    add rsp, 40
    ret
startup ENDP

.data
Lwin_ucrt_name db "ucrtbase.dll",0
Lwin_gcvt_name db "_gcvt",0
Lwin_strtod_name db "strtod",0
Lwin_sqrt_name db "sqrt",0

.code

; dll_load_lib
dll_load_lib PROC
    sub rsp, 616
    mov qword ptr [rsp + 600], rcx
    mov dword ptr [rsp + 596], 0
LBB212_1:
    mov eax, dword ptr [rsp + 596]
    cmp eax, dword ptr [rip + dll_lib_count]
    jge LBB212_6
    mov rdx, qword ptr [rsp + 600]
    movsxd rax, dword ptr [rsp + 596]
    lea rcx, [rip + dll_libs]
    imul rax, rax, 272
    add rcx, rax
    call my_strcmp
    cmp eax, 0
    jne LBB212_4
    movsxd rcx, dword ptr [rsp + 596]
    lea rax, [rip + dll_libs]
    imul rcx, rcx, 272
    add rax, rcx
    mov rax, qword ptr [rax + 264]
    mov qword ptr [rsp + 608], rax
    jmp LBB212_22
LBB212_4:
    jmp LBB212_5
LBB212_5:
    mov eax, dword ptr [rsp + 596]
    add eax, 1
    mov dword ptr [rsp + 596], eax
    jmp LBB212_1
LBB212_6:
    mov rcx, qword ptr [rsp + 600]
    call dll_utf8_to_utf16
    mov rcx, rax
    call qword ptr [rip + LoadLibraryW]
    mov qword ptr [rsp + 584], rax
    cmp qword ptr [rsp + 584], 0
    jne LBB212_14
    lea rax, [rip + Lstr_0141]
    mov qword ptr [rsp + 64], rax
    lea rax, [rsp + 72]
    mov qword ptr [rsp + 56], rax
LBB212_8:
    mov rax, qword ptr [rsp + 64]
    cmp byte ptr [rax], 0
    je LBB212_10
    mov rax, qword ptr [rsp + 64]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 64], rcx
    mov cl, byte ptr [rax]
    mov rax, qword ptr [rsp + 56]
    mov rdx, rax
    add rdx, 1
    mov qword ptr [rsp + 56], rdx
    mov byte ptr [rax], cl
    jmp LBB212_8
LBB212_10:
    jmp LBB212_11
LBB212_11:
    mov rax, qword ptr [rsp + 600]
    cmp byte ptr [rax], 0
    je LBB212_13
    mov rax, qword ptr [rsp + 600]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 600], rcx
    mov cl, byte ptr [rax]
    mov rax, qword ptr [rsp + 56]
    mov rdx, rax
    add rdx, 1
    mov qword ptr [rsp + 56], rdx
    mov byte ptr [rax], cl
    jmp LBB212_11
LBB212_13:
    mov rax, qword ptr [rsp + 56]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 56], rcx
    mov byte ptr [rax], 39
    mov rax, qword ptr [rsp + 56]
    mov byte ptr [rax], 0
    lea rcx, [rsp + 72]
    call runtime_raise_error
    mov qword ptr [rsp + 608], 0
    jmp LBB212_22
LBB212_14:
    cmp dword ptr [rip + dll_lib_count], 16
    jge LBB212_21
    mov eax, dword ptr [rip + dll_lib_count]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rip + dll_lib_count], ecx
    movsxd rcx, eax
    lea rax, [rip + dll_libs]
    imul rcx, rcx, 272
    add rax, rcx
    mov qword ptr [rsp + 48], rax
    mov dword ptr [rsp + 44], 0
LBB212_16:
    mov rax, qword ptr [rsp + 600]
    movsxd rcx, dword ptr [rsp + 44]
    movsx ecx, byte ptr [rax + rcx]
    xor eax, eax
    cmp ecx, 0
    mov byte ptr [rsp + 43], al
    je LBB212_18
    cmp dword ptr [rsp + 44], 259
    setl al
    mov byte ptr [rsp + 43], al
LBB212_18:
    mov al, byte ptr [rsp + 43]
    test al, 1
    jne LBB212_19
    jmp LBB212_20
LBB212_19:
    mov rax, qword ptr [rsp + 600]
    movsxd rcx, dword ptr [rsp + 44]
    mov dl, byte ptr [rax + rcx]
    mov rax, qword ptr [rsp + 48]
    movsxd rcx, dword ptr [rsp + 44]
    mov byte ptr [rax + rcx], dl
    mov eax, dword ptr [rsp + 44]
    add eax, 1
    mov dword ptr [rsp + 44], eax
    jmp LBB212_16
LBB212_20:
    mov rax, qword ptr [rsp + 48]
    movsxd rcx, dword ptr [rsp + 44]
    mov byte ptr [rax + rcx], 0
    mov rcx, qword ptr [rsp + 584]
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 264], rcx
LBB212_21:
    mov rax, qword ptr [rsp + 584]
    mov qword ptr [rsp + 608], rax
LBB212_22:
    mov rax, qword ptr [rsp + 608]
    add rsp, 616
    ret
dll_load_lib ENDP

; dll_utf16_to_utf8
dll_utf16_to_utf8 PROC
    sub rsp, 104
    mov qword ptr [rsp + 88], rcx
    cmp qword ptr [rsp + 88], 0
    jne LBB209_2
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov qword ptr [rsp + 96], rax
    jmp LBB209_7
LBB209_2:
    mov r8, qword ptr [rsp + 88]
    mov ecx, 65001
    xor edx, edx
    mov r9d, 4294967295
    xor eax, eax
    mov qword ptr [rsp + 32], 0
    mov dword ptr [rsp + 40], 0
    mov qword ptr [rsp + 48], 0
    mov qword ptr [rsp + 56], 0
    call qword ptr [rip + WideCharToMultiByte]
    mov dword ptr [rsp + 84], eax
    cmp dword ptr [rsp + 84], 0
    jg LBB209_4
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov qword ptr [rsp + 96], rax
    jmp LBB209_7
LBB209_4:
    movsxd rcx, dword ptr [rsp + 84]
    call no_crt_alloc
    mov qword ptr [rsp + 72], rax
    cmp qword ptr [rsp + 72], 0
    jne LBB209_6
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov qword ptr [rsp + 96], rax
    jmp LBB209_7
LBB209_6:
    mov eax, dword ptr [rsp + 84]
    mov r10, qword ptr [rsp + 72]
    mov r8, qword ptr [rsp + 88]
    mov ecx, 65001
    xor edx, edx
    mov r9d, 4294967295
    xor r11d, r11d
    mov qword ptr [rsp + 32], r10
    mov dword ptr [rsp + 40], eax
    mov qword ptr [rsp + 48], 0
    mov qword ptr [rsp + 56], 0
    call qword ptr [rip + WideCharToMultiByte]
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rsp + 96], rax
LBB209_7:
    mov rax, qword ptr [rsp + 96]
    add rsp, 104
    ret
dll_utf16_to_utf8 ENDP

; dll_utf8_to_utf16
dll_utf8_to_utf16 PROC
    sub rsp, 88
    mov qword ptr [rsp + 72], rcx
    cmp qword ptr [rsp + 72], 0
    jne LBB207_2
    lea rax, [rip + Lstr_0001]
    mov qword ptr [rsp + 72], rax
LBB207_2:
    mov r8, qword ptr [rsp + 72]
    mov ecx, 65001
    xor edx, edx
    mov r9d, 4294967295
    xor eax, eax
    mov qword ptr [rsp + 32], 0
    mov dword ptr [rsp + 40], 0
    call qword ptr [rip + MultiByteToWideChar]
    mov dword ptr [rsp + 68], eax
    cmp dword ptr [rsp + 68], 0
    jg LBB207_4
    mov qword ptr [rsp + 80], 0
    jmp LBB207_7
LBB207_4:
    movsxd rcx, dword ptr [rsp + 68]
    shl rcx
    call no_crt_alloc
    mov qword ptr [rsp + 56], rax
    cmp qword ptr [rsp + 56], 0
    jne LBB207_6
    mov qword ptr [rsp + 80], 0
    jmp LBB207_7
LBB207_6:
    mov eax, dword ptr [rsp + 68]
    mov r10, qword ptr [rsp + 56]
    mov r8, qword ptr [rsp + 72]
    mov ecx, 65001
    xor edx, edx
    mov r9d, 4294967295
    mov qword ptr [rsp + 32], r10
    mov dword ptr [rsp + 40], eax
    call qword ptr [rip + MultiByteToWideChar]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 80], rax
LBB207_7:
    mov rax, qword ptr [rsp + 80]
    add rsp, 88
    ret
dll_utf8_to_utf16 ENDP

; runtime_dll_call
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
    jne LBB211_2
    mov rax, qword ptr [rsp + 2936]
    add rax, 1
    mov qword ptr [rsp + 2936], rax
LBB211_2:
    lea rcx, [rsp + 2980]
    mov edx, 128
    lea r8, [rsp + 2936]
    mov r9d, 124
    mov dword ptr [rsp + 32], 124
    call dll_copy_name
    mov rax, qword ptr [rsp + 2936]
    movsx eax, byte ptr [rax]
    cmp eax, 124
    jne LBB211_4
    mov rax, qword ptr [rsp + 2936]
    add rax, 1
    mov qword ptr [rsp + 2936], rax
LBB211_4:
    lea rcx, [rsp + 2948]
    mov edx, 32
    lea r8, [rsp + 2936]
    mov r9d, 124
    mov dword ptr [rsp + 32], 124
    call dll_copy_name
    mov rax, qword ptr [rsp + 2936]
    movsx eax, byte ptr [rax]
    cmp eax, 124
    jne LBB211_6
    mov rax, qword ptr [rsp + 2936]
    add rax, 1
    mov qword ptr [rsp + 2936], rax
LBB211_6:
    mov dword ptr [rsp + 2356], 0
LBB211_7:
    mov rax, qword ptr [rsp + 2936]
    movsx ecx, byte ptr [rax]
    xor eax, eax
    cmp ecx, 0
    mov byte ptr [rsp + 79], al
    je LBB211_9
    cmp dword ptr [rsp + 2356], 16
    setl al
    mov byte ptr [rsp + 79], al
LBB211_9:
    mov al, byte ptr [rsp + 79]
    test al, 1
    jne LBB211_10
    jmp LBB211_23
LBB211_10:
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
    jne LBB211_20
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
    lea rdx, [rip + Lstr_0041]
    call my_strcmp
    cmp eax, 0
    jne LBB211_13
    movsxd rax, dword ptr [rsp + 2356]
    mov dword ptr [rsp + 4*rax + 2360], 1
    jmp LBB211_19
LBB211_13:
    lea rcx, [rsp + 2340]
    lea rdx, [rip + Lstr_0021]
    call my_strcmp
    cmp eax, 0
    jne LBB211_15
    movsxd rax, dword ptr [rsp + 2356]
    mov dword ptr [rsp + 4*rax + 2360], 2
    jmp LBB211_18
LBB211_15:
    lea rcx, [rsp + 2340]
    lea rdx, [rip + Lstr_0034]
    call my_strcmp
    cmp eax, 0
    jne LBB211_17
    movsxd rax, dword ptr [rsp + 2356]
    mov dword ptr [rsp + 4*rax + 2360], 3
LBB211_17:
    jmp LBB211_18
LBB211_18:
    jmp LBB211_19
LBB211_19:
    jmp LBB211_20
LBB211_20:
    mov eax, dword ptr [rsp + 2356]
    add eax, 1
    mov dword ptr [rsp + 2356], eax
    mov rax, qword ptr [rsp + 2936]
    movsx eax, byte ptr [rax]
    cmp eax, 59
    jne LBB211_22
    mov rax, qword ptr [rsp + 2936]
    add rax, 1
    mov qword ptr [rsp + 2936], rax
LBB211_22:
    jmp LBB211_7
LBB211_23:
    mov rax, qword ptr [rsp + 3392]
    movsxd rcx, dword ptr [rsp + 2356]
    cmp rax, rcx
    je LBB211_25
    lea rcx, [rip + Lstr_0137]
    call runtime_raise_error
LBB211_25:
    lea rcx, [rsp + 3108]
    call dll_load_lib
    mov qword ptr [rsp + 2328], rax
    lea rdx, [rsp + 2980]
    mov rcx, qword ptr [rsp + 2328]
    call qword ptr [rip + GetProcAddress]
    mov qword ptr [rsp + 2320], rax
    cmp qword ptr [rsp + 2320], 0
    jne LBB211_33
    lea rax, [rip + Lstr_0148]
    mov qword ptr [rsp + 2056], rax
    lea rax, [rsp + 2064]
    mov qword ptr [rsp + 2048], rax
LBB211_27:
    mov rax, qword ptr [rsp + 2056]
    cmp byte ptr [rax], 0
    je LBB211_29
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
    jmp LBB211_27
LBB211_29:
    lea rax, [rsp + 2980]
    mov qword ptr [rsp + 2936], rax
LBB211_30:
    mov rax, qword ptr [rsp + 2936]
    cmp byte ptr [rax], 0
    je LBB211_32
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
    jmp LBB211_30
LBB211_32:
    mov rax, qword ptr [rsp + 2048]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 2048], rcx
    mov byte ptr [rax], 39
    mov rax, qword ptr [rsp + 2048]
    mov byte ptr [rax], 0
    lea rcx, [rsp + 2064]
    call runtime_raise_error
    jmp LBB211_168
LBB211_33:
    mov qword ptr [rsp + 1784], 0
    mov dword ptr [rsp + 884], 0
    mov dword ptr [rsp + 364], 0
    mov dword ptr [rsp + 360], 0
LBB211_34:
    mov eax, dword ptr [rsp + 360]
    cmp eax, dword ptr [rsp + 2356]
    jge LBB211_128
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
    jne LBB211_53
    mov dword ptr [rsp + 324], 0
    mov dword ptr [rsp + 320], 0
LBB211_37:
    movsxd rcx, dword ptr [rsp + 320]
    lea rax, [rip + runtime_dll_call_base_types]
    cmp qword ptr [rax + 8*rcx], 0
    je LBB211_42
    movsxd rcx, dword ptr [rsp + 320]
    lea rax, [rip + runtime_dll_call_base_types]
    mov rdx, qword ptr [rax + 8*rcx]
    mov rcx, qword ptr [rsp + 352]
    call my_strcmp
    cmp eax, 0
    jne LBB211_40
    mov dword ptr [rsp + 324], 1
    jmp LBB211_42
LBB211_40:
    jmp LBB211_41
LBB211_41:
    mov eax, dword ptr [rsp + 320]
    add eax, 1
    mov dword ptr [rsp + 320], eax
    jmp LBB211_37
LBB211_42:
    cmp dword ptr [rsp + 324], 0
    jne LBB211_52
    lea rax, [rip + Lstr_0169]
    mov qword ptr [rsp + 184], rax
    lea rax, [rsp + 192]
    mov qword ptr [rsp + 176], rax
LBB211_44:
    mov rax, qword ptr [rsp + 184]
    cmp byte ptr [rax], 0
    je LBB211_46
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
    jmp LBB211_44
LBB211_46:
    mov rax, qword ptr [rsp + 352]
    mov qword ptr [rsp + 168], rax
LBB211_47:
    mov rax, qword ptr [rsp + 168]
    movsx ecx, byte ptr [rax]
    xor eax, eax
    cmp ecx, 0
    mov byte ptr [rsp + 78], al
    je LBB211_49
    mov rax, qword ptr [rsp + 176]
    lea rcx, [rsp + 192]
    add rcx, 110
    cmp rax, rcx
    setb al
    mov byte ptr [rsp + 78], al
LBB211_49:
    mov al, byte ptr [rsp + 78]
    test al, 1
    jne LBB211_50
    jmp LBB211_51
LBB211_50:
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
    jmp LBB211_47
LBB211_51:
    mov rax, qword ptr [rsp + 176]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 176], rcx
    mov byte ptr [rax], 39
    mov rax, qword ptr [rsp + 176]
    mov byte ptr [rax], 0
    lea rcx, [rsp + 192]
    call runtime_raise_error
    jmp LBB211_168
LBB211_52:
    jmp LBB211_53
LBB211_53:
    cmp qword ptr [rsp + 328], 0
    je LBB211_83
    cmp dword ptr [rsp + 348], 3
    jne LBB211_59
    mov rax, qword ptr [rsp + 328]
    cmp dword ptr [rax + 2500], 0
    jle LBB211_57
    mov rax, qword ptr [rsp + 328]
    mov eax, dword ptr [rax + 2500]
    mov dword ptr [rsp + 72], eax
    jmp LBB211_58
LBB211_57:
    mov eax, 1
    mov dword ptr [rsp + 72], eax
    jmp LBB211_58
LBB211_58:
    mov eax, dword ptr [rsp + 72]
    movsxd rcx, eax
    call no_crt_alloc
    mov qword ptr [rsp + 160], rax
    mov rax, qword ptr [rsp + 328]
    movsxd r8, dword ptr [rax + 2500]
    mov rcx, qword ptr [rsp + 160]
    xor edx, edx
    call memset
    jmp LBB211_63
LBB211_59:
    mov rdx, qword ptr [rsp + 336]
    mov rcx, qword ptr [rsp + 328]
    call dll_fill_struct
    mov qword ptr [rsp + 160], rax
    cmp qword ptr [rsp + 160], 0
    je LBB211_62
    mov rcx, qword ptr [rsp + 352]
    lea rdx, [rip + Lstr_0184]
    call my_strcmp
    cmp eax, 0
    jne LBB211_62
    mov r9, qword ptr [rsp + 352]
    mov rdx, qword ptr [rsp + 160]
    mov rcx, qword ptr [rsp + 328]
    lea r8, [rip + Lstr_0107]
    call dll_check_nonnull
LBB211_62:
    jmp LBB211_63
LBB211_63:
    mov rcx, qword ptr [rsp + 160]
    mov eax, dword ptr [rsp + 364]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 364], edx
    cdqe
    mov qword ptr [rsp + 8*rax + 368], rcx
    cmp dword ptr [rsp + 348], 0
    jne LBB211_78
    mov rax, qword ptr [rsp + 328]
    cmp dword ptr [rax + 2500], 1
    je LBB211_68
    mov rax, qword ptr [rsp + 328]
    cmp dword ptr [rax + 2500], 2
    je LBB211_68
    mov rax, qword ptr [rsp + 328]
    cmp dword ptr [rax + 2500], 4
    je LBB211_68
    mov rax, qword ptr [rsp + 328]
    cmp dword ptr [rax + 2500], 8
    jne LBB211_78
LBB211_68:
    mov rax, qword ptr [rsp + 328]
    cmp dword ptr [rax + 2500], 1
    jne LBB211_70
    mov rax, qword ptr [rsp + 160]
    movzx eax, byte ptr [rax]
    mov ecx, eax
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
    jmp LBB211_77
LBB211_70:
    mov rax, qword ptr [rsp + 328]
    cmp dword ptr [rax + 2500], 2
    jne LBB211_72
    mov rax, qword ptr [rsp + 160]
    movzx eax, word ptr [rax]
    mov ecx, eax
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
    jmp LBB211_76
LBB211_72:
    mov rax, qword ptr [rsp + 328]
    cmp dword ptr [rax + 2500], 4
    jne LBB211_74
    mov rax, qword ptr [rsp + 160]
    mov eax, dword ptr [rax]
    mov ecx, eax
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
    jmp LBB211_75
LBB211_74:
    mov rax, qword ptr [rsp + 160]
    mov rcx, qword ptr [rax]
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
LBB211_75:
    jmp LBB211_76
LBB211_76:
    jmp LBB211_77
LBB211_77:
    jmp LBB211_79
LBB211_78:
    mov rcx, qword ptr [rsp + 160]
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
LBB211_79:
    cmp dword ptr [rsp + 348], 1
    je LBB211_81
    cmp dword ptr [rsp + 348], 3
    jne LBB211_82
LBB211_81:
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
LBB211_82:
    mov eax, dword ptr [rsp + 360]
    shl eax
    mov eax, eax
    mov ecx, eax
    xor eax, eax
    shl rax, cl
    or rax, qword ptr [rsp + 1784]
    mov qword ptr [rsp + 1784], rax
    jmp LBB211_126
LBB211_83:
    mov rcx, qword ptr [rsp + 352]
    lea rdx, [rip + Lstr_0065]
    call my_strcmp
    cmp eax, 0
    jne LBB211_87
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
    cmp dword ptr [rsp + 360], 4
    jge LBB211_86
    mov eax, dword ptr [rsp + 360]
    shl eax
    mov eax, eax
    mov ecx, eax
    mov eax, 1
    shl rax, cl
    or rax, qword ptr [rsp + 1784]
    mov qword ptr [rsp + 1784], rax
LBB211_86:
    jmp LBB211_125
LBB211_87:
    mov rcx, qword ptr [rsp + 352]
    lea rdx, [rip + Lstr_0073]
    call my_strcmp
    cmp eax, 0
    jne LBB211_91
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
    cmp dword ptr [rsp + 360], 4
    jge LBB211_90
    mov eax, dword ptr [rsp + 360]
    shl eax
    mov eax, eax
    mov ecx, eax
    mov eax, 2
    shl rax, cl
    or rax, qword ptr [rsp + 1784]
    mov qword ptr [rsp + 1784], rax
LBB211_90:
    jmp LBB211_124
LBB211_91:
    mov rcx, qword ptr [rsp + 352]
    lea rdx, [rip + Lstr_0040]
    call my_strcmp
    cmp eax, 0
    jne LBB211_97
    cmp qword ptr [rsp + 336], 0
    je LBB211_95
    mov rax, qword ptr [rsp + 336]
    cmp qword ptr [rax], 2
    jne LBB211_95
    mov rax, qword ptr [rsp + 336]
    mov rcx, qword ptr [rax + 8]
    call dll_utf8_to_utf16
    mov qword ptr [rsp + 64], rax
    jmp LBB211_96
LBB211_95:
    lea rcx, [rip + Lstr_0001]
    call dll_utf8_to_utf16
    mov qword ptr [rsp + 64], rax
LBB211_96:
    mov rax, qword ptr [rsp + 64]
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
    jmp LBB211_123
LBB211_97:
    mov rcx, qword ptr [rsp + 352]
    lea rdx, [rip + Lstr_0048]
    call my_strcmp
    cmp eax, 0
    jne LBB211_107
    cmp qword ptr [rsp + 336], 0
    je LBB211_101
    mov rax, qword ptr [rsp + 336]
    cmp qword ptr [rax], 26
    jne LBB211_101
    mov rax, qword ptr [rsp + 336]
    mov rcx, qword ptr [rax + 8]
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
    jmp LBB211_106
LBB211_101:
    cmp qword ptr [rsp + 336], 0
    je LBB211_104
    mov rax, qword ptr [rsp + 336]
    cmp qword ptr [rax], 2
    jne LBB211_104
    mov rax, qword ptr [rsp + 336]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 56], rax
    jmp LBB211_105
LBB211_104:
    lea rax, [rip + Lstr_0001]
    mov qword ptr [rsp + 56], rax
    jmp LBB211_105
LBB211_105:
    mov rcx, qword ptr [rsp + 56]
    call dll_utf8_to_utf16
    mov qword ptr [rsp + 128], rax
    mov rcx, qword ptr [rsp + 128]
    mov eax, dword ptr [rsp + 364]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 364], edx
    cdqe
    mov qword ptr [rsp + 8*rax + 368], rcx
    mov rcx, qword ptr [rsp + 128]
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
LBB211_106:
    jmp LBB211_122
LBB211_107:
    mov rcx, qword ptr [rsp + 352]
    lea rdx, [rip + Lstr_0055]
    call my_strcmp
    cmp eax, 0
    jne LBB211_117
    cmp qword ptr [rsp + 336], 0
    je LBB211_111
    mov rax, qword ptr [rsp + 336]
    cmp qword ptr [rax], 0
    jne LBB211_111
    mov rax, qword ptr [rsp + 336]
    mov rcx, qword ptr [rax + 8]
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
    jmp LBB211_116
LBB211_111:
    cmp qword ptr [rsp + 336], 0
    je LBB211_114
    mov rax, qword ptr [rsp + 336]
    cmp qword ptr [rax], 2
    jne LBB211_114
    mov rax, qword ptr [rsp + 336]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    jmp LBB211_115
LBB211_114:
    lea rax, [rip + Lstr_0001]
    mov qword ptr [rsp + 48], rax
    jmp LBB211_115
LBB211_115:
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rsp + 120], rax
    mov rcx, qword ptr [rsp + 120]
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
LBB211_116:
    jmp LBB211_121
LBB211_117:
    mov rcx, qword ptr [rsp + 352]
    lea rdx, [rip + Lstr_0041]
    call my_strcmp
    cmp eax, 0
    jne LBB211_119
    mov rcx, qword ptr [rsp + 336]
    call dll_to_int
    mov rcx, rax
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
    jmp LBB211_120
LBB211_119:
    mov rcx, qword ptr [rsp + 336]
    call dll_to_int
    mov rcx, rax
    movsxd rax, dword ptr [rsp + 360]
    mov qword ptr [rsp + 8*rax + 1792], rcx
LBB211_120:
    jmp LBB211_121
LBB211_121:
    jmp LBB211_122
LBB211_122:
    jmp LBB211_123
LBB211_123:
    jmp LBB211_124
LBB211_124:
    jmp LBB211_125
LBB211_125:
    jmp LBB211_126
LBB211_126:
    jmp LBB211_127
LBB211_127:
    mov eax, dword ptr [rsp + 360]
    add eax, 1
    mov dword ptr [rsp + 360], eax
    jmp LBB211_34
LBB211_128:
    movsxd r9, dword ptr [rsp + 2356]
    mov r8, qword ptr [rsp + 1784]
    lea rdx, [rsp + 1792]
    mov rcx, qword ptr [rsp + 2320]
    call pcrn_invoke
    mov qword ptr [rsp + 112], rax
    mov dword ptr [rsp + 108], 0
LBB211_129:
    mov eax, dword ptr [rsp + 108]
    cmp eax, dword ptr [rsp + 884]
    jge LBB211_135
    movsxd rax, dword ptr [rsp + 108]
    cmp qword ptr [rsp + 8*rax + 1272], 0
    je LBB211_133
    movsxd rax, dword ptr [rsp + 108]
    mov rax, qword ptr [rsp + 8*rax + 1272]
    cmp qword ptr [rax], 6
    jne LBB211_133
    movsxd rax, dword ptr [rsp + 108]
    mov r8, qword ptr [rsp + 8*rax + 1272]
    movsxd rax, dword ptr [rsp + 108]
    mov rdx, qword ptr [rsp + 8*rax + 1528]
    movsxd rax, dword ptr [rsp + 108]
    mov rcx, qword ptr [rsp + 8*rax + 888]
    call dll_read_struct
LBB211_133:
    jmp LBB211_134
LBB211_134:
    mov eax, dword ptr [rsp + 108]
    add eax, 1
    mov dword ptr [rsp + 108], eax
    jmp LBB211_129
LBB211_135:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Lstr_0043]
    call my_strcmp
    cmp eax, 0
    jne LBB211_137
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], 0
    jmp LBB211_168
LBB211_137:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Lstr_0045]
    call my_strcmp
    cmp eax, 0
    jne LBB211_139
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 19
    mov rax, qword ptr [rsp + 112]
    cmp eax, 0
    setne al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], rcx
    jmp LBB211_167
LBB211_139:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Lstr_0029]
    call my_strcmp
    cmp eax, 0
    jne LBB211_141
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 22
    mov rax, qword ptr [rsp + 112]
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], rcx
    jmp LBB211_166
LBB211_141:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Lstr_0028]
    call my_strcmp
    cmp eax, 0
    jne LBB211_143
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 20
    mov rcx, qword ptr [rsp + 112]
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], rcx
    jmp LBB211_165
LBB211_143:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Lstr_0032]
    call my_strcmp
    cmp eax, 0
    jne LBB211_145
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 0
    mov rcx, qword ptr [rsp + 112]
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], rcx
    jmp LBB211_164
LBB211_145:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Lstr_0065]
    call my_strcmp
    cmp eax, 0
    jne LBB211_147
    mov rax, qword ptr [rip + pcrn_xmm0_result]
    mov dword ptr [rsp + 100], eax
    lea rcx, [rsp + 104]
    lea rdx, [rsp + 100]
    mov r8d, 4
    call memcpy
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 1
    movss xmm0, dword ptr [rsp + 104]
    cvtss2sd xmm0, xmm0
    mov rax, qword ptr [rsp + 3368]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB211_163
LBB211_147:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Lstr_0073]
    call my_strcmp
    cmp eax, 0
    jne LBB211_149
    lea rcx, [rsp + 88]
    lea rdx, [rip + pcrn_xmm0_result]
    mov r8d, 8
    call memcpy
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 21
    movsd xmm0, qword ptr [rsp + 88]
    mov rax, qword ptr [rsp + 3368]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB211_162
LBB211_149:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Lstr_0040]
    call my_strcmp
    cmp eax, 0
    jne LBB211_151
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 2
    mov rcx, qword ptr [rsp + 112]
    call dll_utf16_to_utf8
    mov rcx, rax
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], rcx
    jmp LBB211_161
LBB211_151:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Lstr_0055]
    call my_strcmp
    cmp eax, 0
    jne LBB211_156
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rsp + 80], rax
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 2
    cmp qword ptr [rsp + 80], 0
    je LBB211_154
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rsp + 40], rax
    jmp LBB211_155
LBB211_154:
    lea rax, [rip + Lstr_0001]
    mov qword ptr [rsp + 40], rax
    jmp LBB211_155
LBB211_155:
    mov rcx, qword ptr [rsp + 40]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], rcx
    jmp LBB211_160
LBB211_156:
    lea rcx, [rsp + 2948]
    lea rdx, [rip + Lstr_0041]
    call my_strcmp
    cmp eax, 0
    jne LBB211_158
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 0
    mov rcx, qword ptr [rsp + 112]
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], rcx
    jmp LBB211_159
LBB211_158:
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 3368]
    mov qword ptr [rax + 8], 0
LBB211_159:
    jmp LBB211_160
LBB211_160:
    jmp LBB211_161
LBB211_161:
    jmp LBB211_162
LBB211_162:
    jmp LBB211_163
LBB211_163:
    jmp LBB211_164
LBB211_164:
    jmp LBB211_165
LBB211_165:
    jmp LBB211_166
LBB211_166:
    jmp LBB211_167
LBB211_167:
    jmp LBB211_168
LBB211_168:
    add rsp, 3400
    ret
runtime_dll_call ENDP

.data
PUBLIC Lstr_0021
ALIGN 4
Lstr_0021:
db 105,110,0

.data
PUBLIC Lstr_0034
ALIGN 4
Lstr_0034:
db 111,117,116,0

.data
PUBLIC Lstr_0107
ALIGN 8
Lstr_0107:
db 108,112,115,116,114,70,105,108,101,0

.data
PUBLIC Lstr_0137
ALIGN 8
Lstr_0137:
db 84,121,112,101,69,114,114,111,114,58,32,68,76,76,32,97,114,103,117,109,101,110,116,32,99,111,117,110,116,32,109,105,115,109,97,116,99,104,0

.data
PUBLIC Lstr_0141
ALIGN 8
Lstr_0141:
db 68,108,108,78,111,116,70,111,117,110,100,69,114,114,111,114,58,32,102,97,105,108,101,100,32,116,111,32,108,111,97,100,32,68,76,76,32,39,0

.data
PUBLIC Lstr_0148
ALIGN 8
Lstr_0148:
db 65,116,116,114,105,98,117,116,101,69,114,114,111,114,58,32,68,76,76,32,102,117,110,99,116,105,111,110,32,110,111,116,32,102,111,117,110,100,32,39,0

.data
PUBLIC Lstr_0169
ALIGN 8
Lstr_0169:
db 84,121,112,101,69,114,114,111,114,58,32,100,108,108,32,97,114,103,117,109,101,110,116,32,116,121,112,101,32,105,115,32,110,111,116,32,97,32,114,101,103,105,115,116,101,114,101,100,32,115,116,114,117,99,116,58,32,39,0

.data
PUBLIC Lstr_0184
ALIGN 8
Lstr_0184:
db 79,80,69,78,70,73,76,69,78,65,77,69,87,0

.bss
PUBLIC dll_lib_count
ALIGN 4
dll_lib_count:
db 4 dup (?)

.bss
PUBLIC dll_libs
ALIGN 16
dll_libs:
db 4352 dup (?)

.data
PUBLIC runtime_dll_call_base_types
ALIGN 16
runtime_dll_call_base_types:
dq Lstr_0045
dq Lstr_0029
dq Lstr_0028
dq Lstr_0032
dq Lstr_0065
dq Lstr_0073
dq Lstr_0040
dq Lstr_0048
dq Lstr_0055
dq Lstr_0041
dq 0

END
