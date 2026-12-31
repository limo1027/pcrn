; both.asm - platform-independent pcrn runtime
; Common runtime code is written for the Windows x64 calling convention.

EXTERN dll_utf16_to_utf8:PROC
EXTERN dll_utf8_to_utf16:PROC
EXTERN pcrn_os_alloc:PROC
EXTERN pcrn_os_exit:PROC
EXTERN pcrn_os_free:PROC
EXTERN pcrn_os_input_line:PROC
EXTERN pcrn_os_load_ucrt:PROC
EXTERN pcrn_os_write:PROC

.code

; add_mag
add_mag PROC
    sub rsp, 184
    mov rax, qword ptr [rsp + 224]
    mov qword ptr [rsp + 176], r9
    mov qword ptr [rsp + 168], r8
    mov qword ptr [rsp + 160], rdx
    mov qword ptr [rsp + 152], rcx
    mov rax, qword ptr [rsp + 160]
    cmp rax, qword ptr [rsp + 176]
    jb LBB227_2
    mov rax, qword ptr [rsp + 152]
    mov qword ptr [rsp + 72], rax
    jmp LBB227_3
LBB227_2:
    mov rax, qword ptr [rsp + 168]
    mov qword ptr [rsp + 72], rax
LBB227_3:
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rsp + 144], rax
    mov rax, qword ptr [rsp + 160]
    cmp rax, qword ptr [rsp + 176]
    jb LBB227_5
    mov rax, qword ptr [rsp + 168]
    mov qword ptr [rsp + 64], rax
    jmp LBB227_6
LBB227_5:
    mov rax, qword ptr [rsp + 152]
    mov qword ptr [rsp + 64], rax
LBB227_6:
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rsp + 136], rax
    mov rax, qword ptr [rsp + 160]
    cmp rax, qword ptr [rsp + 176]
    jb LBB227_8
    mov rax, qword ptr [rsp + 160]
    mov qword ptr [rsp + 56], rax
    jmp LBB227_9
LBB227_8:
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rsp + 56], rax
LBB227_9:
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 128], rax
    mov rax, qword ptr [rsp + 160]
    cmp rax, qword ptr [rsp + 176]
    jb LBB227_11
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rsp + 48], rax
    jmp LBB227_12
LBB227_11:
    mov rax, qword ptr [rsp + 160]
    mov qword ptr [rsp + 48], rax
LBB227_12:
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rsp + 120], rax
    mov rdx, qword ptr [rsp + 128]
    add rdx, 1
    mov rcx, qword ptr [rsp + 224]
    call bi_reserve
    mov qword ptr [rsp + 112], 0
    mov qword ptr [rsp + 104], 0
LBB227_13:
    mov rax, qword ptr [rsp + 104]
    cmp rax, qword ptr [rsp + 128]
    jae LBB227_19
    mov rax, qword ptr [rsp + 144]
    mov rcx, qword ptr [rsp + 104]
    mov eax, dword ptr [rax + 4*rcx]
    mov qword ptr [rsp + 96], rax
    mov rax, qword ptr [rsp + 104]
    cmp rax, qword ptr [rsp + 120]
    jae LBB227_16
    mov rax, qword ptr [rsp + 136]
    mov rcx, qword ptr [rsp + 104]
    mov eax, dword ptr [rax + 4*rcx]
    mov dword ptr [rsp + 44], eax
    jmp LBB227_17
LBB227_16:
    xor eax, eax
    mov dword ptr [rsp + 44], eax
    jmp LBB227_17
LBB227_17:
    mov eax, dword ptr [rsp + 44]
    mov eax, eax
    mov qword ptr [rsp + 88], rax
    mov rax, qword ptr [rsp + 96]
    add rax, qword ptr [rsp + 88]
    add rax, qword ptr [rsp + 112]
    mov qword ptr [rsp + 80], rax
    mov rax, 4294967295
    and rax, qword ptr [rsp + 80]
    mov edx, eax
    mov rax, qword ptr [rsp + 224]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 104]
    mov dword ptr [rax + 4*rcx], edx
    mov rax, qword ptr [rsp + 80]
    shr rax, 32
    mov qword ptr [rsp + 112], rax
    mov rax, qword ptr [rsp + 104]
    add rax, 1
    mov qword ptr [rsp + 104], rax
    jmp LBB227_13
LBB227_19:
    mov rcx, qword ptr [rsp + 128]
    mov rax, qword ptr [rsp + 224]
    mov qword ptr [rax + 16], rcx
    cmp qword ptr [rsp + 112], 0
    je LBB227_21
    mov rax, qword ptr [rsp + 112]
    mov edx, eax
    mov rax, qword ptr [rsp + 224]
    mov rax, qword ptr [rax + 8]
    mov r8, qword ptr [rsp + 224]
    mov rcx, qword ptr [r8 + 16]
    mov r9, rcx
    add r9, 1
    mov qword ptr [r8 + 16], r9
    mov dword ptr [rax + 4*rcx], edx
LBB227_21:
    mov rax, qword ptr [rsp + 224]
    mov dword ptr [rax], 1
    add rsp, 184
    ret
add_mag ENDP

; alloc_value
alloc_value PROC
    sub rsp, 40
    cmp dword ptr [rip + value_pool_count], 1048576
    jl LBB5_2
    mov ecx, 1
    call pcrn_os_exit
LBB5_2:
    mov eax, dword ptr [rip + value_pool_count]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rip + value_pool_count], ecx
    movsxd rcx, eax
    lea rax, [rip + value_pool]
    shl rcx, 4
    add rax, rcx
    add rsp, 40
    ret
alloc_value ENDP

; bi_add
bi_add PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], r8
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    mov rax, qword ptr [rsp + 56]
    cmp dword ptr [rax], 0
    jne LBB21_2
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 64]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rdx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rdx
    mov rdx, qword ptr [rcx + 16]
    mov qword ptr [rax + 16], rdx
    mov rcx, qword ptr [rcx + 24]
    mov qword ptr [rax + 24], rcx
    jmp LBB21_14
LBB21_2:
    mov rax, qword ptr [rsp + 64]
    cmp dword ptr [rax], 0
    jne LBB21_4
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 56]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rdx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rdx
    mov rdx, qword ptr [rcx + 16]
    mov qword ptr [rax + 16], rdx
    mov rcx, qword ptr [rcx + 24]
    mov qword ptr [rax + 24], rcx
    jmp LBB21_14
LBB21_4:
    mov rax, qword ptr [rsp + 56]
    mov eax, dword ptr [rax]
    mov rcx, qword ptr [rsp + 64]
    cmp eax, dword ptr [rcx]
    jne LBB21_6
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 64]
    mov r9, qword ptr [rcx + 16]
    mov rcx, qword ptr [rsp + 64]
    mov r8, qword ptr [rcx + 8]
    mov rcx, qword ptr [rsp + 56]
    mov rdx, qword ptr [rcx + 16]
    mov rcx, qword ptr [rsp + 56]
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rsp + 32], rax
    call add_mag
    mov rax, qword ptr [rsp + 56]
    mov ecx, dword ptr [rax]
    mov rax, qword ptr [rsp + 48]
    mov dword ptr [rax], ecx
    jmp LBB21_13
LBB21_6:
    mov rax, qword ptr [rsp + 64]
    mov r9, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 64]
    mov r8, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 56]
    mov rdx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rax + 8]
    call cmp_mag
    mov dword ptr [rsp + 44], eax
    cmp dword ptr [rsp + 44], 0
    jne LBB21_8
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 16], 0
    mov rax, qword ptr [rsp + 48]
    mov dword ptr [rax], 0
    jmp LBB21_12
LBB21_8:
    cmp dword ptr [rsp + 44], 0
    jle LBB21_10
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 64]
    mov r9, qword ptr [rcx + 16]
    mov rcx, qword ptr [rsp + 64]
    mov r8, qword ptr [rcx + 8]
    mov rcx, qword ptr [rsp + 56]
    mov rdx, qword ptr [rcx + 16]
    mov rcx, qword ptr [rsp + 56]
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rsp + 32], rax
    call sub_mag
    mov rax, qword ptr [rsp + 56]
    mov ecx, dword ptr [rax]
    mov rax, qword ptr [rsp + 48]
    mov dword ptr [rax], ecx
    jmp LBB21_11
LBB21_10:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 56]
    mov r9, qword ptr [rcx + 16]
    mov rcx, qword ptr [rsp + 56]
    mov r8, qword ptr [rcx + 8]
    mov rcx, qword ptr [rsp + 64]
    mov rdx, qword ptr [rcx + 16]
    mov rcx, qword ptr [rsp + 64]
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rsp + 32], rax
    call sub_mag
    mov rax, qword ptr [rsp + 64]
    mov ecx, dword ptr [rax]
    mov rax, qword ptr [rsp + 48]
    mov dword ptr [rax], ecx
LBB21_11:
    jmp LBB21_12
LBB21_12:
    jmp LBB21_13
LBB21_13:
    mov rcx, qword ptr [rsp + 48]
    call bi_normalize
LBB21_14:
    add rsp, 72
    ret
bi_add ENDP

; bi_init
bi_init PROC
    push rax
    mov qword ptr [rsp], rcx
    mov rax, qword ptr [rsp]
    mov dword ptr [rax], 0
    mov rax, qword ptr [rsp]
    mov qword ptr [rax + 8], 0
    mov rax, qword ptr [rsp]
    mov qword ptr [rax + 16], 0
    mov rax, qword ptr [rsp]
    mov qword ptr [rax + 24], 0
    pop rax
    ret
bi_init ENDP

; bi_mul
bi_mul PROC
    sub rsp, 120
    mov qword ptr [rsp + 112], r8
    mov qword ptr [rsp + 104], rdx
    mov qword ptr [rsp + 96], rcx
    mov rax, qword ptr [rsp + 104]
    cmp dword ptr [rax], 0
    je LBB20_2
    mov rax, qword ptr [rsp + 112]
    cmp dword ptr [rax], 0
    jne LBB20_3
LBB20_2:
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax + 16], 0
    mov rax, qword ptr [rsp + 96]
    mov dword ptr [rax], 0
    jmp LBB20_15
LBB20_3:
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 112]
    add rax, qword ptr [rcx + 16]
    mov qword ptr [rsp + 88], rax
    mov rdx, qword ptr [rsp + 88]
    add rdx, 2
    mov rcx, qword ptr [rsp + 96]
    call bi_reserve
    mov r8, qword ptr [rsp + 88]
    add r8, 2
    shl r8, 2
    mov rax, qword ptr [rsp + 96]
    mov rcx, qword ptr [rax + 8]
    xor edx, edx
    call memset
    mov qword ptr [rsp + 80], 0
LBB20_4:
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 104]
    cmp rax, qword ptr [rcx + 16]
    jae LBB20_14
    mov qword ptr [rsp + 72], 0
    mov qword ptr [rsp + 64], 0
LBB20_6:
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 112]
    cmp rax, qword ptr [rcx + 16]
    jae LBB20_9
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 80]
    mov eax, dword ptr [rax + 4*rcx]
    mov rcx, qword ptr [rsp + 112]
    mov rcx, qword ptr [rcx + 8]
    mov rdx, qword ptr [rsp + 64]
    mov ecx, dword ptr [rcx + 4*rdx]
    imul rax, rcx
    mov rcx, qword ptr [rsp + 96]
    mov rcx, qword ptr [rcx + 8]
    mov rdx, qword ptr [rsp + 80]
    add rdx, qword ptr [rsp + 64]
    mov ecx, dword ptr [rcx + 4*rdx]
    add rax, rcx
    add rax, qword ptr [rsp + 72]
    mov qword ptr [rsp + 56], rax
    mov rax, 4294967295
    and rax, qword ptr [rsp + 56]
    mov edx, eax
    mov rax, qword ptr [rsp + 96]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 80]
    add rcx, qword ptr [rsp + 64]
    mov dword ptr [rax + 4*rcx], edx
    mov rax, qword ptr [rsp + 56]
    shr rax, 32
    mov qword ptr [rsp + 72], rax
    mov rax, qword ptr [rsp + 64]
    add rax, 1
    mov qword ptr [rsp + 64], rax
    jmp LBB20_6
LBB20_9:
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 112]
    add rax, qword ptr [rcx + 16]
    mov qword ptr [rsp + 48], rax
LBB20_10:
    cmp qword ptr [rsp + 72], 0
    je LBB20_12
    mov rax, qword ptr [rsp + 96]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 48]
    mov eax, dword ptr [rax + 4*rcx]
    add rax, qword ptr [rsp + 72]
    mov qword ptr [rsp + 40], rax
    mov rax, 4294967295
    and rax, qword ptr [rsp + 40]
    mov edx, eax
    mov rax, qword ptr [rsp + 96]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 48]
    mov dword ptr [rax + 4*rcx], edx
    mov rax, qword ptr [rsp + 40]
    shr rax, 32
    mov qword ptr [rsp + 72], rax
    mov rax, qword ptr [rsp + 48]
    add rax, 1
    mov qword ptr [rsp + 48], rax
    jmp LBB20_10
LBB20_12:
    jmp LBB20_13
LBB20_13:
    mov rax, qword ptr [rsp + 80]
    add rax, 1
    mov qword ptr [rsp + 80], rax
    jmp LBB20_4
LBB20_14:
    mov rcx, qword ptr [rsp + 88]
    add rcx, 1
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax + 16], rcx
    mov rax, qword ptr [rsp + 104]
    mov ecx, dword ptr [rax]
    mov rax, qword ptr [rsp + 112]
    imul ecx, dword ptr [rax]
    mov rax, qword ptr [rsp + 96]
    mov dword ptr [rax], ecx
    mov rcx, qword ptr [rsp + 96]
    call bi_normalize
LBB20_15:
    add rsp, 120
    ret
bi_mul ENDP

; bi_normalize
bi_normalize PROC
    sub rsp, 16
    mov qword ptr [rsp + 8], rcx
LBB224_1:
    mov rcx, qword ptr [rsp + 8]
    xor eax, eax
    cmp qword ptr [rcx + 16], 0
    mov byte ptr [rsp + 7], al
    jbe LBB224_3
    mov rax, qword ptr [rsp + 8]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 8]
    mov rcx, qword ptr [rcx + 16]
    sub rcx, 1
    cmp dword ptr [rax + 4*rcx], 0
    sete al
    mov byte ptr [rsp + 7], al
LBB224_3:
    mov al, byte ptr [rsp + 7]
    test al, 1
    jne LBB224_4
    jmp LBB224_5
LBB224_4:
    mov rax, qword ptr [rsp + 8]
    mov rcx, qword ptr [rax + 16]
    add rcx, -1
    mov qword ptr [rax + 16], rcx
    jmp LBB224_1
LBB224_5:
    mov rax, qword ptr [rsp + 8]
    cmp qword ptr [rax + 16], 0
    jne LBB224_7
    mov rax, qword ptr [rsp + 8]
    mov dword ptr [rax], 0
LBB224_7:
    add rsp, 16
    ret
bi_normalize ENDP

; bi_reserve
bi_reserve PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 24]
    cmp rax, qword ptr [rsp + 64]
    jb LBB30_2
    jmp LBB30_9
LBB30_2:
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax + 24], 0
    je LBB30_4
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 40], rax
    jmp LBB30_5
LBB30_4:
    mov eax, 4
    mov qword ptr [rsp + 40], rax
    jmp LBB30_5
LBB30_5:
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rsp + 48], rax
LBB30_6:
    mov rax, qword ptr [rsp + 48]
    cmp rax, qword ptr [rsp + 64]
    jae LBB30_8
    mov rax, qword ptr [rsp + 48]
    shl rax
    mov qword ptr [rsp + 48], rax
    jmp LBB30_6
LBB30_8:
    mov r8, qword ptr [rsp + 48]
    shl r8, 2
    mov rax, qword ptr [rsp + 56]
    mov rdx, qword ptr [rax + 24]
    shl rdx, 2
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rax + 8]
    call no_crt_realloc
    mov rcx, rax
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 24], rcx
LBB30_9:
    add rsp, 72
    ret
bi_reserve ENDP

; bi_set_i64
bi_set_i64 PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    cmp qword ptr [rsp + 48], 0
    jne LBB25_2
    mov rcx, qword ptr [rsp + 40]
    xor eax, eax
    mov edx, eax
    call bi_set_u64
    jmp LBB25_5
LBB25_2:
    cmp qword ptr [rsp + 48], 0
    jle LBB25_4
    mov rdx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    call bi_set_u64
    jmp LBB25_5
LBB25_4:
    mov rax, qword ptr [rsp + 48]
    add rax, 1
    xor ecx, ecx
    mov edx, ecx
    sub rdx, rax
    add rdx, 1
    mov rcx, qword ptr [rsp + 40]
    call bi_set_u64
    mov rax, qword ptr [rsp + 40]
    mov dword ptr [rax], -1
LBB25_5:
    add rsp, 56
    ret
bi_set_i64 ENDP

; bi_set_u64
bi_set_u64 PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    cmp qword ptr [rsp + 48], 0
    jne LBB229_2
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 16], 0
    mov rax, qword ptr [rsp + 40]
    mov dword ptr [rax], 0
    jmp LBB229_6
LBB229_2:
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 16], 0
LBB229_3:
    cmp qword ptr [rsp + 48], 0
    je LBB229_5
    mov rax, qword ptr [rsp + 40]
    mov rdx, qword ptr [rax + 16]
    add rdx, 1
    mov rcx, qword ptr [rsp + 40]
    call bi_reserve
    mov rax, 4294967295
    and rax, qword ptr [rsp + 48]
    mov edx, eax
    mov rax, qword ptr [rsp + 40]
    mov rax, qword ptr [rax + 8]
    mov r8, qword ptr [rsp + 40]
    mov rcx, qword ptr [r8 + 16]
    mov r9, rcx
    add r9, 1
    mov qword ptr [r8 + 16], r9
    mov dword ptr [rax + 4*rcx], edx
    mov rax, qword ptr [rsp + 48]
    shr rax, 32
    mov qword ptr [rsp + 48], rax
    jmp LBB229_3
LBB229_5:
    mov rax, qword ptr [rsp + 40]
    mov dword ptr [rax], 1
LBB229_6:
    add rsp, 56
    ret
bi_set_u64 ENDP

; bi_to_dec
bi_to_dec PROC
    sub rsp, 232
    mov qword ptr [rsp + 216], rcx
    mov rax, qword ptr [rsp + 216]
    cmp dword ptr [rax], 0
    jne LBB220_2
    lea rcx, [rip + Lstr_0005]
    call my_strdup
    mov qword ptr [rsp + 224], rax
    jmp LBB220_24
LBB220_2:
    lea rcx, [rsp + 184]
    call bi_init
    mov rax, qword ptr [rsp + 216]
    mov rdx, qword ptr [rax + 16]
    lea rcx, [rsp + 184]
    call bi_reserve
    mov qword ptr [rsp + 176], 0
LBB220_3:
    mov rax, qword ptr [rsp + 176]
    mov rcx, qword ptr [rsp + 216]
    cmp rax, qword ptr [rcx + 16]
    jae LBB220_6
    mov rax, qword ptr [rsp + 216]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 176]
    mov edx, dword ptr [rax + 4*rcx]
    mov rax, qword ptr [rsp + 192]
    mov rcx, qword ptr [rsp + 176]
    mov dword ptr [rax + 4*rcx], edx
    mov rax, qword ptr [rsp + 176]
    add rax, 1
    mov qword ptr [rsp + 176], rax
    jmp LBB220_3
LBB220_6:
    mov rax, qword ptr [rsp + 216]
    mov rax, qword ptr [rax + 16]
    mov qword ptr [rsp + 200], rax
    mov dword ptr [rsp + 184], 1
    mov qword ptr [rsp + 168], 8
    mov qword ptr [rsp + 160], 0
    mov rcx, qword ptr [rsp + 168]
    shl rcx, 2
    call no_crt_alloc
    mov qword ptr [rsp + 152], rax
LBB220_7:
    cmp qword ptr [rsp + 200], 0
    jbe LBB220_14
    mov qword ptr [rsp + 144], 0
    mov rax, qword ptr [rsp + 200]
    mov qword ptr [rsp + 136], rax
LBB220_9:
    mov rax, qword ptr [rsp + 136]
    mov rcx, rax
    add rcx, -1
    mov qword ptr [rsp + 136], rcx
    cmp rax, 0
    jbe LBB220_11
    mov rax, qword ptr [rsp + 144]
    shl rax, 32
    mov rcx, qword ptr [rsp + 192]
    mov rdx, qword ptr [rsp + 136]
    mov ecx, dword ptr [rcx + 4*rdx]
    or rax, rcx
    mov qword ptr [rsp + 128], rax
    mov rax, qword ptr [rsp + 128]
    mov ecx, 1000000000
    xor edx, edx
    div rcx
    mov edx, eax
    mov rax, qword ptr [rsp + 192]
    mov rcx, qword ptr [rsp + 136]
    mov dword ptr [rax + 4*rcx], edx
    mov rax, qword ptr [rsp + 128]
    mov ecx, 1000000000
    xor edx, edx
    div rcx
    mov qword ptr [rsp + 144], rdx
    jmp LBB220_9
LBB220_11:
    lea rcx, [rsp + 184]
    call bi_normalize
    mov rax, qword ptr [rsp + 160]
    cmp rax, qword ptr [rsp + 168]
    jne LBB220_13
    mov rax, qword ptr [rsp + 168]
    shl rax
    mov qword ptr [rsp + 168], rax
    mov rcx, qword ptr [rsp + 168]
    shl rcx, 2
    call no_crt_alloc
    mov qword ptr [rsp + 120], rax
    mov r8, qword ptr [rsp + 160]
    shl r8, 2
    mov rdx, qword ptr [rsp + 152]
    mov rcx, qword ptr [rsp + 120]
    call memcpy
    mov rax, qword ptr [rsp + 120]
    mov qword ptr [rsp + 152], rax
LBB220_13:
    mov rax, qword ptr [rsp + 144]
    mov edx, eax
    mov rax, qword ptr [rsp + 152]
    mov rcx, qword ptr [rsp + 160]
    mov r8, rcx
    add r8, 1
    mov qword ptr [rsp + 160], r8
    mov dword ptr [rax + 4*rcx], edx
    jmp LBB220_7
LBB220_14:
    lea rdx, [rsp + 88]
    mov rax, qword ptr [rsp + 152]
    mov rcx, qword ptr [rsp + 160]
    sub rcx, 1
    mov eax, dword ptr [rax + 4*rcx]
    mov ecx, eax
    call itoa10
    mov dword ptr [rsp + 84], eax
    movsxd rax, dword ptr [rsp + 84]
    mov byte ptr [rsp + rax + 88], 0
    mov rax, qword ptr [rsp + 216]
    mov edx, dword ptr [rax]
    xor eax, eax
    mov ecx, 1
    cmp edx, 0
    cmovl eax, ecx
    cdqe
    movsxd rcx, dword ptr [rsp + 84]
    add rax, rcx
    mov rcx, qword ptr [rsp + 160]
    sub rcx, 1
    imul rcx, rcx, 9
    add rax, rcx
    mov qword ptr [rsp + 72], rax
    mov rcx, qword ptr [rsp + 72]
    add rcx, 1
    call no_crt_alloc
    mov qword ptr [rsp + 64], rax
    mov qword ptr [rsp + 56], 0
    mov rax, qword ptr [rsp + 216]
    cmp dword ptr [rax], 0
    jge LBB220_16
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 56]
    mov rdx, rcx
    add rdx, 1
    mov qword ptr [rsp + 56], rdx
    mov byte ptr [rax + rcx], 45
LBB220_16:
    mov rdx, qword ptr [rsp + 64]
    add rdx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 152]
    mov rcx, qword ptr [rsp + 160]
    sub rcx, 1
    mov eax, dword ptr [rax + 4*rcx]
    mov ecx, eax
    call itoa10
    cdqe
    add rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 56], rax
    mov rax, qword ptr [rsp + 160]
    sub rax, 1
    mov qword ptr [rsp + 48], rax
LBB220_17:
    mov rax, qword ptr [rsp + 48]
    mov rcx, rax
    add rcx, -1
    mov qword ptr [rsp + 48], rcx
    cmp rax, 0
    jbe LBB220_23
    lea rdx, [rsp + 88]
    mov rax, qword ptr [rsp + 152]
    mov rcx, qword ptr [rsp + 48]
    mov eax, dword ptr [rax + 4*rcx]
    mov ecx, eax
    call itoa10
    mov dword ptr [rsp + 44], eax
    movsxd rax, dword ptr [rsp + 44]
    mov byte ptr [rsp + rax + 88], 0
    mov dword ptr [rsp + 40], 0
LBB220_19:
    mov eax, dword ptr [rsp + 40]
    mov ecx, 9
    sub ecx, dword ptr [rsp + 44]
    cmp eax, ecx
    jge LBB220_22
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 56]
    mov rdx, rcx
    add rdx, 1
    mov qword ptr [rsp + 56], rdx
    mov byte ptr [rax + rcx], 48
    mov eax, dword ptr [rsp + 40]
    add eax, 1
    mov dword ptr [rsp + 40], eax
    jmp LBB220_19
LBB220_22:
    lea rdx, [rsp + 88]
    mov rcx, qword ptr [rsp + 64]
    add rcx, qword ptr [rsp + 56]
    call my_strcpy
    movsxd rax, dword ptr [rsp + 44]
    add rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 56], rax
    jmp LBB220_17
LBB220_23:
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 56]
    mov byte ptr [rax + rcx], 0
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rsp + 224], rax
LBB220_24:
    mov rax, qword ptr [rsp + 224]
    add rsp, 232
    ret
bi_to_dec ENDP

; bigint_fits_i64
bigint_fits_i64 PROC
    sub rsp, 24
    mov qword ptr [rsp + 8], rcx
    mov rax, qword ptr [rsp + 8]
    cmp qword ptr [rax + 16], 0
    jne LBB49_2
    mov dword ptr [rsp + 20], 1
    jmp LBB49_9
LBB49_2:
    mov rax, qword ptr [rsp + 8]
    cmp qword ptr [rax + 16], 2
    jbe LBB49_4
    mov dword ptr [rsp + 20], 0
    jmp LBB49_9
LBB49_4:
    mov rax, qword ptr [rsp + 8]
    mov rax, qword ptr [rax + 8]
    mov eax, dword ptr [rax]
    mov qword ptr [rsp], rax
    mov rax, qword ptr [rsp + 8]
    cmp qword ptr [rax + 16], 2
    jne LBB49_6
    mov rax, qword ptr [rsp + 8]
    mov rax, qword ptr [rax + 8]
    mov eax, dword ptr [rax + 4]
    shl rax, 32
    or rax, qword ptr [rsp]
    mov qword ptr [rsp], rax
LBB49_6:
    mov rax, qword ptr [rsp + 8]
    cmp dword ptr [rax], 0
    jge LBB49_8
    mov rax, -9223372036854775808
    cmp qword ptr [rsp], rax
    setbe al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 20], eax
    jmp LBB49_9
LBB49_8:
    mov rax, 9223372036854775807
    cmp qword ptr [rsp], rax
    setbe al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 20], eax
LBB49_9:
    mov eax, dword ptr [rsp + 20]
    add rsp, 24
    ret
bigint_fits_i64 ENDP

; bigint_low_i64
bigint_low_i64 PROC
    sub rsp, 16
    mov qword ptr [rsp + 8], rcx
    mov qword ptr [rsp], 0
    mov rax, qword ptr [rsp + 8]
    cmp qword ptr [rax + 16], 0
    jbe LBB50_2
    mov rax, qword ptr [rsp + 8]
    mov rax, qword ptr [rax + 8]
    mov eax, dword ptr [rax]
    mov qword ptr [rsp], rax
LBB50_2:
    mov rax, qword ptr [rsp + 8]
    cmp qword ptr [rax + 16], 1
    jbe LBB50_4
    mov rax, qword ptr [rsp + 8]
    mov rax, qword ptr [rax + 8]
    mov eax, dword ptr [rax + 4]
    shl rax, 32
    or rax, qword ptr [rsp]
    mov qword ptr [rsp], rax
LBB50_4:
    mov rax, qword ptr [rsp + 8]
    cmp dword ptr [rax], 0
    jge LBB50_6
    xor eax, eax
    sub rax, qword ptr [rsp]
    mov qword ptr [rsp], rax
LBB50_6:
    mov rax, qword ptr [rsp]
    add rsp, 16
    ret
bigint_low_i64 ENDP

; builtin_list
builtin_list PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov rdx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    call collect_iterable
    add rsp, 56
    ret
builtin_list ENDP

; builtin_list_append
builtin_list_append PROC
    sub rsp, 72
    mov dword ptr [rsp + 68], r8d
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    cmp dword ptr [rsp + 68], 2
    jl LBB122_3
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 5
    jne LBB122_3
    mov rax, qword ptr [rsp + 56]
    mov rdx, qword ptr [rax + 8]
    lea rcx, [rsp + 32]
    call value_clone
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax + 8]
    lea rdx, [rsp + 32]
    call list_push_raw
LBB122_3:
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], 0
    add rsp, 72
    ret
builtin_list_append ENDP

; builtin_list_clear
builtin_list_clear PROC
    sub rsp, 88
    mov dword ptr [rsp + 84], r8d
    mov qword ptr [rsp + 72], rdx
    mov qword ptr [rsp + 64], rcx
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rax + 8], 0
    cmp dword ptr [rsp + 84], 1
    jge LBB124_2
    jmp LBB124_11
LBB124_2:
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rax]
    call deref_ptr
    mov qword ptr [rsp + 56], rax
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 5
    je LBB124_4
    lea rcx, [rip + Lstr_0153]
    call runtime_raise_error
    jmp LBB124_11
LBB124_4:
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    cmp qword ptr [rsp + 48], 0
    jne LBB124_6
    jmp LBB124_11
LBB124_6:
    mov qword ptr [rsp + 40], 0
LBB124_7:
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 48]
    cmp rax, qword ptr [rcx]
    jge LBB124_10
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 40]
    shl rax, 4
    add rcx, rax
    call value_destroy
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 40]
    shl rcx, 4
    add rax, rcx
    mov qword ptr [rax], 3
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 40]
    shl rcx, 4
    add rax, rcx
    mov qword ptr [rax + 8], 0
    mov rax, qword ptr [rsp + 40]
    add rax, 1
    mov qword ptr [rsp + 40], rax
    jmp LBB124_7
LBB124_10:
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], 0
LBB124_11:
    add rsp, 88
    ret
builtin_list_clear ENDP

; builtin_list_pop
builtin_list_pop PROC
    sub rsp, 56
    mov dword ptr [rsp + 52], r8d
    mov qword ptr [rsp + 40], rdx
    mov qword ptr [rsp + 32], rcx
    cmp dword ptr [rsp + 52], 1
    jge LBB123_2
    lea rcx, [rip + Lstr_0140]
    call runtime_raise_error
    jmp LBB123_3
LBB123_2:
    mov rax, qword ptr [rsp + 40]
    mov rdx, qword ptr [rax]
    mov rcx, qword ptr [rsp + 32]
    call list_pop_impl
LBB123_3:
    add rsp, 56
    ret
builtin_list_pop ENDP

; builtin_write
builtin_write PROC
    sub rsp, 88
    mov dword ptr [rsp + 84], r9d
    mov dword ptr [rsp + 80], r8d
    mov qword ptr [rsp + 72], rdx
    mov qword ptr [rsp + 64], rcx
    mov dword ptr [rsp + 60], 0
LBB60_1:
    mov eax, dword ptr [rsp + 60]
    cmp eax, dword ptr [rsp + 80]
    jge LBB60_12
    mov rax, qword ptr [rsp + 72]
    movsxd rcx, dword ptr [rsp + 60]
    mov rdx, qword ptr [rax + 8*rcx]
    lea rcx, [rsp + 40]
    call runtime_str
    cmp dword ptr [rsp + 60], 0
    je LBB60_7
    cmp dword ptr [rsp + 84], 0
    je LBB60_5
    lea rcx, [rip + Lstr_0003]
    mov edx, 1
    call write_str_err
    jmp LBB60_6
LBB60_5:
    lea rcx, [rip + Lstr_0003]
    mov edx, 1
    call write_str
LBB60_6:
    jmp LBB60_7
LBB60_7:
    cmp dword ptr [rsp + 84], 0
    je LBB60_9
    mov rcx, qword ptr [rsp + 48]
    call my_strlen
    mov rdx, rax
    mov rcx, qword ptr [rsp + 48]
    call write_str_err
    jmp LBB60_10
LBB60_9:
    mov rcx, qword ptr [rsp + 48]
    call my_strlen
    mov rdx, rax
    mov rcx, qword ptr [rsp + 48]
    call write_str
LBB60_10:
    jmp LBB60_11
LBB60_11:
    mov eax, dword ptr [rsp + 60]
    add eax, 1
    mov dword ptr [rsp + 60], eax
    jmp LBB60_1
LBB60_12:
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rax + 8], 0
    add rsp, 88
    ret
builtin_write ENDP

; call_bound
call_bound PROC
    sub rsp, 1864
    mov rax, qword ptr [rsp + 1928]
    mov eax, dword ptr [rsp + 1920]
    mov rax, qword ptr [rsp + 1912]
    mov rax, qword ptr [rsp + 1904]
    mov qword ptr [rsp + 1856], r9
    mov qword ptr [rsp + 1848], r8
    mov qword ptr [rsp + 1840], rdx
    mov qword ptr [rsp + 1832], rcx
    cmp qword ptr [rsp + 1848], 0
    jne LBB225_10
    mov qword ptr [rsp + 1816], 11
    mov rax, qword ptr [rsp + 1904]
    mov qword ptr [rsp + 1824], rax
    mov dword ptr [rsp + 1540], 0
    cmp qword ptr [rsp + 1904], 0
    je LBB225_3
    mov eax, dword ptr [rsp + 1540]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 1540], ecx
    cdqe
    lea rcx, [rsp + 1816]
    mov qword ptr [rsp + 8*rax + 1544], rcx
LBB225_3:
    mov dword ptr [rsp + 1536], 0
LBB225_4:
    mov ecx, dword ptr [rsp + 1536]
    xor eax, eax
    cmp ecx, dword ptr [rsp + 1920]
    mov byte ptr [rsp + 47], al
    jge LBB225_6
    cmp dword ptr [rsp + 1540], 34
    setl al
    mov byte ptr [rsp + 47], al
LBB225_6:
    mov al, byte ptr [rsp + 47]
    test al, 1
    jne LBB225_7
    jmp LBB225_9
LBB225_7:
    mov rax, qword ptr [rsp + 1912]
    movsxd rcx, dword ptr [rsp + 1536]
    mov rcx, qword ptr [rax + 8*rcx]
    mov eax, dword ptr [rsp + 1540]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 1540], edx
    cdqe
    mov qword ptr [rsp + 8*rax + 1544], rcx
    mov eax, dword ptr [rsp + 1536]
    add eax, 1
    mov dword ptr [rsp + 1536], eax
    jmp LBB225_4
LBB225_9:
    mov rax, qword ptr [rsp + 1840]
    mov r8d, dword ptr [rsp + 1540]
    lea rdx, [rsp + 1544]
    mov rcx, qword ptr [rsp + 1832]
    call rax
    jmp LBB225_70
LBB225_10:
    mov rax, qword ptr [rsp + 1848]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 1528], rax
    cmp qword ptr [rsp + 1528], 32
    jle LBB225_12
    mov qword ptr [rsp + 1528], 32
LBB225_12:
    mov dword ptr [rsp + 244], 0
    mov dword ptr [rsp + 240], 0
    mov rax, qword ptr [rsp + 1848]
    mov rax, qword ptr [rax + 24]
    mov dword ptr [rsp + 236], eax
    mov rax, qword ptr [rsp + 1848]
    mov rax, qword ptr [rax + 32]
    mov dword ptr [rsp + 232], eax
    mov qword ptr [rsp + 216], 11
    mov rax, qword ptr [rsp + 1904]
    mov qword ptr [rsp + 224], rax
    mov dword ptr [rsp + 212], 0
LBB225_13:
    movsxd rax, dword ptr [rsp + 212]
    cmp rax, qword ptr [rsp + 1528]
    jge LBB225_66
    mov rax, qword ptr [rsp + 1848]
    mov rax, qword ptr [rax + 8]
    movsxd rcx, dword ptr [rsp + 212]
    mov rax, qword ptr [rax + 8*rcx]
    mov qword ptr [rsp + 200], rax
    mov eax, dword ptr [rsp + 212]
    cmp eax, dword ptr [rsp + 236]
    jne LBB225_20
    call list_new
    mov qword ptr [rsp + 192], rax
LBB225_16:
    mov eax, dword ptr [rsp + 240]
    cmp eax, dword ptr [rsp + 1920]
    jge LBB225_19
    mov rax, qword ptr [rsp + 1912]
    movsxd rcx, dword ptr [rsp + 240]
    mov rax, qword ptr [rax + 8*rcx]
    mov rcx, qword ptr [rsp + 192]
    mov rdx, qword ptr [rax]
    mov qword ptr [rsp + 176], rdx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 184], rax
    lea rdx, [rsp + 176]
    call list_push_raw
    mov eax, dword ptr [rsp + 240]
    add eax, 1
    mov dword ptr [rsp + 240], eax
    jmp LBB225_16
LBB225_19:
    mov eax, dword ptr [rsp + 244]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 244], ecx
    movsxd rcx, eax
    lea rax, [rsp + 248]
    shl rcx, 4
    add rax, rcx
    mov qword ptr [rsp + 168], rax
    mov rax, qword ptr [rsp + 168]
    mov qword ptr [rax], 5
    mov rcx, qword ptr [rsp + 192]
    mov rax, qword ptr [rsp + 168]
    mov qword ptr [rax + 8], rcx
    mov rcx, qword ptr [rsp + 168]
    movsxd rax, dword ptr [rsp + 212]
    mov qword ptr [rsp + 8*rax + 1272], rcx
    jmp LBB225_65
LBB225_20:
    mov eax, dword ptr [rsp + 212]
    cmp eax, dword ptr [rsp + 232]
    jne LBB225_39
    call dict_new
    mov qword ptr [rsp + 160], rax
    cmp qword ptr [rsp + 1928], 0
    je LBB225_38
    mov rax, qword ptr [rsp + 1928]
    cmp qword ptr [rax], 6
    jne LBB225_38
    mov rax, qword ptr [rsp + 1928]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 152], rax
    mov rax, qword ptr [rsp + 152]
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 144], rax
LBB225_24:
    cmp qword ptr [rsp + 144], 0
    je LBB225_37
    mov dword ptr [rsp + 140], 0
    mov dword ptr [rsp + 136], 0
LBB225_26:
    movsxd rax, dword ptr [rsp + 136]
    cmp rax, qword ptr [rsp + 1528]
    jge LBB225_33
    mov rax, qword ptr [rsp + 144]
    cmp qword ptr [rax], 2
    jne LBB225_31
    mov rax, qword ptr [rsp + 1848]
    mov rax, qword ptr [rax + 8]
    movsxd rcx, dword ptr [rsp + 136]
    cmp qword ptr [rax + 8*rcx], 0
    je LBB225_31
    mov rax, qword ptr [rsp + 1848]
    mov rax, qword ptr [rax + 8]
    movsxd rcx, dword ptr [rsp + 136]
    mov rdx, qword ptr [rax + 8*rcx]
    mov rax, qword ptr [rsp + 144]
    mov rcx, qword ptr [rax + 8]
    call my_strcmp
    cmp eax, 0
    jne LBB225_31
    mov dword ptr [rsp + 140], 1
    jmp LBB225_33
LBB225_31:
    jmp LBB225_32
LBB225_32:
    mov eax, dword ptr [rsp + 136]
    add eax, 1
    mov dword ptr [rsp + 136], eax
    jmp LBB225_26
LBB225_33:
    cmp dword ptr [rsp + 140], 0
    jne LBB225_35
    mov rax, qword ptr [rsp + 144]
    mov rdx, qword ptr [rsp + 144]
    mov rcx, qword ptr [rsp + 160]
    mov r8, qword ptr [rdx]
    mov qword ptr [rsp + 120], r8
    mov rdx, qword ptr [rdx + 8]
    mov qword ptr [rsp + 128], rdx
    mov rdx, qword ptr [rax + 16]
    mov qword ptr [rsp + 104], rdx
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 112], rax
    lea rdx, [rsp + 120]
    lea r8, [rsp + 104]
    call dict_put_raw
LBB225_35:
    jmp LBB225_36
LBB225_36:
    mov rax, qword ptr [rsp + 144]
    mov rax, qword ptr [rax + 40]
    mov qword ptr [rsp + 144], rax
    jmp LBB225_24
LBB225_37:
    jmp LBB225_38
LBB225_38:
    mov eax, dword ptr [rsp + 244]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 244], ecx
    movsxd rcx, eax
    lea rax, [rsp + 248]
    shl rcx, 4
    add rax, rcx
    mov qword ptr [rsp + 96], rax
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax], 6
    mov rcx, qword ptr [rsp + 160]
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax + 8], rcx
    mov rcx, qword ptr [rsp + 96]
    movsxd rax, dword ptr [rsp + 212]
    mov qword ptr [rsp + 8*rax + 1272], rcx
    jmp LBB225_65
LBB225_39:
    cmp dword ptr [rsp + 212], 0
    jne LBB225_42
    cmp qword ptr [rsp + 1904], 0
    je LBB225_42
    movsxd rax, dword ptr [rsp + 212]
    lea rcx, [rsp + 216]
    mov qword ptr [rsp + 8*rax + 1272], rcx
    jmp LBB225_65
LBB225_42:
    mov qword ptr [rsp + 88], 0
    mov al, 1
    cmp dword ptr [rsp + 236], 0
    mov byte ptr [rsp + 46], al
    jl LBB225_44
    mov eax, dword ptr [rsp + 212]
    cmp eax, dword ptr [rsp + 236]
    setl al
    mov byte ptr [rsp + 46], al
LBB225_44:
    mov al, byte ptr [rsp + 46]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 84], eax
    cmp dword ptr [rsp + 84], 0
    je LBB225_47
    mov eax, dword ptr [rsp + 240]
    cmp eax, dword ptr [rsp + 1920]
    jge LBB225_47
    mov rax, qword ptr [rsp + 1912]
    mov ecx, dword ptr [rsp + 240]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 240], edx
    movsxd rcx, ecx
    mov rax, qword ptr [rax + 8*rcx]
    mov qword ptr [rsp + 88], rax
    jmp LBB225_54
LBB225_47:
    mov rdx, qword ptr [rsp + 200]
    mov rcx, qword ptr [rsp + 1928]
    lea r8, [rsp + 64]
    call kw_lookup
    cmp eax, 0
    je LBB225_49
    lea rax, [rsp + 64]
    mov qword ptr [rsp + 88], rax
    jmp LBB225_53
LBB225_49:
    cmp qword ptr [rsp + 1856], 0
    je LBB225_52
    mov rax, qword ptr [rsp + 1856]
    movsxd rcx, dword ptr [rsp + 212]
    shl rcx, 4
    add rax, rcx
    cmp qword ptr [rax], -1
    je LBB225_52
    mov rax, qword ptr [rsp + 1856]
    movsxd rcx, dword ptr [rsp + 212]
    shl rcx, 4
    add rax, rcx
    mov qword ptr [rsp + 88], rax
LBB225_52:
    jmp LBB225_53
LBB225_53:
    jmp LBB225_54
LBB225_54:
    cmp qword ptr [rsp + 88], 0
    jne LBB225_56
    lea rcx, [rip + Lstr_0154]
    call runtime_raise_error
    mov eax, dword ptr [rsp + 244]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 244], ecx
    cdqe
    lea rcx, [rsp + 248]
    shl rax, 4
    add rcx, rax
    movsxd rax, dword ptr [rsp + 212]
    mov qword ptr [rsp + 8*rax + 1272], rcx
    movsxd rax, dword ptr [rsp + 212]
    mov rax, qword ptr [rsp + 8*rax + 1272]
    mov qword ptr [rax], 4
    jmp LBB225_65
LBB225_56:
    mov eax, dword ptr [rsp + 244]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 244], ecx
    movsxd rcx, eax
    lea rax, [rsp + 248]
    shl rcx, 4
    add rax, rcx
    mov qword ptr [rsp + 56], rax
    mov rax, qword ptr [rsp + 1848]
    cmp qword ptr [rax + 16], 0
    je LBB225_58
    mov rax, qword ptr [rsp + 1848]
    mov rax, qword ptr [rax + 16]
    movsxd rcx, dword ptr [rsp + 212]
    mov rax, qword ptr [rax + 8*rcx]
    mov qword ptr [rsp + 32], rax
    jmp LBB225_59
LBB225_58:
    xor eax, eax
    mov qword ptr [rsp + 32], rax
    jmp LBB225_59
LBB225_59:
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rsp + 48], rax
    cmp qword ptr [rsp + 48], 0
    je LBB225_63
    mov rax, qword ptr [rsp + 48]
    movsx eax, byte ptr [rax]
    cmp eax, 0
    je LBB225_63
    mov rcx, qword ptr [rsp + 48]
    lea rdx, [rip + Lstr_0039]
    call my_strcmp
    cmp eax, 0
    je LBB225_63
    mov r8, qword ptr [rsp + 48]
    mov rdx, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 56]
    call runtime_convert
    jmp LBB225_64
LBB225_63:
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 88]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
LBB225_64:
    mov rcx, qword ptr [rsp + 56]
    movsxd rax, dword ptr [rsp + 212]
    mov qword ptr [rsp + 8*rax + 1272], rcx
LBB225_65:
    mov eax, dword ptr [rsp + 212]
    add eax, 1
    mov dword ptr [rsp + 212], eax
    jmp LBB225_13
LBB225_66:
    mov eax, dword ptr [rsp + 240]
    cmp eax, dword ptr [rsp + 1920]
    jge LBB225_69
    cmp dword ptr [rsp + 236], 0
    jge LBB225_69
    lea rcx, [rip + Lstr_0158]
    call runtime_raise_error
LBB225_69:
    mov rax, qword ptr [rsp + 1840]
    mov rcx, qword ptr [rsp + 1528]
    mov r8d, ecx
    lea rdx, [rsp + 1272]
    mov rcx, qword ptr [rsp + 1832]
    call rax
LBB225_70:
    add rsp, 1864
    ret
call_bound ENDP

; cap_key
cap_key PROC
    sub rsp, 16
    mov rax, rcx
    mov qword ptr [rsp + 8], rcx
    mov qword ptr [rsp], rdx
    mov qword ptr [rcx], 2
    mov qword ptr [rcx + 8], 0
    mov rdx, qword ptr [rsp]
    mov qword ptr [rcx + 8], rdx
    add rsp, 16
    ret
cap_key ENDP

; choose_overload
choose_overload PROC
    sub rsp, 152
    mov dword ptr [rsp + 148], r8d
    mov qword ptr [rsp + 136], rdx
    mov qword ptr [rsp + 128], rcx
    mov qword ptr [rsp + 120], 0
    mov dword ptr [rsp + 116], 2147483647
    mov rax, qword ptr [rsp + 128]
    mov qword ptr [rsp + 104], rax
LBB236_1:
    cmp qword ptr [rsp + 104], 0
    je LBB236_57
    mov rax, qword ptr [rsp + 104]
    cmp qword ptr [rax + 32], 0
    jne LBB236_6
    cmp qword ptr [rsp + 120], 0
    jne LBB236_5
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rsp + 120], rax
LBB236_5:
    jmp LBB236_56
LBB236_6:
    mov rax, qword ptr [rsp + 104]
    mov rdx, qword ptr [rax + 24]
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rax + 32]
    call sig_min_args
    mov dword ptr [rsp + 100], eax
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rax + 32]
    call sig_max_args
    mov dword ptr [rsp + 96], eax
    mov eax, dword ptr [rsp + 148]
    cmp eax, dword ptr [rsp + 100]
    jl LBB236_8
    mov eax, dword ptr [rsp + 148]
    cmp eax, dword ptr [rsp + 96]
    jle LBB236_9
LBB236_8:
    jmp LBB236_56
LBB236_9:
    mov dword ptr [rsp + 92], 0
    mov dword ptr [rsp + 88], 0
    mov dword ptr [rsp + 84], 1
    mov dword ptr [rsp + 80], 0
LBB236_10:
    movsxd rax, dword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 104]
    mov rcx, qword ptr [rcx + 32]
    cmp rax, qword ptr [rcx]
    jge LBB236_51
    movsxd rax, dword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 104]
    mov rcx, qword ptr [rcx + 32]
    cmp rax, qword ptr [rcx + 24]
    je LBB236_13
    movsxd rax, dword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 104]
    mov rcx, qword ptr [rcx + 32]
    cmp rax, qword ptr [rcx + 32]
    jne LBB236_14
LBB236_13:
    jmp LBB236_50
LBB236_14:
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax + 32]
    cmp qword ptr [rax + 24], 0
    jl LBB236_17
    movsxd rax, dword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 104]
    mov rcx, qword ptr [rcx + 32]
    cmp rax, qword ptr [rcx + 24]
    jle LBB236_17
    mov dword ptr [rsp + 76], 1
    jmp LBB236_18
LBB236_17:
    mov eax, dword ptr [rsp + 80]
    cmp eax, dword ptr [rsp + 148]
    setl al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 76], eax
LBB236_18:
    cmp dword ptr [rsp + 76], 0
    jne LBB236_20
    mov eax, dword ptr [rsp + 88]
    add eax, 1
    mov dword ptr [rsp + 88], eax
LBB236_20:
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax + 32]
    cmp qword ptr [rax + 16], 0
    je LBB236_22
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax + 32]
    mov rax, qword ptr [rax + 16]
    movsxd rcx, dword ptr [rsp + 80]
    mov rax, qword ptr [rax + 8*rcx]
    mov qword ptr [rsp + 48], rax
    jmp LBB236_23
LBB236_22:
    xor eax, eax
    mov qword ptr [rsp + 48], rax
    jmp LBB236_23
LBB236_23:
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rsp + 64], rax
    cmp qword ptr [rsp + 64], 0
    je LBB236_49
    mov rax, qword ptr [rsp + 64]
    movsx eax, byte ptr [rax]
    cmp eax, 0
    je LBB236_49
    cmp dword ptr [rsp + 76], 0
    je LBB236_49
    mov eax, dword ptr [rsp + 80]
    cmp eax, dword ptr [rsp + 148]
    jge LBB236_49
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0032]
    call my_strcmp
    mov ecx, eax
    mov al, 1
    cmp ecx, 0
    mov byte ptr [rsp + 47], al
    je LBB236_32
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0028]
    call my_strcmp
    mov ecx, eax
    mov al, 1
    cmp ecx, 0
    mov byte ptr [rsp + 47], al
    je LBB236_32
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0029]
    call my_strcmp
    mov ecx, eax
    mov al, 1
    cmp ecx, 0
    mov byte ptr [rsp + 47], al
    je LBB236_32
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0065]
    call my_strcmp
    mov ecx, eax
    mov al, 1
    cmp ecx, 0
    mov byte ptr [rsp + 47], al
    je LBB236_32
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0073]
    call my_strcmp
    cmp eax, 0
    sete al
    mov byte ptr [rsp + 47], al
LBB236_32:
    mov al, byte ptr [rsp + 47]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 60], eax
    mov rax, qword ptr [rsp + 136]
    movsxd rcx, dword ptr [rsp + 80]
    mov rcx, qword ptr [rax + 8*rcx]
    mov al, 1
    cmp qword ptr [rcx], 0
    mov byte ptr [rsp + 46], al
    je LBB236_38
    mov rax, qword ptr [rsp + 136]
    movsxd rcx, dword ptr [rsp + 80]
    mov rcx, qword ptr [rax + 8*rcx]
    mov al, 1
    cmp qword ptr [rcx], 20
    mov byte ptr [rsp + 46], al
    je LBB236_38
    mov rax, qword ptr [rsp + 136]
    movsxd rcx, dword ptr [rsp + 80]
    mov rcx, qword ptr [rax + 8*rcx]
    mov al, 1
    cmp qword ptr [rcx], 22
    mov byte ptr [rsp + 46], al
    je LBB236_38
    mov rax, qword ptr [rsp + 136]
    movsxd rcx, dword ptr [rsp + 80]
    mov rcx, qword ptr [rax + 8*rcx]
    mov al, 1
    cmp qword ptr [rcx], 1
    mov byte ptr [rsp + 46], al
    je LBB236_38
    mov rax, qword ptr [rsp + 136]
    movsxd rcx, dword ptr [rsp + 80]
    mov rcx, qword ptr [rax + 8*rcx]
    mov al, 1
    cmp qword ptr [rcx], 21
    mov byte ptr [rsp + 46], al
    je LBB236_38
    mov rax, qword ptr [rsp + 136]
    movsxd rcx, dword ptr [rsp + 80]
    mov rax, qword ptr [rax + 8*rcx]
    cmp qword ptr [rax], 19
    sete al
    mov byte ptr [rsp + 46], al
LBB236_38:
    mov al, byte ptr [rsp + 46]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 56], eax
    mov rdx, qword ptr [rsp + 64]
    mov rax, qword ptr [rsp + 136]
    movsxd rcx, dword ptr [rsp + 80]
    mov rcx, qword ptr [rax + 8*rcx]
    call value_is_exact_type
    cmp eax, 0
    je LBB236_40
    jmp LBB236_48
LBB236_40:
    cmp dword ptr [rsp + 60], 0
    je LBB236_43
    cmp dword ptr [rsp + 56], 0
    je LBB236_43
    mov eax, dword ptr [rsp + 92]
    add eax, 1
    mov dword ptr [rsp + 92], eax
    jmp LBB236_47
LBB236_43:
    mov rdx, qword ptr [rsp + 64]
    mov rax, qword ptr [rsp + 136]
    movsxd rcx, dword ptr [rsp + 80]
    mov rcx, qword ptr [rax + 8*rcx]
    call value_is_type
    cmp eax, 0
    je LBB236_45
    jmp LBB236_46
LBB236_45:
    mov dword ptr [rsp + 84], 0
LBB236_46:
    jmp LBB236_47
LBB236_47:
    jmp LBB236_48
LBB236_48:
    jmp LBB236_49
LBB236_49:
    jmp LBB236_50
LBB236_50:
    mov eax, dword ptr [rsp + 80]
    add eax, 1
    mov dword ptr [rsp + 80], eax
    jmp LBB236_10
LBB236_51:
    cmp dword ptr [rsp + 84], 0
    jne LBB236_53
    jmp LBB236_56
LBB236_53:
    imul eax, dword ptr [rsp + 88], 10
    add eax, dword ptr [rsp + 92]
    mov dword ptr [rsp + 92], eax
    mov eax, dword ptr [rsp + 92]
    cmp eax, dword ptr [rsp + 116]
    jge LBB236_55
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rsp + 120], rax
    mov eax, dword ptr [rsp + 92]
    mov dword ptr [rsp + 116], eax
LBB236_55:
    jmp LBB236_56
LBB236_56:
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax + 40]
    mov qword ptr [rsp + 104], rax
    jmp LBB236_1
LBB236_57:
    cmp qword ptr [rsp + 120], 0
    je LBB236_59
    mov rax, qword ptr [rsp + 120]
    mov qword ptr [rsp + 32], rax
    jmp LBB236_60
LBB236_59:
    mov rax, qword ptr [rsp + 128]
    mov qword ptr [rsp + 32], rax
LBB236_60:
    mov rax, qword ptr [rsp + 32]
    add rsp, 152
    ret
choose_overload ENDP

; clear_exc_value
clear_exc_value PROC
    mov dword ptr [rip + exc_value_set], 0
    mov qword ptr [rip + exc_class], 0
    ret
clear_exc_value ENDP

; cmp_mag
cmp_mag PROC
    sub rsp, 48
    mov qword ptr [rsp + 32], r9
    mov qword ptr [rsp + 24], r8
    mov qword ptr [rsp + 16], rdx
    mov qword ptr [rsp + 8], rcx
    mov rax, qword ptr [rsp + 16]
    cmp rax, qword ptr [rsp + 32]
    je LBB52_2
    mov rdx, qword ptr [rsp + 16]
    mov r8, qword ptr [rsp + 32]
    mov eax, 1
    mov ecx, 4294967295
    cmp rdx, r8
    cmovb eax, ecx
    mov dword ptr [rsp + 44], eax
    jmp LBB52_8
LBB52_2:
    mov rax, qword ptr [rsp + 16]
    mov qword ptr [rsp], rax
LBB52_3:
    mov rax, qword ptr [rsp]
    mov rcx, rax
    add rcx, -1
    mov qword ptr [rsp], rcx
    cmp rax, 0
    jbe LBB52_7
    mov rax, qword ptr [rsp + 8]
    mov rcx, qword ptr [rsp]
    mov eax, dword ptr [rax + 4*rcx]
    mov rcx, qword ptr [rsp + 24]
    mov rdx, qword ptr [rsp]
    cmp eax, dword ptr [rcx + 4*rdx]
    je LBB52_6
    mov rax, qword ptr [rsp + 8]
    mov rcx, qword ptr [rsp]
    mov edx, dword ptr [rax + 4*rcx]
    mov rax, qword ptr [rsp + 24]
    mov rcx, qword ptr [rsp]
    mov r8d, dword ptr [rax + 4*rcx]
    mov eax, 1
    mov ecx, 4294967295
    cmp edx, r8d
    cmovb eax, ecx
    mov dword ptr [rsp + 44], eax
    jmp LBB52_8
LBB52_6:
    jmp LBB52_3
LBB52_7:
    mov dword ptr [rsp + 44], 0
LBB52_8:
    mov eax, dword ptr [rsp + 44]
    add rsp, 48
    ret
cmp_mag ENDP

; collect_iterable
collect_iterable PROC
    sub rsp, 216
    mov qword ptr [rsp + 208], rdx
    mov qword ptr [rsp + 200], rcx
    call list_new
    mov qword ptr [rsp + 192], rax
    mov rax, qword ptr [rsp + 208]
    cmp qword ptr [rax], 5
    je LBB71_2
    mov rax, qword ptr [rsp + 208]
    cmp qword ptr [rax], 14
    jne LBB71_7
LBB71_2:
    mov rax, qword ptr [rsp + 208]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 184], rax
    mov qword ptr [rsp + 176], 0
LBB71_3:
    mov rax, qword ptr [rsp + 176]
    mov rcx, qword ptr [rsp + 184]
    cmp rax, qword ptr [rcx]
    jge LBB71_6
    mov rax, qword ptr [rsp + 184]
    mov rdx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 176]
    shl rax, 4
    add rdx, rax
    lea rcx, [rsp + 160]
    call value_clone
    mov rcx, qword ptr [rsp + 192]
    lea rdx, [rsp + 160]
    call list_push_raw
    mov rax, qword ptr [rsp + 176]
    add rax, 1
    mov qword ptr [rsp + 176], rax
    jmp LBB71_3
LBB71_6:
    jmp LBB71_32
LBB71_7:
    mov rax, qword ptr [rsp + 208]
    cmp qword ptr [rax], 2
    jne LBB71_9
    mov rax, qword ptr [rsp + 208]
    mov rdx, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 192]
    call push_str_chars
    jmp LBB71_31
LBB71_9:
    mov rax, qword ptr [rsp + 208]
    cmp qword ptr [rax], 6
    jne LBB71_15
    mov rax, qword ptr [rsp + 208]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 152], rax
    mov rax, qword ptr [rsp + 152]
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 144], rax
LBB71_11:
    cmp qword ptr [rsp + 144], 0
    je LBB71_14
    mov rdx, qword ptr [rsp + 144]
    lea rcx, [rsp + 128]
    call value_clone
    mov rcx, qword ptr [rsp + 192]
    lea rdx, [rsp + 128]
    call list_push_raw
    mov rax, qword ptr [rsp + 144]
    mov rax, qword ptr [rax + 40]
    mov qword ptr [rsp + 144], rax
    jmp LBB71_11
LBB71_14:
    jmp LBB71_30
LBB71_15:
    mov rax, qword ptr [rsp + 208]
    cmp qword ptr [rax], 24
    jne LBB71_21
    mov rax, qword ptr [rsp + 208]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 120], rax
    mov qword ptr [rsp + 112], 0
LBB71_17:
    mov rax, qword ptr [rsp + 112]
    mov rcx, qword ptr [rsp + 120]
    cmp rax, qword ptr [rcx + 8]
    jge LBB71_20
    mov qword ptr [rsp + 96], 0
    mov rax, qword ptr [rsp + 120]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rsp + 112]
    movzx eax, byte ptr [rax + rcx]
    mov qword ptr [rsp + 104], rax
    mov rcx, qword ptr [rsp + 192]
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rsp + 80], rax
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rsp + 88], rax
    lea rdx, [rsp + 80]
    call list_push_raw
    mov rax, qword ptr [rsp + 112]
    add rax, 1
    mov qword ptr [rsp + 112], rax
    jmp LBB71_17
LBB71_20:
    jmp LBB71_29
LBB71_21:
    mov rax, qword ptr [rsp + 208]
    cmp qword ptr [rax], 27
    je LBB71_23
    mov rax, qword ptr [rsp + 208]
    cmp qword ptr [rax], 11
    jne LBB71_28
LBB71_23:
    mov rdx, qword ptr [rsp + 208]
    lea rcx, [rsp + 64]
    call runtime_get_iter
LBB71_24:
    lea rcx, [rsp + 48]
    lea rdx, [rsp + 64]
    call runtime_iter_next
    cmp rax, 0
    jne LBB71_26
    jmp LBB71_27
LBB71_26:
    lea rcx, [rsp + 32]
    lea rdx, [rsp + 48]
    call value_clone
    mov rcx, qword ptr [rsp + 192]
    lea rdx, [rsp + 32]
    call list_push_raw
    jmp LBB71_24
LBB71_27:
    jmp LBB71_28
LBB71_28:
    jmp LBB71_29
LBB71_29:
    jmp LBB71_30
LBB71_30:
    jmp LBB71_31
LBB71_31:
    jmp LBB71_32
LBB71_32:
    mov rax, qword ptr [rsp + 200]
    mov qword ptr [rax], 5
    mov rcx, qword ptr [rsp + 192]
    mov rax, qword ptr [rsp + 200]
    mov qword ptr [rax + 8], rcx
    add rsp, 216
    ret
collect_iterable ENDP

; copy_value
copy_value PROC
    sub rsp, 72
    mov rax, rcx
    mov qword ptr [rsp + 32], rax
    mov qword ptr [rsp + 64], rcx
    mov qword ptr [rsp + 56], rdx
    mov rax, qword ptr [rdx]
    mov qword ptr [rsp + 40], rax
    mov rax, qword ptr [rdx + 8]
    mov qword ptr [rsp + 48], rax
    lea rdx, [rsp + 40]
    call value_clone
    mov rax, qword ptr [rsp + 32]
    add rsp, 72
    ret
copy_value ENDP

; deref_ptr
deref_ptr PROC
    push rax
    mov qword ptr [rsp], rcx
    mov rax, qword ptr [rsp]
    pop rcx
    ret
deref_ptr ENDP

; dict_find
dict_find PROC
    sub rsp, 136
    mov qword ptr [rsp + 40], rdx
    mov qword ptr [rsp + 120], rdx
    mov qword ptr [rsp + 112], rcx
    mov rax, qword ptr [rdx]
    mov qword ptr [rsp + 88], rax
    mov rax, qword ptr [rdx + 8]
    mov qword ptr [rsp + 96], rax
    lea rcx, [rsp + 88]
    call value_hash
    mov rcx, qword ptr [rsp + 112]
    mov rcx, qword ptr [rcx + 8]
    xor edx, edx
    div ecx
    mov dword ptr [rsp + 108], edx
    mov rax, qword ptr [rsp + 112]
    mov rax, qword ptr [rax + 16]
    mov ecx, dword ptr [rsp + 108]
    mov rax, qword ptr [rax + 8*rcx]
    mov qword ptr [rsp + 80], rax
LBB86_1:
    cmp qword ptr [rsp + 80], 0
    je LBB86_5
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 80]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rsp + 64], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rsp + 72], rcx
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 48], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 56], rax
    lea rcx, [rsp + 64]
    lea rdx, [rsp + 48]
    call value_eq_raw
    cmp eax, 0
    je LBB86_4
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rsp + 128], rax
    jmp LBB86_6
LBB86_4:
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 32]
    mov qword ptr [rsp + 80], rax
    jmp LBB86_1
LBB86_5:
    mov qword ptr [rsp + 128], 0
LBB86_6:
    mov rax, qword ptr [rsp + 128]
    add rsp, 136
    ret
dict_find ENDP

; dict_method_get
dict_method_get PROC
    sub rsp, 104
    mov dword ptr [rsp + 100], r8d
    mov qword ptr [rsp + 88], rdx
    mov qword ptr [rsp + 80], rcx
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 6
    je LBB118_2
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rax], 4
    jmp LBB118_10
LBB118_2:
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 72], rax
    cmp dword ptr [rsp + 100], 2
    jl LBB118_4
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 72]
    mov rdx, qword ptr [rax]
    mov qword ptr [rsp + 48], rdx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 56], rax
    lea rdx, [rsp + 48]
    call dict_find
    mov qword ptr [rsp + 40], rax
    jmp LBB118_5
LBB118_4:
    xor eax, eax
    mov qword ptr [rsp + 40], rax
    jmp LBB118_5
LBB118_5:
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rsp + 64], rax
    cmp qword ptr [rsp + 64], 0
    je LBB118_7
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 64]
    mov rdx, qword ptr [rcx + 16]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 24]
    mov qword ptr [rax + 8], rcx
    jmp LBB118_10
LBB118_7:
    cmp dword ptr [rsp + 100], 3
    jl LBB118_9
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 88]
    mov rcx, qword ptr [rcx + 16]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
    jmp LBB118_10
LBB118_9:
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rax], 4
LBB118_10:
    add rsp, 104
    ret
dict_method_get ENDP

; dict_method_has
dict_method_has PROC
    sub rsp, 72
    mov dword ptr [rsp + 68], r8d
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], 19
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], 0
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 6
    jne LBB119_2
    cmp dword ptr [rsp + 68], 2
    jge LBB119_3
LBB119_2:
    jmp LBB119_4
LBB119_3:
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 56]
    mov rcx, qword ptr [rcx]
    mov rcx, qword ptr [rcx + 8]
    mov rdx, qword ptr [rax]
    mov qword ptr [rsp + 32], rdx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 40], rax
    lea rdx, [rsp + 32]
    call dict_find
    cmp rax, 0
    setne al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], rcx
LBB119_4:
    add rsp, 72
    ret
dict_method_has ENDP

; dict_method_keys
dict_method_keys PROC
    sub rsp, 104
    mov dword ptr [rsp + 100], r8d
    mov qword ptr [rsp + 88], rdx
    mov qword ptr [rsp + 80], rcx
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rax], 5
    call list_new
    mov rcx, rax
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 6
    je LBB120_2
    jmp LBB120_6
LBB120_2:
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 72], rax
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 64], rax
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 56], rax
LBB120_3:
    cmp qword ptr [rsp + 56], 0
    je LBB120_6
    mov rdx, qword ptr [rsp + 56]
    lea rcx, [rsp + 40]
    call value_clone
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rsp + 40]
    call list_push_raw
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 40]
    mov qword ptr [rsp + 56], rax
    jmp LBB120_3
LBB120_6:
    add rsp, 104
    ret
dict_method_keys ENDP

; dict_method_values
dict_method_values PROC
    sub rsp, 104
    mov dword ptr [rsp + 100], r8d
    mov qword ptr [rsp + 88], rdx
    mov qword ptr [rsp + 80], rcx
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rax], 5
    call list_new
    mov rcx, rax
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 6
    je LBB121_2
    jmp LBB121_6
LBB121_2:
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 72], rax
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 64], rax
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 56], rax
LBB121_3:
    cmp qword ptr [rsp + 56], 0
    je LBB121_6
    mov rdx, qword ptr [rsp + 56]
    add rdx, 16
    lea rcx, [rsp + 40]
    call value_clone
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rsp + 40]
    call list_push_raw
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 40]
    mov qword ptr [rsp + 56], rax
    jmp LBB121_3
LBB121_6:
    add rsp, 104
    ret
dict_method_values ENDP

; dict_new
dict_new PROC
    sub rsp, 40
    mov ecx, 40
    call no_crt_alloc
    mov qword ptr [rsp + 32], rax
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 8], 8
    mov ecx, 64
    call no_crt_alloc
    mov rcx, rax
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 16], rcx
    mov rax, qword ptr [rsp + 32]
    mov rcx, qword ptr [rax + 16]
    xor edx, edx
    mov r8d, 64
    call memset
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 24], 0
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 32], 0
    mov rax, qword ptr [rsp + 32]
    add rsp, 40
    ret
dict_new ENDP

; dict_put_raw
dict_put_raw PROC
    sub rsp, 152
    mov qword ptr [rsp + 40], r8
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 144], r8
    mov qword ptr [rsp + 136], rdx
    mov qword ptr [rsp + 128], rcx
    mov rax, qword ptr [rsp + 128]
    mov rax, qword ptr [rax]
    shl rax, 2
    mov rcx, qword ptr [rsp + 128]
    imul rcx, qword ptr [rcx + 8], 3
    cmp rax, rcx
    jle LBB67_2
    mov rax, qword ptr [rsp + 128]
    mov rdx, qword ptr [rax + 8]
    shl rdx
    mov rcx, qword ptr [rsp + 128]
    call dict_rehash
LBB67_2:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 104], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 112], rax
    lea rcx, [rsp + 104]
    call value_hash
    mov rcx, qword ptr [rsp + 128]
    mov rcx, qword ptr [rcx + 8]
    xor edx, edx
    div ecx
    mov dword ptr [rsp + 124], edx
    mov rax, qword ptr [rsp + 128]
    mov rax, qword ptr [rax + 16]
    mov ecx, dword ptr [rsp + 124]
    mov rax, qword ptr [rax + 8*rcx]
    mov qword ptr [rsp + 96], rax
LBB67_3:
    cmp qword ptr [rsp + 96], 0
    je LBB67_8
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 96]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rsp + 80], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rsp + 88], rcx
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 64], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 72], rax
    lea rcx, [rsp + 80]
    lea rdx, [rsp + 64]
    call value_eq_raw
    cmp eax, 0
    je LBB67_6
    mov rcx, qword ptr [rsp + 40]
    mov rax, qword ptr [rsp + 96]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax + 16], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 24], rcx
    jmp LBB67_12
LBB67_6:
    jmp LBB67_7
LBB67_7:
    mov rax, qword ptr [rsp + 96]
    mov rax, qword ptr [rax + 32]
    mov qword ptr [rsp + 96], rax
    jmp LBB67_3
LBB67_8:
    mov ecx, 48
    call no_crt_alloc
    mov rdx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    mov qword ptr [rsp + 56], rax
    mov rax, qword ptr [rsp + 56]
    mov r8, qword ptr [rdx]
    mov qword ptr [rax], r8
    mov rdx, qword ptr [rdx + 8]
    mov qword ptr [rax + 8], rdx
    mov rax, qword ptr [rsp + 56]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax + 16], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 24], rcx
    mov rax, qword ptr [rsp + 128]
    mov rax, qword ptr [rax + 16]
    mov ecx, dword ptr [rsp + 124]
    mov rcx, qword ptr [rax + 8*rcx]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 32], rcx
    mov rdx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 128]
    mov rax, qword ptr [rax + 16]
    mov ecx, dword ptr [rsp + 124]
    mov qword ptr [rax + 8*rcx], rdx
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 40], 0
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax + 32], 0
    je LBB67_10
    mov rcx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 128]
    mov rax, qword ptr [rax + 32]
    mov qword ptr [rax + 40], rcx
    jmp LBB67_11
LBB67_10:
    mov rcx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 128]
    mov qword ptr [rax + 24], rcx
LBB67_11:
    mov rcx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 128]
    mov qword ptr [rax + 32], rcx
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rax]
    add rcx, 1
    mov qword ptr [rax], rcx
LBB67_12:
    add rsp, 152
    ret
dict_put_raw ENDP

; dict_rehash
dict_rehash PROC
    sub rsp, 104
    mov qword ptr [rsp + 96], rdx
    mov qword ptr [rsp + 88], rcx
    mov rcx, qword ptr [rsp + 96]
    shl rcx, 3
    call no_crt_alloc
    mov qword ptr [rsp + 80], rax
    mov r8, qword ptr [rsp + 96]
    shl r8, 3
    mov rcx, qword ptr [rsp + 80]
    xor edx, edx
    call memset
    mov qword ptr [rsp + 72], 0
LBB234_1:
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rsp + 88]
    cmp rax, qword ptr [rcx + 8]
    jge LBB234_7
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 72]
    mov rax, qword ptr [rax + 8*rcx]
    mov qword ptr [rsp + 64], rax
LBB234_3:
    cmp qword ptr [rsp + 64], 0
    je LBB234_5
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 32]
    mov qword ptr [rsp + 56], rax
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 32], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 40], rax
    lea rcx, [rsp + 32]
    call value_hash
    mov rcx, qword ptr [rsp + 96]
    xor edx, edx
    div ecx
    mov dword ptr [rsp + 52], edx
    mov rax, qword ptr [rsp + 80]
    mov ecx, dword ptr [rsp + 52]
    mov rcx, qword ptr [rax + 8*rcx]
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rax + 32], rcx
    mov rdx, qword ptr [rsp + 64]
    mov rax, qword ptr [rsp + 80]
    mov ecx, dword ptr [rsp + 52]
    mov qword ptr [rax + 8*rcx], rdx
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 64], rax
    jmp LBB234_3
LBB234_5:
    jmp LBB234_6
LBB234_6:
    mov rax, qword ptr [rsp + 72]
    add rax, 1
    mov qword ptr [rsp + 72], rax
    jmp LBB234_1
LBB234_7:
    mov rcx, qword ptr [rsp + 80]
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rax + 16], rcx
    mov rcx, qword ptr [rsp + 96]
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rax + 8], rcx
    add rsp, 104
    ret
dict_rehash ENDP

; dispatch_call
dispatch_call PROC
    push rsi
    sub rsp, 448
    mov rax, qword ptr [rsp + 496]
    mov dword ptr [rsp + 444], r9d
    mov qword ptr [rsp + 432], r8
    mov qword ptr [rsp + 424], rdx
    mov qword ptr [rsp + 416], rcx
    mov rax, qword ptr [rsp + 424]
    cmp qword ptr [rax], 18
    jne LBB91_6
    mov ecx, 16
    call no_crt_alloc
    mov qword ptr [rsp + 408], rax
    mov rax, qword ptr [rsp + 424]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 408]
    mov qword ptr [rax], rcx
    cmp dword ptr [rsp + 444], 1
    jl LBB91_4
    mov rax, qword ptr [rsp + 432]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 2
    jne LBB91_4
    mov rax, qword ptr [rsp + 432]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 408]
    mov qword ptr [rax + 8], rcx
    jmp LBB91_5
LBB91_4:
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 408]
    mov qword ptr [rax + 8], rcx
LBB91_5:
    mov rax, qword ptr [rsp + 416]
    mov qword ptr [rax], 16
    mov rcx, qword ptr [rsp + 408]
    mov rax, qword ptr [rsp + 416]
    mov qword ptr [rax + 8], rcx
    jmp LBB91_29
LBB91_6:
    mov rax, qword ptr [rsp + 424]
    cmp qword ptr [rax], 10
    jne LBB91_10
    mov rax, qword ptr [rsp + 424]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 400], rax
    mov ecx, 16
    call no_crt_alloc
    mov qword ptr [rsp + 392], rax
    mov rcx, qword ptr [rsp + 400]
    mov rax, qword ptr [rsp + 392]
    mov qword ptr [rax], rcx
    mov rax, qword ptr [rsp + 392]
    mov qword ptr [rax + 8], 0
    mov rax, qword ptr [rsp + 416]
    mov qword ptr [rax], 11
    mov rcx, qword ptr [rsp + 392]
    mov rax, qword ptr [rsp + 416]
    mov qword ptr [rax + 8], rcx
    mov rdx, qword ptr [rsp + 392]
    mov rcx, qword ptr [rsp + 400]
    xor r8d, r8d
    call run_class_bodies
    mov rcx, qword ptr [rsp + 400]
    lea rdx, [rip + Lstr_0094]
    call find_method
    mov qword ptr [rsp + 384], rax
    cmp qword ptr [rsp + 384], 0
    je LBB91_9
    mov rax, qword ptr [rsp + 496]
    mov r10d, dword ptr [rsp + 444]
    mov r9, qword ptr [rsp + 432]
    mov r8, qword ptr [rsp + 392]
    mov rdx, qword ptr [rsp + 384]
    lea rcx, [rsp + 368]
    mov dword ptr [rsp + 32], r10d
    mov qword ptr [rsp + 40], rax
    call invoke_method
LBB91_9:
    jmp LBB91_29
LBB91_10:
    mov rax, qword ptr [rsp + 424]
    cmp qword ptr [rax], 12
    jne LBB91_22
    mov rax, qword ptr [rsp + 424]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 360], rax
    mov rax, qword ptr [rsp + 360]
    cmp qword ptr [rax + 16], 0
    je LBB91_21
    mov rax, qword ptr [rsp + 360]
    add rax, 24
    mov qword ptr [rsp + 96], rax
    mov dword ptr [rsp + 92], 0
LBB91_13:
    mov ecx, dword ptr [rsp + 92]
    xor eax, eax
    cmp ecx, dword ptr [rsp + 444]
    mov byte ptr [rsp + 75], al
    jge LBB91_15
    cmp dword ptr [rsp + 92], 32
    setl al
    mov byte ptr [rsp + 75], al
LBB91_15:
    mov al, byte ptr [rsp + 75]
    test al, 1
    jne LBB91_16
    jmp LBB91_18
LBB91_16:
    mov rax, qword ptr [rsp + 432]
    movsxd rcx, dword ptr [rsp + 92]
    mov rcx, qword ptr [rax + 8*rcx]
    mov eax, dword ptr [rsp + 92]
    add eax, 1
    cdqe
    mov qword ptr [rsp + 8*rax + 96], rcx
    mov eax, dword ptr [rsp + 92]
    add eax, 1
    mov dword ptr [rsp + 92], eax
    jmp LBB91_13
LBB91_18:
    mov eax, dword ptr [rsp + 444]
    add eax, 1
    mov dword ptr [rsp + 88], eax
    cmp dword ptr [rsp + 88], 33
    jle LBB91_20
    mov dword ptr [rsp + 88], 33
LBB91_20:
    mov rax, qword ptr [rsp + 360]
    mov rax, qword ptr [rax + 16]
    mov r8d, dword ptr [rsp + 88]
    lea rdx, [rsp + 96]
    mov rcx, qword ptr [rsp + 416]
    call rax
    jmp LBB91_29
LBB91_21:
    mov rax, qword ptr [rsp + 496]
    mov r10d, dword ptr [rsp + 444]
    mov r9, qword ptr [rsp + 432]
    mov rcx, qword ptr [rsp + 360]
    mov r8, qword ptr [rcx]
    mov rcx, qword ptr [rsp + 360]
    mov rdx, qword ptr [rcx + 8]
    mov rcx, qword ptr [rsp + 416]
    mov dword ptr [rsp + 32], r10d
    mov qword ptr [rsp + 40], rax
    call invoke_method
    jmp LBB91_29
LBB91_22:
    mov rax, qword ptr [rsp + 424]
    cmp qword ptr [rax], 9
    jne LBB91_28
    mov r8d, dword ptr [rsp + 444]
    mov rdx, qword ptr [rsp + 432]
    mov rax, qword ptr [rsp + 424]
    mov rcx, qword ptr [rax + 8]
    call choose_overload
    mov qword ptr [rsp + 80], rax
    mov dword ptr [rsp + 76], 0
    mov rax, qword ptr [rsp + 80]
    cmp qword ptr [rax + 48], 0
    je LBB91_25
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rax + 48]
    call runtime_cap_push_value
    mov dword ptr [rsp + 76], 1
LBB91_25:
    mov rax, qword ptr [rsp + 496]
    mov r10d, dword ptr [rsp + 444]
    mov r11, qword ptr [rsp + 432]
    mov rcx, qword ptr [rsp + 80]
    mov r9, qword ptr [rcx + 24]
    mov rcx, qword ptr [rsp + 80]
    mov r8, qword ptr [rcx + 32]
    mov rcx, qword ptr [rsp + 80]
    mov rdx, qword ptr [rcx + 8]
    mov rcx, qword ptr [rsp + 416]
    xor esi, esi
    mov qword ptr [rsp + 32], 0
    mov qword ptr [rsp + 40], r11
    mov dword ptr [rsp + 48], r10d
    mov qword ptr [rsp + 56], rax
    call call_bound
    cmp dword ptr [rsp + 76], 0
    je LBB91_27
    call runtime_cap_pop
LBB91_27:
    jmp LBB91_29
LBB91_28:
    lea rcx, [rip + Lstr_0126]
    call runtime_raise_error
    mov rax, qword ptr [rsp + 416]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 416]
    mov qword ptr [rax + 8], 0
LBB91_29:
    add rsp, 448
    pop rsi
    ret
dispatch_call ENDP

; dll_check_nonnull
dll_check_nonnull PROC
    sub rsp, 312
    mov qword ptr [rsp + 304], r9
    mov qword ptr [rsp + 296], r8
    mov qword ptr [rsp + 288], rdx
    mov qword ptr [rsp + 280], rcx
    mov rdx, qword ptr [rsp + 296]
    mov rcx, qword ptr [rsp + 280]
    call struct_field_index
    mov dword ptr [rsp + 276], eax
    cmp dword ptr [rsp + 276], 0
    jge LBB214_2
    jmp LBB214_17
LBB214_2:
    mov rax, qword ptr [rsp + 288]
    mov rcx, qword ptr [rsp + 280]
    movsxd rdx, dword ptr [rsp + 276]
    movsxd rcx, dword ptr [rcx + 4*rdx + 2116]
    add rax, rcx
    mov qword ptr [rsp + 264], rax
    mov rax, qword ptr [rsp + 264]
    cmp qword ptr [rax], 0
    jne LBB214_17
    lea rax, [rip + Lstr_0152]
    mov qword ptr [rsp + 64], rax
    lea rax, [rsp + 72]
    mov qword ptr [rsp + 56], rax
LBB214_4:
    mov rax, qword ptr [rsp + 64]
    cmp byte ptr [rax], 0
    je LBB214_6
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
    jmp LBB214_4
LBB214_6:
    mov rax, qword ptr [rsp + 304]
    mov qword ptr [rsp + 48], rax
LBB214_7:
    mov rax, qword ptr [rsp + 48]
    movsx ecx, byte ptr [rax]
    xor eax, eax
    cmp ecx, 0
    mov byte ptr [rsp + 39], al
    je LBB214_9
    mov rax, qword ptr [rsp + 56]
    lea rcx, [rsp + 72]
    add rcx, 150
    cmp rax, rcx
    setb al
    mov byte ptr [rsp + 39], al
LBB214_9:
    mov al, byte ptr [rsp + 39]
    test al, 1
    jne LBB214_10
    jmp LBB214_11
LBB214_10:
    mov rax, qword ptr [rsp + 48]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 48], rcx
    mov cl, byte ptr [rax]
    mov rax, qword ptr [rsp + 56]
    mov rdx, rax
    add rdx, 1
    mov qword ptr [rsp + 56], rdx
    mov byte ptr [rax], cl
    jmp LBB214_7
LBB214_11:
    mov rax, qword ptr [rsp + 56]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 56], rcx
    mov byte ptr [rax], 46
    mov rax, qword ptr [rsp + 296]
    mov qword ptr [rsp + 40], rax
LBB214_12:
    mov rax, qword ptr [rsp + 40]
    movsx ecx, byte ptr [rax]
    xor eax, eax
    cmp ecx, 0
    mov byte ptr [rsp + 38], al
    je LBB214_14
    mov rax, qword ptr [rsp + 56]
    lea rcx, [rsp + 72]
    add rcx, 185
    cmp rax, rcx
    setb al
    mov byte ptr [rsp + 38], al
LBB214_14:
    mov al, byte ptr [rsp + 38]
    test al, 1
    jne LBB214_15
    jmp LBB214_16
LBB214_15:
    mov rax, qword ptr [rsp + 40]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 40], rcx
    mov cl, byte ptr [rax]
    mov rax, qword ptr [rsp + 56]
    mov rdx, rax
    add rdx, 1
    mov qword ptr [rsp + 56], rdx
    mov byte ptr [rax], cl
    jmp LBB214_12
LBB214_16:
    mov rax, qword ptr [rsp + 56]
    mov byte ptr [rax], 0
    lea rcx, [rsp + 72]
    call runtime_raise_error
LBB214_17:
    add rsp, 312
    ret
dll_check_nonnull ENDP

; dll_copy_name
dll_copy_name PROC
    sub rsp, 48
    mov al, byte ptr [rsp + 88]
    mov byte ptr [rsp + 47], r9b
    mov qword ptr [rsp + 32], r8
    mov dword ptr [rsp + 28], edx
    mov qword ptr [rsp + 16], rcx
    mov rax, qword ptr [rsp + 32]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 8], rax
    mov dword ptr [rsp + 4], 0
LBB200_1:
    mov rax, qword ptr [rsp + 8]
    movsx ecx, byte ptr [rax]
    xor eax, eax
    cmp ecx, 0
    mov byte ptr [rsp + 3], al
    je LBB200_5
    mov rax, qword ptr [rsp + 8]
    movsx ecx, byte ptr [rax]
    movsx edx, byte ptr [rsp + 47]
    xor eax, eax
    cmp ecx, edx
    mov byte ptr [rsp + 3], al
    je LBB200_5
    mov rax, qword ptr [rsp + 8]
    movsx ecx, byte ptr [rax]
    movsx edx, byte ptr [rsp + 88]
    xor eax, eax
    cmp ecx, edx
    mov byte ptr [rsp + 3], al
    je LBB200_5
    mov eax, dword ptr [rsp + 4]
    mov ecx, dword ptr [rsp + 28]
    sub ecx, 1
    cmp eax, ecx
    setl al
    mov byte ptr [rsp + 3], al
LBB200_5:
    mov al, byte ptr [rsp + 3]
    test al, 1
    jne LBB200_6
    jmp LBB200_7
LBB200_6:
    mov rax, qword ptr [rsp + 8]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 8], rcx
    mov dl, byte ptr [rax]
    mov rax, qword ptr [rsp + 16]
    mov ecx, dword ptr [rsp + 4]
    mov r8d, ecx
    add r8d, 1
    mov dword ptr [rsp + 4], r8d
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], dl
    jmp LBB200_1
LBB200_7:
    mov rax, qword ptr [rsp + 16]
    movsxd rcx, dword ptr [rsp + 4]
    mov byte ptr [rax + rcx], 0
    mov rcx, qword ptr [rsp + 8]
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], rcx
    add rsp, 48
    ret
dll_copy_name ENDP

; dll_dict_set_str
dll_dict_set_str PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], r8
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    mov qword ptr [rsp + 32], 2
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 40], rax
    mov r8, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 48]
    lea rdx, [rsp + 32]
    call runtime_dict_set
    add rsp, 72
    ret
dll_dict_set_str ENDP

; dll_fill_struct
dll_fill_struct PROC
    sub rsp, 184
    mov qword ptr [rsp + 168], rdx
    mov qword ptr [rsp + 160], rcx
    mov rax, qword ptr [rsp + 160]
    cmp dword ptr [rax + 2500], 0
    jle LBB213_2
    mov rax, qword ptr [rsp + 160]
    mov eax, dword ptr [rax + 2500]
    mov dword ptr [rsp + 44], eax
    jmp LBB213_3
LBB213_2:
    mov eax, 1
    mov dword ptr [rsp + 44], eax
    jmp LBB213_3
LBB213_3:
    mov eax, dword ptr [rsp + 44]
    movsxd rcx, eax
    call no_crt_alloc
    mov qword ptr [rsp + 152], rax
    cmp qword ptr [rsp + 152], 0
    jne LBB213_5
    mov qword ptr [rsp + 176], 0
    jmp LBB213_48
LBB213_5:
    mov rax, qword ptr [rsp + 160]
    movsxd r8, dword ptr [rax + 2500]
    mov rcx, qword ptr [rsp + 152]
    xor edx, edx
    call memset
    cmp qword ptr [rsp + 168], 0
    je LBB213_7
    mov rax, qword ptr [rsp + 168]
    cmp qword ptr [rax], 6
    je LBB213_8
LBB213_7:
    mov rax, qword ptr [rsp + 152]
    mov qword ptr [rsp + 176], rax
    jmp LBB213_48
LBB213_8:
    mov rax, qword ptr [rsp + 168]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 144], rax
    mov dword ptr [rsp + 140], 0
LBB213_9:
    mov eax, dword ptr [rsp + 140]
    mov rcx, qword ptr [rsp + 160]
    cmp eax, dword ptr [rcx + 64]
    jge LBB213_47
    mov qword ptr [rsp + 120], 2
    mov rax, qword ptr [rsp + 160]
    add rax, 1092
    movsxd rcx, dword ptr [rsp + 140]
    shl rcx, 5
    add rax, rcx
    mov qword ptr [rsp + 128], rax
    mov rcx, qword ptr [rsp + 144]
    mov rax, qword ptr [rsp + 120]
    mov qword ptr [rsp + 96], rax
    mov rax, qword ptr [rsp + 128]
    mov qword ptr [rsp + 104], rax
    lea rdx, [rsp + 96]
    call dict_find
    mov qword ptr [rsp + 112], rax
    cmp qword ptr [rsp + 112], 0
    jne LBB213_12
    jmp LBB213_46
LBB213_12:
    mov rax, qword ptr [rsp + 112]
    add rax, 16
    mov qword ptr [rsp + 88], rax
    mov rax, qword ptr [rsp + 152]
    mov rcx, qword ptr [rsp + 160]
    movsxd rdx, dword ptr [rsp + 140]
    movsxd rcx, dword ptr [rcx + 4*rdx + 2116]
    add rax, rcx
    mov qword ptr [rsp + 80], rax
    mov rax, qword ptr [rsp + 160]
    add rax, 68
    movsxd rcx, dword ptr [rsp + 140]
    shl rcx, 5
    add rax, rcx
    mov qword ptr [rsp + 72], rax
    mov rcx, qword ptr [rsp + 72]
    call dll_find_layout
    mov qword ptr [rsp + 64], rax
    cmp qword ptr [rsp + 64], 0
    je LBB213_16
    mov rdx, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 64]
    call dll_fill_struct
    mov qword ptr [rsp + 56], rax
    cmp qword ptr [rsp + 56], 0
    je LBB213_15
    mov rax, qword ptr [rsp + 64]
    movsxd r8, dword ptr [rax + 2500]
    mov rdx, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 80]
    call memcpy
LBB213_15:
    jmp LBB213_45
LBB213_16:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0045]
    call my_strcmp
    cmp eax, 0
    je LBB213_18
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0029]
    call my_strcmp
    cmp eax, 0
    jne LBB213_19
LBB213_18:
    mov rcx, qword ptr [rsp + 88]
    call dll_to_int
    mov ecx, eax
    mov rax, qword ptr [rsp + 80]
    mov dword ptr [rax], ecx
    jmp LBB213_44
LBB213_19:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0028]
    call my_strcmp
    cmp eax, 0
    je LBB213_21
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0032]
    call my_strcmp
    cmp eax, 0
    jne LBB213_22
LBB213_21:
    mov rcx, qword ptr [rsp + 88]
    call dll_to_int
    mov rcx, rax
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rax], rcx
    jmp LBB213_43
LBB213_22:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0065]
    call my_strcmp
    cmp eax, 0
    jne LBB213_24
    mov rcx, qword ptr [rsp + 88]
    call dll_to_double
    cvtsd2ss xmm0, xmm0
    mov rax, qword ptr [rsp + 80]
    movss dword ptr [rax], xmm0
    jmp LBB213_42
LBB213_24:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0073]
    call my_strcmp
    cmp eax, 0
    jne LBB213_26
    mov rcx, qword ptr [rsp + 88]
    call dll_to_double
    mov rax, qword ptr [rsp + 80]
    movsd qword ptr [rax], xmm0
    jmp LBB213_41
LBB213_26:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0040]
    call my_strcmp
    cmp eax, 0
    jne LBB213_32
    mov rax, qword ptr [rsp + 88]
    cmp qword ptr [rax], 2
    jne LBB213_31
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rax + 8]
    call dll_utf8_to_utf16
    mov qword ptr [rsp + 48], rax
    cmp qword ptr [rsp + 48], 0
    jne LBB213_30
    lea rcx, [rip + Lstr_0168]
    call runtime_raise_error
LBB213_30:
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rax], rcx
LBB213_31:
    jmp LBB213_40
LBB213_32:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0055]
    call my_strcmp
    cmp eax, 0
    jne LBB213_36
    mov rax, qword ptr [rsp + 88]
    cmp qword ptr [rax], 2
    jne LBB213_35
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rax], rcx
LBB213_35:
    jmp LBB213_39
LBB213_36:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0041]
    call my_strcmp
    cmp eax, 0
    jne LBB213_38
    mov rcx, qword ptr [rsp + 88]
    call dll_to_int
    mov rcx, rax
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rax], rcx
LBB213_38:
    jmp LBB213_39
LBB213_39:
    jmp LBB213_40
LBB213_40:
    jmp LBB213_41
LBB213_41:
    jmp LBB213_42
LBB213_42:
    jmp LBB213_43
LBB213_43:
    jmp LBB213_44
LBB213_44:
    jmp LBB213_45
LBB213_45:
    jmp LBB213_46
LBB213_46:
    mov eax, dword ptr [rsp + 140]
    add eax, 1
    mov dword ptr [rsp + 140], eax
    jmp LBB213_9
LBB213_47:
    mov rax, qword ptr [rsp + 152]
    mov qword ptr [rsp + 176], rax
LBB213_48:
    mov rax, qword ptr [rsp + 176]
    add rsp, 184
    ret
dll_fill_struct ENDP

; dll_find_layout
dll_find_layout PROC
    sub rsp, 56
    mov qword ptr [rsp + 40], rcx
    mov dword ptr [rsp + 36], 0
LBB203_1:
    mov eax, dword ptr [rsp + 36]
    cmp eax, dword ptr [rip + dll_layout_count]
    jge LBB203_6
    mov rdx, qword ptr [rsp + 40]
    movsxd rax, dword ptr [rsp + 36]
    lea rcx, [rip + dll_layouts]
    imul rax, rax, 2516
    add rcx, rax
    call my_strcmp
    cmp eax, 0
    jne LBB203_4
    movsxd rcx, dword ptr [rsp + 36]
    lea rax, [rip + dll_layouts]
    imul rcx, rcx, 2516
    add rax, rcx
    mov qword ptr [rsp + 48], rax
    jmp LBB203_7
LBB203_4:
    jmp LBB203_5
LBB203_5:
    mov eax, dword ptr [rsp + 36]
    add eax, 1
    mov dword ptr [rsp + 36], eax
    jmp LBB203_1
LBB203_6:
    mov qword ptr [rsp + 48], 0
LBB203_7:
    mov rax, qword ptr [rsp + 48]
    add rsp, 56
    ret
dll_find_layout ENDP

; dll_read_struct
dll_read_struct PROC
    sub rsp, 120
    mov qword ptr [rsp + 112], r8
    mov qword ptr [rsp + 104], rdx
    mov qword ptr [rsp + 96], rcx
    mov dword ptr [rsp + 92], 0
LBB215_1:
    mov eax, dword ptr [rsp + 92]
    mov rcx, qword ptr [rsp + 96]
    cmp eax, dword ptr [rcx + 64]
    jge LBB215_35
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 96]
    movsxd rdx, dword ptr [rsp + 92]
    movsxd rcx, dword ptr [rcx + 4*rdx + 2116]
    add rax, rcx
    mov qword ptr [rsp + 80], rax
    mov rax, qword ptr [rsp + 96]
    add rax, 68
    movsxd rcx, dword ptr [rsp + 92]
    shl rcx, 5
    add rax, rcx
    mov qword ptr [rsp + 72], rax
    mov rcx, qword ptr [rsp + 72]
    call dll_find_layout
    mov qword ptr [rsp + 48], rax
    cmp qword ptr [rsp + 48], 0
    je LBB215_4
    mov qword ptr [rsp + 56], 6
    call dict_new
    mov qword ptr [rsp + 64], rax
    mov rdx, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 48]
    lea r8, [rsp + 56]
    call dll_read_struct
    jmp LBB215_33
LBB215_4:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0045]
    call my_strcmp
    cmp eax, 0
    jne LBB215_6
    mov qword ptr [rsp + 56], 19
    mov rax, qword ptr [rsp + 80]
    cmp dword ptr [rax], 0
    setne al
    and al, 1
    movzx eax, al
    cdqe
    mov qword ptr [rsp + 64], rax
    jmp LBB215_32
LBB215_6:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0029]
    call my_strcmp
    cmp eax, 0
    jne LBB215_8
    mov qword ptr [rsp + 56], 22
    mov rax, qword ptr [rsp + 80]
    movsxd rax, dword ptr [rax]
    mov qword ptr [rsp + 64], rax
    jmp LBB215_31
LBB215_8:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0028]
    call my_strcmp
    cmp eax, 0
    je LBB215_10
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0032]
    call my_strcmp
    cmp eax, 0
    jne LBB215_11
LBB215_10:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0028]
    call my_strcmp
    mov edx, eax
    xor eax, eax
    mov ecx, 20
    cmp edx, 0
    cmove eax, ecx
    cdqe
    mov qword ptr [rsp + 56], rax
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 64], rax
    jmp LBB215_30
LBB215_11:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0065]
    call my_strcmp
    cmp eax, 0
    jne LBB215_13
    mov qword ptr [rsp + 56], 1
    mov rax, qword ptr [rsp + 80]
    movss xmm0, dword ptr [rax]
    cvtss2sd xmm0, xmm0
    movsd qword ptr [rsp + 64], xmm0
    jmp LBB215_29
LBB215_13:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0073]
    call my_strcmp
    cmp eax, 0
    jne LBB215_15
    mov qword ptr [rsp + 56], 21
    mov rax, qword ptr [rsp + 80]
    movsd xmm0, qword ptr [rax]
    movsd qword ptr [rsp + 64], xmm0
    jmp LBB215_28
LBB215_15:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0040]
    call my_strcmp
    cmp eax, 0
    jne LBB215_17
    mov qword ptr [rsp + 56], 2
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rax]
    call dll_utf16_to_utf8
    mov qword ptr [rsp + 64], rax
    jmp LBB215_27
LBB215_17:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0055]
    call my_strcmp
    cmp eax, 0
    jne LBB215_22
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 40], rax
    mov qword ptr [rsp + 56], 2
    cmp qword ptr [rsp + 40], 0
    je LBB215_20
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rsp + 32], rax
    jmp LBB215_21
LBB215_20:
    lea rax, [rip + Lstr_0001]
    mov qword ptr [rsp + 32], rax
    jmp LBB215_21
LBB215_21:
    mov rcx, qword ptr [rsp + 32]
    call my_strdup
    mov qword ptr [rsp + 64], rax
    jmp LBB215_26
LBB215_22:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0041]
    call my_strcmp
    cmp eax, 0
    jne LBB215_24
    mov qword ptr [rsp + 56], 0
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 64], rax
    jmp LBB215_25
LBB215_24:
    mov qword ptr [rsp + 56], 4
    mov qword ptr [rsp + 64], 0
LBB215_25:
    jmp LBB215_26
LBB215_26:
    jmp LBB215_27
LBB215_27:
    jmp LBB215_28
LBB215_28:
    jmp LBB215_29
LBB215_29:
    jmp LBB215_30
LBB215_30:
    jmp LBB215_31
LBB215_31:
    jmp LBB215_32
LBB215_32:
    jmp LBB215_33
LBB215_33:
    mov rdx, qword ptr [rsp + 96]
    add rdx, 1092
    movsxd rax, dword ptr [rsp + 92]
    shl rax, 5
    add rdx, rax
    mov rcx, qword ptr [rsp + 112]
    lea r8, [rsp + 56]
    call dll_dict_set_str
    mov eax, dword ptr [rsp + 92]
    add eax, 1
    mov dword ptr [rsp + 92], eax
    jmp LBB215_1
LBB215_35:
    add rsp, 120
    ret
dll_read_struct ENDP

; dll_resolve_layout
dll_resolve_layout PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rcx
    mov rax, qword ptr [rsp + 64]
    cmp dword ptr [rax + 2508], 0
    je LBB201_2
    jmp LBB201_16
LBB201_2:
    mov rax, qword ptr [rsp + 64]
    cmp dword ptr [rax + 2512], 0
    je LBB201_4
    mov rax, qword ptr [rsp + 64]
    mov dword ptr [rax + 2508], 1
    mov rax, qword ptr [rsp + 64]
    mov dword ptr [rax + 2500], 0
    mov rax, qword ptr [rsp + 64]
    mov dword ptr [rax + 2504], 1
    jmp LBB201_16
LBB201_4:
    mov rax, qword ptr [rsp + 64]
    mov dword ptr [rax + 2512], 1
    mov dword ptr [rsp + 60], 0
    mov dword ptr [rsp + 56], 1
    mov dword ptr [rsp + 52], 0
LBB201_5:
    mov eax, dword ptr [rsp + 52]
    mov rcx, qword ptr [rsp + 64]
    cmp eax, dword ptr [rcx + 64]
    jge LBB201_15
    mov rcx, qword ptr [rsp + 64]
    add rcx, 68
    movsxd rax, dword ptr [rsp + 52]
    shl rax, 5
    add rcx, rax
    call dll_find_layout
    mov qword ptr [rsp + 32], rax
    cmp qword ptr [rsp + 32], 0
    je LBB201_8
    mov rcx, qword ptr [rsp + 32]
    call dll_resolve_layout
    mov rax, qword ptr [rsp + 32]
    mov eax, dword ptr [rax + 2500]
    mov dword ptr [rsp + 48], eax
    mov rax, qword ptr [rsp + 32]
    mov eax, dword ptr [rax + 2504]
    mov dword ptr [rsp + 44], eax
    jmp LBB201_9
LBB201_8:
    mov rcx, qword ptr [rsp + 64]
    add rcx, 68
    movsxd rax, dword ptr [rsp + 52]
    shl rax, 5
    add rcx, rax
    call dll_type_size
    mov dword ptr [rsp + 48], eax
    mov rcx, qword ptr [rsp + 64]
    add rcx, 68
    movsxd rax, dword ptr [rsp + 52]
    shl rax, 5
    add rcx, rax
    call dll_type_align
    mov dword ptr [rsp + 44], eax
LBB201_9:
    cmp dword ptr [rsp + 44], 1
    jge LBB201_11
    mov dword ptr [rsp + 44], 1
LBB201_11:
    mov eax, dword ptr [rsp + 60]
    add eax, dword ptr [rsp + 44]
    sub eax, 1
    cdq
    idiv dword ptr [rsp + 44]
    imul eax, dword ptr [rsp + 44]
    mov dword ptr [rsp + 60], eax
    mov edx, dword ptr [rsp + 60]
    mov rax, qword ptr [rsp + 64]
    movsxd rcx, dword ptr [rsp + 52]
    mov dword ptr [rax + 4*rcx + 2116], edx
    mov edx, dword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 64]
    movsxd rcx, dword ptr [rsp + 52]
    mov dword ptr [rax + 4*rcx + 2244], edx
    mov edx, dword ptr [rsp + 44]
    mov rax, qword ptr [rsp + 64]
    movsxd rcx, dword ptr [rsp + 52]
    mov dword ptr [rax + 4*rcx + 2372], edx
    mov eax, dword ptr [rsp + 48]
    add eax, dword ptr [rsp + 60]
    mov dword ptr [rsp + 60], eax
    mov eax, dword ptr [rsp + 44]
    cmp eax, dword ptr [rsp + 56]
    jle LBB201_13
    mov eax, dword ptr [rsp + 44]
    mov dword ptr [rsp + 56], eax
LBB201_13:
    jmp LBB201_14
LBB201_14:
    mov eax, dword ptr [rsp + 52]
    add eax, 1
    mov dword ptr [rsp + 52], eax
    jmp LBB201_5
LBB201_15:
    mov eax, dword ptr [rsp + 60]
    add eax, dword ptr [rsp + 56]
    sub eax, 1
    cdq
    idiv dword ptr [rsp + 56]
    mov ecx, eax
    imul ecx, dword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 64]
    mov dword ptr [rax + 2500], ecx
    mov ecx, dword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 64]
    mov dword ptr [rax + 2504], ecx
    mov rax, qword ptr [rsp + 64]
    mov dword ptr [rax + 2512], 0
    mov rax, qword ptr [rsp + 64]
    mov dword ptr [rax + 2508], 1
LBB201_16:
    add rsp, 72
    ret
dll_resolve_layout ENDP

; dll_to_double
dll_to_double PROC
    sub rsp, 24
    mov qword ptr [rsp + 8], rcx
    cmp qword ptr [rsp + 8], 0
    jne LBB206_2
    xorps xmm0, xmm0
    movsd qword ptr [rsp + 16], xmm0
    jmp LBB206_6
LBB206_2:
    mov rax, qword ptr [rsp + 8]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp], rax
    test rax, rax
    je LBB206_4
    jmp LBB206_7
LBB206_7:
    mov rax, qword ptr [rsp]
    sub rax, 1
    je LBB206_3
    jmp LBB206_8
LBB206_8:
    mov rax, qword ptr [rsp]
    add rax, -19
    sub rax, 2
    jb LBB206_4
    jmp LBB206_9
LBB206_9:
    mov rax, qword ptr [rsp]
    sub rax, 21
    je LBB206_3
    jmp LBB206_10
LBB206_10:
    mov rax, qword ptr [rsp]
    sub rax, 22
    je LBB206_4
    jmp LBB206_5
LBB206_3:
    mov rax, qword ptr [rsp + 8]
    movsd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 16], xmm0
    jmp LBB206_6
LBB206_4:
    mov rax, qword ptr [rsp + 8]
    cvtsi2sd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 16], xmm0
    jmp LBB206_6
LBB206_5:
    xorps xmm0, xmm0
    movsd qword ptr [rsp + 16], xmm0
LBB206_6:
    movsd xmm0, qword ptr [rsp + 16]
    add rsp, 24
    ret
dll_to_double ENDP

; dll_to_int
dll_to_int PROC
    sub rsp, 64
    mov qword ptr [rsp + 48], rcx
    cmp qword ptr [rsp + 48], 0
    jne LBB144_2
    mov qword ptr [rsp + 56], 0
    jmp LBB144_17
LBB144_2:
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 16], rax
    test rax, rax
    je LBB144_3
    jmp LBB144_18
LBB144_18:
    mov rax, qword ptr [rsp + 16]
    sub rax, 1
    je LBB144_4
    jmp LBB144_19
LBB144_19:
    mov rax, qword ptr [rsp + 16]
    sub rax, 2
    je LBB144_5
    jmp LBB144_20
LBB144_20:
    mov rax, qword ptr [rsp + 16]
    add rax, -19
    sub rax, 2
    jb LBB144_3
    jmp LBB144_21
LBB144_21:
    mov rax, qword ptr [rsp + 16]
    sub rax, 21
    je LBB144_4
    jmp LBB144_22
LBB144_22:
    mov rax, qword ptr [rsp + 16]
    sub rax, 22
    jne LBB144_16
    jmp LBB144_3
LBB144_3:
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 56], rax
    jmp LBB144_17
LBB144_4:
    mov rax, qword ptr [rsp + 48]
    cvttsd2si rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 56], rax
    jmp LBB144_17
LBB144_5:
    mov qword ptr [rsp + 40], 0
    mov dword ptr [rsp + 36], 0
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 24], rax
    mov rax, qword ptr [rsp + 24]
    movsx eax, byte ptr [rax]
    cmp eax, 45
    jne LBB144_7
    mov dword ptr [rsp + 36], 1
    mov rax, qword ptr [rsp + 24]
    add rax, 1
    mov qword ptr [rsp + 24], rax
LBB144_7:
    jmp LBB144_8
LBB144_8:
    mov rax, qword ptr [rsp + 24]
    movsx ecx, byte ptr [rax]
    xor eax, eax
    cmp ecx, 48
    mov byte ptr [rsp + 15], al
    jl LBB144_10
    mov rax, qword ptr [rsp + 24]
    movsx eax, byte ptr [rax]
    cmp eax, 57
    setle al
    mov byte ptr [rsp + 15], al
LBB144_10:
    mov al, byte ptr [rsp + 15]
    test al, 1
    jne LBB144_11
    jmp LBB144_12
LBB144_11:
    imul rax, qword ptr [rsp + 40], 10
    mov rcx, qword ptr [rsp + 24]
    movsx ecx, byte ptr [rcx]
    sub ecx, 48
    movsxd rcx, ecx
    add rax, rcx
    mov qword ptr [rsp + 40], rax
    mov rax, qword ptr [rsp + 24]
    add rax, 1
    mov qword ptr [rsp + 24], rax
    jmp LBB144_8
LBB144_12:
    cmp dword ptr [rsp + 36], 0
    je LBB144_14
    xor eax, eax
    sub rax, qword ptr [rsp + 40]
    mov qword ptr [rsp], rax
    jmp LBB144_15
LBB144_14:
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rsp], rax
LBB144_15:
    mov rax, qword ptr [rsp]
    mov qword ptr [rsp + 56], rax
    jmp LBB144_17
LBB144_16:
    mov qword ptr [rsp + 56], 0
LBB144_17:
    mov rax, qword ptr [rsp + 56]
    add rsp, 64
    ret
dll_to_int ENDP

; dll_type_align
dll_type_align PROC
    sub rsp, 40
    mov qword ptr [rsp + 32], rcx
    mov rcx, qword ptr [rsp + 32]
    call dll_type_size
    add rsp, 40
    ret
dll_type_align ENDP

; dll_type_size
dll_type_size PROC
    sub rsp, 56
    mov qword ptr [rsp + 40], rcx
    mov rcx, qword ptr [rsp + 40]
    lea rdx, [rip + Lstr_0045]
    call my_strcmp
    cmp eax, 0
    je LBB244_3
    mov rcx, qword ptr [rsp + 40]
    lea rdx, [rip + Lstr_0029]
    call my_strcmp
    cmp eax, 0
    je LBB244_3
    mov rcx, qword ptr [rsp + 40]
    lea rdx, [rip + Lstr_0065]
    call my_strcmp
    cmp eax, 0
    jne LBB244_4
LBB244_3:
    mov dword ptr [rsp + 52], 4
    jmp LBB244_5
LBB244_4:
    mov dword ptr [rsp + 52], 8
LBB244_5:
    mov eax, dword ptr [rsp + 52]
    add rsp, 56
    ret
dll_type_size ENDP

; double_bits
double_bits PROC
    sub rsp, 16
    movsd qword ptr [rsp + 8], xmm0
    movsd xmm0, qword ptr [rsp + 8]
    movsd qword ptr [rsp], xmm0
    mov rax, qword ptr [rsp]
    add rsp, 16
    ret
double_bits ENDP

; dtoa
dtoa PROC
    sub rsp, 728
    mov qword ptr [rsp + 712], rdx
    movsd qword ptr [rsp + 704], xmm0
    call load_ucrt
    cmp eax, 0
    jne LBB218_2
    mov rdx, qword ptr [rsp + 712]
    movsd xmm0, qword ptr [rsp + 704]
    call dtoa_fallback
    mov dword ptr [rsp + 724], eax
    jmp LBB218_192
LBB218_2:
    movsd xmm0, qword ptr [rsp + 704]
    call double_bits
    mov qword ptr [rsp + 696], rax
    mov rax, qword ptr [rsp + 696]
    shr rax, 52
    cmp rax, 2047
    jne LBB218_10
    mov dword ptr [rsp + 692], 0
    mov rax, -4503599627370496
    cmp qword ptr [rsp + 696], rax
    jne LBB218_5
    mov rax, qword ptr [rsp + 712]
    mov ecx, dword ptr [rsp + 692]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 692], edx
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], 45
LBB218_5:
    mov rax, 9218868437227405312
    cmp qword ptr [rsp + 696], rax
    je LBB218_8
    mov rax, -4503599627370496
    cmp qword ptr [rsp + 696], rax
    je LBB218_8
    mov rax, qword ptr [rsp + 712]
    mov ecx, dword ptr [rsp + 692]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 692], edx
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], 110
    mov rax, qword ptr [rsp + 712]
    mov ecx, dword ptr [rsp + 692]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 692], edx
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], 97
    mov rax, qword ptr [rsp + 712]
    mov ecx, dword ptr [rsp + 692]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 692], edx
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], 110
    jmp LBB218_9
LBB218_8:
    mov rax, qword ptr [rsp + 712]
    mov ecx, dword ptr [rsp + 692]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 692], edx
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], 105
    mov rax, qword ptr [rsp + 712]
    mov ecx, dword ptr [rsp + 692]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 692], edx
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], 110
    mov rax, qword ptr [rsp + 712]
    mov ecx, dword ptr [rsp + 692]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 692], edx
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], 102
LBB218_9:
    mov rax, qword ptr [rsp + 712]
    movsxd rcx, dword ptr [rsp + 692]
    mov byte ptr [rax + rcx], 0
    mov eax, dword ptr [rsp + 692]
    mov dword ptr [rsp + 724], eax
    jmp LBB218_192
LBB218_10:
    movsd xmm0, qword ptr [rsp + 704]
    xorps xmm1, xmm1
    ucomisd xmm0, xmm1
    jne LBB218_14
    jp LBB218_14
    mov dword ptr [rsp + 688], 0
    cmp qword ptr [rsp + 696], 0
    je LBB218_13
    mov rax, qword ptr [rsp + 712]
    mov ecx, dword ptr [rsp + 688]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 688], edx
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], 45
LBB218_13:
    mov rax, qword ptr [rsp + 712]
    mov ecx, dword ptr [rsp + 688]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 688], edx
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], 48
    mov rax, qword ptr [rsp + 712]
    mov ecx, dword ptr [rsp + 688]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 688], edx
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], 46
    mov rax, qword ptr [rsp + 712]
    mov ecx, dword ptr [rsp + 688]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 688], edx
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], 48
    mov rax, qword ptr [rsp + 712]
    movsxd rcx, dword ptr [rsp + 688]
    mov byte ptr [rax + rcx], 0
    mov eax, dword ptr [rsp + 688]
    mov dword ptr [rsp + 724], eax
    jmp LBB218_192
LBB218_14:
    mov byte ptr [rsp + 624], 0
    mov rax, qword ptr [rip + g_gcvt]
    lea r8, [rsp + 624]
    movsd xmm0, qword ptr [rsp + 704]
    mov edx, 17
    call rax
    cmp byte ptr [rsp + 624], 0
    jne LBB218_16
    mov rdx, qword ptr [rsp + 712]
    movsd xmm0, qword ptr [rsp + 704]
    call dtoa_fallback
    mov dword ptr [rsp + 724], eax
    jmp LBB218_192
LBB218_16:
    mov dword ptr [rsp + 620], 0
    mov dword ptr [rsp + 616], 0
    mov dword ptr [rsp + 612], -1
    mov dword ptr [rsp + 608], 0
    mov dword ptr [rsp + 604], 0
    lea rax, [rsp + 624]
    mov qword ptr [rsp + 448], rax
    mov rax, qword ptr [rsp + 448]
    movsx eax, byte ptr [rax]
    cmp eax, 45
    jne LBB218_18
    mov dword ptr [rsp + 620], 1
    mov rax, qword ptr [rsp + 448]
    add rax, 1
    mov qword ptr [rsp + 448], rax
LBB218_18:
    jmp LBB218_19
LBB218_19:
    mov rax, qword ptr [rsp + 448]
    cmp byte ptr [rax], 0
    je LBB218_43
    mov rax, qword ptr [rsp + 448]
    movsx eax, byte ptr [rax]
    cmp eax, 46
    jne LBB218_22
    mov eax, dword ptr [rsp + 616]
    mov dword ptr [rsp + 612], eax
    jmp LBB218_42
LBB218_22:
    mov rax, qword ptr [rsp + 448]
    movsx eax, byte ptr [rax]
    cmp eax, 48
    jl LBB218_27
    mov rax, qword ptr [rsp + 448]
    movsx eax, byte ptr [rax]
    cmp eax, 57
    jg LBB218_27
    cmp dword ptr [rsp + 616], 34
    jge LBB218_26
    mov rax, qword ptr [rsp + 448]
    movsx ecx, byte ptr [rax]
    sub ecx, 48
    mov eax, dword ptr [rsp + 616]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 616], edx
    cdqe
    mov dword ptr [rsp + 4*rax + 460], ecx
LBB218_26:
    jmp LBB218_41
LBB218_27:
    mov rax, qword ptr [rsp + 448]
    movsx eax, byte ptr [rax]
    cmp eax, 101
    je LBB218_29
    mov rax, qword ptr [rsp + 448]
    movsx eax, byte ptr [rax]
    cmp eax, 69
    jne LBB218_40
LBB218_29:
    mov dword ptr [rsp + 604], 1
    mov rax, qword ptr [rsp + 448]
    add rax, 1
    mov qword ptr [rsp + 448], rax
    mov dword ptr [rsp + 444], 1
    mov rax, qword ptr [rsp + 448]
    movsx eax, byte ptr [rax]
    cmp eax, 43
    jne LBB218_31
    mov rax, qword ptr [rsp + 448]
    add rax, 1
    mov qword ptr [rsp + 448], rax
    jmp LBB218_34
LBB218_31:
    mov rax, qword ptr [rsp + 448]
    movsx eax, byte ptr [rax]
    cmp eax, 45
    jne LBB218_33
    mov dword ptr [rsp + 444], -1
    mov rax, qword ptr [rsp + 448]
    add rax, 1
    mov qword ptr [rsp + 448], rax
LBB218_33:
    jmp LBB218_34
LBB218_34:
    mov dword ptr [rsp + 440], 0
LBB218_35:
    mov rax, qword ptr [rsp + 448]
    movsx ecx, byte ptr [rax]
    xor eax, eax
    cmp ecx, 48
    mov byte ptr [rsp + 47], al
    jl LBB218_37
    mov rax, qword ptr [rsp + 448]
    movsx eax, byte ptr [rax]
    cmp eax, 57
    setle al
    mov byte ptr [rsp + 47], al
LBB218_37:
    mov al, byte ptr [rsp + 47]
    test al, 1
    jne LBB218_38
    jmp LBB218_39
LBB218_38:
    imul eax, dword ptr [rsp + 440], 10
    mov rcx, qword ptr [rsp + 448]
    movsx ecx, byte ptr [rcx]
    sub ecx, 48
    add eax, ecx
    mov dword ptr [rsp + 440], eax
    mov rax, qword ptr [rsp + 448]
    add rax, 1
    mov qword ptr [rsp + 448], rax
    jmp LBB218_35
LBB218_39:
    mov eax, dword ptr [rsp + 444]
    imul eax, dword ptr [rsp + 440]
    mov dword ptr [rsp + 608], eax
    jmp LBB218_43
LBB218_40:
    jmp LBB218_41
LBB218_41:
    jmp LBB218_42
LBB218_42:
    mov rax, qword ptr [rsp + 448]
    add rax, 1
    mov qword ptr [rsp + 448], rax
    jmp LBB218_19
LBB218_43:
    cmp dword ptr [rsp + 616], 0
    jne LBB218_45
    mov rdx, qword ptr [rsp + 712]
    movsd xmm0, qword ptr [rsp + 704]
    call dtoa_fallback
    mov dword ptr [rsp + 724], eax
    jmp LBB218_192
LBB218_45:
    cmp dword ptr [rsp + 612], 0
    jge LBB218_47
    mov eax, dword ptr [rsp + 616]
    mov dword ptr [rsp + 612], eax
LBB218_47:
    mov dword ptr [rsp + 436], 0
LBB218_48:
    mov ecx, dword ptr [rsp + 436]
    xor eax, eax
    cmp ecx, dword ptr [rsp + 616]
    mov byte ptr [rsp + 46], al
    jge LBB218_50
    movsxd rax, dword ptr [rsp + 436]
    cmp dword ptr [rsp + 4*rax + 460], 0
    sete al
    mov byte ptr [rsp + 46], al
LBB218_50:
    mov al, byte ptr [rsp + 46]
    test al, 1
    jne LBB218_51
    jmp LBB218_52
LBB218_51:
    mov eax, dword ptr [rsp + 436]
    add eax, 1
    mov dword ptr [rsp + 436], eax
    jmp LBB218_48
LBB218_52:
    cmp dword ptr [rsp + 436], 0
    jle LBB218_58
    mov dword ptr [rsp + 432], 0
LBB218_54:
    mov eax, dword ptr [rsp + 432]
    mov ecx, dword ptr [rsp + 616]
    sub ecx, dword ptr [rsp + 436]
    cmp eax, ecx
    jge LBB218_57
    mov eax, dword ptr [rsp + 432]
    add eax, dword ptr [rsp + 436]
    cdqe
    mov ecx, dword ptr [rsp + 4*rax + 460]
    movsxd rax, dword ptr [rsp + 432]
    mov dword ptr [rsp + 4*rax + 460], ecx
    mov eax, dword ptr [rsp + 432]
    add eax, 1
    mov dword ptr [rsp + 432], eax
    jmp LBB218_54
LBB218_57:
    mov ecx, dword ptr [rsp + 436]
    mov eax, dword ptr [rsp + 616]
    sub eax, ecx
    mov dword ptr [rsp + 616], eax
LBB218_58:
    cmp dword ptr [rsp + 616], 0
    jne LBB218_60
    mov rdx, qword ptr [rsp + 712]
    movsd xmm0, qword ptr [rsp + 704]
    call dtoa_fallback
    mov dword ptr [rsp + 724], eax
    jmp LBB218_192
LBB218_60:
    mov eax, dword ptr [rsp + 612]
    sub eax, dword ptr [rsp + 436]
    sub eax, dword ptr [rsp + 616]
    add eax, dword ptr [rsp + 608]
    mov dword ptr [rsp + 428], eax
    mov dword ptr [rsp + 424], 1
LBB218_61:
    xor eax, eax
    cmp dword ptr [rsp + 424], 17
    mov byte ptr [rsp + 45], al
    jg LBB218_63
    mov eax, dword ptr [rsp + 424]
    cmp eax, dword ptr [rsp + 616]
    setle al
    mov byte ptr [rsp + 45], al
LBB218_63:
    mov al, byte ptr [rsp + 45]
    test al, 1
    jne LBB218_64
    jmp LBB218_147
LBB218_64:
    mov dword ptr [rsp + 284], 0
LBB218_65:
    mov eax, dword ptr [rsp + 284]
    cmp eax, dword ptr [rsp + 424]
    jge LBB218_68
    movsxd rax, dword ptr [rsp + 284]
    mov ecx, dword ptr [rsp + 4*rax + 460]
    movsxd rax, dword ptr [rsp + 284]
    mov dword ptr [rsp + 4*rax + 288], ecx
    mov eax, dword ptr [rsp + 284]
    add eax, 1
    mov dword ptr [rsp + 284], eax
    jmp LBB218_65
LBB218_68:
    mov ecx, dword ptr [rsp + 424]
    xor eax, eax
    cmp ecx, dword ptr [rsp + 616]
    mov byte ptr [rsp + 44], al
    jge LBB218_70
    movsxd rax, dword ptr [rsp + 424]
    cmp dword ptr [rsp + 4*rax + 460], 5
    setge al
    mov byte ptr [rsp + 44], al
LBB218_70:
    mov al, byte ptr [rsp + 44]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 280], eax
    mov eax, dword ptr [rsp + 424]
    sub eax, 1
    mov dword ptr [rsp + 276], eax
LBB218_71:
    xor eax, eax
    cmp dword ptr [rsp + 276], 0
    mov byte ptr [rsp + 43], al
    jl LBB218_73
    cmp dword ptr [rsp + 280], 0
    setne al
    mov byte ptr [rsp + 43], al
LBB218_73:
    mov al, byte ptr [rsp + 43]
    test al, 1
    jne LBB218_74
    jmp LBB218_79
LBB218_74:
    movsxd rax, dword ptr [rsp + 276]
    cmp dword ptr [rsp + 4*rax + 288], 9
    jne LBB218_76
    movsxd rax, dword ptr [rsp + 276]
    mov dword ptr [rsp + 4*rax + 288], 0
    jmp LBB218_77
LBB218_76:
    movsxd rax, dword ptr [rsp + 276]
    mov ecx, dword ptr [rsp + 4*rax + 288]
    add ecx, 1
    mov dword ptr [rsp + 4*rax + 288], ecx
    mov dword ptr [rsp + 280], 0
LBB218_77:
    jmp LBB218_78
LBB218_78:
    mov eax, dword ptr [rsp + 276]
    add eax, -1
    mov dword ptr [rsp + 276], eax
    jmp LBB218_71
LBB218_79:
    mov eax, dword ptr [rsp + 428]
    add eax, dword ptr [rsp + 616]
    sub eax, dword ptr [rsp + 424]
    mov r8d, dword ptr [rsp + 280]
    xor ecx, ecx
    mov edx, 1
    cmp r8d, 0
    cmovne ecx, edx
    add eax, ecx
    mov dword ptr [rsp + 272], eax
    cmp dword ptr [rsp + 280], 0
    je LBB218_85
    mov dword ptr [rsp + 288], 1
    mov dword ptr [rsp + 268], 1
LBB218_81:
    mov eax, dword ptr [rsp + 268]
    cmp eax, dword ptr [rsp + 424]
    jge LBB218_84
    movsxd rax, dword ptr [rsp + 268]
    mov dword ptr [rsp + 4*rax + 288], 0
    mov eax, dword ptr [rsp + 268]
    add eax, 1
    mov dword ptr [rsp + 268], eax
    jmp LBB218_81
LBB218_84:
    jmp LBB218_85
LBB218_85:
    mov dword ptr [rsp + 200], 0
    cmp dword ptr [rsp + 604], 0
    je LBB218_106
    cmp dword ptr [rsp + 620], 0
    je LBB218_88
    mov eax, dword ptr [rsp + 200]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 200], ecx
    cdqe
    mov byte ptr [rsp + rax + 204], 45
LBB218_88:
    mov eax, dword ptr [rsp + 288]
    add eax, 48
    mov cl, al
    mov eax, dword ptr [rsp + 200]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 200], edx
    cdqe
    mov byte ptr [rsp + rax + 204], cl
    cmp dword ptr [rsp + 424], 1
    jle LBB218_94
    mov eax, dword ptr [rsp + 200]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 200], ecx
    cdqe
    mov byte ptr [rsp + rax + 204], 46
    mov dword ptr [rsp + 196], 1
LBB218_90:
    mov eax, dword ptr [rsp + 196]
    cmp eax, dword ptr [rsp + 424]
    jge LBB218_93
    movsxd rax, dword ptr [rsp + 196]
    mov eax, dword ptr [rsp + 4*rax + 288]
    add eax, 48
    mov cl, al
    mov eax, dword ptr [rsp + 200]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 200], edx
    cdqe
    mov byte ptr [rsp + rax + 204], cl
    mov eax, dword ptr [rsp + 196]
    add eax, 1
    mov dword ptr [rsp + 196], eax
    jmp LBB218_90
LBB218_93:
    jmp LBB218_94
LBB218_94:
    mov eax, dword ptr [rsp + 200]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 200], ecx
    cdqe
    mov byte ptr [rsp + rax + 204], 101
    mov eax, dword ptr [rsp + 272]
    mov dword ptr [rsp + 192], eax
    cmp dword ptr [rsp + 192], 0
    jge LBB218_96
    mov eax, dword ptr [rsp + 200]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 200], ecx
    cdqe
    mov byte ptr [rsp + rax + 204], 45
    xor eax, eax
    sub eax, dword ptr [rsp + 192]
    mov dword ptr [rsp + 192], eax
    jmp LBB218_97
LBB218_96:
    mov eax, dword ptr [rsp + 200]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 200], ecx
    cdqe
    mov byte ptr [rsp + rax + 204], 43
LBB218_97:
    mov dword ptr [rsp + 184], 0
    cmp dword ptr [rsp + 192], 0
    jne LBB218_99
    mov eax, dword ptr [rsp + 184]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 184], ecx
    cdqe
    mov byte ptr [rsp + rax + 188], 48
LBB218_99:
    jmp LBB218_100
LBB218_100:
    cmp dword ptr [rsp + 192], 0
    jle LBB218_102
    mov eax, dword ptr [rsp + 192]
    mov ecx, 10
    cdq
    idiv ecx
    add edx, 48
    mov cl, dl
    mov eax, dword ptr [rsp + 184]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 184], edx
    cdqe
    mov byte ptr [rsp + rax + 188], cl
    mov eax, dword ptr [rsp + 192]
    mov ecx, 10
    cdq
    idiv ecx
    mov dword ptr [rsp + 192], eax
    jmp LBB218_100
LBB218_102:
    jmp LBB218_103
LBB218_103:
    cmp dword ptr [rsp + 184], 0
    jle LBB218_105
    mov eax, dword ptr [rsp + 184]
    add eax, -1
    mov dword ptr [rsp + 184], eax
    cdqe
    mov cl, byte ptr [rsp + rax + 188]
    mov eax, dword ptr [rsp + 200]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 200], edx
    cdqe
    mov byte ptr [rsp + rax + 204], cl
    jmp LBB218_103
LBB218_105:
    movsxd rax, dword ptr [rsp + 200]
    mov byte ptr [rsp + rax + 204], 0
    jmp LBB218_139
LBB218_106:
    cmp dword ptr [rsp + 620], 0
    je LBB218_108
    mov eax, dword ptr [rsp + 200]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 200], ecx
    cdqe
    mov byte ptr [rsp + rax + 204], 45
LBB218_108:
    mov eax, dword ptr [rsp + 424]
    add eax, dword ptr [rsp + 272]
    mov dword ptr [rsp + 180], eax
    cmp dword ptr [rsp + 180], 0
    jg LBB218_118
    mov eax, dword ptr [rsp + 200]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 200], ecx
    cdqe
    mov byte ptr [rsp + rax + 204], 48
    mov eax, dword ptr [rsp + 200]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 200], ecx
    cdqe
    mov byte ptr [rsp + rax + 204], 46
    mov dword ptr [rsp + 176], 0
LBB218_110:
    mov eax, dword ptr [rsp + 176]
    xor ecx, ecx
    sub ecx, dword ptr [rsp + 180]
    cmp eax, ecx
    jge LBB218_113
    mov eax, dword ptr [rsp + 200]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 200], ecx
    cdqe
    mov byte ptr [rsp + rax + 204], 48
    mov eax, dword ptr [rsp + 176]
    add eax, 1
    mov dword ptr [rsp + 176], eax
    jmp LBB218_110
LBB218_113:
    mov dword ptr [rsp + 172], 0
LBB218_114:
    mov eax, dword ptr [rsp + 172]
    cmp eax, dword ptr [rsp + 424]
    jge LBB218_117
    movsxd rax, dword ptr [rsp + 172]
    mov eax, dword ptr [rsp + 4*rax + 288]
    add eax, 48
    mov cl, al
    mov eax, dword ptr [rsp + 200]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 200], edx
    cdqe
    mov byte ptr [rsp + rax + 204], cl
    mov eax, dword ptr [rsp + 172]
    add eax, 1
    mov dword ptr [rsp + 172], eax
    jmp LBB218_114
LBB218_117:
    jmp LBB218_138
LBB218_118:
    mov eax, dword ptr [rsp + 180]
    cmp eax, dword ptr [rsp + 424]
    jl LBB218_128
    mov dword ptr [rsp + 168], 0
LBB218_120:
    mov eax, dword ptr [rsp + 168]
    cmp eax, dword ptr [rsp + 424]
    jge LBB218_123
    movsxd rax, dword ptr [rsp + 168]
    mov eax, dword ptr [rsp + 4*rax + 288]
    add eax, 48
    mov cl, al
    mov eax, dword ptr [rsp + 200]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 200], edx
    cdqe
    mov byte ptr [rsp + rax + 204], cl
    mov eax, dword ptr [rsp + 168]
    add eax, 1
    mov dword ptr [rsp + 168], eax
    jmp LBB218_120
LBB218_123:
    mov dword ptr [rsp + 164], 0
LBB218_124:
    mov eax, dword ptr [rsp + 164]
    mov ecx, dword ptr [rsp + 180]
    sub ecx, dword ptr [rsp + 424]
    cmp eax, ecx
    jge LBB218_127
    mov eax, dword ptr [rsp + 200]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 200], ecx
    cdqe
    mov byte ptr [rsp + rax + 204], 48
    mov eax, dword ptr [rsp + 164]
    add eax, 1
    mov dword ptr [rsp + 164], eax
    jmp LBB218_124
LBB218_127:
    mov eax, dword ptr [rsp + 200]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 200], ecx
    cdqe
    mov byte ptr [rsp + rax + 204], 46
    mov eax, dword ptr [rsp + 200]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 200], ecx
    cdqe
    mov byte ptr [rsp + rax + 204], 48
    jmp LBB218_137
LBB218_128:
    mov dword ptr [rsp + 160], 0
LBB218_129:
    mov eax, dword ptr [rsp + 160]
    cmp eax, dword ptr [rsp + 180]
    jge LBB218_132
    movsxd rax, dword ptr [rsp + 160]
    mov eax, dword ptr [rsp + 4*rax + 288]
    add eax, 48
    mov cl, al
    mov eax, dword ptr [rsp + 200]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 200], edx
    cdqe
    mov byte ptr [rsp + rax + 204], cl
    mov eax, dword ptr [rsp + 160]
    add eax, 1
    mov dword ptr [rsp + 160], eax
    jmp LBB218_129
LBB218_132:
    mov eax, dword ptr [rsp + 200]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 200], ecx
    cdqe
    mov byte ptr [rsp + rax + 204], 46
    mov eax, dword ptr [rsp + 180]
    mov dword ptr [rsp + 156], eax
LBB218_133:
    mov eax, dword ptr [rsp + 156]
    cmp eax, dword ptr [rsp + 424]
    jge LBB218_136
    movsxd rax, dword ptr [rsp + 156]
    mov eax, dword ptr [rsp + 4*rax + 288]
    add eax, 48
    mov cl, al
    mov eax, dword ptr [rsp + 200]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 200], edx
    cdqe
    mov byte ptr [rsp + rax + 204], cl
    mov eax, dword ptr [rsp + 156]
    add eax, 1
    mov dword ptr [rsp + 156], eax
    jmp LBB218_133
LBB218_136:
    jmp LBB218_137
LBB218_137:
    jmp LBB218_138
LBB218_138:
    movsxd rax, dword ptr [rsp + 200]
    mov byte ptr [rsp + rax + 204], 0
LBB218_139:
    mov rax, qword ptr [rip + g_strtod]
    lea rcx, [rsp + 204]
    xor edx, edx
    call rax
    call double_bits
    mov qword ptr [rsp + 32], rax
    movsd xmm0, qword ptr [rsp + 704]
    call double_bits
    mov rcx, rax
    mov rax, qword ptr [rsp + 32]
    cmp rax, rcx
    jne LBB218_145
    mov dword ptr [rsp + 152], 0
LBB218_141:
    mov eax, dword ptr [rsp + 152]
    cmp eax, dword ptr [rsp + 200]
    jg LBB218_144
    movsxd rax, dword ptr [rsp + 152]
    mov dl, byte ptr [rsp + rax + 204]
    mov rax, qword ptr [rsp + 712]
    movsxd rcx, dword ptr [rsp + 152]
    mov byte ptr [rax + rcx], dl
    mov eax, dword ptr [rsp + 152]
    add eax, 1
    mov dword ptr [rsp + 152], eax
    jmp LBB218_141
LBB218_144:
    mov eax, dword ptr [rsp + 200]
    mov dword ptr [rsp + 724], eax
    jmp LBB218_192
LBB218_145:
    jmp LBB218_146
LBB218_146:
    mov eax, dword ptr [rsp + 424]
    add eax, 1
    mov dword ptr [rsp + 424], eax
    jmp LBB218_61
LBB218_147:
    mov dword ptr [rsp + 84], 0
    cmp dword ptr [rsp + 604], 0
    je LBB218_166
    cmp dword ptr [rsp + 620], 0
    je LBB218_150
    mov eax, dword ptr [rsp + 84]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 84], ecx
    cdqe
    mov byte ptr [rsp + rax + 88], 45
LBB218_150:
    mov eax, dword ptr [rsp + 460]
    add eax, 48
    mov cl, al
    mov eax, dword ptr [rsp + 84]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 84], edx
    cdqe
    mov byte ptr [rsp + rax + 88], cl
    cmp dword ptr [rsp + 616], 1
    jle LBB218_156
    mov eax, dword ptr [rsp + 84]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 84], ecx
    cdqe
    mov byte ptr [rsp + rax + 88], 46
    mov dword ptr [rsp + 80], 1
LBB218_152:
    mov eax, dword ptr [rsp + 80]
    cmp eax, dword ptr [rsp + 616]
    jge LBB218_155
    movsxd rax, dword ptr [rsp + 80]
    mov eax, dword ptr [rsp + 4*rax + 460]
    add eax, 48
    mov cl, al
    mov eax, dword ptr [rsp + 84]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 84], edx
    cdqe
    mov byte ptr [rsp + rax + 88], cl
    mov eax, dword ptr [rsp + 80]
    add eax, 1
    mov dword ptr [rsp + 80], eax
    jmp LBB218_152
LBB218_155:
    jmp LBB218_156
LBB218_156:
    mov eax, dword ptr [rsp + 84]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 84], ecx
    cdqe
    mov byte ptr [rsp + rax + 88], 101
    mov eax, dword ptr [rsp + 428]
    add eax, dword ptr [rsp + 616]
    sub eax, 1
    mov dword ptr [rsp + 76], eax
    cmp dword ptr [rsp + 76], 0
    jge LBB218_158
    mov eax, dword ptr [rsp + 84]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 84], ecx
    cdqe
    mov byte ptr [rsp + rax + 88], 45
    xor eax, eax
    sub eax, dword ptr [rsp + 76]
    mov dword ptr [rsp + 76], eax
    jmp LBB218_159
LBB218_158:
    mov eax, dword ptr [rsp + 84]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 84], ecx
    cdqe
    mov byte ptr [rsp + rax + 88], 43
LBB218_159:
    mov dword ptr [rsp + 68], 0
LBB218_160:
    cmp dword ptr [rsp + 76], 0
    jle LBB218_162
    mov eax, dword ptr [rsp + 76]
    mov ecx, 10
    cdq
    idiv ecx
    add edx, 48
    mov cl, dl
    mov eax, dword ptr [rsp + 68]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 68], edx
    cdqe
    mov byte ptr [rsp + rax + 72], cl
    mov eax, dword ptr [rsp + 76]
    mov ecx, 10
    cdq
    idiv ecx
    mov dword ptr [rsp + 76], eax
    jmp LBB218_160
LBB218_162:
    jmp LBB218_163
LBB218_163:
    cmp dword ptr [rsp + 68], 0
    jle LBB218_165
    mov eax, dword ptr [rsp + 68]
    add eax, -1
    mov dword ptr [rsp + 68], eax
    cdqe
    mov cl, byte ptr [rsp + rax + 72]
    mov eax, dword ptr [rsp + 84]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 84], edx
    cdqe
    mov byte ptr [rsp + rax + 88], cl
    jmp LBB218_163
LBB218_165:
    jmp LBB218_187
LBB218_166:
    mov eax, dword ptr [rsp + 616]
    add eax, dword ptr [rsp + 428]
    mov dword ptr [rsp + 64], eax
    cmp dword ptr [rsp + 620], 0
    je LBB218_168
    mov eax, dword ptr [rsp + 84]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 84], ecx
    cdqe
    mov byte ptr [rsp + rax + 88], 45
LBB218_168:
    cmp dword ptr [rsp + 64], 0
    jg LBB218_174
    mov eax, dword ptr [rsp + 84]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 84], ecx
    cdqe
    mov byte ptr [rsp + rax + 88], 48
    mov eax, dword ptr [rsp + 84]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 84], ecx
    cdqe
    mov byte ptr [rsp + rax + 88], 46
    mov dword ptr [rsp + 60], 0
LBB218_170:
    mov eax, dword ptr [rsp + 60]
    xor ecx, ecx
    sub ecx, dword ptr [rsp + 64]
    cmp eax, ecx
    jge LBB218_173
    mov eax, dword ptr [rsp + 84]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 84], ecx
    cdqe
    mov byte ptr [rsp + rax + 88], 48
    mov eax, dword ptr [rsp + 60]
    add eax, 1
    mov dword ptr [rsp + 60], eax
    jmp LBB218_170
LBB218_173:
    jmp LBB218_174
LBB218_174:
    mov dword ptr [rsp + 56], 0
LBB218_175:
    mov eax, dword ptr [rsp + 56]
    cmp eax, dword ptr [rsp + 616]
    jge LBB218_178
    movsxd rax, dword ptr [rsp + 56]
    mov eax, dword ptr [rsp + 4*rax + 460]
    add eax, 48
    mov cl, al
    mov eax, dword ptr [rsp + 84]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 84], edx
    cdqe
    mov byte ptr [rsp + rax + 88], cl
    mov eax, dword ptr [rsp + 56]
    add eax, 1
    mov dword ptr [rsp + 56], eax
    jmp LBB218_175
LBB218_178:
    cmp dword ptr [rsp + 64], 0
    jle LBB218_185
    mov eax, dword ptr [rsp + 64]
    cmp eax, dword ptr [rsp + 616]
    jge LBB218_185
    mov eax, dword ptr [rsp + 84]
    sub eax, 1
    mov dword ptr [rsp + 52], eax
LBB218_181:
    mov eax, dword ptr [rsp + 52]
    mov r8d, dword ptr [rsp + 620]
    xor ecx, ecx
    mov edx, 1
    cmp r8d, 0
    cmovne ecx, edx
    add ecx, dword ptr [rsp + 64]
    cmp eax, ecx
    jl LBB218_184
    movsxd rax, dword ptr [rsp + 52]
    mov cl, byte ptr [rsp + rax + 88]
    mov eax, dword ptr [rsp + 52]
    add eax, 1
    cdqe
    mov byte ptr [rsp + rax + 88], cl
    mov eax, dword ptr [rsp + 52]
    add eax, -1
    mov dword ptr [rsp + 52], eax
    jmp LBB218_181
LBB218_184:
    mov edx, dword ptr [rsp + 620]
    xor eax, eax
    mov ecx, 1
    cmp edx, 0
    cmovne eax, ecx
    add eax, dword ptr [rsp + 64]
    cdqe
    mov byte ptr [rsp + rax + 88], 46
    mov eax, dword ptr [rsp + 84]
    add eax, 1
    mov dword ptr [rsp + 84], eax
    jmp LBB218_186
LBB218_185:
    mov eax, dword ptr [rsp + 84]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 84], ecx
    cdqe
    mov byte ptr [rsp + rax + 88], 46
    mov eax, dword ptr [rsp + 84]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 84], ecx
    cdqe
    mov byte ptr [rsp + rax + 88], 48
LBB218_186:
    jmp LBB218_187
LBB218_187:
    movsxd rax, dword ptr [rsp + 84]
    mov byte ptr [rsp + rax + 88], 0
    mov dword ptr [rsp + 48], 0
LBB218_188:
    mov eax, dword ptr [rsp + 48]
    cmp eax, dword ptr [rsp + 84]
    jg LBB218_191
    movsxd rax, dword ptr [rsp + 48]
    mov dl, byte ptr [rsp + rax + 88]
    mov rax, qword ptr [rsp + 712]
    movsxd rcx, dword ptr [rsp + 48]
    mov byte ptr [rax + rcx], dl
    mov eax, dword ptr [rsp + 48]
    add eax, 1
    mov dword ptr [rsp + 48], eax
    jmp LBB218_188
LBB218_191:
    mov eax, dword ptr [rsp + 84]
    mov dword ptr [rsp + 724], eax
LBB218_192:
    mov eax, dword ptr [rsp + 724]
    add rsp, 728
    ret
dtoa ENDP

; dtoa_fallback
dtoa_fallback PROC
    sub rsp, 88
    mov qword ptr [rsp + 80], rdx
    movsd qword ptr [rsp + 72], xmm0
    mov dword ptr [rsp + 68], 0
    mov dword ptr [rsp + 64], 0
    xorps xmm0, xmm0
    ucomisd xmm0, qword ptr [rsp + 72]
    jbe LBB222_2
    mov dword ptr [rsp + 64], 1
    movsd xmm0, qword ptr [rsp + 72]
    movq rax, xmm0
    mov rcx, -9223372036854775808
    xor rax, rcx
    movq xmm0, rax
    movsd qword ptr [rsp + 72], xmm0
LBB222_2:
    cvttsd2si rax, qword ptr [rsp + 72]
    mov qword ptr [rsp + 56], rax
    movsd xmm0, qword ptr [rsp + 72]
    cvtsi2sd xmm1, qword ptr [rsp + 56]
    subsd xmm0, xmm1
    movsd qword ptr [rsp + 48], xmm0
    cmp dword ptr [rsp + 64], 0
    je LBB222_4
    mov rax, qword ptr [rsp + 80]
    mov ecx, dword ptr [rsp + 68]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 68], edx
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], 45
LBB222_4:
    mov rdx, qword ptr [rsp + 80]
    movsxd rax, dword ptr [rsp + 68]
    add rdx, rax
    mov rcx, qword ptr [rsp + 56]
    call itoa10
    add eax, dword ptr [rsp + 68]
    mov dword ptr [rsp + 68], eax
    movsd xmm0, qword ptr [rsp + 48]
    movsd xmm1, qword ptr [rip + Lreal_3d719799812dea11]
    ucomisd xmm0, xmm1
    jbe LBB222_22
    mov rax, qword ptr [rsp + 80]
    mov ecx, dword ptr [rsp + 68]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 68], edx
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], 46
    mov dword ptr [rsp + 44], 15
    mov dword ptr [rsp + 40], 0
LBB222_6:
    mov eax, dword ptr [rsp + 40]
    cmp eax, dword ptr [rsp + 44]
    jge LBB222_13
    movsd xmm0, qword ptr [rip + Lreal_4024000000000000]
    mulsd xmm0, qword ptr [rsp + 48]
    movsd qword ptr [rsp + 48], xmm0
    cvttsd2si eax, qword ptr [rsp + 48]
    mov dword ptr [rsp + 36], eax
    cmp dword ptr [rsp + 36], 9
    jle LBB222_9
    mov dword ptr [rsp + 36], 9
LBB222_9:
    mov eax, dword ptr [rsp + 36]
    add eax, 48
    mov dl, al
    mov rax, qword ptr [rsp + 80]
    mov ecx, dword ptr [rsp + 68]
    mov r8d, ecx
    add r8d, 1
    mov dword ptr [rsp + 68], r8d
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], dl
    cvtsi2sd xmm1, dword ptr [rsp + 36]
    movsd xmm0, qword ptr [rsp + 48]
    subsd xmm0, xmm1
    movsd qword ptr [rsp + 48], xmm0
    movsd xmm0, qword ptr [rip + Lreal_3d719799812dea11]
    ucomisd xmm0, qword ptr [rsp + 48]
    jbe LBB222_11
    jmp LBB222_13
LBB222_11:
    jmp LBB222_12
LBB222_12:
    mov eax, dword ptr [rsp + 40]
    add eax, 1
    mov dword ptr [rsp + 40], eax
    jmp LBB222_6
LBB222_13:
    jmp LBB222_14
LBB222_14:
    xor eax, eax
    cmp dword ptr [rsp + 68], 0
    mov byte ptr [rsp + 35], al
    jle LBB222_16
    mov rax, qword ptr [rsp + 80]
    mov ecx, dword ptr [rsp + 68]
    sub ecx, 1
    movsxd rcx, ecx
    movsx eax, byte ptr [rax + rcx]
    cmp eax, 48
    sete al
    mov byte ptr [rsp + 35], al
LBB222_16:
    mov al, byte ptr [rsp + 35]
    test al, 1
    jne LBB222_17
    jmp LBB222_18
LBB222_17:
    mov eax, dword ptr [rsp + 68]
    add eax, -1
    mov dword ptr [rsp + 68], eax
    jmp LBB222_14
LBB222_18:
    cmp dword ptr [rsp + 68], 0
    jle LBB222_21
    mov rax, qword ptr [rsp + 80]
    mov ecx, dword ptr [rsp + 68]
    sub ecx, 1
    movsxd rcx, ecx
    movsx eax, byte ptr [rax + rcx]
    cmp eax, 46
    jne LBB222_21
    mov eax, dword ptr [rsp + 68]
    add eax, 1
    mov dword ptr [rsp + 68], eax
LBB222_21:
    jmp LBB222_23
LBB222_22:
    mov rax, qword ptr [rsp + 80]
    mov ecx, dword ptr [rsp + 68]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 68], edx
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], 46
    mov rax, qword ptr [rsp + 80]
    mov ecx, dword ptr [rsp + 68]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 68], edx
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], 48
LBB222_23:
    mov rax, qword ptr [rsp + 80]
    movsxd rcx, dword ptr [rsp + 68]
    mov byte ptr [rax + rcx], 0
    mov eax, dword ptr [rsp + 68]
    add rsp, 88
    ret
dtoa_fallback ENDP

; ensure_ascii_table
ensure_ascii_table PROC
    push rax
    cmp dword ptr [rip + g_ascii_ready], 0
    je LBB139_2
    jmp LBB139_7
LBB139_2:
    mov dword ptr [rsp + 4], 0
LBB139_3:
    cmp dword ptr [rsp + 4], 256
    jge LBB139_6
    mov eax, dword ptr [rsp + 4]
    mov dl, al
    movsxd rcx, dword ptr [rsp + 4]
    lea rax, [rip + g_ascii_char]
    mov byte ptr [rax + 2*rcx], dl
    movsxd rcx, dword ptr [rsp + 4]
    lea rax, [rip + g_ascii_char]
    mov byte ptr [rax + 2*rcx + 1], 0
    mov eax, dword ptr [rsp + 4]
    add eax, 1
    mov dword ptr [rsp + 4], eax
    jmp LBB139_3
LBB139_6:
    mov dword ptr [rip + g_ascii_ready], 1
LBB139_7:
    pop rax
    ret
ensure_ascii_table ENDP

; exc_class_matches
exc_class_matches PROC
    sub rsp, 72
    mov dword ptr [rsp + 64], r8d
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    cmp qword ptr [rsp + 48], 0
    je LBB181_2
    cmp dword ptr [rsp + 64], 32
    jle LBB181_3
LBB181_2:
    mov dword ptr [rsp + 68], 0
    jmp LBB181_19
LBB181_3:
    mov rdx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rax]
    call my_strcmp
    cmp eax, 0
    jne LBB181_5
    mov dword ptr [rsp + 68], 1
    jmp LBB181_19
LBB181_5:
    mov dword ptr [rsp + 44], 0
LBB181_6:
    mov eax, dword ptr [rsp + 44]
    mov rcx, qword ptr [rsp + 48]
    cmp eax, dword ptr [rcx + 96]
    jge LBB181_12
    mov rax, qword ptr [rsp + 48]
    movsxd rcx, dword ptr [rsp + 44]
    cmp qword ptr [rax + 8*rcx + 32], 0
    je LBB181_10
    mov rdx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 48]
    movsxd rcx, dword ptr [rsp + 44]
    mov rcx, qword ptr [rax + 8*rcx + 32]
    call my_strcmp
    cmp eax, 0
    jne LBB181_10
    mov dword ptr [rsp + 68], 1
    jmp LBB181_19
LBB181_10:
    jmp LBB181_11
LBB181_11:
    mov eax, dword ptr [rsp + 44]
    add eax, 1
    mov dword ptr [rsp + 44], eax
    jmp LBB181_6
LBB181_12:
    mov dword ptr [rsp + 40], 0
LBB181_13:
    mov eax, dword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 48]
    cmp eax, dword ptr [rcx + 24]
    jge LBB181_18
    mov r8d, dword ptr [rsp + 64]
    add r8d, 1
    mov rdx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 16]
    movsxd rcx, dword ptr [rsp + 40]
    mov rcx, qword ptr [rax + 8*rcx]
    call exc_class_matches
    cmp eax, 0
    je LBB181_16
    mov dword ptr [rsp + 68], 1
    jmp LBB181_19
LBB181_16:
    jmp LBB181_17
LBB181_17:
    mov eax, dword ptr [rsp + 40]
    add eax, 1
    mov dword ptr [rsp + 40], eax
    jmp LBB181_13
LBB181_18:
    mov dword ptr [rsp + 68], 0
LBB181_19:
    mov eax, dword ptr [rsp + 68]
    add rsp, 72
    ret
exc_class_matches ENDP

; find_attr
find_attr PROC
    sub rsp, 72
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 40], rax
LBB107_1:
    cmp qword ptr [rsp + 40], 0
    je LBB107_6
    mov rdx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rax]
    call my_strcmp
    cmp eax, 0
    jne LBB107_4
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rsp + 64], rax
    jmp LBB107_7
LBB107_4:
    jmp LBB107_5
LBB107_5:
    mov rax, qword ptr [rsp + 40]
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 40], rax
    jmp LBB107_1
LBB107_6:
    mov qword ptr [rsp + 64], 0
LBB107_7:
    mov rax, qword ptr [rsp + 64]
    add rsp, 72
    ret
find_attr ENDP

; find_method
find_method PROC
    sub rsp, 88
    mov qword ptr [rsp + 72], rdx
    mov qword ptr [rsp + 64], rcx
    cmp qword ptr [rsp + 64], 0
    jne LBB108_2
    mov qword ptr [rsp + 80], 0
    jmp LBB108_15
LBB108_2:
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 56], rax
LBB108_3:
    cmp qword ptr [rsp + 56], 0
    je LBB108_8
    mov rdx, qword ptr [rsp + 72]
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rax]
    call my_strcmp
    cmp eax, 0
    jne LBB108_6
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 80], rax
    jmp LBB108_15
LBB108_6:
    jmp LBB108_7
LBB108_7:
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 40]
    mov qword ptr [rsp + 56], rax
    jmp LBB108_3
LBB108_8:
    mov dword ptr [rsp + 52], 0
LBB108_9:
    mov eax, dword ptr [rsp + 52]
    mov rcx, qword ptr [rsp + 64]
    cmp eax, dword ptr [rcx + 24]
    jge LBB108_14
    mov rdx, qword ptr [rsp + 72]
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 16]
    movsxd rcx, dword ptr [rsp + 52]
    mov rcx, qword ptr [rax + 8*rcx]
    call find_method
    mov qword ptr [rsp + 40], rax
    cmp qword ptr [rsp + 40], 0
    je LBB108_12
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rsp + 80], rax
    jmp LBB108_15
LBB108_12:
    jmp LBB108_13
LBB108_13:
    mov eax, dword ptr [rsp + 52]
    add eax, 1
    mov dword ptr [rsp + 52], eax
    jmp LBB108_9
LBB108_14:
    mov qword ptr [rsp + 80], 0
LBB108_15:
    mov rax, qword ptr [rsp + 80]
    add rsp, 88
    ret
find_method ENDP

; format_value
format_value PROC
    sub rsp, 808
    mov dword ptr [rsp + 804], r9d
    mov dword ptr [rsp + 800], r8d
    mov qword ptr [rsp + 792], rdx
    mov qword ptr [rsp + 784], rcx
    mov dword ptr [rsp + 780], 0
    mov rax, qword ptr [rsp + 784]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 64], rax
    test rax, rax
    je LBB147_1
    jmp LBB147_406
LBB147_406:
    mov rax, qword ptr [rsp + 64]
    sub rax, 1
    je LBB147_20
    jmp LBB147_407
LBB147_407:
    mov rax, qword ptr [rsp + 64]
    sub rax, 2
    je LBB147_41
    jmp LBB147_408
LBB147_408:
    mov rax, qword ptr [rsp + 64]
    sub rax, 3
    je LBB147_122
    jmp LBB147_409
LBB147_409:
    mov rax, qword ptr [rsp + 64]
    sub rax, 4
    je LBB147_132
    jmp LBB147_410
LBB147_410:
    mov rax, qword ptr [rsp + 64]
    sub rax, 5
    je LBB147_172
    jmp LBB147_411
LBB147_411:
    mov rax, qword ptr [rsp + 64]
    sub rax, 6
    je LBB147_202
    jmp LBB147_412
LBB147_412:
    mov rax, qword ptr [rsp + 64]
    sub rax, 8
    je LBB147_383
    jmp LBB147_413
LBB147_413:
    mov rax, qword ptr [rsp + 64]
    sub rax, 9
    je LBB147_300
    jmp LBB147_414
LBB147_414:
    mov rax, qword ptr [rsp + 64]
    sub rax, 10
    je LBB147_273
    jmp LBB147_415
LBB147_415:
    mov rax, qword ptr [rsp + 64]
    sub rax, 11
    je LBB147_233
    jmp LBB147_416
LBB147_416:
    mov rax, qword ptr [rsp + 64]
    sub rax, 12
    je LBB147_300
    jmp LBB147_417
LBB147_417:
    mov rax, qword ptr [rsp + 64]
    sub rax, 13
    je LBB147_162
    jmp LBB147_418
LBB147_418:
    mov rax, qword ptr [rsp + 64]
    sub rax, 14
    je LBB147_172
    jmp LBB147_419
LBB147_419:
    mov rax, qword ptr [rsp + 64]
    sub rax, 15
    je LBB147_152
    jmp LBB147_420
LBB147_420:
    mov rax, qword ptr [rsp + 64]
    sub rax, 16
    je LBB147_310
    jmp LBB147_421
LBB147_421:
    mov rax, qword ptr [rsp + 64]
    sub rax, 18
    je LBB147_356
    jmp LBB147_422
LBB147_422:
    mov rax, qword ptr [rsp + 64]
    sub rax, 19
    je LBB147_10
    jmp LBB147_423
LBB147_423:
    mov rax, qword ptr [rsp + 64]
    sub rax, 20
    je LBB147_1
    jmp LBB147_424
LBB147_424:
    mov rax, qword ptr [rsp + 64]
    sub rax, 21
    je LBB147_29
    jmp LBB147_425
LBB147_425:
    mov rax, qword ptr [rsp + 64]
    sub rax, 22
    je LBB147_1
    jmp LBB147_426
LBB147_426:
    mov rax, qword ptr [rsp + 64]
    sub rax, 27
    je LBB147_142
    jmp LBB147_393
LBB147_1:
    lea rdx, [rsp + 748]
    mov rax, qword ptr [rsp + 784]
    mov rcx, qword ptr [rax + 8]
    call itoa10
    mov dword ptr [rsp + 744], eax
    mov dword ptr [rsp + 740], 0
LBB147_2:
    mov eax, dword ptr [rsp + 740]
    cmp eax, dword ptr [rsp + 744]
    jge LBB147_9
    jmp LBB147_4
LBB147_4:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_6
    movsxd rax, dword ptr [rsp + 740]
    mov dl, byte ptr [rsp + rax + 748]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_6:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_8
LBB147_8:
    mov eax, dword ptr [rsp + 740]
    add eax, 1
    mov dword ptr [rsp + 740], eax
    jmp LBB147_2
LBB147_9:
    jmp LBB147_403
LBB147_10:
    jmp LBB147_11
LBB147_11:
    mov rax, qword ptr [rsp + 784]
    mov rdx, qword ptr [rax + 8]
    lea rax, [rip + Lstr_0068]
    lea rcx, [rip + Lstr_0051]
    cmp rdx, 0
    cmovne rax, rcx
    mov qword ptr [rsp + 728], rax
LBB147_12:
    mov rax, qword ptr [rsp + 728]
    cmp byte ptr [rax], 0
    je LBB147_18
    mov rax, qword ptr [rsp + 728]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 728], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 727], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_16
    mov dl, byte ptr [rsp + 727]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_16:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_12
LBB147_18:
    jmp LBB147_19
LBB147_19:
    jmp LBB147_403
LBB147_20:
    lea rdx, [rsp + 663]
    mov rax, qword ptr [rsp + 784]
    movsd xmm0, qword ptr [rax + 8]
    call dtoa
    mov dword ptr [rsp + 656], eax
    mov dword ptr [rsp + 652], 0
LBB147_21:
    mov eax, dword ptr [rsp + 652]
    cmp eax, dword ptr [rsp + 656]
    jge LBB147_28
    jmp LBB147_23
LBB147_23:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_25
    movsxd rax, dword ptr [rsp + 652]
    mov dl, byte ptr [rsp + rax + 663]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_25:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_27
LBB147_27:
    mov eax, dword ptr [rsp + 652]
    add eax, 1
    mov dword ptr [rsp + 652], eax
    jmp LBB147_21
LBB147_28:
    jmp LBB147_403
LBB147_29:
    mov rax, qword ptr [rsp + 784]
    movsd xmm0, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 784]
    cvttsd2si rax, qword ptr [rax + 8]
    cvtsi2sd xmm1, rax
    ucomisd xmm0, xmm1
    jne LBB147_31
    jp LBB147_31
    lea rdx, [rsp + 588]
    mov rax, qword ptr [rsp + 784]
    cvttsd2si rcx, qword ptr [rax + 8]
    call itoa10
    mov dword ptr [rsp + 584], eax
    jmp LBB147_32
LBB147_31:
    lea rdx, [rsp + 588]
    mov rax, qword ptr [rsp + 784]
    movsd xmm0, qword ptr [rax + 8]
    call dtoa
    mov dword ptr [rsp + 584], eax
LBB147_32:
    mov dword ptr [rsp + 580], 0
LBB147_33:
    mov eax, dword ptr [rsp + 580]
    cmp eax, dword ptr [rsp + 584]
    jge LBB147_40
    jmp LBB147_35
LBB147_35:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_37
    movsxd rax, dword ptr [rsp + 580]
    mov dl, byte ptr [rsp + rax + 588]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_37:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_39
LBB147_39:
    mov eax, dword ptr [rsp + 580]
    add eax, 1
    mov dword ptr [rsp + 580], eax
    jmp LBB147_33
LBB147_40:
    jmp LBB147_403
LBB147_41:
    cmp dword ptr [rsp + 804], 0
    je LBB147_111
    jmp LBB147_43
LBB147_43:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_45
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 39
LBB147_45:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    mov rax, qword ptr [rsp + 784]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 568], rax
LBB147_47:
    mov rax, qword ptr [rsp + 568]
    cmp byte ptr [rax], 0
    je LBB147_106
    mov rax, qword ptr [rsp + 568]
    movsx eax, byte ptr [rax]
    mov dword ptr [rsp + 60], eax
    sub eax, 9
    je LBB147_89
    jmp LBB147_427
LBB147_427:
    mov eax, dword ptr [rsp + 60]
    sub eax, 10
    je LBB147_79
    jmp LBB147_428
LBB147_428:
    mov eax, dword ptr [rsp + 60]
    sub eax, 34
    je LBB147_69
    jmp LBB147_429
LBB147_429:
    mov eax, dword ptr [rsp + 60]
    sub eax, 39
    je LBB147_59
    jmp LBB147_430
LBB147_430:
    mov eax, dword ptr [rsp + 60]
    sub eax, 92
    jne LBB147_99
    jmp LBB147_49
LBB147_49:
    jmp LBB147_50
LBB147_50:
    lea rax, [rip + Lstr_0017]
    mov qword ptr [rsp + 560], rax
LBB147_51:
    mov rax, qword ptr [rsp + 560]
    cmp byte ptr [rax], 0
    je LBB147_57
    mov rax, qword ptr [rsp + 560]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 560], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 559], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_55
    mov dl, byte ptr [rsp + 559]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_55:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_51
LBB147_57:
    jmp LBB147_58
LBB147_58:
    jmp LBB147_104
LBB147_59:
    jmp LBB147_60
LBB147_60:
    lea rax, [rip + Lstr_0022]
    mov qword ptr [rsp + 544], rax
LBB147_61:
    mov rax, qword ptr [rsp + 544]
    cmp byte ptr [rax], 0
    je LBB147_67
    mov rax, qword ptr [rsp + 544]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 544], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 543], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_65
    mov dl, byte ptr [rsp + 543]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_65:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_61
LBB147_67:
    jmp LBB147_68
LBB147_68:
    jmp LBB147_104
LBB147_69:
    jmp LBB147_70
LBB147_70:
    lea rax, [rip + Lstr_0023]
    mov qword ptr [rsp + 528], rax
LBB147_71:
    mov rax, qword ptr [rsp + 528]
    cmp byte ptr [rax], 0
    je LBB147_77
    mov rax, qword ptr [rsp + 528]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 528], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 527], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_75
    mov dl, byte ptr [rsp + 527]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_75:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_71
LBB147_77:
    jmp LBB147_78
LBB147_78:
    jmp LBB147_104
LBB147_79:
    jmp LBB147_80
LBB147_80:
    lea rax, [rip + Lstr_0018]
    mov qword ptr [rsp + 512], rax
LBB147_81:
    mov rax, qword ptr [rsp + 512]
    cmp byte ptr [rax], 0
    je LBB147_87
    mov rax, qword ptr [rsp + 512]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 512], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 511], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_85
    mov dl, byte ptr [rsp + 511]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_85:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_81
LBB147_87:
    jmp LBB147_88
LBB147_88:
    jmp LBB147_104
LBB147_89:
    jmp LBB147_90
LBB147_90:
    lea rax, [rip + Lstr_0015]
    mov qword ptr [rsp + 496], rax
LBB147_91:
    mov rax, qword ptr [rsp + 496]
    cmp byte ptr [rax], 0
    je LBB147_97
    mov rax, qword ptr [rsp + 496]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 496], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 495], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_95
    mov dl, byte ptr [rsp + 495]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_95:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_91
LBB147_97:
    jmp LBB147_98
LBB147_98:
    jmp LBB147_104
LBB147_99:
    jmp LBB147_100
LBB147_100:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_102
    mov rax, qword ptr [rsp + 568]
    mov dl, byte ptr [rax]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_102:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_104
LBB147_104:
    jmp LBB147_105
LBB147_105:
    mov rax, qword ptr [rsp + 568]
    add rax, 1
    mov qword ptr [rsp + 568], rax
    jmp LBB147_47
LBB147_106:
    jmp LBB147_107
LBB147_107:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_109
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 39
LBB147_109:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_121
LBB147_111:
    jmp LBB147_112
LBB147_112:
    mov rax, qword ptr [rsp + 784]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 480], rax
LBB147_113:
    mov rax, qword ptr [rsp + 480]
    cmp byte ptr [rax], 0
    je LBB147_119
    mov rax, qword ptr [rsp + 480]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 480], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 479], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_117
    mov dl, byte ptr [rsp + 479]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_117:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_113
LBB147_119:
    jmp LBB147_120
LBB147_120:
    jmp LBB147_121
LBB147_121:
    jmp LBB147_403
LBB147_122:
    jmp LBB147_123
LBB147_123:
    lea rax, [rip + Lstr_0054]
    mov qword ptr [rsp + 464], rax
LBB147_124:
    mov rax, qword ptr [rsp + 464]
    cmp byte ptr [rax], 0
    je LBB147_130
    mov rax, qword ptr [rsp + 464]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 464], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 463], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_128
    mov dl, byte ptr [rsp + 463]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_128:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_124
LBB147_130:
    jmp LBB147_131
LBB147_131:
    jmp LBB147_403
LBB147_132:
    jmp LBB147_133
LBB147_133:
    lea rax, [rip + Lstr_0043]
    mov qword ptr [rsp + 448], rax
LBB147_134:
    mov rax, qword ptr [rsp + 448]
    cmp byte ptr [rax], 0
    je LBB147_140
    mov rax, qword ptr [rsp + 448]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 448], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 447], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_138
    mov dl, byte ptr [rsp + 447]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_138:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_134
LBB147_140:
    jmp LBB147_141
LBB147_141:
    jmp LBB147_403
LBB147_142:
    jmp LBB147_143
LBB147_143:
    lea rax, [rip + Lstr_0174]
    mov qword ptr [rsp + 432], rax
LBB147_144:
    mov rax, qword ptr [rsp + 432]
    cmp byte ptr [rax], 0
    je LBB147_150
    mov rax, qword ptr [rsp + 432]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 432], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 431], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_148
    mov dl, byte ptr [rsp + 431]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_148:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_144
LBB147_150:
    jmp LBB147_151
LBB147_151:
    jmp LBB147_403
LBB147_152:
    jmp LBB147_153
LBB147_153:
    lea rax, [rip + Lstr_0087]
    mov qword ptr [rsp + 416], rax
LBB147_154:
    mov rax, qword ptr [rsp + 416]
    cmp byte ptr [rax], 0
    je LBB147_160
    mov rax, qword ptr [rsp + 416]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 416], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 415], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_158
    mov dl, byte ptr [rsp + 415]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_158:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_154
LBB147_160:
    jmp LBB147_161
LBB147_161:
    jmp LBB147_403
LBB147_162:
    mov rax, qword ptr [rsp + 784]
    mov rcx, qword ptr [rax + 8]
    call bi_to_dec
    mov qword ptr [rsp + 400], rax
    mov rax, qword ptr [rsp + 400]
    mov qword ptr [rsp + 392], rax
LBB147_164:
    mov rax, qword ptr [rsp + 392]
    cmp byte ptr [rax], 0
    je LBB147_170
    mov rax, qword ptr [rsp + 392]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 392], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 391], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_168
    mov dl, byte ptr [rsp + 391]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_168:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_164
LBB147_170:
    jmp LBB147_171
LBB147_171:
    jmp LBB147_403
LBB147_172:
    mov rax, qword ptr [rsp + 784]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 376], rax
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_175
    mov rax, qword ptr [rsp + 784]
    mov rdx, qword ptr [rax]
    mov eax, 40
    mov ecx, 91
    cmp rdx, 5
    cmove eax, ecx
    mov dl, al
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_175:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    mov qword ptr [rsp + 368], 0
LBB147_177:
    mov rax, qword ptr [rsp + 368]
    mov rcx, qword ptr [rsp + 376]
    cmp rax, qword ptr [rcx]
    jge LBB147_190
    cmp qword ptr [rsp + 368], 0
    je LBB147_188
    jmp LBB147_180
LBB147_180:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_182
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 44
LBB147_182:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_184
LBB147_184:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_186
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 32
LBB147_186:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_188
LBB147_188:
    mov r8d, dword ptr [rsp + 800]
    sub r8d, dword ptr [rsp + 780]
    mov rdx, qword ptr [rsp + 792]
    movsxd rax, dword ptr [rsp + 780]
    add rdx, rax
    mov rax, qword ptr [rsp + 376]
    mov rcx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 368]
    shl rax, 4
    add rcx, rax
    mov r9d, 1
    call format_value
    add eax, dword ptr [rsp + 780]
    mov dword ptr [rsp + 780], eax
    mov rax, qword ptr [rsp + 368]
    add rax, 1
    mov qword ptr [rsp + 368], rax
    jmp LBB147_177
LBB147_190:
    mov rax, qword ptr [rsp + 784]
    cmp qword ptr [rax], 14
    jne LBB147_197
    mov rax, qword ptr [rsp + 376]
    cmp qword ptr [rax], 1
    jne LBB147_197
    jmp LBB147_193
LBB147_193:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_195
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 44
LBB147_195:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_197
LBB147_197:
    jmp LBB147_198
LBB147_198:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_200
    mov rax, qword ptr [rsp + 784]
    mov rdx, qword ptr [rax]
    mov eax, 41
    mov ecx, 93
    cmp rdx, 5
    cmove eax, ecx
    mov dl, al
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_200:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_403
LBB147_202:
    mov rax, qword ptr [rsp + 784]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 360], rax
    mov dword ptr [rsp + 356], 1
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_205
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 123
LBB147_205:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    mov rax, qword ptr [rsp + 360]
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 344], rax
LBB147_207:
    cmp qword ptr [rsp + 344], 0
    je LBB147_228
    cmp dword ptr [rsp + 356], 0
    jne LBB147_218
    jmp LBB147_210
LBB147_210:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_212
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 44
LBB147_212:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_214
LBB147_214:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_216
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 32
LBB147_216:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_218
LBB147_218:
    mov dword ptr [rsp + 356], 0
    mov r8d, dword ptr [rsp + 800]
    sub r8d, dword ptr [rsp + 780]
    mov rdx, qword ptr [rsp + 792]
    movsxd rax, dword ptr [rsp + 780]
    add rdx, rax
    mov rcx, qword ptr [rsp + 344]
    mov r9d, 1
    call format_value
    add eax, dword ptr [rsp + 780]
    mov dword ptr [rsp + 780], eax
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_221
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 58
LBB147_221:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_223
LBB147_223:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_225
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 32
LBB147_225:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    mov r8d, dword ptr [rsp + 800]
    sub r8d, dword ptr [rsp + 780]
    mov rdx, qword ptr [rsp + 792]
    movsxd rax, dword ptr [rsp + 780]
    add rdx, rax
    mov rcx, qword ptr [rsp + 344]
    add rcx, 16
    mov r9d, 1
    call format_value
    add eax, dword ptr [rsp + 780]
    mov dword ptr [rsp + 780], eax
    mov rax, qword ptr [rsp + 344]
    mov rax, qword ptr [rax + 40]
    mov qword ptr [rsp + 344], rax
    jmp LBB147_207
LBB147_228:
    jmp LBB147_229
LBB147_229:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_231
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 125
LBB147_231:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_403
LBB147_233:
    mov rax, qword ptr [rsp + 784]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 336], rax
    mov rax, qword ptr [rsp + 336]
    mov rcx, qword ptr [rax]
    lea rdx, [rip + Lstr_0092]
    call find_method
    mov qword ptr [rsp + 328], rax
    cmp qword ptr [rsp + 328], 0
    je LBB147_235
    mov r8, qword ptr [rsp + 336]
    mov rdx, qword ptr [rsp + 328]
    lea rcx, [rsp + 312]
    xor eax, eax
    mov r9d, eax
    xor eax, eax
    mov dword ptr [rsp + 32], 0
    mov qword ptr [rsp + 40], 0
    call invoke_method
    mov r8d, dword ptr [rsp + 800]
    sub r8d, dword ptr [rsp + 780]
    mov rdx, qword ptr [rsp + 792]
    movsxd rax, dword ptr [rsp + 780]
    add rdx, rax
    lea rcx, [rsp + 312]
    xor r9d, r9d
    call format_value
    add eax, dword ptr [rsp + 780]
    mov dword ptr [rsp + 780], eax
    jmp LBB147_272
LBB147_235:
    mov rcx, qword ptr [rsp + 336]
    lea rdx, [rip + Lstr_0181]
    call find_attr
    mov qword ptr [rsp + 304], rax
    cmp qword ptr [rsp + 304], 0
    je LBB147_248
    mov rax, qword ptr [rsp + 304]
    cmp qword ptr [rax + 8], 2
    jne LBB147_248
    mov rax, qword ptr [rsp + 304]
    cmp qword ptr [rax + 16], 0
    je LBB147_248
    jmp LBB147_239
LBB147_239:
    mov rax, qword ptr [rsp + 304]
    mov rax, qword ptr [rax + 16]
    mov qword ptr [rsp + 296], rax
LBB147_240:
    mov rax, qword ptr [rsp + 296]
    cmp byte ptr [rax], 0
    je LBB147_246
    mov rax, qword ptr [rsp + 296]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 296], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 295], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_244
    mov dl, byte ptr [rsp + 295]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_244:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_240
LBB147_246:
    jmp LBB147_247
LBB147_247:
    jmp LBB147_271
LBB147_248:
    jmp LBB147_249
LBB147_249:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_251
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 60
LBB147_251:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_253
LBB147_253:
    mov rax, qword ptr [rsp + 336]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 280], rax
LBB147_254:
    mov rax, qword ptr [rsp + 280]
    cmp byte ptr [rax], 0
    je LBB147_260
    mov rax, qword ptr [rsp + 280]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 280], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 279], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_258
    mov dl, byte ptr [rsp + 279]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_258:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_254
LBB147_260:
    jmp LBB147_261
LBB147_261:
    jmp LBB147_262
LBB147_262:
    lea rax, [rip + Lstr_0096]
    mov qword ptr [rsp + 264], rax
LBB147_263:
    mov rax, qword ptr [rsp + 264]
    cmp byte ptr [rax], 0
    je LBB147_269
    mov rax, qword ptr [rsp + 264]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 264], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 263], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_267
    mov dl, byte ptr [rsp + 263]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_267:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_263
LBB147_269:
    jmp LBB147_270
LBB147_270:
    jmp LBB147_271
LBB147_271:
    jmp LBB147_272
LBB147_272:
    jmp LBB147_403
LBB147_273:
    jmp LBB147_274
LBB147_274:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_276
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 60
LBB147_276:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_278
LBB147_278:
    lea rax, [rip + Lstr_0083]
    mov qword ptr [rsp + 248], rax
LBB147_279:
    mov rax, qword ptr [rsp + 248]
    cmp byte ptr [rax], 0
    je LBB147_285
    mov rax, qword ptr [rsp + 248]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 248], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 247], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_283
    mov dl, byte ptr [rsp + 247]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_283:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_279
LBB147_285:
    jmp LBB147_286
LBB147_286:
    jmp LBB147_287
LBB147_287:
    mov rax, qword ptr [rsp + 784]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 232], rax
LBB147_288:
    mov rax, qword ptr [rsp + 232]
    cmp byte ptr [rax], 0
    je LBB147_294
    mov rax, qword ptr [rsp + 232]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 232], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 231], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_292
    mov dl, byte ptr [rsp + 231]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_292:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_288
LBB147_294:
    jmp LBB147_295
LBB147_295:
    jmp LBB147_296
LBB147_296:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_298
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 62
LBB147_298:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_403
LBB147_300:
    jmp LBB147_301
LBB147_301:
    lea rax, [rip + Lstr_0176]
    mov qword ptr [rsp + 216], rax
LBB147_302:
    mov rax, qword ptr [rsp + 216]
    cmp byte ptr [rax], 0
    je LBB147_308
    mov rax, qword ptr [rsp + 216]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 216], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 215], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_306
    mov dl, byte ptr [rsp + 215]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_306:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_302
LBB147_308:
    jmp LBB147_309
LBB147_309:
    jmp LBB147_403
LBB147_310:
    mov rax, qword ptr [rsp + 784]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 200], rax
    mov rax, qword ptr [rsp + 200]
    cmp qword ptr [rax], 0
    je LBB147_343
    mov rax, qword ptr [rsp + 200]
    mov rax, qword ptr [rax]
    movsx eax, byte ptr [rax]
    cmp eax, 0
    je LBB147_343
    jmp LBB147_313
LBB147_313:
    mov rax, qword ptr [rsp + 200]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 192], rax
LBB147_314:
    mov rax, qword ptr [rsp + 192]
    cmp byte ptr [rax], 0
    je LBB147_320
    mov rax, qword ptr [rsp + 192]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 192], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 191], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_318
    mov dl, byte ptr [rsp + 191]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_318:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_314
LBB147_320:
    jmp LBB147_321
LBB147_321:
    mov rax, qword ptr [rsp + 200]
    cmp qword ptr [rax + 8], 0
    je LBB147_342
    mov rax, qword ptr [rsp + 200]
    mov rax, qword ptr [rax + 8]
    movsx eax, byte ptr [rax]
    cmp eax, 0
    je LBB147_342
    jmp LBB147_324
LBB147_324:
    lea rax, [rip + Lstr_0020]
    mov qword ptr [rsp + 176], rax
LBB147_325:
    mov rax, qword ptr [rsp + 176]
    cmp byte ptr [rax], 0
    je LBB147_331
    mov rax, qword ptr [rsp + 176]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 176], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 175], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_329
    mov dl, byte ptr [rsp + 175]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_329:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_325
LBB147_331:
    jmp LBB147_332
LBB147_332:
    jmp LBB147_333
LBB147_333:
    mov rax, qword ptr [rsp + 200]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 160], rax
LBB147_334:
    mov rax, qword ptr [rsp + 160]
    cmp byte ptr [rax], 0
    je LBB147_340
    mov rax, qword ptr [rsp + 160]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 160], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 159], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_338
    mov dl, byte ptr [rsp + 159]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_338:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_334
LBB147_340:
    jmp LBB147_341
LBB147_341:
    jmp LBB147_342
LBB147_342:
    jmp LBB147_355
LBB147_343:
    mov rax, qword ptr [rsp + 200]
    cmp qword ptr [rax + 8], 0
    je LBB147_354
    jmp LBB147_345
LBB147_345:
    mov rax, qword ptr [rsp + 200]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 144], rax
LBB147_346:
    mov rax, qword ptr [rsp + 144]
    cmp byte ptr [rax], 0
    je LBB147_352
    mov rax, qword ptr [rsp + 144]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 144], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 143], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_350
    mov dl, byte ptr [rsp + 143]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_350:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_346
LBB147_352:
    jmp LBB147_353
LBB147_353:
    jmp LBB147_354
LBB147_354:
    jmp LBB147_355
LBB147_355:
    jmp LBB147_403
LBB147_356:
    jmp LBB147_357
LBB147_357:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_359
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 60
LBB147_359:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_361
LBB147_361:
    lea rax, [rip + Lstr_0083]
    mov qword ptr [rsp + 128], rax
LBB147_362:
    mov rax, qword ptr [rsp + 128]
    cmp byte ptr [rax], 0
    je LBB147_368
    mov rax, qword ptr [rsp + 128]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 128], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 127], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_366
    mov dl, byte ptr [rsp + 127]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_366:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_362
LBB147_368:
    jmp LBB147_369
LBB147_369:
    jmp LBB147_370
LBB147_370:
    mov rax, qword ptr [rsp + 784]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 112], rax
LBB147_371:
    mov rax, qword ptr [rsp + 112]
    cmp byte ptr [rax], 0
    je LBB147_377
    mov rax, qword ptr [rsp + 112]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 112], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 111], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_375
    mov dl, byte ptr [rsp + 111]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_375:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_371
LBB147_377:
    jmp LBB147_378
LBB147_378:
    jmp LBB147_379
LBB147_379:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_381
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 62
LBB147_381:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_403
LBB147_383:
    jmp LBB147_384
LBB147_384:
    lea rax, [rip + Lstr_0074]
    mov qword ptr [rsp + 96], rax
LBB147_385:
    mov rax, qword ptr [rsp + 96]
    cmp byte ptr [rax], 0
    je LBB147_391
    mov rax, qword ptr [rsp + 96]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 96], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 95], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_389
    mov dl, byte ptr [rsp + 95]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_389:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_385
LBB147_391:
    jmp LBB147_392
LBB147_392:
    jmp LBB147_403
LBB147_393:
    jmp LBB147_394
LBB147_394:
    lea rax, [rip + Lstr_0091]
    mov qword ptr [rsp + 80], rax
LBB147_395:
    mov rax, qword ptr [rsp + 80]
    cmp byte ptr [rax], 0
    je LBB147_401
    mov rax, qword ptr [rsp + 80]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 80], rcx
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 79], al
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_399
    mov dl, byte ptr [rsp + 79]
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], dl
LBB147_399:
    mov eax, dword ptr [rsp + 780]
    add eax, 1
    mov dword ptr [rsp + 780], eax
    jmp LBB147_395
LBB147_401:
    jmp LBB147_402
LBB147_402:
    jmp LBB147_403
LBB147_403:
    mov eax, dword ptr [rsp + 780]
    cmp eax, dword ptr [rsp + 800]
    jge LBB147_405
    mov rax, qword ptr [rsp + 792]
    movsxd rcx, dword ptr [rsp + 780]
    mov byte ptr [rax + rcx], 0
LBB147_405:
    mov eax, dword ptr [rsp + 780]
    add rsp, 808
    ret
format_value ENDP

; get_var
get_var PROC
    sub rsp, 40
    mov qword ptr [rsp + 32], rcx
    mov rcx, qword ptr [rsp + 32]
    call get_var_slot
    mov rcx, rax
    call deref_ptr
    add rsp, 40
    ret
get_var ENDP

; get_var_slot
get_var_slot PROC
    sub rsp, 104
    mov qword ptr [rsp + 88], rcx
    mov rcx, qword ptr [rsp + 88]
    call hash_str
    mov dword ptr [rsp + 84], eax
    mov eax, dword ptr [rsp + 84]
    mov ecx, eax
    lea rax, [rip + hash_table]
    mov rax, qword ptr [rax + 8*rcx]
    mov qword ptr [rsp + 72], rax
LBB2_1:
    cmp qword ptr [rsp + 72], 0
    je LBB2_5
    mov rdx, qword ptr [rsp + 88]
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rax]
    call my_strcmp
    cmp eax, 0
    jne LBB2_4
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 96], rax
    jmp LBB2_18
LBB2_4:
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax + 16]
    mov qword ptr [rsp + 72], rax
    jmp LBB2_1
LBB2_5:
    mov dword ptr [rsp + 68], 0
LBB2_6:
    movsxd rcx, dword ptr [rsp + 68]
    lea rax, [rip + get_var_slot_exc_names]
    cmp qword ptr [rax + 8*rcx], 0
    je LBB2_11
    movsxd rcx, dword ptr [rsp + 68]
    lea rax, [rip + get_var_slot_exc_names]
    mov rdx, qword ptr [rax + 8*rcx]
    mov rcx, qword ptr [rsp + 88]
    call my_strcmp
    cmp eax, 0
    jne LBB2_9
    call alloc_value
    mov qword ptr [rsp + 56], rax
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], 18
    mov rcx, qword ptr [rsp + 88]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 96], rax
    jmp LBB2_18
LBB2_9:
    jmp LBB2_10
LBB2_10:
    mov eax, dword ptr [rsp + 68]
    add eax, 1
    mov dword ptr [rsp + 68], eax
    jmp LBB2_6
LBB2_11:
    mov dword ptr [rsp + 52], 0
LBB2_12:
    movsxd rcx, dword ptr [rsp + 52]
    lea rax, [rip + get_var_slot_type_names]
    cmp qword ptr [rax + 8*rcx], 0
    je LBB2_17
    movsxd rcx, dword ptr [rsp + 52]
    lea rax, [rip + get_var_slot_type_names]
    mov rdx, qword ptr [rax + 8*rcx]
    mov rcx, qword ptr [rsp + 88]
    call my_strcmp
    cmp eax, 0
    jne LBB2_15
    call alloc_value
    mov qword ptr [rsp + 40], rax
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], 18
    movsxd rcx, dword ptr [rsp + 52]
    lea rax, [rip + get_var_slot_type_names]
    mov rcx, qword ptr [rax + 8*rcx]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rsp + 96], rax
    jmp LBB2_18
LBB2_15:
    jmp LBB2_16
LBB2_16:
    mov eax, dword ptr [rsp + 52]
    add eax, 1
    mov dword ptr [rsp + 52], eax
    jmp LBB2_12
LBB2_17:
    mov ecx, 24
    call no_crt_alloc
    mov qword ptr [rsp + 32], rax
    mov rcx, qword ptr [rsp + 88]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], rcx
    call alloc_value
    mov rcx, rax
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 32]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rax], 15
    mov rax, qword ptr [rsp + 32]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rax + 8], 0
    mov eax, dword ptr [rsp + 84]
    mov ecx, eax
    lea rax, [rip + hash_table]
    mov rcx, qword ptr [rax + 8*rcx]
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 16], rcx
    mov rdx, qword ptr [rsp + 32]
    mov eax, dword ptr [rsp + 84]
    mov ecx, eax
    lea rax, [rip + hash_table]
    mov qword ptr [rax + 8*rcx], rdx
    mov rax, qword ptr [rsp + 32]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 96], rax
LBB2_18:
    mov rax, qword ptr [rsp + 96]
    add rsp, 104
    ret
get_var_slot ENDP

; hash_str
hash_str PROC
    sub rsp, 16
    mov qword ptr [rsp + 8], rcx
    mov dword ptr [rsp + 4], 5381
LBB3_1:
    mov rax, qword ptr [rsp + 8]
    cmp byte ptr [rax], 0
    je LBB3_3
    mov eax, dword ptr [rsp + 4]
    shl eax, 5
    add eax, dword ptr [rsp + 4]
    mov rcx, qword ptr [rsp + 8]
    mov rdx, rcx
    add rdx, 1
    mov qword ptr [rsp + 8], rdx
    movzx ecx, byte ptr [rcx]
    add eax, ecx
    mov dword ptr [rsp + 4], eax
    jmp LBB3_1
LBB3_3:
    mov eax, dword ptr [rsp + 4]
    and eax, 255
    add rsp, 16
    ret
hash_str ENDP

; i32_finish
i32_finish PROC
    sub rsp, 16
    mov dword ptr [rsp + 12], edx
    mov qword ptr [rsp], rcx
    cmp dword ptr [rsp + 12], 0
    je LBB35_3
    mov rax, qword ptr [rsp]
    cmp qword ptr [rax], 0
    jne LBB35_3
    mov rax, qword ptr [rsp]
    mov qword ptr [rax], 22
    mov rax, qword ptr [rsp]
    mov rax, qword ptr [rax + 8]
    movsxd rcx, eax
    mov rax, qword ptr [rsp]
    mov qword ptr [rax + 8], rcx
LBB35_3:
    add rsp, 16
    ret
i32_finish ENDP

; invoke_method
invoke_method PROC
    push rsi
    sub rsp, 112
    mov rax, qword ptr [rsp + 168]
    mov eax, dword ptr [rsp + 160]
    mov qword ptr [rsp + 104], r9
    mov qword ptr [rsp + 96], r8
    mov qword ptr [rsp + 88], rdx
    mov qword ptr [rsp + 80], rcx
    mov dword ptr [rsp + 76], 0
    mov rax, qword ptr [rsp + 88]
    cmp qword ptr [rax + 48], 0
    je LBB221_2
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rax + 48]
    call runtime_cap_push_value
    mov dword ptr [rsp + 76], 1
LBB221_2:
    mov rax, qword ptr [rsp + 168]
    mov r10d, dword ptr [rsp + 160]
    mov r11, qword ptr [rsp + 104]
    mov rsi, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 88]
    mov r9, qword ptr [rcx + 32]
    mov rcx, qword ptr [rsp + 88]
    mov r8, qword ptr [rcx + 24]
    mov rcx, qword ptr [rsp + 88]
    mov rdx, qword ptr [rcx + 8]
    mov rcx, qword ptr [rsp + 80]
    mov qword ptr [rsp + 32], rsi
    mov qword ptr [rsp + 40], r11
    mov dword ptr [rsp + 48], r10d
    mov qword ptr [rsp + 56], rax
    call call_bound
    cmp dword ptr [rsp + 76], 0
    je LBB221_4
    call runtime_cap_pop
LBB221_4:
    add rsp, 112
    pop rsi
    ret
invoke_method ENDP

; is_class_a
is_class_a PROC
    sub rsp, 72
    mov dword ptr [rsp + 64], r8d
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    cmp qword ptr [rsp + 48], 0
    je LBB159_2
    cmp dword ptr [rsp + 64], 32
    jle LBB159_3
LBB159_2:
    mov dword ptr [rsp + 68], 0
    jmp LBB159_19
LBB159_3:
    mov rdx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rax]
    call my_strcmp
    cmp eax, 0
    jne LBB159_5
    mov dword ptr [rsp + 68], 1
    jmp LBB159_19
LBB159_5:
    mov dword ptr [rsp + 44], 0
LBB159_6:
    mov eax, dword ptr [rsp + 44]
    mov rcx, qword ptr [rsp + 48]
    cmp eax, dword ptr [rcx + 96]
    jge LBB159_12
    mov rax, qword ptr [rsp + 48]
    movsxd rcx, dword ptr [rsp + 44]
    cmp qword ptr [rax + 8*rcx + 32], 0
    je LBB159_10
    mov rdx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 48]
    movsxd rcx, dword ptr [rsp + 44]
    mov rcx, qword ptr [rax + 8*rcx + 32]
    call my_strcmp
    cmp eax, 0
    jne LBB159_10
    mov dword ptr [rsp + 68], 1
    jmp LBB159_19
LBB159_10:
    jmp LBB159_11
LBB159_11:
    mov eax, dword ptr [rsp + 44]
    add eax, 1
    mov dword ptr [rsp + 44], eax
    jmp LBB159_6
LBB159_12:
    mov dword ptr [rsp + 40], 0
LBB159_13:
    mov eax, dword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 48]
    cmp eax, dword ptr [rcx + 24]
    jge LBB159_18
    mov r8d, dword ptr [rsp + 64]
    add r8d, 1
    mov rdx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 16]
    movsxd rcx, dword ptr [rsp + 40]
    mov rcx, qword ptr [rax + 8*rcx]
    call is_class_a
    cmp eax, 0
    je LBB159_16
    mov dword ptr [rsp + 68], 1
    jmp LBB159_19
LBB159_16:
    jmp LBB159_17
LBB159_17:
    mov eax, dword ptr [rsp + 40]
    add eax, 1
    mov dword ptr [rsp + 40], eax
    jmp LBB159_13
LBB159_18:
    mov dword ptr [rsp + 68], 0
LBB159_19:
    mov eax, dword ptr [rsp + 68]
    add rsp, 72
    ret
is_class_a ENDP

; is_dunder
is_dunder PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rcx
    mov rcx, qword ptr [rsp + 48]
    call my_strlen
    mov qword ptr [rsp + 40], rax
    xor eax, eax
    cmp qword ptr [rsp + 40], 4
    mov byte ptr [rsp + 39], al
    jl LBB104_5
    mov rax, qword ptr [rsp + 48]
    movsx ecx, byte ptr [rax]
    xor eax, eax
    cmp ecx, 95
    mov byte ptr [rsp + 39], al
    jne LBB104_5
    mov rax, qword ptr [rsp + 48]
    movsx ecx, byte ptr [rax + 1]
    xor eax, eax
    cmp ecx, 95
    mov byte ptr [rsp + 39], al
    jne LBB104_5
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    sub rcx, 1
    movsx ecx, byte ptr [rax + rcx]
    xor eax, eax
    cmp ecx, 95
    mov byte ptr [rsp + 39], al
    jne LBB104_5
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    sub rcx, 2
    movsx eax, byte ptr [rax + rcx]
    cmp eax, 95
    sete al
    mov byte ptr [rsp + 39], al
LBB104_5:
    mov al, byte ptr [rsp + 39]
    and al, 1
    movzx eax, al
    add rsp, 56
    ret
is_dunder ENDP

; is_space_char
is_space_char PROC
    push rax
    mov byte ptr [rsp + 7], cl
    movsx ecx, byte ptr [rsp + 7]
    mov al, 1
    cmp ecx, 32
    mov byte ptr [rsp + 6], al
    je LBB241_4
    movsx ecx, byte ptr [rsp + 7]
    mov al, 1
    cmp ecx, 9
    mov byte ptr [rsp + 6], al
    je LBB241_4
    movsx ecx, byte ptr [rsp + 7]
    mov al, 1
    cmp ecx, 10
    mov byte ptr [rsp + 6], al
    je LBB241_4
    movsx eax, byte ptr [rsp + 7]
    cmp eax, 13
    sete al
    mov byte ptr [rsp + 6], al
LBB241_4:
    mov al, byte ptr [rsp + 6]
    and al, 1
    movzx eax, al
    pop rcx
    ret
is_space_char ENDP

; iter_method_iter
iter_method_iter PROC
    sub rsp, 72
    mov dword ptr [rsp + 68], r8d
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], 0
    cmp dword ptr [rsp + 68], 1
    jge LBB102_2
    jmp LBB102_11
LBB102_2:
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 40], rax
    mov rax, qword ptr [rsp + 40]
    cmp qword ptr [rax], 27
    jne LBB102_4
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
    jmp LBB102_11
LBB102_4:
    mov rax, qword ptr [rsp + 40]
    cmp qword ptr [rax], 5
    je LBB102_9
    mov rax, qword ptr [rsp + 40]
    cmp qword ptr [rax], 14
    je LBB102_9
    mov rax, qword ptr [rsp + 40]
    cmp qword ptr [rax], 2
    je LBB102_9
    mov rax, qword ptr [rsp + 40]
    cmp qword ptr [rax], 6
    je LBB102_9
    mov rax, qword ptr [rsp + 40]
    cmp qword ptr [rax], 24
    jne LBB102_10
LBB102_9:
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], 27
    mov rcx, qword ptr [rsp + 40]
    call make_native_iter
    mov rcx, rax
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], rcx
    jmp LBB102_11
LBB102_10:
    lea rcx, [rip + Lstr_0127]
    call runtime_raise_error
LBB102_11:
    add rsp, 72
    ret
iter_method_iter ENDP

; iter_method_next
iter_method_next PROC
    sub rsp, 56
    mov dword ptr [rsp + 52], r8d
    mov qword ptr [rsp + 40], rdx
    mov qword ptr [rsp + 32], rcx
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 8], 0
    cmp dword ptr [rsp + 52], 1
    jge LBB103_2
    jmp LBB103_4
LBB103_2:
    mov rax, qword ptr [rsp + 40]
    mov rdx, qword ptr [rax]
    mov rcx, qword ptr [rsp + 32]
    call runtime_iter_next
    cmp rax, 0
    jne LBB103_4
    lea rcx, [rip + Lstr_0123]
    call runtime_raise_error
LBB103_4:
    add rsp, 56
    ret
iter_method_next ENDP

; iter_msg_raise
iter_msg_raise PROC
    sub rsp, 440
    mov qword ptr [rsp + 432], r8
    mov qword ptr [rsp + 424], rdx
    mov qword ptr [rsp + 416], rcx
    mov dword ptr [rsp + 92], 0
    mov rax, qword ptr [rsp + 416]
    mov qword ptr [rsp + 64], rax
    mov rax, qword ptr [rsp + 424]
    mov qword ptr [rsp + 72], rax
    mov rax, qword ptr [rsp + 432]
    mov qword ptr [rsp + 80], rax
    mov dword ptr [rsp + 60], 0
LBB188_1:
    cmp dword ptr [rsp + 60], 3
    jge LBB188_11
    movsxd rax, dword ptr [rsp + 60]
    mov rax, qword ptr [rsp + 8*rax + 64]
    mov qword ptr [rsp + 48], rax
    cmp qword ptr [rsp + 48], 0
    jne LBB188_4
    jmp LBB188_10
LBB188_4:
    jmp LBB188_5
LBB188_5:
    mov rax, qword ptr [rsp + 48]
    movsx ecx, byte ptr [rax]
    xor eax, eax
    cmp ecx, 0
    mov byte ptr [rsp + 47], al
    je LBB188_7
    cmp dword ptr [rsp + 92], 310
    setl al
    mov byte ptr [rsp + 47], al
LBB188_7:
    mov al, byte ptr [rsp + 47]
    test al, 1
    jne LBB188_8
    jmp LBB188_9
LBB188_8:
    mov rax, qword ptr [rsp + 48]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 48], rcx
    mov cl, byte ptr [rax]
    mov eax, dword ptr [rsp + 92]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 92], edx
    cdqe
    mov byte ptr [rsp + rax + 96], cl
    jmp LBB188_5
LBB188_9:
    jmp LBB188_10
LBB188_10:
    mov eax, dword ptr [rsp + 60]
    add eax, 1
    mov dword ptr [rsp + 60], eax
    jmp LBB188_1
LBB188_11:
    movsxd rax, dword ptr [rsp + 92]
    mov byte ptr [rsp + rax + 96], 0
    lea rcx, [rsp + 96]
    call runtime_raise_error
    add rsp, 440
    ret
iter_msg_raise ENDP

; itoa10
itoa10 PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    mov dword ptr [rsp + 20], 0
    mov dword ptr [rsp + 16], 0
    cmp qword ptr [rsp + 56], 0
    jge LBB217_2
    mov dword ptr [rsp + 16], 1
    mov rcx, qword ptr [rsp + 56]
    add rcx, 1
    xor eax, eax
    sub rax, rcx
    add rax, 1
    mov qword ptr [rsp + 8], rax
    jmp LBB217_3
LBB217_2:
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 8], rax
LBB217_3:
    cmp qword ptr [rsp + 8], 0
    jne LBB217_5
    mov eax, dword ptr [rsp + 20]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rsp + 20], ecx
    cdqe
    mov byte ptr [rsp + rax + 24], 48
LBB217_5:
    jmp LBB217_6
LBB217_6:
    cmp qword ptr [rsp + 8], 0
    jbe LBB217_8
    mov rax, qword ptr [rsp + 8]
    mov ecx, 10
    xor edx, edx
    div rcx
    mov eax, edx
    add eax, 48
    mov cl, al
    mov eax, dword ptr [rsp + 20]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 20], edx
    cdqe
    mov byte ptr [rsp + rax + 24], cl
    mov rax, qword ptr [rsp + 8]
    mov ecx, 10
    xor edx, edx
    div rcx
    mov qword ptr [rsp + 8], rax
    jmp LBB217_6
LBB217_8:
    mov dword ptr [rsp + 4], 0
    cmp dword ptr [rsp + 16], 0
    je LBB217_10
    mov rax, qword ptr [rsp + 64]
    mov ecx, dword ptr [rsp + 4]
    mov edx, ecx
    add edx, 1
    mov dword ptr [rsp + 4], edx
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], 45
LBB217_10:
    mov eax, dword ptr [rsp + 20]
    sub eax, 1
    mov dword ptr [rsp], eax
LBB217_11:
    cmp dword ptr [rsp], 0
    jl LBB217_14
    movsxd rax, dword ptr [rsp]
    mov dl, byte ptr [rsp + rax + 24]
    mov rax, qword ptr [rsp + 64]
    mov ecx, dword ptr [rsp + 4]
    mov r8d, ecx
    add r8d, 1
    mov dword ptr [rsp + 4], r8d
    movsxd rcx, ecx
    mov byte ptr [rax + rcx], dl
    mov eax, dword ptr [rsp]
    add eax, -1
    mov dword ptr [rsp], eax
    jmp LBB217_11
LBB217_14:
    mov rax, qword ptr [rsp + 64]
    movsxd rcx, dword ptr [rsp + 4]
    mov byte ptr [rax + rcx], 0
    mov eax, dword ptr [rsp + 4]
    add rsp, 72
    ret
itoa10 ENDP

; kw_lookup
kw_lookup PROC
    sub rsp, 104
    mov qword ptr [rsp + 88], r8
    mov qword ptr [rsp + 80], rdx
    mov qword ptr [rsp + 72], rcx
    cmp qword ptr [rsp + 72], 0
    je LBB226_2
    mov rax, qword ptr [rsp + 72]
    cmp qword ptr [rax], 6
    je LBB226_3
LBB226_2:
    mov dword ptr [rsp + 100], 0
    jmp LBB226_6
LBB226_3:
    mov qword ptr [rsp + 56], 2
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rsp + 64], rax
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 32], rax
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rsp + 40], rax
    lea rdx, [rsp + 32]
    call dict_find
    mov qword ptr [rsp + 48], rax
    cmp qword ptr [rsp + 48], 0
    jne LBB226_5
    mov dword ptr [rsp + 100], 0
    jmp LBB226_6
LBB226_5:
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 48]
    mov rdx, qword ptr [rcx + 16]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 24]
    mov qword ptr [rax + 8], rcx
    mov dword ptr [rsp + 100], 1
LBB226_6:
    mov eax, dword ptr [rsp + 100]
    add rsp, 104
    ret
kw_lookup ENDP

; list_new
list_new PROC
    sub rsp, 40
    mov ecx, 24
    call no_crt_alloc
    mov qword ptr [rsp + 32], rax
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 8], 0
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 16], 0
    mov rax, qword ptr [rsp + 32]
    add rsp, 40
    ret
list_new ENDP

; list_pop_impl
list_pop_impl PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], 0
    mov rcx, qword ptr [rsp + 64]
    call deref_ptr
    mov qword ptr [rsp + 64], rax
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 5
    je LBB133_2
    lea rcx, [rip + Lstr_0151]
    call runtime_raise_error
    jmp LBB133_7
LBB133_2:
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    cmp qword ptr [rsp + 48], 0
    jne LBB133_4
    lea rcx, [rip + Lstr_0147]
    call runtime_raise_error
    jmp LBB133_7
LBB133_4:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 0
    jg LBB133_6
    lea rcx, [rip + Lstr_0121]
    call runtime_raise_error
    jmp LBB133_7
LBB133_6:
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rcx]
    sub rcx, 1
    shl rcx, 4
    add rax, rcx
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 32], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 40], rax
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rax]
    add rcx, -1
    mov qword ptr [rax], rcx
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 32]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
LBB133_7:
    add rsp, 72
    ret
list_pop_impl ENDP

; list_push_raw
list_push_raw PROC
    sub rsp, 56
    mov qword ptr [rsp + 32], rdx
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov rax, qword ptr [rsp + 40]
    mov rdx, qword ptr [rax]
    add rdx, 1
    mov rcx, qword ptr [rsp + 40]
    call list_reserve
    mov rdx, qword ptr [rsp + 32]
    mov rax, qword ptr [rsp + 40]
    mov rax, qword ptr [rax + 16]
    mov r8, qword ptr [rsp + 40]
    mov rcx, qword ptr [r8]
    mov r9, rcx
    add r9, 1
    mov qword ptr [r8], r9
    shl rcx, 4
    add rax, rcx
    mov rcx, qword ptr [rdx]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rdx + 8]
    mov qword ptr [rax + 8], rcx
    add rsp, 56
    ret
list_push_raw ENDP

; list_reserve
list_reserve PROC
    sub rsp, 88
    mov qword ptr [rsp + 80], rdx
    mov qword ptr [rsp + 72], rcx
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 72]
    cmp rax, qword ptr [rcx + 8]
    jg LBB232_2
    jmp LBB232_13
LBB232_2:
    mov rax, qword ptr [rsp + 72]
    cmp qword ptr [rax + 8], 0
    je LBB232_4
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax + 8]
    shl rax
    mov qword ptr [rsp + 40], rax
    jmp LBB232_5
LBB232_4:
    mov eax, 8
    mov qword ptr [rsp + 40], rax
    jmp LBB232_5
LBB232_5:
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rsp + 64], rax
LBB232_6:
    mov rax, qword ptr [rsp + 64]
    cmp rax, qword ptr [rsp + 80]
    jge LBB232_8
    mov rax, qword ptr [rsp + 64]
    shl rax
    mov qword ptr [rsp + 64], rax
    jmp LBB232_6
LBB232_8:
    mov rcx, qword ptr [rsp + 64]
    shl rcx, 4
    call no_crt_alloc
    mov qword ptr [rsp + 56], rax
    mov qword ptr [rsp + 48], 0
LBB232_9:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 72]
    cmp rax, qword ptr [rcx]
    jge LBB232_12
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 48]
    shl rcx, 4
    add rax, rcx
    mov rcx, qword ptr [rsp + 72]
    mov rcx, qword ptr [rcx + 16]
    mov rdx, qword ptr [rsp + 48]
    shl rdx, 4
    add rcx, rdx
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 48]
    add rax, 1
    mov qword ptr [rsp + 48], rax
    jmp LBB232_9
LBB232_12:
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rax + 16]
    call no_crt_free
    mov rcx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 16], rcx
    mov rcx, qword ptr [rsp + 64]
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
LBB232_13:
    add rsp, 88
    ret
list_reserve ENDP

; load_ucrt
load_ucrt PROC
    sub rsp, 40
    cmp dword ptr [rip + g_crt_state], 0
    je LBB149_2
    cmp dword ptr [rip + g_crt_state], 0
    setg al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 36], eax
    jmp LBB149_5
LBB149_2:
    mov dword ptr [rip + g_crt_state], -1
    call pcrn_os_load_ucrt
    cmp eax, 0
    je LBB149_4
    mov dword ptr [rip + g_crt_state], 1
LBB149_4:
    cmp dword ptr [rip + g_crt_state], 0
    setg al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 36], eax
LBB149_5:
    mov eax, dword ptr [rsp + 36]
    add rsp, 40
    ret
load_ucrt ENDP

; make_big_from_val
make_big_from_val PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rcx
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 56], rax
    mov rcx, qword ptr [rsp + 56]
    call bi_init
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 13
    jne LBB38_6
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    mov rax, qword ptr [rsp + 48]
    mov rdx, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 56]
    call bi_reserve
    mov qword ptr [rsp + 40], 0
LBB38_2:
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 48]
    cmp rax, qword ptr [rcx + 16]
    jae LBB38_5
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 40]
    mov edx, dword ptr [rax + 4*rcx]
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 40]
    mov dword ptr [rax + 4*rcx], edx
    mov rax, qword ptr [rsp + 40]
    add rax, 1
    mov qword ptr [rsp + 40], rax
    jmp LBB38_2
LBB38_5:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 16], rcx
    mov rax, qword ptr [rsp + 48]
    mov ecx, dword ptr [rax]
    mov rax, qword ptr [rsp + 56]
    mov dword ptr [rax], ecx
    jmp LBB38_10
LBB38_6:
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 0
    jne LBB38_8
    mov rax, qword ptr [rsp + 64]
    mov rdx, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 56]
    call bi_set_i64
    jmp LBB38_9
LBB38_8:
    mov rcx, qword ptr [rsp + 56]
    xor eax, eax
    mov edx, eax
    call bi_set_i64
LBB38_9:
    jmp LBB38_10
LBB38_10:
    mov rax, qword ptr [rsp + 56]
    add rsp, 72
    ret
make_big_from_val ENDP

; make_big_i64
make_big_i64 PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rcx
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 40], rax
    mov rcx, qword ptr [rsp + 40]
    call bi_init
    mov rdx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    call bi_set_i64
    mov rax, qword ptr [rsp + 40]
    add rsp, 56
    ret
make_big_i64 ENDP

; make_bound
make_bound PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov ecx, 40
    call no_crt_alloc
    mov qword ptr [rsp + 32], rax
    mov rcx, qword ptr [rsp + 40]
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 16], 0
    mov rax, qword ptr [rsp + 32]
    add rsp, 56
    ret
make_bound ENDP

; make_bound_builtin
make_bound_builtin PROC
    sub rsp, 88
    mov qword ptr [rsp + 40], rcx
    mov rax, rcx
    mov qword ptr [rsp + 48], rax
    mov qword ptr [rsp + 80], rcx
    mov qword ptr [rsp + 72], r8
    mov qword ptr [rsp + 64], rdx
    mov ecx, 40
    call no_crt_alloc
    mov rcx, qword ptr [rsp + 40]
    mov rdx, rax
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rsp + 56], rdx
    mov rdx, qword ptr [rsp + 56]
    mov qword ptr [rdx], 0
    mov rdx, qword ptr [rsp + 56]
    mov qword ptr [rdx + 8], 0
    mov r8, qword ptr [rsp + 72]
    mov rdx, qword ptr [rsp + 56]
    mov qword ptr [rdx + 16], r8
    mov rdx, qword ptr [rsp + 56]
    mov r8, qword ptr [rsp + 64]
    mov r9, qword ptr [r8]
    mov qword ptr [rdx + 24], r9
    mov r8, qword ptr [r8 + 8]
    mov qword ptr [rdx + 32], r8
    mov qword ptr [rcx], 12
    mov rdx, qword ptr [rsp + 56]
    mov qword ptr [rcx + 8], rdx
    add rsp, 88
    ret
make_bound_builtin ENDP

; make_native_iter
make_native_iter PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rcx
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 40], rax
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 24], 0
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 48]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax + 8], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 16], rcx
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 2
    jne LBB187_2
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], 1
    jmp LBB187_9
LBB187_2:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 6
    jne LBB187_4
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], 2
    jmp LBB187_8
LBB187_4:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 24
    jne LBB187_6
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], 3
    jmp LBB187_7
LBB187_6:
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], 0
LBB187_7:
    jmp LBB187_8
LBB187_8:
    jmp LBB187_9
LBB187_9:
    mov rax, qword ptr [rsp + 40]
    add rsp, 56
    ret
make_native_iter ENDP

; make_str_value
make_str_value PROC
    sub rsp, 72
    mov qword ptr [rsp + 40], rcx
    mov rax, rcx
    mov qword ptr [rsp + 48], rax
    mov qword ptr [rsp + 64], rcx
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rcx], 2
    mov rcx, qword ptr [rsp + 56]
    call my_strdup
    mov rcx, qword ptr [rsp + 40]
    mov rdx, rax
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rcx + 8], rdx
    add rsp, 72
    ret
make_str_value ENDP

; memcpy
memcpy PROC
    sub rsp, 40
    mov qword ptr [rsp + 32], r8
    mov qword ptr [rsp + 24], rdx
    mov qword ptr [rsp + 16], rcx
    mov rax, qword ptr [rsp + 16]
    mov qword ptr [rsp + 8], rax
    mov rax, qword ptr [rsp + 24]
    mov qword ptr [rsp], rax
LBB0_1:
    mov rax, qword ptr [rsp + 32]
    mov rcx, rax
    add rcx, -1
    mov qword ptr [rsp + 32], rcx
    cmp rax, 0
    je LBB0_3
    mov rax, qword ptr [rsp]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp], rcx
    mov cl, byte ptr [rax]
    mov rax, qword ptr [rsp + 8]
    mov rdx, rax
    add rdx, 1
    mov qword ptr [rsp + 8], rdx
    mov byte ptr [rax], cl
    jmp LBB0_1
LBB0_3:
    mov rax, qword ptr [rsp + 16]
    add rsp, 40
    ret
memcpy ENDP

; memset
memset PROC
    sub rsp, 32
    mov qword ptr [rsp + 24], r8
    mov dword ptr [rsp + 20], edx
    mov qword ptr [rsp + 8], rcx
    mov rax, qword ptr [rsp + 8]
    mov qword ptr [rsp], rax
LBB1_1:
    mov rax, qword ptr [rsp + 24]
    mov rcx, rax
    add rcx, -1
    mov qword ptr [rsp + 24], rcx
    cmp rax, 0
    je LBB1_3
    mov eax, dword ptr [rsp + 20]
    mov cl, al
    mov rax, qword ptr [rsp]
    mov rdx, rax
    add rdx, 1
    mov qword ptr [rsp], rdx
    mov byte ptr [rax], cl
    jmp LBB1_1
LBB1_3:
    mov rax, qword ptr [rsp + 8]
    add rsp, 32
    ret
memset ENDP

; mul_repeat_list
mul_repeat_list PROC
    sub rsp, 104
    mov qword ptr [rsp + 96], r8
    mov qword ptr [rsp + 88], rdx
    mov qword ptr [rsp + 80], rcx
    call list_new
    mov qword ptr [rsp + 72], rax
    cmp qword ptr [rsp + 96], 0
    jle LBB41_13
    mov rax, qword ptr [rsp + 88]
    cmp qword ptr [rax], 0
    jle LBB41_13
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rsp + 32], rax
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rax]
    shl rcx, 4
    mov eax, 1073741824
    cqo
    idiv rcx
    mov rcx, rax
    mov rax, qword ptr [rsp + 32]
    cmp rax, rcx
    jle LBB41_4
    lea rcx, [rip + Lstr_0146]
    call runtime_raise_error
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rax], 5
    mov rcx, qword ptr [rsp + 72]
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rax + 8], rcx
    jmp LBB41_14
LBB41_4:
    mov rax, qword ptr [rsp + 88]
    mov rdx, qword ptr [rax]
    imul rdx, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 72]
    call list_reserve
    mov qword ptr [rsp + 64], 0
LBB41_5:
    mov rax, qword ptr [rsp + 64]
    cmp rax, qword ptr [rsp + 96]
    jge LBB41_12
    mov qword ptr [rsp + 56], 0
LBB41_7:
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 88]
    cmp rax, qword ptr [rcx]
    jge LBB41_10
    mov rax, qword ptr [rsp + 88]
    mov rdx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 56]
    shl rax, 4
    add rdx, rax
    lea rcx, [rsp + 40]
    call value_clone
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rsp + 40]
    call list_push_raw
    mov rax, qword ptr [rsp + 56]
    add rax, 1
    mov qword ptr [rsp + 56], rax
    jmp LBB41_7
LBB41_10:
    jmp LBB41_11
LBB41_11:
    mov rax, qword ptr [rsp + 64]
    add rax, 1
    mov qword ptr [rsp + 64], rax
    jmp LBB41_5
LBB41_12:
    jmp LBB41_13
LBB41_13:
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rax], 5
    mov rcx, qword ptr [rsp + 72]
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rax + 8], rcx
LBB41_14:
    add rsp, 104
    ret
mul_repeat_list ENDP

; mul_repeat_str
mul_repeat_str PROC
    sub rsp, 120
    mov qword ptr [rsp + 112], r8
    mov qword ptr [rsp + 104], rdx
    mov qword ptr [rsp + 96], rcx
    mov rcx, qword ptr [rsp + 104]
    call my_strlen
    mov qword ptr [rsp + 88], rax
    cmp qword ptr [rsp + 112], 0
    jge LBB42_2
    mov qword ptr [rsp + 112], 0
LBB42_2:
    cmp qword ptr [rsp + 88], 0
    jle LBB42_5
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rsp + 48], rax
    mov eax, 1073741824
    cqo
    idiv qword ptr [rsp + 88]
    mov rcx, rax
    mov rax, qword ptr [rsp + 48]
    cmp rax, rcx
    jle LBB42_5
    lea rcx, [rip + Lstr_0138]
    call runtime_raise_error
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax], 2
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax + 8], rcx
    jmp LBB42_19
LBB42_5:
    mov rcx, qword ptr [rsp + 88]
    imul rcx, qword ptr [rsp + 112]
    add rcx, 1
    call no_crt_alloc
    mov qword ptr [rsp + 80], rax
    mov qword ptr [rsp + 72], 0
    mov qword ptr [rsp + 64], 0
LBB42_6:
    xor eax, eax
    cmp qword ptr [rsp + 80], 0
    mov byte ptr [rsp + 47], al
    je LBB42_8
    mov rax, qword ptr [rsp + 64]
    cmp rax, qword ptr [rsp + 112]
    setl al
    mov byte ptr [rsp + 47], al
LBB42_8:
    mov al, byte ptr [rsp + 47]
    test al, 1
    jne LBB42_9
    jmp LBB42_15
LBB42_9:
    mov qword ptr [rsp + 56], 0
LBB42_10:
    mov rax, qword ptr [rsp + 56]
    cmp rax, qword ptr [rsp + 88]
    jge LBB42_13
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 56]
    mov dl, byte ptr [rax + rcx]
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 72]
    mov r8, rcx
    add r8, 1
    mov qword ptr [rsp + 72], r8
    mov byte ptr [rax + rcx], dl
    mov rax, qword ptr [rsp + 56]
    add rax, 1
    mov qword ptr [rsp + 56], rax
    jmp LBB42_10
LBB42_13:
    jmp LBB42_14
LBB42_14:
    mov rax, qword ptr [rsp + 64]
    add rax, 1
    mov qword ptr [rsp + 64], rax
    jmp LBB42_6
LBB42_15:
    cmp qword ptr [rsp + 80], 0
    je LBB42_17
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 72]
    mov byte ptr [rax + rcx], 0
    jmp LBB42_18
LBB42_17:
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov qword ptr [rsp + 80], rax
LBB42_18:
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax], 2
    mov rcx, qword ptr [rsp + 80]
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax + 8], rcx
LBB42_19:
    add rsp, 120
    ret
mul_repeat_str ENDP

; my_sqrt
my_sqrt PROC
    sub rsp, 72
    movsd qword ptr [rsp + 56], xmm0
    call load_ucrt
    cmp eax, 0
    je LBB47_3
    cmp qword ptr [rip + g_sqrt_fn], 0
    je LBB47_3
    mov rax, qword ptr [rip + g_sqrt_fn]
    movsd xmm0, qword ptr [rsp + 56]
    call rax
    movsd qword ptr [rsp + 64], xmm0
    jmp LBB47_15
LBB47_3:
    xorps xmm0, xmm0
    ucomisd xmm0, qword ptr [rsp + 56]
    jbe LBB47_5
    xorps xmm0, xmm0
    movsd qword ptr [rsp + 64], xmm0
    jmp LBB47_15
LBB47_5:
    movsd xmm0, qword ptr [rsp + 56]
    xorps xmm1, xmm1
    ucomisd xmm0, xmm1
    jne LBB47_7
    jp LBB47_7
    xorps xmm0, xmm0
    movsd qword ptr [rsp + 64], xmm0
    jmp LBB47_15
LBB47_7:
    movsd xmm0, qword ptr [rsp + 56]
    movsd xmm1, qword ptr [rip + Lreal_3ff0000000000000]
    ucomisd xmm0, xmm1
    jbe LBB47_9
    movsd xmm0, qword ptr [rsp + 56]
    movsd qword ptr [rsp + 32], xmm0
    jmp LBB47_10
LBB47_9:
    movsd xmm0, qword ptr [rip + Lreal_3ff0000000000000]
    movsd qword ptr [rsp + 32], xmm0
    jmp LBB47_10
LBB47_10:
    movsd xmm0, qword ptr [rsp + 32]
    movsd qword ptr [rsp + 48], xmm0
    mov dword ptr [rsp + 44], 0
LBB47_11:
    cmp dword ptr [rsp + 44], 80
    jge LBB47_14
    movsd xmm1, qword ptr [rsp + 48]
    movsd xmm0, qword ptr [rsp + 56]
    divsd xmm0, qword ptr [rsp + 48]
    addsd xmm1, xmm0
    movsd xmm0, qword ptr [rip + Lreal_3fe0000000000000]
    mulsd xmm0, xmm1
    movsd qword ptr [rsp + 48], xmm0
    mov eax, dword ptr [rsp + 44]
    add eax, 1
    mov dword ptr [rsp + 44], eax
    jmp LBB47_11
LBB47_14:
    movsd xmm0, qword ptr [rsp + 48]
    movsd qword ptr [rsp + 64], xmm0
LBB47_15:
    movsd xmm0, qword ptr [rsp + 64]
    add rsp, 72
    ret
my_sqrt ENDP

; my_strcmp
my_strcmp PROC
    sub rsp, 24
    mov qword ptr [rsp + 16], rdx
    mov qword ptr [rsp + 8], rcx
LBB4_1:
    mov rax, qword ptr [rsp + 8]
    movsx ecx, byte ptr [rax]
    xor eax, eax
    cmp ecx, 0
    mov byte ptr [rsp + 7], al
    je LBB4_3
    mov rax, qword ptr [rsp + 8]
    movsx eax, byte ptr [rax]
    mov rcx, qword ptr [rsp + 16]
    movsx ecx, byte ptr [rcx]
    cmp eax, ecx
    sete al
    mov byte ptr [rsp + 7], al
LBB4_3:
    mov al, byte ptr [rsp + 7]
    test al, 1
    jne LBB4_4
    jmp LBB4_5
LBB4_4:
    mov rax, qword ptr [rsp + 8]
    add rax, 1
    mov qword ptr [rsp + 8], rax
    mov rax, qword ptr [rsp + 16]
    add rax, 1
    mov qword ptr [rsp + 16], rax
    jmp LBB4_1
LBB4_5:
    mov rax, qword ptr [rsp + 8]
    movzx eax, byte ptr [rax]
    mov rcx, qword ptr [rsp + 16]
    movzx ecx, byte ptr [rcx]
    sub eax, ecx
    add rsp, 24
    ret
my_strcmp ENDP

; my_strcpy
my_strcpy PROC
    sub rsp, 24
    mov qword ptr [rsp + 16], rdx
    mov qword ptr [rsp + 8], rcx
    mov rax, qword ptr [rsp + 8]
    mov qword ptr [rsp], rax
LBB216_1:
    mov rax, qword ptr [rsp + 16]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 16], rcx
    mov al, byte ptr [rax]
    mov rcx, qword ptr [rsp]
    mov rdx, rcx
    add rdx, 1
    mov qword ptr [rsp], rdx
    mov byte ptr [rcx], al
    cmp al, 0
    je LBB216_3
    jmp LBB216_1
LBB216_3:
    mov rax, qword ptr [rsp + 8]
    add rsp, 24
    ret
my_strcpy ENDP

; my_strdup
my_strdup PROC
    sub rsp, 72
    mov qword ptr [rsp + 56], rcx
    mov rcx, qword ptr [rsp + 56]
    call my_strlen
    mov qword ptr [rsp + 48], rax
    mov rcx, qword ptr [rsp + 48]
    add rcx, 1
    call no_crt_alloc
    mov qword ptr [rsp + 40], rax
    cmp qword ptr [rsp + 40], 0
    jne LBB6_2
    mov qword ptr [rsp + 64], 0
    jmp LBB6_3
LBB6_2:
    mov rdx, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 40]
    call my_strcpy
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rsp + 64], rax
LBB6_3:
    mov rax, qword ptr [rsp + 64]
    add rsp, 72
    ret
my_strdup ENDP

; my_strlen
my_strlen PROC
    sub rsp, 16
    mov qword ptr [rsp + 8], rcx
    mov qword ptr [rsp], 0
LBB36_1:
    mov rax, qword ptr [rsp + 8]
    mov rcx, rax
    add rcx, 1
    mov qword ptr [rsp + 8], rcx
    cmp byte ptr [rax], 0
    je LBB36_3
    mov rax, qword ptr [rsp]
    add rax, 1
    mov qword ptr [rsp], rax
    jmp LBB36_1
LBB36_3:
    mov rax, qword ptr [rsp]
    add rsp, 16
    ret
my_strlen ENDP

; no_crt_alloc
no_crt_alloc PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rcx
    mov rcx, qword ptr [rsp + 48]
    call pcrn_os_alloc
    mov qword ptr [rsp + 40], rax
    cmp qword ptr [rsp + 40], 0
    je LBB7_3
    cmp dword ptr [rip + g_alloc_count], 65536
    jge LBB7_3
    mov rdx, qword ptr [rsp + 40]
    mov eax, dword ptr [rip + g_alloc_count]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rip + g_alloc_count], ecx
    movsxd rcx, eax
    lea rax, [rip + g_allocs]
    mov qword ptr [rax + 8*rcx], rdx
LBB7_3:
    mov rax, qword ptr [rsp + 40]
    add rsp, 56
    ret
no_crt_alloc ENDP

; no_crt_free
no_crt_free PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rcx
    cmp qword ptr [rsp + 48], 0
    jne LBB48_2
    jmp LBB48_9
LBB48_2:
    mov dword ptr [rsp + 44], 0
LBB48_3:
    mov eax, dword ptr [rsp + 44]
    cmp eax, dword ptr [rip + g_alloc_count]
    jge LBB48_8
    movsxd rcx, dword ptr [rsp + 44]
    lea rax, [rip + g_allocs]
    mov rax, qword ptr [rax + 8*rcx]
    cmp rax, qword ptr [rsp + 48]
    jne LBB48_6
    mov eax, dword ptr [rip + g_alloc_count]
    add eax, -1
    mov dword ptr [rip + g_alloc_count], eax
    movsxd rcx, eax
    lea rax, [rip + g_allocs]
    mov rdx, qword ptr [rax + 8*rcx]
    movsxd rcx, dword ptr [rsp + 44]
    lea rax, [rip + g_allocs]
    mov qword ptr [rax + 8*rcx], rdx
    jmp LBB48_8
LBB48_6:
    jmp LBB48_7
LBB48_7:
    mov eax, dword ptr [rsp + 44]
    add eax, 1
    mov dword ptr [rsp + 44], eax
    jmp LBB48_3
LBB48_8:
    mov rcx, qword ptr [rsp + 48]
    call pcrn_os_free
LBB48_9:
    add rsp, 56
    ret
no_crt_free ENDP

; no_crt_realloc
no_crt_realloc PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], r8
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    mov rcx, qword ptr [rsp + 64]
    call no_crt_alloc
    mov qword ptr [rsp + 40], rax
    cmp qword ptr [rsp + 48], 0
    je LBB230_6
    cmp qword ptr [rsp + 56], 0
    jbe LBB230_6
    mov rax, qword ptr [rsp + 56]
    cmp rax, qword ptr [rsp + 64]
    jae LBB230_4
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 32], rax
    jmp LBB230_5
LBB230_4:
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rsp + 32], rax
LBB230_5:
    mov r8, qword ptr [rsp + 32]
    mov rdx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    call memcpy
LBB230_6:
    cmp qword ptr [rsp + 48], 0
    je LBB230_8
    mov rcx, qword ptr [rsp + 48]
    call no_crt_free
LBB230_8:
    mov rax, qword ptr [rsp + 40]
    add rsp, 72
    ret
no_crt_realloc ENDP

; numeric_value
numeric_value PROC
    sub rsp, 56
    mov qword ptr [rsp + 40], rdx
    mov qword ptr [rsp + 32], rcx
    mov rax, qword ptr [rsp + 32]
    cmp qword ptr [rax], 0
    je LBB156_4
    mov rax, qword ptr [rsp + 32]
    cmp qword ptr [rax], 20
    je LBB156_4
    mov rax, qword ptr [rsp + 32]
    cmp qword ptr [rax], 22
    je LBB156_4
    mov rax, qword ptr [rsp + 32]
    cmp qword ptr [rax], 19
    jne LBB156_5
LBB156_4:
    mov rax, qword ptr [rsp + 32]
    cvtsi2sd xmm0, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 40]
    movsd qword ptr [rax], xmm0
    mov dword ptr [rsp + 52], 1
    jmp LBB156_17
LBB156_5:
    mov rax, qword ptr [rsp + 32]
    cmp qword ptr [rax], 1
    je LBB156_7
    mov rax, qword ptr [rsp + 32]
    cmp qword ptr [rax], 21
    jne LBB156_8
LBB156_7:
    mov rax, qword ptr [rsp + 32]
    movsd xmm0, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 40]
    movsd qword ptr [rax], xmm0
    mov dword ptr [rsp + 52], 1
    jmp LBB156_17
LBB156_8:
    mov rax, qword ptr [rsp + 32]
    cmp qword ptr [rax], 13
    jne LBB156_16
    mov rax, qword ptr [rsp + 32]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 24], rax
    xorps xmm0, xmm0
    movsd qword ptr [rsp + 16], xmm0
    mov rax, qword ptr [rsp + 24]
    mov rax, qword ptr [rax + 16]
    mov qword ptr [rsp + 8], rax
LBB156_10:
    mov rax, qword ptr [rsp + 8]
    mov rcx, rax
    add rcx, -1
    mov qword ptr [rsp + 8], rcx
    cmp rax, 0
    jbe LBB156_12
    movsd xmm0, qword ptr [rsp + 16]
    mov rax, qword ptr [rsp + 24]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 8]
    mov eax, dword ptr [rax + 4*rcx]
    cvtsi2sd xmm1, rax
    movsd xmm2, qword ptr [rip + Lreal_41f0000000000000]
    mulsd xmm0, xmm2
    addsd xmm0, xmm1
    movsd qword ptr [rsp + 16], xmm0
    jmp LBB156_10
LBB156_12:
    mov rax, qword ptr [rsp + 24]
    cmp dword ptr [rax], 0
    jge LBB156_14
    movsd xmm0, qword ptr [rsp + 16]
    movq rax, xmm0
    mov rcx, -9223372036854775808
    xor rax, rcx
    movq xmm0, rax
    movsd qword ptr [rsp], xmm0
    jmp LBB156_15
LBB156_14:
    movsd xmm0, qword ptr [rsp + 16]
    movsd qword ptr [rsp], xmm0
LBB156_15:
    movsd xmm0, qword ptr [rsp]
    mov rax, qword ptr [rsp + 40]
    movsd qword ptr [rax], xmm0
    mov dword ptr [rsp + 52], 1
    jmp LBB156_17
LBB156_16:
    mov dword ptr [rsp + 52], 0
LBB156_17:
    mov eax, dword ptr [rsp + 52]
    add rsp, 56
    ret
numeric_value ENDP

; parse_int_bigint
parse_int_bigint PROC
    sub rsp, 120
    mov qword ptr [rsp + 104], rdx
    mov qword ptr [rsp + 96], rcx
LBB148_1:
    mov rax, qword ptr [rsp + 96]
    movsx ecx, byte ptr [rax]
    mov al, 1
    cmp ecx, 32
    mov byte ptr [rsp + 39], al
    je LBB148_7
    mov rax, qword ptr [rsp + 96]
    movsx ecx, byte ptr [rax]
    mov al, 1
    cmp ecx, 9
    mov byte ptr [rsp + 39], al
    je LBB148_7
    mov rax, qword ptr [rsp + 96]
    movsx ecx, byte ptr [rax]
    mov al, 1
    cmp ecx, 13
    mov byte ptr [rsp + 39], al
    je LBB148_7
    mov rax, qword ptr [rsp + 96]
    movsx ecx, byte ptr [rax]
    mov al, 1
    cmp ecx, 10
    mov byte ptr [rsp + 39], al
    je LBB148_7
    mov rax, qword ptr [rsp + 96]
    movsx ecx, byte ptr [rax]
    mov al, 1
    cmp ecx, 11
    mov byte ptr [rsp + 39], al
    je LBB148_7
    mov rax, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax]
    cmp eax, 12
    sete al
    mov byte ptr [rsp + 39], al
LBB148_7:
    mov al, byte ptr [rsp + 39]
    test al, 1
    jne LBB148_8
    jmp LBB148_9
LBB148_8:
    mov rax, qword ptr [rsp + 96]
    add rax, 1
    mov qword ptr [rsp + 96], rax
    jmp LBB148_1
LBB148_9:
    mov dword ptr [rsp + 92], 0
    mov rax, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax]
    cmp eax, 43
    je LBB148_11
    mov rax, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax]
    cmp eax, 45
    jne LBB148_12
LBB148_11:
    mov rax, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax]
    cmp eax, 45
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 92], eax
    mov rax, qword ptr [rsp + 96]
    add rax, 1
    mov qword ptr [rsp + 96], rax
LBB148_12:
    mov dword ptr [rsp + 88], 10
    mov rax, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax]
    cmp eax, 48
    jne LBB148_16
    mov rax, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax + 1]
    cmp eax, 120
    je LBB148_15
    mov rax, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax + 1]
    cmp eax, 88
    jne LBB148_16
LBB148_15:
    mov dword ptr [rsp + 88], 16
    mov rax, qword ptr [rsp + 96]
    add rax, 2
    mov qword ptr [rsp + 96], rax
    jmp LBB148_26
LBB148_16:
    mov rax, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax]
    cmp eax, 48
    jne LBB148_20
    mov rax, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax + 1]
    cmp eax, 111
    je LBB148_19
    mov rax, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax + 1]
    cmp eax, 79
    jne LBB148_20
LBB148_19:
    mov dword ptr [rsp + 88], 8
    mov rax, qword ptr [rsp + 96]
    add rax, 2
    mov qword ptr [rsp + 96], rax
    jmp LBB148_25
LBB148_20:
    mov rax, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax]
    cmp eax, 48
    jne LBB148_24
    mov rax, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax + 1]
    cmp eax, 98
    je LBB148_23
    mov rax, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax + 1]
    cmp eax, 66
    jne LBB148_24
LBB148_23:
    mov dword ptr [rsp + 88], 2
    mov rax, qword ptr [rsp + 96]
    add rax, 2
    mov qword ptr [rsp + 96], rax
LBB148_24:
    jmp LBB148_25
LBB148_25:
    jmp LBB148_26
LBB148_26:
    mov rcx, qword ptr [rsp + 104]
    call bi_init
    mov dword ptr [rsp + 84], 0
    mov dword ptr [rsp + 80], 0
    mov dword ptr [rsp + 76], 0
LBB148_27:
    mov rax, qword ptr [rsp + 96]
    cmp byte ptr [rax], 0
    je LBB148_54
    mov rax, qword ptr [rsp + 96]
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 75], al
    movsx eax, byte ptr [rsp + 75]
    cmp eax, 95
    jne LBB148_32
    cmp dword ptr [rsp + 80], 0
    jne LBB148_31
    jmp LBB148_71
LBB148_31:
    mov dword ptr [rsp + 80], 0
    mov dword ptr [rsp + 76], 1
    mov rax, qword ptr [rsp + 96]
    add rax, 1
    mov qword ptr [rsp + 96], rax
    jmp LBB148_27
LBB148_32:
    movsx eax, byte ptr [rsp + 75]
    cmp eax, 48
    jl LBB148_35
    movsx eax, byte ptr [rsp + 75]
    cmp eax, 57
    jg LBB148_35
    movsx eax, byte ptr [rsp + 75]
    sub eax, 48
    mov dword ptr [rsp + 68], eax
    jmp LBB148_44
LBB148_35:
    movsx eax, byte ptr [rsp + 75]
    cmp eax, 97
    jl LBB148_38
    movsx eax, byte ptr [rsp + 75]
    cmp eax, 102
    jg LBB148_38
    movsx eax, byte ptr [rsp + 75]
    sub eax, 97
    add eax, 10
    mov dword ptr [rsp + 68], eax
    jmp LBB148_43
LBB148_38:
    movsx eax, byte ptr [rsp + 75]
    cmp eax, 65
    jl LBB148_41
    movsx eax, byte ptr [rsp + 75]
    cmp eax, 70
    jg LBB148_41
    movsx eax, byte ptr [rsp + 75]
    sub eax, 65
    add eax, 10
    mov dword ptr [rsp + 68], eax
    jmp LBB148_42
LBB148_41:
    jmp LBB148_54
LBB148_42:
    jmp LBB148_43
LBB148_43:
    jmp LBB148_44
LBB148_44:
    mov eax, dword ptr [rsp + 68]
    cmp eax, dword ptr [rsp + 88]
    jl LBB148_46
    jmp LBB148_54
LBB148_46:
    movsxd rax, dword ptr [rsp + 68]
    mov qword ptr [rsp + 56], rax
    mov qword ptr [rsp + 48], 0
LBB148_47:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 104]
    cmp rax, qword ptr [rcx + 16]
    jae LBB148_50
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 48]
    mov eax, dword ptr [rax + 4*rcx]
    movsxd rcx, dword ptr [rsp + 88]
    imul rax, rcx
    add rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 40], rax
    mov rax, 4294967295
    and rax, qword ptr [rsp + 40]
    mov edx, eax
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 48]
    mov dword ptr [rax + 4*rcx], edx
    mov rax, qword ptr [rsp + 40]
    shr rax, 32
    mov qword ptr [rsp + 56], rax
    mov rax, qword ptr [rsp + 48]
    add rax, 1
    mov qword ptr [rsp + 48], rax
    jmp LBB148_47
LBB148_50:
    jmp LBB148_51
LBB148_51:
    cmp qword ptr [rsp + 56], 0
    je LBB148_53
    mov rax, qword ptr [rsp + 104]
    mov rdx, qword ptr [rax + 16]
    add rdx, 1
    mov rcx, qword ptr [rsp + 104]
    call bi_reserve
    mov rax, 4294967295
    and rax, qword ptr [rsp + 56]
    mov edx, eax
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax + 8]
    mov r8, qword ptr [rsp + 104]
    mov rcx, qword ptr [r8 + 16]
    mov r9, rcx
    add r9, 1
    mov qword ptr [r8 + 16], r9
    mov dword ptr [rax + 4*rcx], edx
    mov rax, qword ptr [rsp + 56]
    shr rax, 32
    mov qword ptr [rsp + 56], rax
    jmp LBB148_51
LBB148_53:
    mov eax, dword ptr [rsp + 84]
    add eax, 1
    mov dword ptr [rsp + 84], eax
    mov dword ptr [rsp + 80], 1
    mov dword ptr [rsp + 76], 0
    mov rax, qword ptr [rsp + 96]
    add rax, 1
    mov qword ptr [rsp + 96], rax
    jmp LBB148_27
LBB148_54:
    cmp dword ptr [rsp + 84], 0
    je LBB148_56
    cmp dword ptr [rsp + 76], 0
    je LBB148_57
LBB148_56:
    jmp LBB148_71
LBB148_57:
    jmp LBB148_58
LBB148_58:
    mov rax, qword ptr [rsp + 96]
    movsx ecx, byte ptr [rax]
    mov al, 1
    cmp ecx, 32
    mov byte ptr [rsp + 38], al
    je LBB148_64
    mov rax, qword ptr [rsp + 96]
    movsx ecx, byte ptr [rax]
    mov al, 1
    cmp ecx, 9
    mov byte ptr [rsp + 38], al
    je LBB148_64
    mov rax, qword ptr [rsp + 96]
    movsx ecx, byte ptr [rax]
    mov al, 1
    cmp ecx, 13
    mov byte ptr [rsp + 38], al
    je LBB148_64
    mov rax, qword ptr [rsp + 96]
    movsx ecx, byte ptr [rax]
    mov al, 1
    cmp ecx, 10
    mov byte ptr [rsp + 38], al
    je LBB148_64
    mov rax, qword ptr [rsp + 96]
    movsx ecx, byte ptr [rax]
    mov al, 1
    cmp ecx, 11
    mov byte ptr [rsp + 38], al
    je LBB148_64
    mov rax, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax]
    cmp eax, 12
    sete al
    mov byte ptr [rsp + 38], al
LBB148_64:
    mov al, byte ptr [rsp + 38]
    test al, 1
    jne LBB148_65
    jmp LBB148_66
LBB148_65:
    mov rax, qword ptr [rsp + 96]
    add rax, 1
    mov qword ptr [rsp + 96], rax
    jmp LBB148_58
LBB148_66:
    mov rax, qword ptr [rsp + 96]
    cmp byte ptr [rax], 0
    je LBB148_68
    jmp LBB148_71
LBB148_68:
    mov rax, qword ptr [rsp + 104]
    cmp qword ptr [rax + 16], 0
    jbe LBB148_70
    mov edx, dword ptr [rsp + 92]
    mov ecx, 1
    mov eax, 4294967295
    cmp edx, 0
    cmovne ecx, eax
    mov rax, qword ptr [rsp + 104]
    mov dword ptr [rax], ecx
LBB148_70:
    mov dword ptr [rsp + 116], 1
    jmp LBB148_72
LBB148_71:
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rax + 8]
    call no_crt_free
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rax + 8], 0
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rax + 16], 0
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rax + 24], 0
    mov rax, qword ptr [rsp + 104]
    mov dword ptr [rax], 0
    mov dword ptr [rsp + 116], 0
LBB148_72:
    mov eax, dword ptr [rsp + 116]
    add rsp, 120
    ret
parse_int_bigint ENDP

; print_value_inner
print_value_inner PROC
    sub rsp, 360
    mov dword ptr [rsp + 356], edx
    mov qword ptr [rsp + 344], rcx
    mov dword ptr [rsp + 276], 0
    mov rax, qword ptr [rsp + 344]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 56], rax
    test rax, rax
    je LBB12_1
    jmp LBB12_92
LBB12_92:
    mov rax, qword ptr [rsp + 56]
    sub rax, 1
    je LBB12_7
    jmp LBB12_93
LBB12_93:
    mov rax, qword ptr [rsp + 56]
    sub rax, 2
    je LBB12_12
    jmp LBB12_94
LBB12_94:
    mov rax, qword ptr [rsp + 56]
    sub rax, 3
    je LBB12_40
    jmp LBB12_95
LBB12_95:
    mov rax, qword ptr [rsp + 56]
    sub rax, 4
    je LBB12_41
    jmp LBB12_96
LBB12_96:
    mov rax, qword ptr [rsp + 56]
    sub rax, 5
    je LBB12_67
    jmp LBB12_97
LBB12_97:
    mov rax, qword ptr [rsp + 56]
    sub rax, 6
    je LBB12_83
    jmp LBB12_98
LBB12_98:
    mov rax, qword ptr [rsp + 56]
    sub rax, 8
    je LBB12_43
    jmp LBB12_99
LBB12_99:
    mov rax, qword ptr [rsp + 56]
    sub rax, 9
    je LBB12_56
    jmp LBB12_100
LBB12_100:
    mov rax, qword ptr [rsp + 56]
    sub rax, 10
    je LBB12_58
    jmp LBB12_101
LBB12_101:
    mov rax, qword ptr [rsp + 56]
    sub rax, 11
    je LBB12_59
    jmp LBB12_102
LBB12_102:
    mov rax, qword ptr [rsp + 56]
    sub rax, 12
    je LBB12_66
    jmp LBB12_103
LBB12_103:
    mov rax, qword ptr [rsp + 56]
    sub rax, 13
    je LBB12_57
    jmp LBB12_104
LBB12_104:
    mov rax, qword ptr [rsp + 56]
    sub rax, 14
    je LBB12_74
    jmp LBB12_105
LBB12_105:
    mov rax, qword ptr [rsp + 56]
    sub rax, 15
    je LBB12_42
    jmp LBB12_106
LBB12_106:
    mov rax, qword ptr [rsp + 56]
    sub rax, 16
    je LBB12_44
    jmp LBB12_107
LBB12_107:
    mov rax, qword ptr [rsp + 56]
    sub rax, 17
    je LBB12_54
    jmp LBB12_108
LBB12_108:
    mov rax, qword ptr [rsp + 56]
    sub rax, 18
    je LBB12_55
    jmp LBB12_109
LBB12_109:
    mov rax, qword ptr [rsp + 56]
    sub rax, 19
    je LBB12_3
    jmp LBB12_110
LBB12_110:
    mov rax, qword ptr [rsp + 56]
    sub rax, 20
    je LBB12_2
    jmp LBB12_111
LBB12_111:
    mov rax, qword ptr [rsp + 56]
    sub rax, 21
    je LBB12_8
    jmp LBB12_112
LBB12_112:
    mov rax, qword ptr [rsp + 56]
    sub rax, 22
    je LBB12_2
    jmp LBB12_113
LBB12_113:
    mov rax, qword ptr [rsp + 56]
    sub rax, 24
    je LBB12_36
    jmp LBB12_114
LBB12_114:
    mov rax, qword ptr [rsp + 56]
    sub rax, 25
    je LBB12_38
    jmp LBB12_115
LBB12_115:
    mov rax, qword ptr [rsp + 56]
    sub rax, 26
    je LBB12_39
    jmp LBB12_116
LBB12_116:
    mov rax, qword ptr [rsp + 56]
    sub rax, 27
    je LBB12_37
    jmp LBB12_90
LBB12_1:
    lea rdx, [rsp + 280]
    mov rax, qword ptr [rsp + 344]
    mov rcx, qword ptr [rax + 8]
    call itoa10
    mov dword ptr [rsp + 276], eax
    movsxd rdx, dword ptr [rsp + 276]
    lea rcx, [rsp + 280]
    call write_str
    jmp LBB12_91
LBB12_2:
    lea rdx, [rsp + 280]
    mov rax, qword ptr [rsp + 344]
    mov rcx, qword ptr [rax + 8]
    call itoa10
    mov dword ptr [rsp + 276], eax
    movsxd rdx, dword ptr [rsp + 276]
    lea rcx, [rsp + 280]
    call write_str
    jmp LBB12_91
LBB12_3:
    mov rax, qword ptr [rsp + 344]
    cmp qword ptr [rax + 8], 0
    je LBB12_5
    lea rcx, [rip + Lstr_0051]
    mov edx, 4
    call write_str
    jmp LBB12_6
LBB12_5:
    lea rcx, [rip + Lstr_0068]
    mov edx, 5
    call write_str
LBB12_6:
    jmp LBB12_91
LBB12_7:
    lea rdx, [rsp + 280]
    mov rax, qword ptr [rsp + 344]
    movsd xmm0, qword ptr [rax + 8]
    call dtoa
    mov dword ptr [rsp + 276], eax
    movsxd rdx, dword ptr [rsp + 276]
    lea rcx, [rsp + 280]
    call write_str
    jmp LBB12_91
LBB12_8:
    mov rax, qword ptr [rsp + 344]
    movsd xmm0, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 344]
    cvttsd2si rax, qword ptr [rax + 8]
    cvtsi2sd xmm1, rax
    ucomisd xmm0, xmm1
    jne LBB12_10
    jp LBB12_10
    lea rdx, [rsp + 280]
    mov rax, qword ptr [rsp + 344]
    cvttsd2si rcx, qword ptr [rax + 8]
    call itoa10
    mov dword ptr [rsp + 276], eax
    jmp LBB12_11
LBB12_10:
    lea rdx, [rsp + 280]
    mov rax, qword ptr [rsp + 344]
    movsd xmm0, qword ptr [rax + 8]
    call dtoa
    mov dword ptr [rsp + 276], eax
LBB12_11:
    movsxd rdx, dword ptr [rsp + 276]
    lea rcx, [rsp + 280]
    call write_str
    jmp LBB12_91
LBB12_12:
    cmp dword ptr [rsp + 356], 0
    je LBB12_34
    lea rcx, [rip + Lstr_0006]
    mov edx, 1
    call write_str
    mov rax, qword ptr [rsp + 344]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 264], rax
    mov rax, qword ptr [rsp + 264]
    mov qword ptr [rsp + 256], rax
LBB12_14:
    mov rax, qword ptr [rsp + 264]
    cmp byte ptr [rax], 0
    je LBB12_31
    mov rax, qword ptr [rsp + 264]
    movsx eax, byte ptr [rax]
    cmp eax, 92
    je LBB12_20
    mov rax, qword ptr [rsp + 264]
    movsx eax, byte ptr [rax]
    cmp eax, 39
    je LBB12_20
    mov rax, qword ptr [rsp + 264]
    movsx eax, byte ptr [rax]
    cmp eax, 34
    je LBB12_20
    mov rax, qword ptr [rsp + 264]
    movsx eax, byte ptr [rax]
    cmp eax, 10
    je LBB12_20
    mov rax, qword ptr [rsp + 264]
    movsx eax, byte ptr [rax]
    cmp eax, 9
    jne LBB12_29
LBB12_20:
    mov rax, qword ptr [rsp + 264]
    cmp rax, qword ptr [rsp + 256]
    jbe LBB12_22
    mov rdx, qword ptr [rsp + 264]
    mov rax, qword ptr [rsp + 256]
    sub rdx, rax
    mov rcx, qword ptr [rsp + 256]
    call write_str
LBB12_22:
    mov rax, qword ptr [rsp + 264]
    movsx eax, byte ptr [rax]
    mov dword ptr [rsp + 52], eax
    sub eax, 9
    je LBB12_27
    jmp LBB12_117
LBB12_117:
    mov eax, dword ptr [rsp + 52]
    sub eax, 10
    je LBB12_26
    jmp LBB12_118
LBB12_118:
    mov eax, dword ptr [rsp + 52]
    sub eax, 34
    je LBB12_25
    jmp LBB12_119
LBB12_119:
    mov eax, dword ptr [rsp + 52]
    sub eax, 39
    je LBB12_24
    jmp LBB12_120
LBB12_120:
    mov eax, dword ptr [rsp + 52]
    sub eax, 92
    jne LBB12_28
    jmp LBB12_23
LBB12_23:
    lea rcx, [rip + Lstr_0017]
    mov edx, 2
    call write_str
    jmp LBB12_28
LBB12_24:
    lea rcx, [rip + Lstr_0022]
    mov edx, 2
    call write_str
    jmp LBB12_28
LBB12_25:
    lea rcx, [rip + Lstr_0023]
    mov edx, 2
    call write_str
    jmp LBB12_28
LBB12_26:
    lea rcx, [rip + Lstr_0018]
    mov edx, 2
    call write_str
    jmp LBB12_28
LBB12_27:
    lea rcx, [rip + Lstr_0015]
    mov edx, 2
    call write_str
LBB12_28:
    mov rax, qword ptr [rsp + 264]
    add rax, 1
    mov qword ptr [rsp + 264], rax
    mov rax, qword ptr [rsp + 264]
    mov qword ptr [rsp + 256], rax
    jmp LBB12_30
LBB12_29:
    mov rax, qword ptr [rsp + 264]
    add rax, 1
    mov qword ptr [rsp + 264], rax
LBB12_30:
    jmp LBB12_14
LBB12_31:
    mov rax, qword ptr [rsp + 264]
    cmp rax, qword ptr [rsp + 256]
    jbe LBB12_33
    mov rdx, qword ptr [rsp + 264]
    mov rax, qword ptr [rsp + 256]
    sub rdx, rax
    mov rcx, qword ptr [rsp + 256]
    call write_str
LBB12_33:
    lea rcx, [rip + Lstr_0006]
    mov edx, 1
    call write_str
    jmp LBB12_35
LBB12_34:
    mov rax, qword ptr [rsp + 344]
    mov rcx, qword ptr [rax + 8]
    call my_strlen
    mov rdx, rax
    mov rax, qword ptr [rsp + 344]
    mov rcx, qword ptr [rax + 8]
    call write_str
LBB12_35:
    jmp LBB12_91
LBB12_36:
    lea rdx, [rsp + 216]
    mov rax, qword ptr [rsp + 344]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax + 8]
    call itoa10
    mov dword ptr [rsp + 212], eax
    lea rcx, [rip + Lstr_0102]
    mov edx, 8
    call write_str
    movsxd rdx, dword ptr [rsp + 212]
    lea rcx, [rsp + 216]
    call write_str
    lea rcx, [rip + Lstr_0014]
    mov edx, 1
    call write_str
    jmp LBB12_91
LBB12_37:
    lea rcx, [rip + Lstr_0174]
    mov edx, 10
    call write_str
    jmp LBB12_91
LBB12_38:
    mov rax, qword ptr [rsp + 344]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 200], rax
    lea rcx, [rip + Lstr_0010]
    mov edx, 1
    call write_str
    mov rcx, qword ptr [rsp + 200]
    call my_strlen
    mov rdx, rax
    mov rcx, qword ptr [rsp + 200]
    call write_str
    lea rcx, [rip + Lstr_0014]
    mov edx, 1
    call write_str
    jmp LBB12_91
LBB12_39:
    mov rax, qword ptr [rsp + 344]
    mov rcx, qword ptr [rax + 8]
    call dll_utf16_to_utf8
    mov qword ptr [rsp + 192], rax
    mov rcx, qword ptr [rsp + 192]
    call my_strlen
    mov rdx, rax
    mov rcx, qword ptr [rsp + 192]
    call write_utf8_as_gbk
    mov rcx, qword ptr [rsp + 192]
    call no_crt_free
    jmp LBB12_91
LBB12_40:
    lea rcx, [rip + Lstr_0054]
    mov edx, 4
    call write_str
    jmp LBB12_91
LBB12_41:
    lea rcx, [rip + Lstr_0043]
    mov edx, 4
    call write_str
    jmp LBB12_91
LBB12_42:
    lea rcx, [rip + Lstr_0087]
    mov edx, 7
    call write_str
    jmp LBB12_91
LBB12_43:
    lea rcx, [rip + Lstr_0074]
    mov edx, 6
    call write_str
    jmp LBB12_91
LBB12_44:
    mov rax, qword ptr [rsp + 344]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 184], rax
    mov rax, qword ptr [rsp + 184]
    cmp qword ptr [rax], 0
    je LBB12_50
    mov rax, qword ptr [rsp + 184]
    mov rax, qword ptr [rax]
    movsx eax, byte ptr [rax]
    cmp eax, 0
    je LBB12_50
    mov rax, qword ptr [rsp + 184]
    mov rcx, qword ptr [rax]
    call my_strlen
    mov rdx, rax
    mov rax, qword ptr [rsp + 184]
    mov rcx, qword ptr [rax]
    call write_str
    mov rax, qword ptr [rsp + 184]
    cmp qword ptr [rax + 8], 0
    je LBB12_49
    mov rax, qword ptr [rsp + 184]
    mov rax, qword ptr [rax + 8]
    movsx eax, byte ptr [rax]
    cmp eax, 0
    je LBB12_49
    lea rcx, [rip + Lstr_0020]
    mov edx, 2
    call write_str
    mov rax, qword ptr [rsp + 184]
    mov rcx, qword ptr [rax + 8]
    call my_strlen
    mov rdx, rax
    mov rax, qword ptr [rsp + 184]
    mov rcx, qword ptr [rax + 8]
    call write_str
LBB12_49:
    jmp LBB12_53
LBB12_50:
    mov rax, qword ptr [rsp + 184]
    cmp qword ptr [rax + 8], 0
    je LBB12_52
    mov rax, qword ptr [rsp + 184]
    mov rcx, qword ptr [rax + 8]
    call my_strlen
    mov rdx, rax
    mov rax, qword ptr [rsp + 184]
    mov rcx, qword ptr [rax + 8]
    call write_str
LBB12_52:
    jmp LBB12_53
LBB12_53:
    jmp LBB12_91
LBB12_54:
    mov rax, qword ptr [rsp + 344]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 176], rax
    lea rcx, [rip + Lstr_0076]
    mov edx, 6
    call write_str
    mov rax, qword ptr [rsp + 176]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    call my_strlen
    mov rdx, rax
    mov rax, qword ptr [rsp + 176]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    call write_str
    lea rcx, [rip + Lstr_0014]
    mov edx, 1
    call write_str
    jmp LBB12_91
LBB12_55:
    lea rcx, [rip + Lstr_0090]
    mov edx, 7
    call write_str
    mov rax, qword ptr [rsp + 344]
    mov rcx, qword ptr [rax + 8]
    call my_strlen
    mov rdx, rax
    mov rax, qword ptr [rsp + 344]
    mov rcx, qword ptr [rax + 8]
    call write_str
    lea rcx, [rip + Lstr_0014]
    mov edx, 1
    call write_str
    jmp LBB12_91
LBB12_56:
    lea rcx, [rip + Lstr_0176]
    mov edx, 10
    call write_str
    jmp LBB12_91
LBB12_57:
    mov rax, qword ptr [rsp + 344]
    mov rcx, qword ptr [rax + 8]
    call bi_to_dec
    mov qword ptr [rsp + 168], rax
    mov rcx, qword ptr [rsp + 168]
    call my_strlen
    mov rdx, rax
    mov rcx, qword ptr [rsp + 168]
    call write_str
    jmp LBB12_91
LBB12_58:
    mov rax, qword ptr [rsp + 344]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 160], rax
    lea rcx, [rip + Lstr_0090]
    mov edx, 7
    call write_str
    mov rax, qword ptr [rsp + 160]
    mov rcx, qword ptr [rax]
    call my_strlen
    mov rdx, rax
    mov rax, qword ptr [rsp + 160]
    mov rcx, qword ptr [rax]
    call write_str
    lea rcx, [rip + Lstr_0014]
    mov edx, 1
    call write_str
    jmp LBB12_91
LBB12_59:
    mov rax, qword ptr [rsp + 344]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 152], rax
    mov rax, qword ptr [rsp + 152]
    mov rcx, qword ptr [rax]
    lea rdx, [rip + Lstr_0092]
    call find_method
    mov qword ptr [rsp + 144], rax
    cmp qword ptr [rsp + 144], 0
    je LBB12_61
    mov r8, qword ptr [rsp + 152]
    mov rdx, qword ptr [rsp + 144]
    lea rcx, [rsp + 128]
    xor eax, eax
    mov r9d, eax
    xor eax, eax
    mov dword ptr [rsp + 32], 0
    mov qword ptr [rsp + 40], 0
    call invoke_method
    mov edx, dword ptr [rsp + 356]
    lea rcx, [rsp + 128]
    call print_value_inner
    jmp LBB12_91
LBB12_61:
    mov rcx, qword ptr [rsp + 152]
    lea rdx, [rip + Lstr_0181]
    call find_attr
    mov qword ptr [rsp + 120], rax
    cmp qword ptr [rsp + 120], 0
    je LBB12_65
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax + 8], 2
    jne LBB12_65
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax + 16], 0
    je LBB12_65
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax + 16]
    call my_strlen
    mov rdx, rax
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax + 16]
    call write_str
    jmp LBB12_91
LBB12_65:
    lea rcx, [rip + Lstr_0010]
    mov edx, 1
    call write_str
    mov rax, qword ptr [rsp + 152]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax]
    call my_strlen
    mov rdx, rax
    mov rax, qword ptr [rsp + 152]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax]
    call write_str
    lea rcx, [rip + Lstr_0096]
    mov edx, 8
    call write_str
    jmp LBB12_91
LBB12_66:
    lea rcx, [rip + Lstr_0189]
    mov edx, 14
    call write_str
    jmp LBB12_91
LBB12_67:
    mov rax, qword ptr [rsp + 344]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 112], rax
    lea rcx, [rip + Lstr_0012]
    mov edx, 1
    call write_str
    mov qword ptr [rsp + 104], 0
LBB12_68:
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 112]
    cmp rax, qword ptr [rcx]
    jge LBB12_73
    cmp qword ptr [rsp + 104], 0
    je LBB12_71
    lea rcx, [rip + Lstr_0019]
    mov edx, 2
    call write_str
LBB12_71:
    mov rax, qword ptr [rsp + 112]
    mov rcx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 104]
    shl rax, 4
    add rcx, rax
    mov edx, 1
    call print_value_inner
    mov rax, qword ptr [rsp + 104]
    add rax, 1
    mov qword ptr [rsp + 104], rax
    jmp LBB12_68
LBB12_73:
    lea rcx, [rip + Lstr_0009]
    mov edx, 1
    call write_str
    jmp LBB12_91
LBB12_74:
    mov rax, qword ptr [rsp + 344]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 96], rax
    lea rcx, [rip + Lstr_0011]
    mov edx, 1
    call write_str
    mov qword ptr [rsp + 88], 0
LBB12_75:
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 96]
    cmp rax, qword ptr [rcx]
    jge LBB12_80
    cmp qword ptr [rsp + 88], 0
    je LBB12_78
    lea rcx, [rip + Lstr_0019]
    mov edx, 2
    call write_str
LBB12_78:
    mov rax, qword ptr [rsp + 96]
    mov rcx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 88]
    shl rax, 4
    add rcx, rax
    mov edx, 1
    call print_value_inner
    mov rax, qword ptr [rsp + 88]
    add rax, 1
    mov qword ptr [rsp + 88], rax
    jmp LBB12_75
LBB12_80:
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 1
    jne LBB12_82
    lea rcx, [rip + Lstr_0008]
    mov edx, 1
    call write_str
LBB12_82:
    lea rcx, [rip + Lstr_0013]
    mov edx, 1
    call write_str
    jmp LBB12_91
LBB12_83:
    mov rax, qword ptr [rsp + 344]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 80], rax
    lea rcx, [rip + Lstr_0007]
    mov edx, 1
    call write_str
    mov dword ptr [rsp + 76], 1
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 64], rax
LBB12_84:
    cmp qword ptr [rsp + 64], 0
    je LBB12_89
    cmp dword ptr [rsp + 76], 0
    jne LBB12_87
    lea rcx, [rip + Lstr_0019]
    mov edx, 2
    call write_str
LBB12_87:
    mov dword ptr [rsp + 76], 0
    mov rcx, qword ptr [rsp + 64]
    mov edx, 1
    call print_value_inner
    lea rcx, [rip + Lstr_0020]
    mov edx, 2
    call write_str
    mov rcx, qword ptr [rsp + 64]
    add rcx, 16
    mov edx, 1
    call print_value_inner
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 40]
    mov qword ptr [rsp + 64], rax
    jmp LBB12_84
LBB12_89:
    lea rcx, [rip + Lstr_0002]
    mov edx, 1
    call write_str
    jmp LBB12_91
LBB12_90:
    lea rcx, [rip + Lstr_0091]
    mov edx, 7
    call write_str
LBB12_91:
    add rsp, 360
    ret
print_value_inner ENDP

; push_str_chars
push_str_chars PROC
    sub rsp, 104
    mov qword ptr [rsp + 96], rdx
    mov qword ptr [rsp + 88], rcx
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rsp + 80], rax
LBB161_1:
    mov rax, qword ptr [rsp + 80]
    cmp byte ptr [rax], 0
    je LBB161_3
    mov rcx, qword ptr [rsp + 80]
    call utf8_seq_len
    mov dword ptr [rsp + 76], eax
    mov qword ptr [rsp + 56], 2
    mov edx, dword ptr [rsp + 76]
    mov rcx, qword ptr [rsp + 80]
    call utf8_substr
    mov qword ptr [rsp + 64], rax
    mov rcx, qword ptr [rsp + 88]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 40], rax
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rsp + 48], rax
    lea rdx, [rsp + 40]
    call list_push_raw
    mov ecx, dword ptr [rsp + 76]
    mov rax, qword ptr [rsp + 80]
    movsxd rcx, ecx
    add rax, rcx
    mov qword ptr [rsp + 80], rax
    jmp LBB161_1
LBB161_3:
    add rsp, 104
    ret
push_str_chars ENDP

; raise_key_error
raise_key_error PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rcx
    mov rcx, qword ptr [rsp + 64]
    call value_to_cstr
    mov qword ptr [rsp + 56], rax
    mov rcx, qword ptr [rsp + 56]
    call my_strlen
    mov qword ptr [rsp + 48], rax
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 2
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    mov rcx, qword ptr [rsp + 48]
    add rcx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 32], rax
    mov rcx, qword ptr [rsp + 32]
    lea rdx, [rip + Lstr_0173]
    call my_strcpy
    cmp dword ptr [rsp + 44], 0
    je LBB142_2
    mov rcx, qword ptr [rsp + 32]
    add rcx, 10
    lea rdx, [rip + Lstr_0006]
    call my_strcpy
LBB142_2:
    mov rdx, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 32]
    add rcx, 10
    mov r9d, dword ptr [rsp + 44]
    xor eax, eax
    mov r8d, 1
    cmp r9d, 0
    cmovne eax, r8d
    cdqe
    add rcx, rax
    call my_strcpy
    mov ecx, dword ptr [rsp + 44]
    lea rdx, [rip + Lstr_0001]
    lea rax, [rip + Lstr_0006]
    cmp ecx, 0
    cmovne rdx, rax
    mov rcx, qword ptr [rsp + 32]
    add rcx, 10
    mov r9d, dword ptr [rsp + 44]
    xor eax, eax
    mov r8d, 1
    cmp r9d, 0
    cmovne eax, r8d
    cdqe
    add rcx, rax
    add rcx, qword ptr [rsp + 48]
    call my_strcpy
    mov rcx, qword ptr [rsp + 32]
    call runtime_raise_error
    add rsp, 72
    ret
raise_key_error ENDP

; reject_unknown
reject_unknown PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov rax, qword ptr [rsp + 40]
    cmp qword ptr [rax], 15
    je LBB33_2
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 15
    jne LBB33_3
LBB33_2:
    lea rcx, [rip + Lstr_0162]
    call runtime_raise_error
LBB33_3:
    add rsp, 56
    ret
reject_unknown ENDP

; report_unhandled
report_unhandled PROC
    sub rsp, 56
    lea rcx, [rip + Lstr_0118]
    mov edx, 21
    call write_str
    call write_pos
    cmp qword ptr [rip + exc_type], 0
    je LBB177_2
    mov rax, qword ptr [rip + exc_type]
    mov qword ptr [rsp + 48], rax
    jmp LBB177_3
LBB177_2:
    lea rax, [rip + Lstr_0104]
    mov qword ptr [rsp + 48], rax
    jmp LBB177_3
LBB177_3:
    mov rcx, qword ptr [rsp + 48]
    call my_strlen
    mov qword ptr [rsp + 40], rax
    cmp qword ptr [rip + exc_type], 0
    je LBB177_5
    mov rax, qword ptr [rip + exc_type]
    mov qword ptr [rsp + 32], rax
    jmp LBB177_6
LBB177_5:
    lea rax, [rip + Lstr_0104]
    mov qword ptr [rsp + 32], rax
    jmp LBB177_6
LBB177_6:
    mov rdx, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 32]
    call write_str
    cmp qword ptr [rip + exc_message], 0
    je LBB177_9
    mov rax, qword ptr [rip + exc_message]
    movsx eax, byte ptr [rax]
    cmp eax, 0
    je LBB177_9
    lea rcx, [rip + Lstr_0020]
    mov edx, 2
    call write_str
    mov rcx, qword ptr [rip + exc_message]
    call my_strlen
    mov rdx, rax
    mov rcx, qword ptr [rip + exc_message]
    call write_str
LBB177_9:
    lea rcx, [rip + Lstr_0004]
    mov edx, 1
    call write_str
    call runtime_shutdown
    mov ecx, 1
    call pcrn_os_exit
report_unhandled ENDP

; round_bigint_negative
round_bigint_negative PROC
    sub rsp, 248
    mov qword ptr [rsp + 240], r8
    mov qword ptr [rsp + 232], rdx
    mov qword ptr [rsp + 224], rcx
    cmp qword ptr [rsp + 240], 0
    jl LBB73_2
    mov rax, qword ptr [rsp + 224]
    mov rcx, qword ptr [rsp + 232]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
    jmp LBB73_58
LBB73_2:
    mov rax, -9223372036854775808
    mov qword ptr [rsp + 216], rax
    mov rax, -9223372036854775808
    cmp qword ptr [rsp + 240], rax
    jne LBB73_4
    mov rax, qword ptr [rsp + 224]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 224]
    mov qword ptr [rax + 8], 0
    jmp LBB73_58
LBB73_4:
    xor eax, eax
    sub rax, qword ptr [rsp + 240]
    mov qword ptr [rsp + 208], rax
    mov rax, qword ptr [rsp + 232]
    mov rcx, qword ptr [rax + 8]
    call bi_to_dec
    mov qword ptr [rsp + 200], rax
    mov rax, qword ptr [rsp + 200]
    movsx eax, byte ptr [rax]
    cmp eax, 45
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 196], eax
    mov rax, qword ptr [rsp + 200]
    mov r8d, dword ptr [rsp + 196]
    xor ecx, ecx
    mov edx, 1
    cmp r8d, 0
    cmovne ecx, edx
    movsxd rcx, ecx
    add rax, rcx
    mov qword ptr [rsp + 184], rax
    mov rcx, qword ptr [rsp + 184]
    call my_strlen
    mov qword ptr [rsp + 176], rax
    cmp qword ptr [rsp + 176], 1
    jne LBB73_7
    mov rax, qword ptr [rsp + 184]
    movsx eax, byte ptr [rax]
    cmp eax, 48
    jne LBB73_7
    mov rax, qword ptr [rsp + 224]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 224]
    mov qword ptr [rax + 8], 0
    jmp LBB73_58
LBB73_7:
    mov rax, qword ptr [rsp + 208]
    cmp rax, qword ptr [rsp + 176]
    jle LBB73_9
    mov rax, qword ptr [rsp + 224]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 224]
    mov qword ptr [rax + 8], 0
    jmp LBB73_58
LBB73_9:
    mov rax, qword ptr [rsp + 176]
    sub rax, qword ptr [rsp + 208]
    mov qword ptr [rsp + 168], rax
    mov dword ptr [rsp + 164], 0
    mov rax, qword ptr [rsp + 184]
    mov rcx, qword ptr [rsp + 168]
    mov al, byte ptr [rax + rcx]
    mov byte ptr [rsp + 163], al
    movsx eax, byte ptr [rsp + 163]
    cmp eax, 53
    jle LBB73_11
    mov dword ptr [rsp + 164], 1
    jmp LBB73_27
LBB73_11:
    movsx eax, byte ptr [rsp + 163]
    cmp eax, 53
    jne LBB73_26
    mov dword ptr [rsp + 156], 0
    mov qword ptr [rsp + 144], 1
LBB73_13:
    mov rax, qword ptr [rsp + 144]
    cmp rax, qword ptr [rsp + 208]
    jge LBB73_18
    mov rax, qword ptr [rsp + 184]
    mov rcx, qword ptr [rsp + 168]
    add rcx, qword ptr [rsp + 144]
    movsx eax, byte ptr [rax + rcx]
    cmp eax, 48
    je LBB73_16
    mov dword ptr [rsp + 156], 1
    jmp LBB73_18
LBB73_16:
    jmp LBB73_17
LBB73_17:
    mov rax, qword ptr [rsp + 144]
    add rax, 1
    mov qword ptr [rsp + 144], rax
    jmp LBB73_13
LBB73_18:
    cmp dword ptr [rsp + 156], 0
    je LBB73_20
    mov dword ptr [rsp + 164], 1
    jmp LBB73_25
LBB73_20:
    cmp qword ptr [rsp + 168], 0
    jle LBB73_24
    mov rax, qword ptr [rsp + 184]
    mov rcx, qword ptr [rsp + 168]
    sub rcx, 1
    mov al, byte ptr [rax + rcx]
    mov byte ptr [rsp + 143], al
    movsx eax, byte ptr [rsp + 143]
    sub eax, 48
    and eax, 1
    cmp eax, 0
    je LBB73_23
    mov dword ptr [rsp + 164], 1
LBB73_23:
    jmp LBB73_24
LBB73_24:
    jmp LBB73_25
LBB73_25:
    jmp LBB73_26
LBB73_26:
    jmp LBB73_27
LBB73_27:
    cmp qword ptr [rsp + 168], 0
    jne LBB73_37
    cmp dword ptr [rsp + 164], 0
    jne LBB73_30
    mov rax, qword ptr [rsp + 224]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 224]
    mov qword ptr [rax + 8], 0
    jmp LBB73_58
LBB73_30:
    mov edx, dword ptr [rsp + 196]
    xor eax, eax
    mov ecx, 1
    cmp edx, 0
    cmovne eax, ecx
    add eax, 1
    cdqe
    add rax, qword ptr [rsp + 208]
    mov qword ptr [rsp + 128], rax
    mov rcx, qword ptr [rsp + 128]
    add rcx, 1
    call no_crt_alloc
    mov qword ptr [rsp + 120], rax
    mov qword ptr [rsp + 112], 0
    cmp dword ptr [rsp + 196], 0
    je LBB73_32
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rsp + 112]
    mov rdx, rcx
    add rdx, 1
    mov qword ptr [rsp + 112], rdx
    mov byte ptr [rax + rcx], 45
LBB73_32:
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rsp + 112]
    mov rdx, rcx
    add rdx, 1
    mov qword ptr [rsp + 112], rdx
    mov byte ptr [rax + rcx], 49
    mov qword ptr [rsp + 104], 0
LBB73_33:
    mov rax, qword ptr [rsp + 104]
    cmp rax, qword ptr [rsp + 208]
    jge LBB73_36
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rsp + 112]
    mov rdx, rcx
    add rdx, 1
    mov qword ptr [rsp + 112], rdx
    mov byte ptr [rax + rcx], 48
    mov rax, qword ptr [rsp + 104]
    add rax, 1
    mov qword ptr [rsp + 104], rax
    jmp LBB73_33
LBB73_36:
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rsp + 112]
    mov byte ptr [rax + rcx], 0
    mov rdx, qword ptr [rsp + 120]
    mov rcx, qword ptr [rsp + 224]
    call runtime_bigint_from_dec
    mov rcx, qword ptr [rsp + 120]
    call no_crt_free
    jmp LBB73_58
LBB73_37:
    mov rcx, qword ptr [rsp + 168]
    add rcx, 2
    call no_crt_alloc
    mov qword ptr [rsp + 96], rax
    mov r8, qword ptr [rsp + 168]
    mov rdx, qword ptr [rsp + 184]
    mov rcx, qword ptr [rsp + 96]
    call memcpy
    mov rax, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 168]
    mov byte ptr [rax + rcx], 0
    mov rax, qword ptr [rsp + 168]
    mov qword ptr [rsp + 88], rax
    cmp dword ptr [rsp + 164], 0
    je LBB73_51
    mov rax, qword ptr [rsp + 88]
    sub rax, 1
    mov qword ptr [rsp + 80], rax
LBB73_39:
    xor eax, eax
    cmp qword ptr [rsp + 80], 0
    mov byte ptr [rsp + 39], al
    jl LBB73_41
    mov rax, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 80]
    movsx eax, byte ptr [rax + rcx]
    cmp eax, 57
    sete al
    mov byte ptr [rsp + 39], al
LBB73_41:
    mov al, byte ptr [rsp + 39]
    test al, 1
    jne LBB73_42
    jmp LBB73_43
LBB73_42:
    mov rax, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 80]
    mov byte ptr [rax + rcx], 48
    mov rax, qword ptr [rsp + 80]
    add rax, -1
    mov qword ptr [rsp + 80], rax
    jmp LBB73_39
LBB73_43:
    cmp qword ptr [rsp + 80], 0
    jl LBB73_45
    mov rax, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 80]
    movsx eax, byte ptr [rax + rcx]
    add eax, 1
    mov dl, al
    mov rax, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 80]
    mov byte ptr [rax + rcx], dl
    jmp LBB73_50
LBB73_45:
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rsp + 72], rax
LBB73_46:
    cmp qword ptr [rsp + 72], 0
    jl LBB73_49
    mov rax, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 72]
    mov dl, byte ptr [rax + rcx]
    mov rax, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 72]
    mov byte ptr [rax + rcx + 1], dl
    mov rax, qword ptr [rsp + 72]
    add rax, -1
    mov qword ptr [rsp + 72], rax
    jmp LBB73_46
LBB73_49:
    mov rax, qword ptr [rsp + 96]
    mov byte ptr [rax], 49
    mov rax, qword ptr [rsp + 88]
    add rax, 1
    mov qword ptr [rsp + 88], rax
LBB73_50:
    jmp LBB73_51
LBB73_51:
    mov edx, dword ptr [rsp + 196]
    xor eax, eax
    mov ecx, 1
    cmp edx, 0
    cmovne eax, ecx
    cdqe
    add rax, qword ptr [rsp + 88]
    add rax, qword ptr [rsp + 208]
    mov qword ptr [rsp + 64], rax
    mov rcx, qword ptr [rsp + 64]
    add rcx, 1
    call no_crt_alloc
    mov qword ptr [rsp + 56], rax
    mov qword ptr [rsp + 48], 0
    cmp dword ptr [rsp + 196], 0
    je LBB73_53
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 48]
    mov rdx, rcx
    add rdx, 1
    mov qword ptr [rsp + 48], rdx
    mov byte ptr [rax + rcx], 45
LBB73_53:
    mov r8, qword ptr [rsp + 88]
    mov rdx, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 56]
    add rcx, qword ptr [rsp + 48]
    call memcpy
    mov rax, qword ptr [rsp + 88]
    add rax, qword ptr [rsp + 48]
    mov qword ptr [rsp + 48], rax
    mov qword ptr [rsp + 40], 0
LBB73_54:
    mov rax, qword ptr [rsp + 40]
    cmp rax, qword ptr [rsp + 208]
    jge LBB73_57
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 48]
    mov rdx, rcx
    add rdx, 1
    mov qword ptr [rsp + 48], rdx
    mov byte ptr [rax + rcx], 48
    mov rax, qword ptr [rsp + 40]
    add rax, 1
    mov qword ptr [rsp + 40], rax
    jmp LBB73_54
LBB73_57:
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 48]
    mov byte ptr [rax + rcx], 0
    mov rdx, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 224]
    call runtime_bigint_from_dec
    mov rcx, qword ptr [rsp + 96]
    call no_crt_free
    mov rcx, qword ptr [rsp + 56]
    call no_crt_free
LBB73_58:
    add rsp, 248
    ret
round_bigint_negative ENDP

; round_int_negative
round_int_negative PROC
    sub rsp, 200
    mov qword ptr [rsp + 192], r8
    mov qword ptr [rsp + 184], rdx
    mov qword ptr [rsp + 176], rcx
    mov rax, 9223372036854775807
    mov qword ptr [rsp + 168], rax
    mov rax, -9223372036854775808
    mov qword ptr [rsp + 160], rax
    cmp qword ptr [rsp + 192], 0
    jl LBB72_2
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax], 0
    mov rcx, qword ptr [rsp + 184]
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax + 8], rcx
    jmp LBB72_38
LBB72_2:
    mov rax, -9223372036854775808
    cmp qword ptr [rsp + 192], rax
    jne LBB72_4
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax + 8], 0
    jmp LBB72_38
LBB72_4:
    xor eax, eax
    sub rax, qword ptr [rsp + 192]
    mov qword ptr [rsp + 152], rax
    cmp qword ptr [rsp + 152], 20
    jl LBB72_6
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax + 8], 0
    jmp LBB72_38
LBB72_6:
    cmp qword ptr [rsp + 152], 19
    jne LBB72_12
    mov rax, 5000000000000000000
    mov qword ptr [rsp + 144], rax
    mov rax, 5000000000000000000
    cmp qword ptr [rsp + 184], rax
    jg LBB72_9
    mov rax, -5000000000000000000
    cmp qword ptr [rsp + 184], rax
    jge LBB72_10
LBB72_9:
    mov rcx, qword ptr [rsp + 184]
    lea rdx, [rip + Lstr_0116]
    lea rax, [rip + Lstr_0117]
    cmp rcx, 0
    cmovl rdx, rax
    mov rcx, qword ptr [rsp + 176]
    call runtime_bigint_from_dec
    jmp LBB72_11
LBB72_10:
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax + 8], 0
LBB72_11:
    jmp LBB72_38
LBB72_12:
    mov qword ptr [rsp + 136], 1
    mov qword ptr [rsp + 128], 0
LBB72_13:
    mov rax, qword ptr [rsp + 128]
    cmp rax, qword ptr [rsp + 152]
    jge LBB72_16
    imul rax, qword ptr [rsp + 136], 10
    mov qword ptr [rsp + 136], rax
    mov rax, qword ptr [rsp + 128]
    add rax, 1
    mov qword ptr [rsp + 128], rax
    jmp LBB72_13
LBB72_16:
    mov rax, qword ptr [rsp + 184]
    cqo
    idiv qword ptr [rsp + 136]
    mov qword ptr [rsp + 120], rax
    mov rax, qword ptr [rsp + 184]
    cqo
    idiv qword ptr [rsp + 136]
    mov qword ptr [rsp + 112], rdx
    cmp qword ptr [rsp + 112], 0
    jge LBB72_18
    mov rax, qword ptr [rsp + 120]
    sub rax, 1
    mov qword ptr [rsp + 120], rax
    mov rax, qword ptr [rsp + 136]
    add rax, qword ptr [rsp + 112]
    mov qword ptr [rsp + 112], rax
LBB72_18:
    mov rax, qword ptr [rsp + 136]
    mov ecx, 2
    cqo
    idiv rcx
    mov qword ptr [rsp + 104], rax
    mov rax, qword ptr [rsp + 112]
    cmp rax, qword ptr [rsp + 104]
    jle LBB72_20
    mov rax, qword ptr [rsp + 120]
    add rax, 1
    mov qword ptr [rsp + 96], rax
    jmp LBB72_27
LBB72_20:
    mov rax, qword ptr [rsp + 112]
    cmp rax, qword ptr [rsp + 104]
    jge LBB72_22
    mov rax, qword ptr [rsp + 120]
    mov qword ptr [rsp + 96], rax
    jmp LBB72_26
LBB72_22:
    mov rax, qword ptr [rsp + 120]
    mov ecx, 2
    cqo
    idiv rcx
    cmp rdx, 0
    jne LBB72_24
    mov rax, qword ptr [rsp + 120]
    mov qword ptr [rsp + 48], rax
    jmp LBB72_25
LBB72_24:
    mov rax, qword ptr [rsp + 120]
    add rax, 1
    mov qword ptr [rsp + 48], rax
LBB72_25:
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rsp + 96], rax
LBB72_26:
    jmp LBB72_27
LBB72_27:
    mov dword ptr [rsp + 92], 0
    mov qword ptr [rsp + 80], 0
    cmp qword ptr [rsp + 96], 0
    jle LBB72_30
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rsp + 40], rax
    mov rax, 9223372036854775807
    cqo
    idiv qword ptr [rsp + 136]
    mov rcx, rax
    mov rax, qword ptr [rsp + 40]
    cmp rax, rcx
    jle LBB72_30
    mov dword ptr [rsp + 92], 1
    jmp LBB72_35
LBB72_30:
    cmp qword ptr [rsp + 96], 0
    jge LBB72_33
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rsp + 32], rax
    mov rax, -9223372036854775808
    cqo
    idiv qword ptr [rsp + 136]
    mov rcx, rax
    mov rax, qword ptr [rsp + 32]
    cmp rax, rcx
    jge LBB72_33
    mov dword ptr [rsp + 92], 1
    jmp LBB72_34
LBB72_33:
    mov rax, qword ptr [rsp + 96]
    imul rax, qword ptr [rsp + 136]
    mov qword ptr [rsp + 80], rax
LBB72_34:
    jmp LBB72_35
LBB72_35:
    cmp dword ptr [rsp + 92], 0
    jne LBB72_37
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax], 0
    mov rcx, qword ptr [rsp + 80]
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax + 8], rcx
    jmp LBB72_38
LBB72_37:
    mov rcx, qword ptr [rsp + 96]
    call make_big_i64
    mov qword ptr [rsp + 72], rax
    mov rcx, qword ptr [rsp + 136]
    call make_big_i64
    mov qword ptr [rsp + 64], rax
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 56], rax
    mov rcx, qword ptr [rsp + 56]
    call bi_init
    mov r8, qword ptr [rsp + 64]
    mov rdx, qword ptr [rsp + 72]
    mov rcx, qword ptr [rsp + 56]
    call bi_mul
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rax + 8]
    call no_crt_free
    mov rcx, qword ptr [rsp + 72]
    call no_crt_free
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rax + 8]
    call no_crt_free
    mov rcx, qword ptr [rsp + 64]
    call no_crt_free
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax], 13
    mov rcx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax + 8], rcx
LBB72_38:
    add rsp, 200
    ret
round_int_negative ENDP

; run_class_bodies
run_class_bodies PROC
    sub rsp, 104
    mov dword ptr [rsp + 100], r8d
    mov qword ptr [rsp + 88], rdx
    mov qword ptr [rsp + 80], rcx
    cmp qword ptr [rsp + 80], 0
    je LBB235_2
    cmp dword ptr [rsp + 100], 16
    jle LBB235_3
LBB235_2:
    jmp LBB235_13
LBB235_3:
    mov dword ptr [rsp + 76], 0
LBB235_4:
    mov eax, dword ptr [rsp + 76]
    mov rcx, qword ptr [rsp + 80]
    cmp eax, dword ptr [rcx + 24]
    jge LBB235_7
    mov r8d, dword ptr [rsp + 100]
    add r8d, 1
    mov rdx, qword ptr [rsp + 88]
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 16]
    movsxd rcx, dword ptr [rsp + 76]
    mov rcx, qword ptr [rax + 8*rcx]
    call run_class_bodies
    mov eax, dword ptr [rsp + 76]
    add eax, 1
    mov dword ptr [rsp + 76], eax
    jmp LBB235_4
LBB235_7:
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 64], rax
LBB235_8:
    cmp qword ptr [rsp + 64], 0
    je LBB235_13
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rax]
    lea rdx, [rip + Lstr_0188]
    call my_strcmp
    cmp eax, 0
    jne LBB235_11
    mov r8, qword ptr [rsp + 88]
    mov rdx, qword ptr [rsp + 64]
    lea rcx, [rsp + 48]
    xor eax, eax
    mov r9d, eax
    xor eax, eax
    mov dword ptr [rsp + 32], 0
    mov qword ptr [rsp + 40], 0
    call invoke_method
LBB235_11:
    jmp LBB235_12
LBB235_12:
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 40]
    mov qword ptr [rsp + 64], rax
    jmp LBB235_8
LBB235_13:
    add rsp, 104
    ret
run_class_bodies ENDP

; runtime_add
runtime_add PROC
    sub rsp, 232
    mov qword ptr [rsp + 224], r8
    mov qword ptr [rsp + 216], rdx
    mov qword ptr [rsp + 208], rcx
    mov rcx, qword ptr [rsp + 216]
    call deref_ptr
    mov qword ptr [rsp + 216], rax
    mov rcx, qword ptr [rsp + 224]
    call deref_ptr
    mov qword ptr [rsp + 224], rax
    mov rdx, qword ptr [rsp + 224]
    mov rcx, qword ptr [rsp + 216]
    call reject_unknown
    mov rcx, qword ptr [rsp + 216]
    mov al, 1
    cmp qword ptr [rcx], 21
    mov byte ptr [rsp + 47], al
    je LBB32_2
    mov rax, qword ptr [rsp + 224]
    cmp qword ptr [rax], 21
    sete al
    mov byte ptr [rsp + 47], al
LBB32_2:
    mov al, byte ptr [rsp + 47]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 204], eax
    mov rcx, qword ptr [rsp + 216]
    mov al, 1
    cmp qword ptr [rcx], 22
    mov byte ptr [rsp + 46], al
    je LBB32_4
    mov rax, qword ptr [rsp + 224]
    cmp qword ptr [rax], 22
    sete al
    mov byte ptr [rsp + 46], al
LBB32_4:
    mov al, byte ptr [rsp + 46]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 200], eax
    mov rax, qword ptr [rsp + 216]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 184], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 192], rax
    mov rax, qword ptr [rsp + 224]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 168], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 176], rax
    cmp qword ptr [rsp + 184], 19
    je LBB32_8
    cmp qword ptr [rsp + 184], 20
    je LBB32_8
    cmp qword ptr [rsp + 184], 22
    jne LBB32_9
LBB32_8:
    mov qword ptr [rsp + 184], 0
    jmp LBB32_12
LBB32_9:
    cmp qword ptr [rsp + 184], 21
    jne LBB32_11
    mov qword ptr [rsp + 184], 1
LBB32_11:
    jmp LBB32_12
LBB32_12:
    jmp LBB32_13
LBB32_13:
    jmp LBB32_14
LBB32_14:
    cmp qword ptr [rsp + 168], 19
    je LBB32_17
    cmp qword ptr [rsp + 168], 20
    je LBB32_17
    cmp qword ptr [rsp + 168], 22
    jne LBB32_18
LBB32_17:
    mov qword ptr [rsp + 168], 0
    jmp LBB32_21
LBB32_18:
    cmp qword ptr [rsp + 168], 21
    jne LBB32_20
    mov qword ptr [rsp + 168], 1
LBB32_20:
    jmp LBB32_21
LBB32_21:
    jmp LBB32_22
LBB32_22:
    lea rax, [rsp + 184]
    mov qword ptr [rsp + 216], rax
    lea rax, [rsp + 168]
    mov qword ptr [rsp + 224], rax
    mov rax, qword ptr [rsp + 216]
    cmp qword ptr [rax], 1
    je LBB32_24
    mov rax, qword ptr [rsp + 224]
    cmp qword ptr [rax], 1
    jne LBB32_25
LBB32_24:
    mov edx, dword ptr [rsp + 204]
    mov eax, 1
    mov ecx, 21
    cmp edx, 0
    cmovne eax, ecx
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 208]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 216]
    call val_double
    movsd qword ptr [rsp + 32], xmm0
    mov rcx, qword ptr [rsp + 224]
    call val_double
    movaps xmm1, xmm0
    movsd xmm0, qword ptr [rsp + 32]
    addsd xmm0, xmm1
    mov rax, qword ptr [rsp + 208]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB32_50
LBB32_25:
    mov rax, qword ptr [rsp + 216]
    cmp qword ptr [rax], 0
    jne LBB32_28
    mov rax, qword ptr [rsp + 224]
    cmp qword ptr [rax], 0
    jne LBB32_28
    mov rax, qword ptr [rsp + 208]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 216]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 224]
    add rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 208]
    mov qword ptr [rax + 8], rcx
    mov edx, dword ptr [rsp + 200]
    mov rcx, qword ptr [rsp + 208]
    call i32_finish
    jmp LBB32_50
LBB32_28:
    mov rax, qword ptr [rsp + 216]
    cmp qword ptr [rax], 2
    jne LBB32_33
    mov rax, qword ptr [rsp + 224]
    cmp qword ptr [rax], 2
    jne LBB32_33
    mov rax, qword ptr [rsp + 216]
    mov rcx, qword ptr [rax + 8]
    call my_strlen
    mov qword ptr [rsp + 160], rax
    mov rax, qword ptr [rsp + 224]
    mov rcx, qword ptr [rax + 8]
    call my_strlen
    mov qword ptr [rsp + 152], rax
    mov rcx, qword ptr [rsp + 160]
    add rcx, qword ptr [rsp + 152]
    add rcx, 1
    call no_crt_alloc
    mov qword ptr [rsp + 144], rax
    cmp qword ptr [rsp + 144], 0
    jne LBB32_32
    mov rax, qword ptr [rsp + 208]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 208]
    mov qword ptr [rax + 8], 0
    jmp LBB32_50
LBB32_32:
    mov r8, qword ptr [rsp + 160]
    mov rax, qword ptr [rsp + 216]
    mov rdx, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 144]
    call memcpy
    mov r8, qword ptr [rsp + 152]
    mov rax, qword ptr [rsp + 224]
    mov rdx, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 144]
    add rcx, qword ptr [rsp + 160]
    call memcpy
    mov rax, qword ptr [rsp + 144]
    mov rcx, qword ptr [rsp + 160]
    add rcx, qword ptr [rsp + 152]
    mov byte ptr [rax + rcx], 0
    mov rax, qword ptr [rsp + 208]
    mov qword ptr [rax], 2
    mov rcx, qword ptr [rsp + 144]
    mov rax, qword ptr [rsp + 208]
    mov qword ptr [rax + 8], rcx
    jmp LBB32_50
LBB32_33:
    mov rax, qword ptr [rsp + 216]
    cmp qword ptr [rax], 5
    jne LBB32_35
    mov rax, qword ptr [rsp + 224]
    cmp qword ptr [rax], 5
    je LBB32_37
LBB32_35:
    mov rax, qword ptr [rsp + 216]
    cmp qword ptr [rax], 14
    jne LBB32_46
    mov rax, qword ptr [rsp + 224]
    cmp qword ptr [rax], 14
    jne LBB32_46
LBB32_37:
    mov rax, qword ptr [rsp + 216]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 136], rax
    mov rax, qword ptr [rsp + 224]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 128], rax
    call list_new
    mov qword ptr [rsp + 120], rax
    mov qword ptr [rsp + 112], 0
LBB32_38:
    mov rax, qword ptr [rsp + 112]
    mov rcx, qword ptr [rsp + 136]
    cmp rax, qword ptr [rcx]
    jge LBB32_41
    mov rax, qword ptr [rsp + 136]
    mov rdx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 112]
    shl rax, 4
    add rdx, rax
    lea rcx, [rsp + 96]
    call value_clone
    mov rcx, qword ptr [rsp + 120]
    lea rdx, [rsp + 96]
    call list_push_raw
    mov rax, qword ptr [rsp + 112]
    add rax, 1
    mov qword ptr [rsp + 112], rax
    jmp LBB32_38
LBB32_41:
    mov qword ptr [rsp + 88], 0
LBB32_42:
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 128]
    cmp rax, qword ptr [rcx]
    jge LBB32_45
    mov rax, qword ptr [rsp + 128]
    mov rdx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 88]
    shl rax, 4
    add rdx, rax
    lea rcx, [rsp + 72]
    call value_clone
    mov rcx, qword ptr [rsp + 120]
    lea rdx, [rsp + 72]
    call list_push_raw
    mov rax, qword ptr [rsp + 88]
    add rax, 1
    mov qword ptr [rsp + 88], rax
    jmp LBB32_42
LBB32_45:
    mov rax, qword ptr [rsp + 216]
    mov rcx, qword ptr [rax]
    mov rax, qword ptr [rsp + 208]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 120]
    mov rax, qword ptr [rsp + 208]
    mov qword ptr [rax + 8], rcx
    jmp LBB32_50
LBB32_46:
    mov rax, qword ptr [rsp + 216]
    cmp qword ptr [rax], 13
    je LBB32_48
    mov rax, qword ptr [rsp + 224]
    cmp qword ptr [rax], 13
    jne LBB32_49
LBB32_48:
    mov rcx, qword ptr [rsp + 216]
    call make_big_from_val
    mov qword ptr [rsp + 64], rax
    mov rcx, qword ptr [rsp + 224]
    call make_big_from_val
    mov qword ptr [rsp + 56], rax
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 48], rax
    mov rcx, qword ptr [rsp + 48]
    call bi_init
    mov r8, qword ptr [rsp + 56]
    mov rdx, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 48]
    call bi_add
    mov rax, qword ptr [rsp + 208]
    mov qword ptr [rax], 13
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 208]
    mov qword ptr [rax + 8], rcx
    jmp LBB32_50
LBB32_49:
    mov rax, qword ptr [rsp + 208]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 208]
    mov qword ptr [rax + 8], 0
LBB32_50:
    add rsp, 232
    ret
runtime_add ENDP

; runtime_base_view
runtime_base_view PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], r8
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 11
    je LBB170_2
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], 0
    jmp LBB170_6
LBB170_2:
    mov rcx, qword ptr [rsp + 64]
    call get_var
    mov qword ptr [rsp + 40], rax
    cmp qword ptr [rsp + 40], 0
    je LBB170_5
    mov rax, qword ptr [rsp + 40]
    cmp qword ptr [rax], 10
    jne LBB170_5
    mov ecx, 16
    call no_crt_alloc
    mov qword ptr [rsp + 32], rax
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], rcx
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], 17
    mov rcx, qword ptr [rsp + 32]
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], rcx
    jmp LBB170_6
LBB170_5:
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], 0
LBB170_6:
    add rsp, 72
    ret
runtime_base_view ENDP

; runtime_bigint_from_dec
runtime_bigint_from_dec PROC
    sub rsp, 104
    mov qword ptr [rsp + 96], rdx
    mov qword ptr [rsp + 88], rcx
    mov dword ptr [rsp + 84], 0
    mov rax, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax]
    cmp eax, 45
    jne LBB17_2
    mov dword ptr [rsp + 84], 1
    mov rax, qword ptr [rsp + 96]
    add rax, 1
    mov qword ptr [rsp + 96], rax
LBB17_2:
    xor eax, eax
    mov ecx, eax
    call make_big_i64
    mov qword ptr [rsp + 72], rax
    mov ecx, 10
    call make_big_i64
    mov qword ptr [rsp + 64], rax
LBB17_3:
    mov rax, qword ptr [rsp + 96]
    cmp byte ptr [rax], 0
    je LBB17_8
    mov rax, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax]
    sub eax, 48
    mov dword ptr [rsp + 60], eax
    cmp dword ptr [rsp + 60], 0
    jl LBB17_6
    cmp dword ptr [rsp + 60], 9
    jle LBB17_7
LBB17_6:
    mov rax, qword ptr [rsp + 96]
    add rax, 1
    mov qword ptr [rsp + 96], rax
    jmp LBB17_3
LBB17_7:
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 48], rax
    mov rcx, qword ptr [rsp + 48]
    call bi_init
    mov r8, qword ptr [rsp + 64]
    mov rdx, qword ptr [rsp + 72]
    mov rcx, qword ptr [rsp + 48]
    call bi_mul
    movsxd rcx, dword ptr [rsp + 60]
    call make_big_i64
    mov qword ptr [rsp + 40], rax
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 32], rax
    mov rcx, qword ptr [rsp + 32]
    call bi_init
    mov r8, qword ptr [rsp + 40]
    mov rdx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 32]
    call bi_add
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rsp + 72], rax
    mov rax, qword ptr [rsp + 96]
    add rax, 1
    mov qword ptr [rsp + 96], rax
    jmp LBB17_3
LBB17_8:
    cmp dword ptr [rsp + 84], 0
    je LBB17_11
    mov rax, qword ptr [rsp + 72]
    cmp qword ptr [rax + 16], 0
    jbe LBB17_11
    mov rax, qword ptr [rsp + 72]
    mov dword ptr [rax], -1
LBB17_11:
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rax], 13
    mov rcx, qword ptr [rsp + 72]
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rax + 8], rcx
    add rsp, 104
    ret
runtime_bigint_from_dec ENDP

; runtime_bool
runtime_bool PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 40], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], 19
    lea rcx, [rsp + 40]
    call runtime_truthy
    mov rcx, rax
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
    add rsp, 72
    ret
runtime_bool ENDP

; runtime_buffer_address
runtime_buffer_address PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    cmp qword ptr [rsp + 64], 0
    je LBB190_3
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 25
    jne LBB190_3
    mov rdx, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 56]
    call runtime_struct_address
    jmp LBB190_14
LBB190_3:
    cmp qword ptr [rsp + 64], 0
    je LBB190_9
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 2
    jne LBB190_9
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax + 8], 0
    je LBB190_7
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    jmp LBB190_8
LBB190_7:
    lea rax, [rip + Lstr_0001]
    mov qword ptr [rsp + 48], rax
    jmp LBB190_8
LBB190_8:
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
    jmp LBB190_14
LBB190_9:
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], 0
    cmp qword ptr [rsp + 64], 0
    je LBB190_12
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 24
    jne LBB190_12
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 40], rax
    jmp LBB190_13
LBB190_12:
    xor eax, eax
    mov qword ptr [rsp + 40], rax
    jmp LBB190_13
LBB190_13:
    mov rcx, qword ptr [rsp + 40]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
LBB190_14:
    add rsp, 72
    ret
runtime_buffer_address ENDP

; runtime_builtin_call
runtime_builtin_call PROC
    sub rsp, 920
    mov qword ptr [rsp + 912], r9
    mov qword ptr [rsp + 904], r8
    mov qword ptr [rsp + 896], rdx
    mov qword ptr [rsp + 888], rcx
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], 0
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0058]
    call my_strcmp
    cmp eax, 0
    jne LBB59_8
    cmp qword ptr [rsp + 912], 1
    jl LBB59_4
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 2
    jne LBB59_4
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax + 8]
    call my_strlen
    mov rdx, rax
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax + 8]
    call write_str
LBB59_4:
    mov ecx, 4096
    call no_crt_alloc
    mov qword ptr [rsp + 880], rax
    mov qword ptr [rsp + 872], 0
    mov rcx, qword ptr [rsp + 880]
    mov edx, 4095
    lea r8, [rsp + 872]
    call pcrn_os_input_line
    mov dword ptr [rsp + 868], eax
    mov rax, qword ptr [rsp + 872]
    mov dword ptr [rsp + 864], eax
    cmp dword ptr [rsp + 864], 0
    je LBB59_7
    cmp dword ptr [rsp + 868], 0
    jne LBB59_7
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], 0
    jmp LBB59_345
LBB59_7:
    mov rax, qword ptr [rsp + 880]
    movsxd rcx, dword ptr [rsp + 868]
    mov byte ptr [rax + rcx], 0
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 2
    mov rcx, qword ptr [rsp + 880]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_345
LBB59_8:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0070]
    call my_strcmp
    cmp eax, 0
    jne LBB59_10
    mov rax, qword ptr [rsp + 912]
    mov r8d, eax
    mov rdx, qword ptr [rsp + 904]
    mov rcx, qword ptr [rsp + 888]
    xor r9d, r9d
    call builtin_write
    jmp LBB59_345
LBB59_10:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0079]
    call my_strcmp
    cmp eax, 0
    jne LBB59_12
    mov rax, qword ptr [rsp + 912]
    mov r8d, eax
    mov rdx, qword ptr [rsp + 904]
    mov rcx, qword ptr [rsp + 888]
    mov r9d, 1
    call builtin_write
    lea rcx, [rip + Lstr_0004]
    mov edx, 1
    call write_str_err
    jmp LBB59_345
LBB59_12:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0073]
    call my_strcmp
    cmp eax, 0
    jne LBB59_16
    cmp qword ptr [rsp + 912], 0
    je LBB59_15
    mov rax, qword ptr [rsp + 904]
    mov rdx, qword ptr [rax]
    mov rcx, qword ptr [rsp + 888]
    call runtime_float
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 21
LBB59_15:
    jmp LBB59_345
LBB59_16:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0028]
    call my_strcmp
    cmp eax, 0
    jne LBB59_20
    cmp qword ptr [rsp + 912], 0
    je LBB59_19
    mov rax, qword ptr [rsp + 904]
    mov rdx, qword ptr [rax]
    mov rcx, qword ptr [rsp + 888]
    call runtime_to_i64
LBB59_19:
    jmp LBB59_345
LBB59_20:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0029]
    call my_strcmp
    cmp eax, 0
    jne LBB59_24
    cmp qword ptr [rsp + 912], 0
    je LBB59_23
    mov rax, qword ptr [rsp + 904]
    mov rdx, qword ptr [rax]
    mov rcx, qword ptr [rsp + 888]
    call runtime_to_i32
LBB59_23:
    jmp LBB59_345
LBB59_24:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0025]
    call my_strcmp
    cmp eax, 0
    jne LBB59_28
    cmp qword ptr [rsp + 912], 0
    je LBB59_27
    mov rax, qword ptr [rsp + 904]
    mov rdx, qword ptr [rax]
    mov rcx, qword ptr [rsp + 888]
    call runtime_to_bi
LBB59_27:
    jmp LBB59_345
LBB59_28:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0047]
    call my_strcmp
    cmp eax, 0
    jne LBB59_33
    cmp qword ptr [rsp + 912], 0
    je LBB59_31
    mov rax, qword ptr [rsp + 904]
    mov rdx, qword ptr [rax]
    mov rcx, qword ptr [rsp + 888]
    call builtin_list
    jmp LBB59_32
LBB59_31:
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 5
    call list_new
    mov rcx, rax
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
LBB59_32:
    jmp LBB59_345
LBB59_33:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0071]
    call my_strcmp
    cmp eax, 0
    jne LBB59_38
    cmp qword ptr [rsp + 912], 0
    je LBB59_36
    mov rax, qword ptr [rsp + 904]
    mov rdx, qword ptr [rax]
    lea rcx, [rsp + 848]
    call builtin_list
    mov rcx, qword ptr [rsp + 888]
    lea rdx, [rsp + 848]
    call runtime_to_tuple
    jmp LBB59_37
LBB59_36:
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 14
    call list_new
    mov rcx, rax
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
LBB59_37:
    jmp LBB59_345
LBB59_38:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0042]
    call my_strcmp
    cmp eax, 0
    jne LBB59_60
    cmp qword ptr [rsp + 912], 0
    jne LBB59_41
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 6
    call dict_new
    mov rcx, rax
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_345
LBB59_41:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 840], rax
    mov rax, qword ptr [rsp + 840]
    cmp qword ptr [rax], 6
    jne LBB59_47
    call dict_new
    mov qword ptr [rsp + 832], rax
    mov rax, qword ptr [rsp + 840]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 824], rax
    mov rax, qword ptr [rsp + 824]
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 816], rax
LBB59_43:
    cmp qword ptr [rsp + 816], 0
    je LBB59_46
    mov rax, qword ptr [rsp + 816]
    mov rdx, qword ptr [rsp + 816]
    mov rcx, qword ptr [rsp + 832]
    mov r8, qword ptr [rdx]
    mov qword ptr [rsp + 800], r8
    mov rdx, qword ptr [rdx + 8]
    mov qword ptr [rsp + 808], rdx
    mov rdx, qword ptr [rax + 16]
    mov qword ptr [rsp + 784], rdx
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 792], rax
    lea rdx, [rsp + 800]
    lea r8, [rsp + 784]
    call dict_put_raw
    mov rax, qword ptr [rsp + 816]
    mov rax, qword ptr [rax + 40]
    mov qword ptr [rsp + 816], rax
    jmp LBB59_43
LBB59_46:
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 6
    mov rcx, qword ptr [rsp + 832]
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_345
LBB59_47:
    mov rax, qword ptr [rsp + 840]
    cmp qword ptr [rax], 5
    je LBB59_49
    mov rax, qword ptr [rsp + 840]
    cmp qword ptr [rax], 14
    jne LBB59_59
LBB59_49:
    call dict_new
    mov qword ptr [rsp + 776], rax
    mov rax, qword ptr [rsp + 840]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 768], rax
    mov qword ptr [rsp + 760], 0
LBB59_50:
    mov rax, qword ptr [rsp + 760]
    mov rcx, qword ptr [rsp + 768]
    cmp rax, qword ptr [rcx]
    jge LBB59_58
    mov rax, qword ptr [rsp + 768]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 760]
    shl rcx, 4
    add rax, rcx
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 744], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 752], rax
    cmp qword ptr [rsp + 744], 5
    je LBB59_54
    cmp qword ptr [rsp + 744], 14
    je LBB59_54
    jmp LBB59_57
LBB59_54:
    mov rax, qword ptr [rsp + 752]
    mov qword ptr [rsp + 736], rax
    mov rax, qword ptr [rsp + 736]
    cmp qword ptr [rax], 2
    jl LBB59_56
    mov rax, qword ptr [rsp + 736]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 736]
    mov rdx, qword ptr [rcx + 16]
    mov rcx, qword ptr [rsp + 776]
    mov r8, qword ptr [rdx]
    mov qword ptr [rsp + 720], r8
    mov rdx, qword ptr [rdx + 8]
    mov qword ptr [rsp + 728], rdx
    mov rdx, qword ptr [rax + 16]
    mov qword ptr [rsp + 704], rdx
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 712], rax
    lea rdx, [rsp + 720]
    lea r8, [rsp + 704]
    call dict_put_raw
LBB59_56:
    jmp LBB59_57
LBB59_57:
    mov rax, qword ptr [rsp + 760]
    add rax, 1
    mov qword ptr [rsp + 760], rax
    jmp LBB59_50
LBB59_58:
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 6
    mov rcx, qword ptr [rsp + 776]
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_345
LBB59_59:
    lea rcx, [rip + Lstr_0125]
    call runtime_raise_error
    jmp LBB59_345
LBB59_60:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0062]
    call my_strcmp
    cmp eax, 0
    jne LBB59_106
    cmp qword ptr [rsp + 912], 3
    jl LBB59_106
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 2
    jne LBB59_87
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax + 8]
    call utf8_len
    mov qword ptr [rsp + 696], rax
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 0
    jne LBB59_65
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 152], rax
    jmp LBB59_66
LBB59_65:
    xor eax, eax
    mov qword ptr [rsp + 152], rax
    jmp LBB59_66
LBB59_66:
    mov rax, qword ptr [rsp + 152]
    mov qword ptr [rsp + 688], rax
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 16]
    cmp qword ptr [rax], 0
    jne LBB59_68
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 16]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 144], rax
    jmp LBB59_69
LBB59_68:
    mov rax, qword ptr [rsp + 696]
    mov qword ptr [rsp + 144], rax
LBB59_69:
    mov rax, qword ptr [rsp + 144]
    mov qword ptr [rsp + 680], rax
    cmp qword ptr [rsp + 688], 0
    jge LBB59_71
    mov rax, qword ptr [rsp + 696]
    add rax, qword ptr [rsp + 688]
    mov qword ptr [rsp + 688], rax
LBB59_71:
    cmp qword ptr [rsp + 680], 0
    jge LBB59_73
    mov rax, qword ptr [rsp + 696]
    add rax, qword ptr [rsp + 680]
    mov qword ptr [rsp + 680], rax
LBB59_73:
    cmp qword ptr [rsp + 688], 0
    jge LBB59_75
    mov qword ptr [rsp + 688], 0
LBB59_75:
    mov rax, qword ptr [rsp + 680]
    cmp rax, qword ptr [rsp + 696]
    jle LBB59_77
    mov rax, qword ptr [rsp + 696]
    mov qword ptr [rsp + 680], rax
LBB59_77:
    mov rax, qword ptr [rsp + 680]
    cmp rax, qword ptr [rsp + 688]
    jge LBB59_79
    mov rax, qword ptr [rsp + 688]
    mov qword ptr [rsp + 680], rax
LBB59_79:
    mov rdx, qword ptr [rsp + 688]
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax + 8]
    call utf8_at
    mov qword ptr [rsp + 672], rax
    mov rdx, qword ptr [rsp + 680]
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax + 8]
    call utf8_at
    mov qword ptr [rsp + 664], rax
    cmp qword ptr [rsp + 672], 0
    je LBB59_82
    cmp qword ptr [rsp + 664], 0
    je LBB59_82
    mov rax, qword ptr [rsp + 664]
    mov rcx, qword ptr [rsp + 672]
    sub rax, rcx
    mov qword ptr [rsp + 136], rax
    jmp LBB59_83
LBB59_82:
    xor eax, eax
    mov qword ptr [rsp + 136], rax
    jmp LBB59_83
LBB59_83:
    mov rax, qword ptr [rsp + 136]
    mov qword ptr [rsp + 656], rax
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 2
    mov rax, qword ptr [rsp + 656]
    mov dword ptr [rsp + 132], eax
    cmp qword ptr [rsp + 672], 0
    je LBB59_85
    mov rax, qword ptr [rsp + 672]
    mov qword ptr [rsp + 120], rax
    jmp LBB59_86
LBB59_85:
    lea rax, [rip + Lstr_0001]
    mov qword ptr [rsp + 120], rax
    jmp LBB59_86
LBB59_86:
    mov edx, dword ptr [rsp + 132]
    mov rcx, qword ptr [rsp + 120]
    call utf8_substr
    mov rcx, rax
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_345
LBB59_87:
    mov rax, qword ptr [rsp + 904]
    mov rdx, qword ptr [rax]
    mov rcx, qword ptr [rsp + 888]
    call builtin_list
    mov rax, qword ptr [rsp + 888]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 648], rax
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 0
    jne LBB59_89
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 112], rax
    jmp LBB59_90
LBB59_89:
    xor eax, eax
    mov qword ptr [rsp + 112], rax
    jmp LBB59_90
LBB59_90:
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rsp + 640], rax
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 16]
    cmp qword ptr [rax], 0
    jne LBB59_92
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 16]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 104], rax
    jmp LBB59_93
LBB59_92:
    mov rax, qword ptr [rsp + 648]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 104], rax
LBB59_93:
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rsp + 632], rax
    cmp qword ptr [rsp + 640], 0
    jge LBB59_95
    mov rax, qword ptr [rsp + 648]
    mov rax, qword ptr [rax]
    add rax, qword ptr [rsp + 640]
    mov qword ptr [rsp + 640], rax
LBB59_95:
    cmp qword ptr [rsp + 632], 0
    jge LBB59_97
    mov rax, qword ptr [rsp + 648]
    mov rax, qword ptr [rax]
    add rax, qword ptr [rsp + 632]
    mov qword ptr [rsp + 632], rax
LBB59_97:
    cmp qword ptr [rsp + 640], 0
    jge LBB59_99
    mov qword ptr [rsp + 640], 0
LBB59_99:
    mov rax, qword ptr [rsp + 632]
    mov rcx, qword ptr [rsp + 648]
    cmp rax, qword ptr [rcx]
    jle LBB59_101
    mov rax, qword ptr [rsp + 648]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 632], rax
LBB59_101:
    call list_new
    mov qword ptr [rsp + 624], rax
    mov rax, qword ptr [rsp + 640]
    mov qword ptr [rsp + 616], rax
LBB59_102:
    mov rax, qword ptr [rsp + 616]
    cmp rax, qword ptr [rsp + 632]
    jge LBB59_105
    mov rax, qword ptr [rsp + 648]
    mov rdx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 616]
    shl rax, 4
    add rdx, rax
    lea rcx, [rsp + 600]
    call value_clone
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rsp + 600]
    call list_push_raw
    mov rax, qword ptr [rsp + 616]
    add rax, 1
    mov qword ptr [rsp + 616], rax
    jmp LBB59_102
LBB59_105:
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 5
    mov rcx, qword ptr [rsp + 624]
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_345
LBB59_106:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0026]
    call my_strcmp
    cmp eax, 0
    jne LBB59_120
    cmp qword ptr [rsp + 912], 1
    jl LBB59_120
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 0
    jne LBB59_113
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax + 8], 0
    jge LBB59_111
    mov rax, qword ptr [rsp + 904]
    mov rcx, qword ptr [rax]
    xor eax, eax
    sub rax, qword ptr [rcx + 8]
    mov qword ptr [rsp + 96], rax
    jmp LBB59_112
LBB59_111:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 96], rax
LBB59_112:
    mov rcx, qword ptr [rsp + 96]
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_119
LBB59_113:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 1
    jne LBB59_118
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 1
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    xorps xmm0, xmm0
    ucomisd xmm0, qword ptr [rax + 8]
    jbe LBB59_116
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    movsd xmm0, qword ptr [rax + 8]
    movq rax, xmm0
    mov rcx, -9223372036854775808
    xor rax, rcx
    movq xmm0, rax
    movsd qword ptr [rsp + 88], xmm0
    jmp LBB59_117
LBB59_116:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    movsd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 88], xmm0
LBB59_117:
    movsd xmm0, qword ptr [rsp + 88]
    mov rax, qword ptr [rsp + 888]
    movsd qword ptr [rax + 8], xmm0
LBB59_118:
    jmp LBB59_119
LBB59_119:
    jmp LBB59_345
LBB59_120:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0037]
    call my_strcmp
    cmp eax, 0
    je LBB59_122
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0035]
    call my_strcmp
    cmp eax, 0
    jne LBB59_150
LBB59_122:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0037]
    call my_strcmp
    cmp eax, 0
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 596], eax
    mov rax, qword ptr [rsp + 904]
    mov qword ptr [rsp + 584], rax
    mov rax, qword ptr [rsp + 912]
    mov qword ptr [rsp + 576], rax
    mov qword ptr [rsp + 568], 0
    cmp qword ptr [rsp + 912], 1
    jne LBB59_126
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 5
    je LBB59_125
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 14
    jne LBB59_126
LBB59_125:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 568], rax
    mov rax, qword ptr [rsp + 568]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 576], rax
    jmp LBB59_132
LBB59_126:
    cmp qword ptr [rsp + 912], 1
    jne LBB59_131
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 27
    je LBB59_130
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 11
    je LBB59_130
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 24
    jne LBB59_131
LBB59_130:
    mov rax, qword ptr [rsp + 904]
    mov rdx, qword ptr [rax]
    lea rcx, [rsp + 552]
    call collect_iterable
    mov rax, qword ptr [rsp + 560]
    mov qword ptr [rsp + 568], rax
    mov rax, qword ptr [rsp + 568]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 576], rax
LBB59_131:
    jmp LBB59_132
LBB59_132:
    cmp qword ptr [rsp + 576], 0
    jg LBB59_134
    jmp LBB59_345
LBB59_134:
    cmp qword ptr [rsp + 568], 0
    je LBB59_136
    mov rax, qword ptr [rsp + 568]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 536], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 544], rax
    jmp LBB59_137
LBB59_136:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 536], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 544], rax
LBB59_137:
    mov qword ptr [rsp + 528], 1
LBB59_138:
    mov rax, qword ptr [rsp + 528]
    cmp rax, qword ptr [rsp + 576]
    jge LBB59_149
    cmp qword ptr [rsp + 568], 0
    je LBB59_141
    mov rax, qword ptr [rsp + 568]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 528]
    shl rcx, 4
    add rax, rcx
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 512], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 520], rax
    jmp LBB59_142
LBB59_141:
    mov rax, qword ptr [rsp + 904]
    mov rcx, qword ptr [rsp + 528]
    mov rax, qword ptr [rax + 8*rcx]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 512], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 520], rax
LBB59_142:
    lea rcx, [rsp + 496]
    lea rdx, [rsp + 512]
    lea r8, [rsp + 536]
    call runtime_lt
    cmp dword ptr [rsp + 596], 0
    je LBB59_144
    cmp qword ptr [rsp + 504], 0
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 84], eax
    jmp LBB59_145
LBB59_144:
    cmp qword ptr [rsp + 504], 0
    setne al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 84], eax
LBB59_145:
    mov eax, dword ptr [rsp + 84]
    mov dword ptr [rsp + 492], eax
    cmp dword ptr [rsp + 492], 0
    je LBB59_147
    mov rax, qword ptr [rsp + 512]
    mov qword ptr [rsp + 536], rax
    mov rax, qword ptr [rsp + 520]
    mov qword ptr [rsp + 544], rax
LBB59_147:
    jmp LBB59_148
LBB59_148:
    mov rax, qword ptr [rsp + 528]
    add rax, 1
    mov qword ptr [rsp + 528], rax
    jmp LBB59_138
LBB59_149:
    mov rax, qword ptr [rsp + 888]
    mov rcx, qword ptr [rsp + 536]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 544]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_345
LBB59_150:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0027]
    call my_strcmp
    cmp eax, 0
    jne LBB59_169
    cmp qword ptr [rsp + 912], 1
    jl LBB59_169
    mov qword ptr [rsp + 472], 0
    mov qword ptr [rsp + 480], 0
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 5
    je LBB59_154
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 14
    jne LBB59_159
LBB59_154:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 464], rax
    mov qword ptr [rsp + 456], 0
LBB59_155:
    mov rax, qword ptr [rsp + 456]
    mov rcx, qword ptr [rsp + 464]
    cmp rax, qword ptr [rcx]
    jge LBB59_158
    mov rax, qword ptr [rsp + 464]
    mov r8, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 456]
    shl rax, 4
    add r8, rax
    lea rdx, [rsp + 472]
    mov rcx, rdx
    call runtime_add
    mov rax, qword ptr [rsp + 456]
    add rax, 1
    mov qword ptr [rsp + 456], rax
    jmp LBB59_155
LBB59_158:
    jmp LBB59_168
LBB59_159:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 11
    je LBB59_162
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 27
    je LBB59_162
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 24
    jne LBB59_167
LBB59_162:
    mov rax, qword ptr [rsp + 904]
    mov rdx, qword ptr [rax]
    lea rcx, [rsp + 440]
    call collect_iterable
    mov rax, qword ptr [rsp + 448]
    mov qword ptr [rsp + 432], rax
    mov qword ptr [rsp + 424], 0
LBB59_163:
    mov rax, qword ptr [rsp + 424]
    mov rcx, qword ptr [rsp + 432]
    cmp rax, qword ptr [rcx]
    jge LBB59_166
    mov rax, qword ptr [rsp + 432]
    mov r8, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 424]
    shl rax, 4
    add r8, rax
    lea rdx, [rsp + 472]
    mov rcx, rdx
    call runtime_add
    mov rax, qword ptr [rsp + 424]
    add rax, 1
    mov qword ptr [rsp + 424], rax
    jmp LBB59_163
LBB59_166:
    jmp LBB59_167
LBB59_167:
    jmp LBB59_168
LBB59_168:
    mov rax, qword ptr [rsp + 888]
    mov rcx, qword ptr [rsp + 472]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 480]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_345
LBB59_169:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0033]
    call my_strcmp
    cmp eax, 0
    jne LBB59_172
    cmp qword ptr [rsp + 912], 2
    jl LBB59_172
    mov rax, qword ptr [rsp + 904]
    mov r8, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 904]
    mov rdx, qword ptr [rax]
    mov rcx, qword ptr [rsp + 888]
    call runtime_pow
    jmp LBB59_345
LBB59_172:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0049]
    call my_strcmp
    cmp eax, 0
    jne LBB59_181
    cmp qword ptr [rsp + 912], 1
    jl LBB59_181
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 0
    je LBB59_176
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 1
    jne LBB59_180
LBB59_176:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 0
    jne LBB59_178
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cvtsi2sd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 72], xmm0
    jmp LBB59_179
LBB59_178:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    movsd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 72], xmm0
LBB59_179:
    movsd xmm0, qword ptr [rsp + 72]
    movsd qword ptr [rsp + 416], xmm0
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 1
    movsd xmm0, qword ptr [rsp + 416]
    call my_sqrt
    mov rax, qword ptr [rsp + 888]
    movsd qword ptr [rax + 8], xmm0
LBB59_180:
    jmp LBB59_345
LBB59_181:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0072]
    call my_strcmp
    cmp eax, 0
    jne LBB59_189
    cmp qword ptr [rsp + 912], 1
    jl LBB59_189
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 1
    jne LBB59_185
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cvttsd2si rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_188
LBB59_185:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 0
    jne LBB59_187
    mov rax, qword ptr [rsp + 888]
    mov rcx, qword ptr [rsp + 904]
    mov rcx, qword ptr [rcx]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
LBB59_187:
    jmp LBB59_188
LBB59_188:
    jmp LBB59_345
LBB59_189:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0050]
    call my_strcmp
    cmp eax, 0
    jne LBB59_199
    cmp qword ptr [rsp + 912], 1
    jl LBB59_199
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 1
    jne LBB59_195
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    movsd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 408], xmm0
    cvttsd2si rax, qword ptr [rsp + 408]
    mov qword ptr [rsp + 400], rax
    cvtsi2sd xmm1, qword ptr [rsp + 400]
    movsd xmm0, qword ptr [rsp + 408]
    ucomisd xmm0, xmm1
    jbe LBB59_194
    mov rax, qword ptr [rsp + 400]
    add rax, 1
    mov qword ptr [rsp + 400], rax
LBB59_194:
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 0
    mov rcx, qword ptr [rsp + 400]
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_198
LBB59_195:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 0
    jne LBB59_197
    mov rax, qword ptr [rsp + 888]
    mov rcx, qword ptr [rsp + 904]
    mov rcx, qword ptr [rcx]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
LBB59_197:
    jmp LBB59_198
LBB59_198:
    jmp LBB59_345
LBB59_199:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0067]
    call my_strcmp
    cmp eax, 0
    jne LBB59_277
    cmp qword ptr [rsp + 912], 1
    jl LBB59_277
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 1
    je LBB59_203
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 21
    jne LBB59_250
LBB59_203:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    movsd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 392], xmm0
    mov dword ptr [rsp + 388], 0
    mov qword ptr [rsp + 376], 0
    cmp qword ptr [rsp + 912], 2
    jl LBB59_209
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 0
    je LBB59_208
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 20
    je LBB59_208
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 22
    je LBB59_208
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 19
    jne LBB59_209
LBB59_208:
    mov dword ptr [rsp + 388], 1
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 376], rax
LBB59_209:
    cmp qword ptr [rsp + 376], 0
    jg LBB59_233
    movsd xmm0, qword ptr [rsp + 392]
    movsd qword ptr [rsp + 368], xmm0
    mov qword ptr [rsp + 360], 0
LBB59_211:
    mov rax, qword ptr [rsp + 360]
    xor ecx, ecx
    sub rcx, qword ptr [rsp + 376]
    cmp rax, rcx
    jge LBB59_214
    movsd xmm0, qword ptr [rsp + 368]
    movsd xmm1, qword ptr [rip + Lreal_4024000000000000]
    divsd xmm0, xmm1
    movsd qword ptr [rsp + 368], xmm0
    mov rax, qword ptr [rsp + 360]
    add rax, 1
    mov qword ptr [rsp + 360], rax
    jmp LBB59_211
LBB59_214:
    cvttsd2si rax, qword ptr [rsp + 368]
    mov qword ptr [rsp + 352], rax
    cvtsi2sd xmm0, qword ptr [rsp + 352]
    ucomisd xmm0, qword ptr [rsp + 368]
    jbe LBB59_216
    mov rax, qword ptr [rsp + 352]
    add rax, -1
    mov qword ptr [rsp + 352], rax
LBB59_216:
    movsd xmm0, qword ptr [rsp + 368]
    cvtsi2sd xmm1, qword ptr [rsp + 352]
    subsd xmm0, xmm1
    movsd qword ptr [rsp + 344], xmm0
    movsd xmm0, qword ptr [rsp + 344]
    movsd xmm1, qword ptr [rip + Lreal_3fe0000000000000]
    ucomisd xmm0, xmm1
    jbe LBB59_218
    mov rax, qword ptr [rsp + 352]
    add rax, 1
    mov qword ptr [rsp + 336], rax
    jmp LBB59_225
LBB59_218:
    movsd xmm0, qword ptr [rip + Lreal_3fe0000000000000]
    ucomisd xmm0, qword ptr [rsp + 344]
    jbe LBB59_220
    mov rax, qword ptr [rsp + 352]
    mov qword ptr [rsp + 336], rax
    jmp LBB59_224
LBB59_220:
    mov rax, qword ptr [rsp + 352]
    mov ecx, 2
    cqo
    idiv rcx
    cmp rdx, 0
    jne LBB59_222
    mov rax, qword ptr [rsp + 352]
    mov qword ptr [rsp + 64], rax
    jmp LBB59_223
LBB59_222:
    mov rax, qword ptr [rsp + 352]
    add rax, 1
    mov qword ptr [rsp + 64], rax
LBB59_223:
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rsp + 336], rax
LBB59_224:
    jmp LBB59_225
LBB59_225:
    mov qword ptr [rsp + 328], 0
LBB59_226:
    mov rax, qword ptr [rsp + 328]
    xor ecx, ecx
    sub rcx, qword ptr [rsp + 376]
    cmp rax, rcx
    jge LBB59_229
    imul rax, qword ptr [rsp + 336], 10
    mov qword ptr [rsp + 336], rax
    mov rax, qword ptr [rsp + 328]
    add rax, 1
    mov qword ptr [rsp + 328], rax
    jmp LBB59_226
LBB59_229:
    cmp dword ptr [rsp + 388], 0
    je LBB59_231
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 1
    cvtsi2sd xmm0, qword ptr [rsp + 336]
    mov rax, qword ptr [rsp + 888]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB59_232
LBB59_231:
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 0
    mov rcx, qword ptr [rsp + 336]
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
LBB59_232:
    jmp LBB59_249
LBB59_233:
    movsd xmm0, qword ptr [rip + Lreal_3ff0000000000000]
    movsd qword ptr [rsp + 320], xmm0
    mov qword ptr [rsp + 312], 0
LBB59_234:
    mov rax, qword ptr [rsp + 312]
    cmp rax, qword ptr [rsp + 376]
    jge LBB59_237
    movsd xmm0, qword ptr [rip + Lreal_4024000000000000]
    mulsd xmm0, qword ptr [rsp + 320]
    movsd qword ptr [rsp + 320], xmm0
    mov rax, qword ptr [rsp + 312]
    add rax, 1
    mov qword ptr [rsp + 312], rax
    jmp LBB59_234
LBB59_237:
    movsd xmm0, qword ptr [rsp + 392]
    mulsd xmm0, qword ptr [rsp + 320]
    movsd qword ptr [rsp + 304], xmm0
    cvttsd2si rax, qword ptr [rsp + 304]
    mov qword ptr [rsp + 296], rax
    cvtsi2sd xmm0, qword ptr [rsp + 296]
    ucomisd xmm0, qword ptr [rsp + 304]
    jbe LBB59_239
    mov rax, qword ptr [rsp + 296]
    add rax, -1
    mov qword ptr [rsp + 296], rax
LBB59_239:
    movsd xmm0, qword ptr [rsp + 304]
    cvtsi2sd xmm1, qword ptr [rsp + 296]
    subsd xmm0, xmm1
    movsd qword ptr [rsp + 288], xmm0
    movsd xmm0, qword ptr [rsp + 288]
    movsd xmm1, qword ptr [rip + Lreal_3fe0000000000000]
    ucomisd xmm0, xmm1
    jbe LBB59_241
    mov rax, qword ptr [rsp + 296]
    add rax, 1
    mov qword ptr [rsp + 280], rax
    jmp LBB59_248
LBB59_241:
    movsd xmm0, qword ptr [rip + Lreal_3fe0000000000000]
    ucomisd xmm0, qword ptr [rsp + 288]
    jbe LBB59_243
    mov rax, qword ptr [rsp + 296]
    mov qword ptr [rsp + 280], rax
    jmp LBB59_247
LBB59_243:
    mov rax, qword ptr [rsp + 296]
    mov ecx, 2
    cqo
    idiv rcx
    cmp rdx, 0
    jne LBB59_245
    mov rax, qword ptr [rsp + 296]
    mov qword ptr [rsp + 56], rax
    jmp LBB59_246
LBB59_245:
    mov rax, qword ptr [rsp + 296]
    add rax, 1
    mov qword ptr [rsp + 56], rax
LBB59_246:
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 280], rax
LBB59_247:
    jmp LBB59_248
LBB59_248:
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 1
    cvtsi2sd xmm0, qword ptr [rsp + 280]
    divsd xmm0, qword ptr [rsp + 320]
    mov rax, qword ptr [rsp + 888]
    movsd qword ptr [rax + 8], xmm0
LBB59_249:
    jmp LBB59_276
LBB59_250:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 0
    je LBB59_254
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 20
    je LBB59_254
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 22
    je LBB59_254
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 19
    jne LBB59_265
LBB59_254:
    mov qword ptr [rsp + 272], 0
    mov dword ptr [rsp + 268], 0
    cmp qword ptr [rsp + 912], 2
    jl LBB59_260
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 0
    je LBB59_259
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 20
    je LBB59_259
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 22
    je LBB59_259
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 19
    jne LBB59_260
LBB59_259:
    mov dword ptr [rsp + 268], 1
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 272], rax
LBB59_260:
    cmp dword ptr [rsp + 268], 0
    je LBB59_263
    cmp qword ptr [rsp + 272], 0
    jge LBB59_263
    mov r8, qword ptr [rsp + 272]
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov rdx, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 888]
    call round_int_negative
    jmp LBB59_264
LBB59_263:
    mov rax, qword ptr [rsp + 888]
    mov rcx, qword ptr [rsp + 904]
    mov rcx, qword ptr [rcx]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
LBB59_264:
    jmp LBB59_275
LBB59_265:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 13
    jne LBB59_274
    cmp qword ptr [rsp + 912], 2
    jl LBB59_272
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 0
    je LBB59_271
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 20
    je LBB59_271
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 22
    je LBB59_271
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 19
    jne LBB59_272
LBB59_271:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax + 8]
    mov r8, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 904]
    mov rdx, qword ptr [rax]
    mov rcx, qword ptr [rsp + 888]
    call round_bigint_negative
    jmp LBB59_273
LBB59_272:
    mov rax, qword ptr [rsp + 888]
    mov rcx, qword ptr [rsp + 904]
    mov rcx, qword ptr [rcx]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
LBB59_273:
    jmp LBB59_274
LBB59_274:
    jmp LBB59_275
LBB59_275:
    jmp LBB59_276
LBB59_276:
    jmp LBB59_345
LBB59_277:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0085]
    call my_strcmp
    cmp eax, 0
    jne LBB59_284
    mov rax, qword ptr [rip + runtime_builtin_call_seed]
    shl rax, 13
    xor rax, qword ptr [rip + runtime_builtin_call_seed]
    mov qword ptr [rip + runtime_builtin_call_seed], rax
    mov rax, qword ptr [rip + runtime_builtin_call_seed]
    shr rax, 7
    xor rax, qword ptr [rip + runtime_builtin_call_seed]
    mov qword ptr [rip + runtime_builtin_call_seed], rax
    mov rax, qword ptr [rip + runtime_builtin_call_seed]
    shl rax, 17
    xor rax, qword ptr [rip + runtime_builtin_call_seed]
    mov qword ptr [rip + runtime_builtin_call_seed], rax
    cmp qword ptr [rsp + 912], 1
    jl LBB59_282
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 0
    jne LBB59_282
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax + 8], 0
    jle LBB59_282
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rip + runtime_builtin_call_seed]
    mov rcx, qword ptr [rsp + 904]
    mov rcx, qword ptr [rcx]
    xor edx, edx
    div qword ptr [rcx + 8]
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rdx
    jmp LBB59_283
LBB59_282:
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 1
    mov rax, qword ptr [rip + runtime_builtin_call_seed]
    shr rax, 11
    cvtsi2sd xmm0, rax
    movsd xmm1, qword ptr [rip + Lreal_4340000000000000]
    divsd xmm0, xmm1
    mov rax, qword ptr [rsp + 888]
    movsd qword ptr [rax + 8], xmm0
LBB59_283:
    jmp LBB59_345
LBB59_284:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0175]
    call my_strcmp
    cmp eax, 0
    jne LBB59_287
    cmp qword ptr [rsp + 912], 1
    jl LBB59_287
    mov rax, qword ptr [rsp + 904]
    mov rdx, qword ptr [rax]
    mov rcx, qword ptr [rsp + 888]
    call runtime_new_buffer
    jmp LBB59_345
LBB59_287:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0182]
    call my_strcmp
    cmp eax, 0
    jne LBB59_318
    cmp qword ptr [rsp + 912], 1
    jge LBB59_290
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 2
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_345
LBB59_290:
    mov rax, qword ptr [rsp + 904]
    mov rcx, qword ptr [rax]
    call deref_ptr
    mov qword ptr [rsp + 256], rax
    mov rax, qword ptr [rsp + 256]
    cmp qword ptr [rax], 0
    je LBB59_295
    mov rax, qword ptr [rsp + 256]
    cmp qword ptr [rax], 20
    je LBB59_295
    mov rax, qword ptr [rsp + 256]
    cmp qword ptr [rax], 22
    je LBB59_295
    mov rax, qword ptr [rsp + 256]
    cmp qword ptr [rax], 19
    je LBB59_295
    lea rcx, [rip + Lstr_0164]
    call runtime_raise_error
    jmp LBB59_345
LBB59_295:
    mov rax, qword ptr [rsp + 256]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 248], rax
    mov qword ptr [rsp + 240], -1
    cmp qword ptr [rsp + 912], 2
    jl LBB59_304
    mov rax, qword ptr [rsp + 904]
    mov rcx, qword ptr [rax + 8]
    call deref_ptr
    mov qword ptr [rsp + 232], rax
    mov rax, qword ptr [rsp + 232]
    cmp qword ptr [rax], 0
    je LBB59_301
    mov rax, qword ptr [rsp + 232]
    cmp qword ptr [rax], 20
    je LBB59_301
    mov rax, qword ptr [rsp + 232]
    cmp qword ptr [rax], 22
    je LBB59_301
    mov rax, qword ptr [rsp + 232]
    cmp qword ptr [rax], 19
    je LBB59_301
    lea rcx, [rip + Lstr_0163]
    call runtime_raise_error
    jmp LBB59_345
LBB59_301:
    mov rax, qword ptr [rsp + 232]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 240], rax
    cmp qword ptr [rsp + 240], 0
    jge LBB59_303
    mov qword ptr [rsp + 240], -1
LBB59_303:
    jmp LBB59_304
LBB59_304:
    cmp qword ptr [rsp + 248], 0
    jne LBB59_308
    cmp qword ptr [rsp + 240], 0
    jne LBB59_307
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 2
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_345
LBB59_307:
    lea rcx, [rip + Lstr_0149]
    call runtime_raise_error
    jmp LBB59_345
LBB59_308:
    mov rax, qword ptr [rsp + 248]
    mov qword ptr [rsp + 224], rax
    cmp qword ptr [rsp + 240], 0
    jne LBB59_310
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 2
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_345
LBB59_310:
    cmp qword ptr [rsp + 240], 0
    jge LBB59_315
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 2
    cmp qword ptr [rsp + 224], 0
    je LBB59_313
    mov rax, qword ptr [rsp + 224]
    mov qword ptr [rsp + 48], rax
    jmp LBB59_314
LBB59_313:
    lea rax, [rip + Lstr_0001]
    mov qword ptr [rsp + 48], rax
    jmp LBB59_314
LBB59_314:
    mov rcx, qword ptr [rsp + 48]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_345
LBB59_315:
    mov rcx, qword ptr [rsp + 240]
    add rcx, 1
    call no_crt_alloc
    mov qword ptr [rsp + 216], rax
    cmp qword ptr [rsp + 216], 0
    jne LBB59_317
    lea rcx, [rip + Lstr_0142]
    call runtime_raise_error
    jmp LBB59_345
LBB59_317:
    mov r8, qword ptr [rsp + 240]
    mov rdx, qword ptr [rsp + 224]
    mov rcx, qword ptr [rsp + 216]
    call memcpy
    mov rax, qword ptr [rsp + 216]
    mov rcx, qword ptr [rsp + 240]
    mov byte ptr [rax + rcx], 0
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 2
    mov rcx, qword ptr [rsp + 216]
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_345
LBB59_318:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0077]
    call my_strcmp
    cmp eax, 0
    jne LBB59_324
    cmp qword ptr [rsp + 912], 1
    jl LBB59_324
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 24
    jne LBB59_322
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_323
LBB59_322:
    mov rax, qword ptr [rsp + 904]
    mov rdx, qword ptr [rax]
    mov rcx, qword ptr [rsp + 888]
    call runtime_len
LBB59_323:
    jmp LBB59_345
LBB59_324:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0064]
    call my_strcmp
    cmp eax, 0
    jne LBB59_327
    cmp qword ptr [rsp + 912], 1
    jl LBB59_327
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rsp + 40], rax
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 184], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 192], rax
    lea rcx, [rsp + 200]
    lea rdx, [rsp + 184]
    call copy_value
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 200]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 208]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_345
LBB59_327:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0016]
    call my_strcmp
    cmp eax, 0
    jne LBB59_333
    cmp qword ptr [rsp + 912], 1
    jl LBB59_333
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 0
    jne LBB59_331
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_332
LBB59_331:
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
LBB59_332:
    jmp LBB59_345
LBB59_333:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0057]
    call my_strcmp
    cmp eax, 0
    jne LBB59_336
    cmp qword ptr [rsp + 912], 1
    jl LBB59_336
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 168], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 176], rax
    lea rcx, [rsp + 168]
    call value_hash
    mov eax, eax
    mov ecx, eax
    mov rax, qword ptr [rsp + 888]
    mov qword ptr [rax + 8], rcx
    jmp LBB59_345
LBB59_336:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0053]
    call my_strcmp
    cmp eax, 0
    jne LBB59_342
    cmp qword ptr [rsp + 912], 1
    jl LBB59_340
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 0
    jne LBB59_340
    mov rax, qword ptr [rsp + 904]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 32], rax
    jmp LBB59_341
LBB59_340:
    xor eax, eax
    mov qword ptr [rsp + 32], rax
    jmp LBB59_341
LBB59_341:
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rsp + 160], rax
    call runtime_shutdown
    mov rcx, qword ptr [rsp + 160]
    call pcrn_os_exit
LBB59_342:
    mov rcx, qword ptr [rsp + 896]
    lea rdx, [rip + Lstr_0056]
    call my_strcmp
    cmp eax, 0
    jne LBB59_344
    lea rcx, [rip + Lstr_0171]
    call runtime_raise_error
    jmp LBB59_345
LBB59_344:
    lea rcx, [rip + Lstr_0139]
    call runtime_raise_error
LBB59_345:
    add rsp, 920
    ret
runtime_builtin_call ENDP

; runtime_call
runtime_call PROC
    sub rsp, 72
    mov dword ptr [rsp + 68], r9d
    mov qword ptr [rsp + 56], r8
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov r9d, dword ptr [rsp + 68]
    mov r8, qword ptr [rsp + 56]
    mov rdx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    xor eax, eax
    mov qword ptr [rsp + 32], 0
    call dispatch_call
    add rsp, 72
    ret
runtime_call ENDP

; runtime_call_kw
runtime_call_kw PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], r9
    mov qword ptr [rsp + 56], r8
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 64]
    mov rcx, qword ptr [rcx]
    mov r9d, ecx
    mov r8, qword ptr [rsp + 56]
    mov rdx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    mov qword ptr [rsp + 32], rax
    call dispatch_call
    add rsp, 72
    ret
runtime_call_kw ENDP

; runtime_call_spread
runtime_call_spread PROC
    sub rsp, 616
    mov qword ptr [rsp + 608], r9
    mov qword ptr [rsp + 600], r8
    mov qword ptr [rsp + 592], rdx
    mov qword ptr [rsp + 584], rcx
    mov dword ptr [rsp + 68], 0
    mov rax, qword ptr [rsp + 600]
    cmp qword ptr [rax], 5
    je LBB93_2
    mov rax, qword ptr [rsp + 600]
    cmp qword ptr [rax], 14
    jne LBB93_10
LBB93_2:
    mov rax, qword ptr [rsp + 600]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 56], rax
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 64
    jle LBB93_4
    mov eax, 64
    mov qword ptr [rsp + 40], rax
    jmp LBB93_5
LBB93_4:
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 40], rax
LBB93_5:
    mov rax, qword ptr [rsp + 40]
    mov dword ptr [rsp + 68], eax
    mov dword ptr [rsp + 52], 0
LBB93_6:
    mov eax, dword ptr [rsp + 52]
    cmp eax, dword ptr [rsp + 68]
    jge LBB93_9
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rax + 16]
    movsxd rax, dword ptr [rsp + 52]
    shl rax, 4
    add rcx, rax
    movsxd rax, dword ptr [rsp + 52]
    mov qword ptr [rsp + 8*rax + 72], rcx
    mov eax, dword ptr [rsp + 52]
    add eax, 1
    mov dword ptr [rsp + 52], eax
    jmp LBB93_6
LBB93_9:
    jmp LBB93_11
LBB93_10:
    lea rcx, [rip + Lstr_0160]
    call runtime_raise_error
LBB93_11:
    mov rax, qword ptr [rsp + 608]
    mov r9d, dword ptr [rsp + 68]
    lea r8, [rsp + 72]
    mov rdx, qword ptr [rsp + 592]
    mov rcx, qword ptr [rsp + 584]
    mov qword ptr [rsp + 32], rax
    call dispatch_call
    add rsp, 616
    ret
runtime_call_spread ENDP

; runtime_cap_get
runtime_cap_get PROC
    sub rsp, 104
    mov qword ptr [rsp + 88], rcx
    mov rdx, qword ptr [rsp + 88]
    lea rcx, [rsp + 72]
    call cap_key
    mov eax, dword ptr [rip + g_cap_top]
    sub eax, 1
    mov dword ptr [rsp + 68], eax
LBB84_1:
    cmp dword ptr [rsp + 68], 0
    jl LBB84_8
    movsxd rcx, dword ptr [rsp + 68]
    lea rax, [rip + g_cap_stack]
    cmp qword ptr [rax + 8*rcx], 0
    jne LBB84_4
    jmp LBB84_7
LBB84_4:
    movsxd rcx, dword ptr [rsp + 68]
    lea rax, [rip + g_cap_stack]
    mov rcx, qword ptr [rax + 8*rcx]
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rsp + 40], rax
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rsp + 48], rax
    lea rdx, [rsp + 40]
    call dict_find
    mov qword ptr [rsp + 56], rax
    cmp qword ptr [rsp + 56], 0
    je LBB84_6
    mov rax, qword ptr [rsp + 56]
    add rax, 16
    mov qword ptr [rsp + 96], rax
    jmp LBB84_9
LBB84_6:
    jmp LBB84_7
LBB84_7:
    mov eax, dword ptr [rsp + 68]
    add eax, -1
    mov dword ptr [rsp + 68], eax
    jmp LBB84_1
LBB84_8:
    mov rcx, qword ptr [rsp + 88]
    call get_var
    mov qword ptr [rsp + 96], rax
LBB84_9:
    mov rax, qword ptr [rsp + 96]
    add rsp, 104
    ret
runtime_cap_get ENDP

; runtime_cap_pop
runtime_cap_pop PROC
    cmp dword ptr [rip + g_cap_top], 0
    jle LBB83_2
    mov eax, dword ptr [rip + g_cap_top]
    add eax, -1
    mov dword ptr [rip + g_cap_top], eax
LBB83_2:
    ret
runtime_cap_pop ENDP

; runtime_cap_push
runtime_cap_push PROC
    push rax
    mov qword ptr [rsp], rcx
    cmp qword ptr [rsp], 0
    je LBB81_4
    mov rax, qword ptr [rsp]
    cmp qword ptr [rax], 6
    jne LBB81_4
    cmp dword ptr [rip + g_cap_top], 256
    jge LBB81_4
    mov rax, qword ptr [rsp]
    mov rdx, qword ptr [rax + 8]
    mov eax, dword ptr [rip + g_cap_top]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rip + g_cap_top], ecx
    movsxd rcx, eax
    lea rax, [rip + g_cap_stack]
    mov qword ptr [rax + 8*rcx], rdx
    jmp LBB81_6
LBB81_4:
    cmp dword ptr [rip + g_cap_top], 256
    jge LBB81_6
    mov eax, dword ptr [rip + g_cap_top]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rip + g_cap_top], ecx
    movsxd rcx, eax
    lea rax, [rip + g_cap_stack]
    mov qword ptr [rax + 8*rcx], 0
LBB81_6:
    pop rax
    ret
runtime_cap_push ENDP

; runtime_cap_push_value
runtime_cap_push_value PROC
    push rax
    mov qword ptr [rsp], rcx
    cmp dword ptr [rip + g_cap_top], 256
    jge LBB82_2
    mov rdx, qword ptr [rsp]
    mov eax, dword ptr [rip + g_cap_top]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rip + g_cap_top], ecx
    movsxd rcx, eax
    lea rax, [rip + g_cap_stack]
    mov qword ptr [rax + 8*rcx], rdx
LBB82_2:
    pop rax
    ret
runtime_cap_push_value ENDP

; runtime_cap_set
runtime_cap_set PROC
    sub rsp, 136
    mov qword ptr [rsp + 128], rdx
    mov qword ptr [rsp + 120], rcx
    mov rdx, qword ptr [rsp + 120]
    lea rcx, [rsp + 104]
    call cap_key
    mov eax, dword ptr [rip + g_cap_top]
    sub eax, 1
    mov dword ptr [rsp + 100], eax
LBB87_1:
    cmp dword ptr [rsp + 100], 0
    jl LBB87_8
    movsxd rcx, dword ptr [rsp + 100]
    lea rax, [rip + g_cap_stack]
    cmp qword ptr [rax + 8*rcx], 0
    jne LBB87_4
    jmp LBB87_7
LBB87_4:
    movsxd rcx, dword ptr [rsp + 100]
    lea rax, [rip + g_cap_stack]
    mov rcx, qword ptr [rax + 8*rcx]
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rsp + 80], rax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rsp + 88], rax
    lea rdx, [rsp + 80]
    call dict_find
    cmp rax, 0
    je LBB87_6
    mov rax, qword ptr [rsp + 128]
    movsxd rdx, dword ptr [rsp + 100]
    lea rcx, [rip + g_cap_stack]
    mov rcx, qword ptr [rcx + 8*rdx]
    mov rdx, qword ptr [rsp + 104]
    mov qword ptr [rsp + 64], rdx
    mov rdx, qword ptr [rsp + 112]
    mov qword ptr [rsp + 72], rdx
    mov rdx, qword ptr [rax]
    mov qword ptr [rsp + 48], rdx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 56], rax
    lea rdx, [rsp + 64]
    lea r8, [rsp + 48]
    call dict_put_raw
    jmp LBB87_9
LBB87_6:
    jmp LBB87_7
LBB87_7:
    mov eax, dword ptr [rsp + 100]
    add eax, -1
    mov dword ptr [rsp + 100], eax
    jmp LBB87_1
LBB87_8:
    mov rcx, qword ptr [rsp + 120]
    call get_var_slot
    mov qword ptr [rsp + 40], rax
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 128]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
LBB87_9:
    add rsp, 136
    ret
runtime_cap_set ENDP

; runtime_chr
runtime_chr PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    mov qword ptr [rsp + 48], 0
    mov rcx, qword ptr [rsp + 64]
    call deref_ptr
    mov qword ptr [rsp + 64], rax
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 0
    je LBB153_4
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 20
    je LBB153_4
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 22
    je LBB153_4
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 19
    jne LBB153_5
LBB153_4:
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    jmp LBB153_10
LBB153_5:
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 1
    je LBB153_7
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 21
    jne LBB153_8
LBB153_7:
    mov rax, qword ptr [rsp + 64]
    cvttsd2si rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    jmp LBB153_9
LBB153_8:
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], 2
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
    lea rcx, [rip + Lstr_0130]
    call runtime_raise_error
    jmp LBB153_25
LBB153_9:
    jmp LBB153_10
LBB153_10:
    cmp qword ptr [rsp + 48], 0
    jl LBB153_12
    cmp qword ptr [rsp + 48], 1114111
    jle LBB153_13
LBB153_12:
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], 2
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
    lea rcx, [rip + Lstr_0143]
    call runtime_raise_error
    jmp LBB153_25
LBB153_13:
    cmp qword ptr [rsp + 48], 0
    jne LBB153_15
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], 2
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
    lea rcx, [rip + Lstr_0172]
    call runtime_raise_error
    jmp LBB153_25
LBB153_15:
    mov dword ptr [rsp + 36], 0
    cmp qword ptr [rsp + 48], 128
    jge LBB153_17
    mov rax, qword ptr [rsp + 48]
    mov cl, al
    mov eax, dword ptr [rsp + 36]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 36], edx
    cdqe
    mov byte ptr [rsp + rax + 43], cl
    jmp LBB153_24
LBB153_17:
    cmp qword ptr [rsp + 48], 2048
    jge LBB153_19
    mov rax, qword ptr [rsp + 48]
    sar rax, 6
    or rax, 192
    mov cl, al
    mov eax, dword ptr [rsp + 36]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 36], edx
    cdqe
    mov byte ptr [rsp + rax + 43], cl
    mov rax, qword ptr [rsp + 48]
    and rax, 63
    or rax, 128
    mov cl, al
    mov eax, dword ptr [rsp + 36]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 36], edx
    cdqe
    mov byte ptr [rsp + rax + 43], cl
    jmp LBB153_23
LBB153_19:
    cmp qword ptr [rsp + 48], 65536
    jge LBB153_21
    mov rax, qword ptr [rsp + 48]
    sar rax, 12
    or rax, 224
    mov cl, al
    mov eax, dword ptr [rsp + 36]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 36], edx
    cdqe
    mov byte ptr [rsp + rax + 43], cl
    mov rax, qword ptr [rsp + 48]
    sar rax, 6
    and rax, 63
    or rax, 128
    mov cl, al
    mov eax, dword ptr [rsp + 36]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 36], edx
    cdqe
    mov byte ptr [rsp + rax + 43], cl
    mov rax, qword ptr [rsp + 48]
    and rax, 63
    or rax, 128
    mov cl, al
    mov eax, dword ptr [rsp + 36]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 36], edx
    cdqe
    mov byte ptr [rsp + rax + 43], cl
    jmp LBB153_22
LBB153_21:
    mov rax, qword ptr [rsp + 48]
    sar rax, 18
    or rax, 240
    mov cl, al
    mov eax, dword ptr [rsp + 36]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 36], edx
    cdqe
    mov byte ptr [rsp + rax + 43], cl
    mov rax, qword ptr [rsp + 48]
    sar rax, 12
    and rax, 63
    or rax, 128
    mov cl, al
    mov eax, dword ptr [rsp + 36]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 36], edx
    cdqe
    mov byte ptr [rsp + rax + 43], cl
    mov rax, qword ptr [rsp + 48]
    sar rax, 6
    and rax, 63
    or rax, 128
    mov cl, al
    mov eax, dword ptr [rsp + 36]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 36], edx
    cdqe
    mov byte ptr [rsp + rax + 43], cl
    mov rax, qword ptr [rsp + 48]
    and rax, 63
    or rax, 128
    mov cl, al
    mov eax, dword ptr [rsp + 36]
    mov edx, eax
    add edx, 1
    mov dword ptr [rsp + 36], edx
    cdqe
    mov byte ptr [rsp + rax + 43], cl
LBB153_22:
    jmp LBB153_23
LBB153_23:
    jmp LBB153_24
LBB153_24:
    movsxd rax, dword ptr [rsp + 36]
    mov byte ptr [rsp + rax + 43], 0
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], 2
    mov edx, dword ptr [rsp + 36]
    lea rcx, [rsp + 43]
    call utf8_substr
    mov rcx, rax
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
LBB153_25:
    add rsp, 72
    ret
runtime_chr ENDP

; runtime_class_add_base
runtime_class_add_base PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    cmp qword ptr [rsp + 40], 0
    je LBB169_2
    cmp qword ptr [rsp + 48], 0
    jne LBB169_3
LBB169_2:
    jmp LBB169_11
LBB169_3:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 10
    jne LBB169_7
    mov rax, qword ptr [rsp + 40]
    cmp dword ptr [rax + 24], 64
    jl LBB169_6
    jmp LBB169_11
LBB169_6:
    mov rax, qword ptr [rsp + 48]
    mov rdx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 40]
    mov rax, qword ptr [rax + 16]
    mov r8, qword ptr [rsp + 40]
    mov ecx, dword ptr [r8 + 24]
    mov r9d, ecx
    add r9d, 1
    mov dword ptr [r8 + 24], r9d
    movsxd rcx, ecx
    mov qword ptr [rax + 8*rcx], rdx
    jmp LBB169_11
LBB169_7:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 18
    jne LBB169_11
    mov rax, qword ptr [rsp + 40]
    cmp dword ptr [rax + 96], 8
    jl LBB169_10
    jmp LBB169_11
LBB169_10:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rax + 8]
    call my_strdup
    mov rdx, rax
    mov rax, qword ptr [rsp + 40]
    mov r8, qword ptr [rsp + 40]
    mov ecx, dword ptr [r8 + 96]
    mov r9d, ecx
    add r9d, 1
    mov dword ptr [r8 + 96], r9d
    movsxd rcx, ecx
    mov qword ptr [rax + 8*rcx + 32], rdx
LBB169_11:
    add rsp, 56
    ret
runtime_class_add_base ENDP

; runtime_class_add_method
runtime_class_add_method PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], r9
    mov qword ptr [rsp + 56], r8
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov ecx, 56
    call no_crt_alloc
    mov qword ptr [rsp + 32], rax
    mov rcx, qword ptr [rsp + 48]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 64]
    mov ecx, eax
    mov rax, qword ptr [rsp + 32]
    mov dword ptr [rax + 16], ecx
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 24], 0
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 32], 0
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 40], rcx
    mov rcx, qword ptr [rsp + 32]
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
    add rsp, 72
    ret
runtime_class_add_method ENDP

; runtime_class_add_method_ex
runtime_class_add_method_ex PROC
    sub rsp, 88
    mov qword ptr [rsp + 80], r9
    mov qword ptr [rsp + 72], r8
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    mov ecx, 56
    call no_crt_alloc
    mov qword ptr [rsp + 48], rax
    mov rcx, qword ptr [rsp + 64]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 72]
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], rcx
    cmp qword ptr [rsp + 80], 0
    je LBB98_2
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax]
    mov dword ptr [rsp + 44], eax
    jmp LBB98_3
LBB98_2:
    xor eax, eax
    mov dword ptr [rsp + 44], eax
    jmp LBB98_3
LBB98_3:
    mov ecx, dword ptr [rsp + 44]
    mov rax, qword ptr [rsp + 48]
    mov dword ptr [rax + 16], ecx
    mov rcx, qword ptr [rsp + 80]
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 24], rcx
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 32], 0
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 40], rcx
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
    add rsp, 88
    ret
runtime_class_add_method_ex ENDP

; runtime_class_method_defaults
runtime_class_method_defaults PROC
    sub rsp, 88
    mov qword ptr [rsp + 80], r8
    mov qword ptr [rsp + 72], rdx
    mov qword ptr [rsp + 64], rcx
    cmp qword ptr [rsp + 64], 0
    je LBB97_3
    cmp qword ptr [rsp + 72], 0
    je LBB97_3
    cmp qword ptr [rsp + 80], 0
    jne LBB97_4
LBB97_3:
    jmp LBB97_18
LBB97_4:
    mov qword ptr [rsp + 56], 0
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
LBB97_5:
    cmp qword ptr [rsp + 48], 0
    je LBB97_10
    mov rdx, qword ptr [rsp + 72]
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rax]
    call my_strcmp
    cmp eax, 0
    jne LBB97_8
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rsp + 56], rax
    jmp LBB97_10
LBB97_8:
    jmp LBB97_9
LBB97_9:
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 40]
    mov qword ptr [rsp + 48], rax
    jmp LBB97_5
LBB97_10:
    cmp qword ptr [rsp + 56], 0
    je LBB97_13
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax + 24], 0
    je LBB97_13
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 24]
    cmp qword ptr [rax], 0
    jg LBB97_14
LBB97_13:
    jmp LBB97_18
LBB97_14:
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 24]
    mov rax, qword ptr [rax]
    mov dword ptr [rsp + 44], eax
    movsxd rcx, dword ptr [rsp + 44]
    shl rcx, 4
    call no_crt_alloc
    mov rcx, rax
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 32], rcx
    mov dword ptr [rsp + 40], 0
LBB97_15:
    mov eax, dword ptr [rsp + 40]
    cmp eax, dword ptr [rsp + 44]
    jge LBB97_18
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 32]
    movsxd rcx, dword ptr [rsp + 40]
    shl rcx, 4
    add rax, rcx
    mov rcx, qword ptr [rsp + 80]
    movsxd rdx, dword ptr [rsp + 40]
    shl rdx, 4
    add rcx, rdx
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
    mov eax, dword ptr [rsp + 40]
    add eax, 1
    mov dword ptr [rsp + 40], eax
    jmp LBB97_15
LBB97_18:
    add rsp, 88
    ret
runtime_class_method_defaults ENDP

; runtime_code_run
runtime_code_run PROC
    sub rsp, 72
    mov dword ptr [rsp + 68], r8d
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], 0
    cmp dword ptr [rsp + 68], 1
    jl LBB106_2
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 8
    je LBB106_3
LBB106_2:
    jmp LBB106_4
LBB106_3:
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 40], rax
    mov rax, qword ptr [rsp + 40]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rsp + 48]
    xor edx, edx
    xor r8d, r8d
    call rax
LBB106_4:
    add rsp, 72
    ret
runtime_code_run ENDP

; runtime_convert
runtime_convert PROC
    sub rsp, 88
    mov qword ptr [rsp + 80], r8
    mov qword ptr [rsp + 72], rdx
    mov qword ptr [rsp + 64], rcx
    mov rcx, qword ptr [rsp + 72]
    call deref_ptr
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 48], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 56], rax
    lea rax, [rsp + 48]
    mov qword ptr [rsp + 40], rax
    mov rcx, qword ptr [rsp + 80]
    lea rdx, [rip + Lstr_0032]
    call my_strcmp
    cmp eax, 0
    jne LBB165_2
    mov rdx, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 64]
    call runtime_int
    jmp LBB165_27
LBB165_2:
    mov rcx, qword ptr [rsp + 80]
    lea rdx, [rip + Lstr_0028]
    call my_strcmp
    cmp eax, 0
    jne LBB165_4
    mov rdx, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 64]
    call runtime_to_i64
    jmp LBB165_26
LBB165_4:
    mov rcx, qword ptr [rsp + 80]
    lea rdx, [rip + Lstr_0029]
    call my_strcmp
    cmp eax, 0
    jne LBB165_6
    mov rdx, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 64]
    call runtime_to_i32
    jmp LBB165_25
LBB165_6:
    mov rcx, qword ptr [rsp + 80]
    lea rdx, [rip + Lstr_0065]
    call my_strcmp
    cmp eax, 0
    jne LBB165_8
    mov rdx, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 64]
    call runtime_float
    jmp LBB165_24
LBB165_8:
    mov rcx, qword ptr [rsp + 80]
    lea rdx, [rip + Lstr_0073]
    call my_strcmp
    cmp eax, 0
    jne LBB165_10
    mov rdx, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 64]
    call runtime_float
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rax], 21
    jmp LBB165_23
LBB165_10:
    mov rcx, qword ptr [rsp + 80]
    lea rdx, [rip + Lstr_0040]
    call my_strcmp
    cmp eax, 0
    jne LBB165_12
    mov rdx, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 64]
    call runtime_str
    jmp LBB165_22
LBB165_12:
    mov rcx, qword ptr [rsp + 80]
    lea rdx, [rip + Lstr_0055]
    call my_strcmp
    cmp eax, 0
    jne LBB165_14
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 40]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
    jmp LBB165_21
LBB165_14:
    mov rcx, qword ptr [rsp + 80]
    lea rdx, [rip + Lstr_0041]
    call my_strcmp
    cmp eax, 0
    jne LBB165_16
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 40]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
    jmp LBB165_20
LBB165_16:
    mov rcx, qword ptr [rsp + 80]
    lea rdx, [rip + Lstr_0045]
    call my_strcmp
    cmp eax, 0
    jne LBB165_18
    mov rdx, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 64]
    call runtime_bool
    jmp LBB165_19
LBB165_18:
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 40]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
LBB165_19:
    jmp LBB165_20
LBB165_20:
    jmp LBB165_21
LBB165_21:
    jmp LBB165_22
LBB165_22:
    jmp LBB165_23
LBB165_23:
    jmp LBB165_24
LBB165_24:
    jmp LBB165_25
LBB165_25:
    jmp LBB165_26
LBB165_26:
    jmp LBB165_27
LBB165_27:
    add rsp, 88
    ret
runtime_convert ENDP

; runtime_define_function
runtime_define_function PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    mov rcx, qword ptr [rsp + 64]
    call get_var
    mov qword ptr [rsp + 48], rax
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 9
    jne LBB88_2
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 40], rax
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 40], rcx
LBB88_2:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 56]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
    add rsp, 72
    ret
runtime_define_function ENDP

; runtime_deref
runtime_deref PROC
    sub rsp, 40
    mov qword ptr [rsp + 32], rcx
    mov rcx, qword ptr [rsp + 32]
    call deref_ptr
    add rsp, 40
    ret
runtime_deref ENDP

; runtime_dict_set
runtime_dict_set PROC
    sub rsp, 88
    mov qword ptr [rsp + 80], r8
    mov qword ptr [rsp + 72], rdx
    mov qword ptr [rsp + 64], rcx
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 6
    je LBB135_2
    jmp LBB135_3
LBB135_2:
    mov rdx, qword ptr [rsp + 80]
    lea rcx, [rsp + 48]
    call value_clone
    mov rdx, qword ptr [rsp + 72]
    lea rcx, [rsp + 32]
    call value_clone
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rax + 8]
    lea rdx, [rsp + 32]
    lea r8, [rsp + 48]
    call dict_put_raw
LBB135_3:
    add rsp, 88
    ret
runtime_dict_set ENDP

; runtime_dict_set_move
runtime_dict_set_move PROC
    sub rsp, 104
    mov qword ptr [rsp + 96], r8
    mov qword ptr [rsp + 88], rdx
    mov qword ptr [rsp + 80], rcx
    mov rax, qword ptr [rsp + 80]
    cmp qword ptr [rax], 6
    je LBB136_2
    jmp LBB136_3
LBB136_2:
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rsp + 40], rax
    mov rdx, qword ptr [rsp + 88]
    lea rcx, [rsp + 64]
    call value_clone
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 80]
    mov rcx, qword ptr [rcx + 8]
    mov rdx, qword ptr [rax]
    mov qword ptr [rsp + 48], rdx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 56], rax
    lea rdx, [rsp + 64]
    lea r8, [rsp + 48]
    call dict_put_raw
LBB136_3:
    add rsp, 104
    ret
runtime_dict_set_move ENDP

; runtime_dict_update
runtime_dict_update PROC
    sub rsp, 120
    mov qword ptr [rsp + 112], r8
    mov qword ptr [rsp + 104], rdx
    mov qword ptr [rsp + 96], rcx
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 6
    je LBB163_2
    jmp LBB163_12
LBB163_2:
    mov rax, qword ptr [rsp + 104]
    cmp qword ptr [rax], 6
    je LBB163_4
    lea rcx, [rip + Lstr_0144]
    call runtime_raise_error
    jmp LBB163_12
LBB163_4:
    mov rax, qword ptr [rsp + 96]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 88], rax
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 80], rax
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 72], rax
LBB163_5:
    cmp qword ptr [rsp + 72], 0
    je LBB163_12
    cmp qword ptr [rsp + 112], 0
    je LBB163_10
    mov rax, qword ptr [rsp + 72]
    cmp qword ptr [rax], 2
    je LBB163_9
    lea rcx, [rip + Lstr_0145]
    call runtime_raise_error
    jmp LBB163_12
LBB163_9:
    jmp LBB163_10
LBB163_10:
    mov rdx, qword ptr [rsp + 72]
    add rdx, 16
    lea rcx, [rsp + 56]
    call value_clone
    mov rdx, qword ptr [rsp + 72]
    lea rcx, [rsp + 40]
    call value_clone
    mov rcx, qword ptr [rsp + 88]
    lea rdx, [rsp + 40]
    lea r8, [rsp + 56]
    call dict_put_raw
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax + 40]
    mov qword ptr [rsp + 72], rax
    jmp LBB163_5
LBB163_12:
    add rsp, 120
    ret
runtime_dict_update ENDP

; runtime_div
runtime_div PROC
    sub rsp, 120
    mov qword ptr [rsp + 112], r8
    mov qword ptr [rsp + 104], rdx
    mov qword ptr [rsp + 96], rcx
    mov rcx, qword ptr [rsp + 104]
    call deref_ptr
    mov qword ptr [rsp + 104], rax
    mov rcx, qword ptr [rsp + 112]
    call deref_ptr
    mov qword ptr [rsp + 112], rax
    mov rdx, qword ptr [rsp + 112]
    mov rcx, qword ptr [rsp + 104]
    call reject_unknown
    mov rcx, qword ptr [rsp + 104]
    mov al, 1
    cmp qword ptr [rcx], 21
    mov byte ptr [rsp + 39], al
    je LBB43_2
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax], 21
    sete al
    mov byte ptr [rsp + 39], al
LBB43_2:
    mov al, byte ptr [rsp + 39]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 92], eax
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 72], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 80], rax
    mov rax, qword ptr [rsp + 112]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 56], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 64], rax
    cmp qword ptr [rsp + 72], 19
    je LBB43_6
    cmp qword ptr [rsp + 72], 20
    je LBB43_6
    cmp qword ptr [rsp + 72], 22
    jne LBB43_7
LBB43_6:
    mov qword ptr [rsp + 72], 0
    jmp LBB43_10
LBB43_7:
    cmp qword ptr [rsp + 72], 21
    jne LBB43_9
    mov qword ptr [rsp + 72], 1
LBB43_9:
    jmp LBB43_10
LBB43_10:
    jmp LBB43_11
LBB43_11:
    jmp LBB43_12
LBB43_12:
    cmp qword ptr [rsp + 56], 19
    je LBB43_15
    cmp qword ptr [rsp + 56], 20
    je LBB43_15
    cmp qword ptr [rsp + 56], 22
    jne LBB43_16
LBB43_15:
    mov qword ptr [rsp + 56], 0
    jmp LBB43_19
LBB43_16:
    cmp qword ptr [rsp + 56], 21
    jne LBB43_18
    mov qword ptr [rsp + 56], 1
LBB43_18:
    jmp LBB43_19
LBB43_19:
    jmp LBB43_20
LBB43_20:
    lea rax, [rsp + 72]
    mov qword ptr [rsp + 104], rax
    lea rax, [rsp + 56]
    mov qword ptr [rsp + 112], rax
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax], 0
    jne LBB43_23
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax + 8], 0
    jne LBB43_23
    lea rcx, [rip + Lstr_0129]
    call runtime_raise_error
LBB43_23:
    mov rax, qword ptr [rsp + 104]
    cmp qword ptr [rax], 1
    je LBB43_25
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax], 1
    jne LBB43_28
LBB43_25:
    mov rcx, qword ptr [rsp + 112]
    call val_double
    movsd qword ptr [rsp + 48], xmm0
    movsd xmm0, qword ptr [rsp + 48]
    xorps xmm1, xmm1
    ucomisd xmm0, xmm1
    jne LBB43_27
    jp LBB43_27
    lea rcx, [rip + Lstr_0129]
    call runtime_raise_error
LBB43_27:
    mov edx, dword ptr [rsp + 92]
    mov eax, 1
    mov ecx, 21
    cmp edx, 0
    cmovne eax, ecx
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 104]
    call val_double
    divsd xmm0, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 96]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB43_37
LBB43_28:
    mov rax, qword ptr [rsp + 104]
    cmp qword ptr [rax], 0
    jne LBB43_31
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax], 0
    jne LBB43_31
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax], 1
    mov rax, qword ptr [rsp + 104]
    cvtsi2sd xmm0, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 112]
    cvtsi2sd xmm1, qword ptr [rax + 8]
    divsd xmm0, xmm1
    mov rax, qword ptr [rsp + 96]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB43_37
LBB43_31:
    mov rax, qword ptr [rsp + 104]
    cmp qword ptr [rax], 13
    je LBB43_33
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax], 13
    jne LBB43_36
LBB43_33:
    mov rcx, qword ptr [rsp + 112]
    call val_double
    movsd qword ptr [rsp + 40], xmm0
    movsd xmm0, qword ptr [rsp + 40]
    xorps xmm1, xmm1
    ucomisd xmm0, xmm1
    jne LBB43_35
    jp LBB43_35
    lea rcx, [rip + Lstr_0129]
    call runtime_raise_error
LBB43_35:
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax], 1
    mov rcx, qword ptr [rsp + 104]
    call val_double
    divsd xmm0, qword ptr [rsp + 40]
    mov rax, qword ptr [rsp + 96]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB43_37
LBB43_36:
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax + 8], 0
LBB43_37:
    add rsp, 120
    ret
runtime_div ENDP

; runtime_dll_register_layouts
runtime_dll_register_layouts PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rcx
    mov dword ptr [rip + dll_layout_count], 0
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rsp + 56], rax
LBB199_1:
    mov rax, qword ptr [rsp + 56]
    movsx ecx, byte ptr [rax]
    xor eax, eax
    cmp ecx, 0
    mov byte ptr [rsp + 43], al
    je LBB199_3
    cmp dword ptr [rip + dll_layout_count], 64
    setl al
    mov byte ptr [rsp + 43], al
LBB199_3:
    mov al, byte ptr [rsp + 43]
    test al, 1
    jne LBB199_4
    jmp LBB199_29
LBB199_4:
    mov eax, dword ptr [rip + dll_layout_count]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rip + dll_layout_count], ecx
    movsxd rcx, eax
    lea rax, [rip + dll_layouts]
    imul rcx, rcx, 2516
    add rax, rcx
    mov qword ptr [rsp + 48], rax
    mov rcx, qword ptr [rsp + 48]
    xor edx, edx
    mov r8d, 2516
    call memset
    mov rcx, qword ptr [rsp + 48]
    mov edx, 64
    lea r8, [rsp + 56]
    mov r9d, 58
    mov dword ptr [rsp + 32], 59
    call dll_copy_name
    mov rax, qword ptr [rsp + 56]
    movsx eax, byte ptr [rax]
    cmp eax, 58
    jne LBB199_6
    mov rax, qword ptr [rsp + 56]
    add rax, 1
    mov qword ptr [rsp + 56], rax
LBB199_6:
    jmp LBB199_7
LBB199_7:
    mov rax, qword ptr [rsp + 56]
    movsx ecx, byte ptr [rax]
    xor eax, eax
    cmp ecx, 0
    mov byte ptr [rsp + 42], al
    je LBB199_10
    mov rax, qword ptr [rsp + 56]
    movsx ecx, byte ptr [rax]
    xor eax, eax
    cmp ecx, 59
    mov byte ptr [rsp + 42], al
    je LBB199_10
    mov rax, qword ptr [rsp + 48]
    cmp dword ptr [rax + 64], 32
    setl al
    mov byte ptr [rsp + 42], al
LBB199_10:
    mov al, byte ptr [rsp + 42]
    test al, 1
    jne LBB199_11
    jmp LBB199_26
LBB199_11:
    jmp LBB199_12
LBB199_12:
    mov rax, qword ptr [rsp + 56]
    movsx ecx, byte ptr [rax]
    mov al, 1
    cmp ecx, 32
    mov byte ptr [rsp + 41], al
    je LBB199_14
    mov rax, qword ptr [rsp + 56]
    movsx eax, byte ptr [rax]
    cmp eax, 44
    sete al
    mov byte ptr [rsp + 41], al
LBB199_14:
    mov al, byte ptr [rsp + 41]
    test al, 1
    jne LBB199_15
    jmp LBB199_16
LBB199_15:
    mov rax, qword ptr [rsp + 56]
    add rax, 1
    mov qword ptr [rsp + 56], rax
    jmp LBB199_12
LBB199_16:
    mov rax, qword ptr [rsp + 56]
    movsx eax, byte ptr [rax]
    cmp eax, 59
    je LBB199_18
    mov rax, qword ptr [rsp + 56]
    cmp byte ptr [rax], 0
    jne LBB199_19
LBB199_18:
    jmp LBB199_26
LBB199_19:
    mov rcx, qword ptr [rsp + 48]
    add rcx, 68
    mov rax, qword ptr [rsp + 48]
    movsxd rax, dword ptr [rax + 64]
    shl rax, 5
    add rcx, rax
    mov r9d, 32
    lea r8, [rsp + 56]
    mov edx, r9d
    mov dword ptr [rsp + 32], 44
    call dll_copy_name
LBB199_20:
    mov rax, qword ptr [rsp + 56]
    movsx eax, byte ptr [rax]
    cmp eax, 32
    jne LBB199_22
    mov rax, qword ptr [rsp + 56]
    add rax, 1
    mov qword ptr [rsp + 56], rax
    jmp LBB199_20
LBB199_22:
    mov rcx, qword ptr [rsp + 48]
    add rcx, 1092
    mov rax, qword ptr [rsp + 48]
    movsxd rax, dword ptr [rax + 64]
    shl rax, 5
    add rcx, rax
    mov edx, 32
    lea r8, [rsp + 56]
    mov r9d, 44
    mov dword ptr [rsp + 32], 59
    call dll_copy_name
    mov rax, qword ptr [rsp + 48]
    mov ecx, dword ptr [rax + 64]
    add ecx, 1
    mov dword ptr [rax + 64], ecx
LBB199_23:
    mov rax, qword ptr [rsp + 56]
    movsx eax, byte ptr [rax]
    cmp eax, 32
    jne LBB199_25
    mov rax, qword ptr [rsp + 56]
    add rax, 1
    mov qword ptr [rsp + 56], rax
    jmp LBB199_23
LBB199_25:
    jmp LBB199_7
LBB199_26:
    mov rax, qword ptr [rsp + 56]
    movsx eax, byte ptr [rax]
    cmp eax, 59
    jne LBB199_28
    mov rax, qword ptr [rsp + 56]
    add rax, 1
    mov qword ptr [rsp + 56], rax
LBB199_28:
    jmp LBB199_1
LBB199_29:
    mov dword ptr [rsp + 44], 0
LBB199_30:
    mov eax, dword ptr [rsp + 44]
    cmp eax, dword ptr [rip + dll_layout_count]
    jge LBB199_33
    movsxd rax, dword ptr [rsp + 44]
    lea rcx, [rip + dll_layouts]
    imul rax, rax, 2516
    add rcx, rax
    call dll_resolve_layout
    mov eax, dword ptr [rsp + 44]
    add eax, 1
    mov dword ptr [rsp + 44], eax
    jmp LBB199_30
LBB199_33:
    add rsp, 72
    ret
runtime_dll_register_layouts ENDP

; runtime_eq
runtime_eq PROC
    sub rsp, 200
    mov qword ptr [rsp + 192], r8
    mov qword ptr [rsp + 184], rdx
    mov qword ptr [rsp + 176], rcx
    mov rcx, qword ptr [rsp + 184]
    call deref_ptr
    mov qword ptr [rsp + 184], rax
    mov rcx, qword ptr [rsp + 192]
    call deref_ptr
    mov qword ptr [rsp + 192], rax
    mov rax, qword ptr [rsp + 184]
    cmp qword ptr [rax], 15
    je LBB51_2
    mov rax, qword ptr [rsp + 192]
    cmp qword ptr [rax], 15
    jne LBB51_5
LBB51_2:
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax], 19
    mov rcx, qword ptr [rsp + 184]
    xor eax, eax
    cmp qword ptr [rcx], 15
    mov byte ptr [rsp + 71], al
    jne LBB51_4
    mov rax, qword ptr [rsp + 192]
    cmp qword ptr [rax], 15
    sete al
    mov byte ptr [rsp + 71], al
LBB51_4:
    mov al, byte ptr [rsp + 71]
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax + 8], rcx
    jmp LBB51_56
LBB51_5:
    mov rax, qword ptr [rsp + 184]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 160], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 168], rax
    mov rax, qword ptr [rsp + 192]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 144], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 152], rax
    cmp qword ptr [rsp + 160], 19
    je LBB51_9
    cmp qword ptr [rsp + 160], 20
    je LBB51_9
    cmp qword ptr [rsp + 160], 22
    jne LBB51_10
LBB51_9:
    mov qword ptr [rsp + 160], 0
    jmp LBB51_13
LBB51_10:
    cmp qword ptr [rsp + 160], 21
    jne LBB51_12
    mov qword ptr [rsp + 160], 1
LBB51_12:
    jmp LBB51_13
LBB51_13:
    jmp LBB51_14
LBB51_14:
    jmp LBB51_15
LBB51_15:
    cmp qword ptr [rsp + 144], 19
    je LBB51_18
    cmp qword ptr [rsp + 144], 20
    je LBB51_18
    cmp qword ptr [rsp + 144], 22
    jne LBB51_19
LBB51_18:
    mov qword ptr [rsp + 144], 0
    jmp LBB51_22
LBB51_19:
    cmp qword ptr [rsp + 144], 21
    jne LBB51_21
    mov qword ptr [rsp + 144], 1
LBB51_21:
    jmp LBB51_22
LBB51_22:
    jmp LBB51_23
LBB51_23:
    lea rax, [rsp + 160]
    mov qword ptr [rsp + 184], rax
    lea rax, [rsp + 144]
    mov qword ptr [rsp + 192], rax
    mov dword ptr [rsp + 140], 0
    mov rax, qword ptr [rsp + 184]
    cmp qword ptr [rax], 13
    je LBB51_25
    mov rax, qword ptr [rsp + 192]
    cmp qword ptr [rax], 13
    jne LBB51_28
LBB51_25:
    mov rcx, qword ptr [rsp + 184]
    call make_big_from_val
    mov qword ptr [rsp + 128], rax
    mov rcx, qword ptr [rsp + 192]
    call make_big_from_val
    mov qword ptr [rsp + 120], rax
    mov rax, qword ptr [rsp + 128]
    mov ecx, dword ptr [rax]
    mov rdx, qword ptr [rsp + 120]
    xor eax, eax
    cmp ecx, dword ptr [rdx]
    mov byte ptr [rsp + 70], al
    jne LBB51_27
    mov rax, qword ptr [rsp + 120]
    mov r9, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 120]
    mov r8, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 128]
    mov rdx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rax + 8]
    call cmp_mag
    cmp eax, 0
    sete al
    mov byte ptr [rsp + 70], al
LBB51_27:
    mov al, byte ptr [rsp + 70]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 140], eax
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax], 19
    movsxd rcx, dword ptr [rsp + 140]
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax + 8], rcx
    jmp LBB51_56
LBB51_28:
    mov rax, qword ptr [rsp + 184]
    cmp qword ptr [rax], 0
    jne LBB51_31
    mov rax, qword ptr [rsp + 192]
    cmp qword ptr [rax], 0
    jne LBB51_31
    mov rax, qword ptr [rsp + 184]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 192]
    cmp rax, qword ptr [rcx + 8]
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 140], eax
    jmp LBB51_55
LBB51_31:
    mov rax, qword ptr [rsp + 184]
    cmp qword ptr [rax], 1
    je LBB51_33
    mov rax, qword ptr [rsp + 192]
    cmp qword ptr [rax], 1
    jne LBB51_40
LBB51_33:
    mov rax, qword ptr [rsp + 184]
    cmp qword ptr [rax], 1
    jne LBB51_35
    mov rax, qword ptr [rsp + 184]
    movsd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 56], xmm0
    jmp LBB51_36
LBB51_35:
    mov rax, qword ptr [rsp + 184]
    cvtsi2sd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 56], xmm0
LBB51_36:
    movsd xmm0, qword ptr [rsp + 56]
    movsd qword ptr [rsp + 112], xmm0
    mov rax, qword ptr [rsp + 192]
    cmp qword ptr [rax], 1
    jne LBB51_38
    mov rax, qword ptr [rsp + 192]
    movsd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 48], xmm0
    jmp LBB51_39
LBB51_38:
    mov rax, qword ptr [rsp + 192]
    cvtsi2sd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 48], xmm0
LBB51_39:
    movsd xmm0, qword ptr [rsp + 48]
    movsd qword ptr [rsp + 104], xmm0
    movsd xmm0, qword ptr [rsp + 112]
    ucomisd xmm0, qword ptr [rsp + 104]
    sete al
    setnp cl
    and al, cl
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 140], eax
    jmp LBB51_54
LBB51_40:
    mov rax, qword ptr [rsp + 184]
    cmp qword ptr [rax], 5
    je LBB51_42
    mov rax, qword ptr [rsp + 184]
    cmp qword ptr [rax], 14
    jne LBB51_44
LBB51_42:
    mov rax, qword ptr [rsp + 184]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rsp + 192]
    cmp rax, qword ptr [rcx]
    jne LBB51_44
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax], 19
    mov rax, qword ptr [rsp + 160]
    mov qword ptr [rsp + 88], rax
    mov rax, qword ptr [rsp + 168]
    mov qword ptr [rsp + 96], rax
    mov rax, qword ptr [rsp + 144]
    mov qword ptr [rsp + 72], rax
    mov rax, qword ptr [rsp + 152]
    mov qword ptr [rsp + 80], rax
    lea rcx, [rsp + 88]
    lea rdx, [rsp + 72]
    call value_eq_raw
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax + 8], rcx
    jmp LBB51_56
LBB51_44:
    mov rax, qword ptr [rsp + 184]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rsp + 192]
    cmp rax, qword ptr [rcx]
    jne LBB51_52
    mov rax, qword ptr [rsp + 184]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 40], rax
    sub rax, 2
    je LBB51_46
    jmp LBB51_57
LBB51_57:
    mov rax, qword ptr [rsp + 40]
    sub rax, 3
    je LBB51_47
    jmp LBB51_58
LBB51_58:
    mov rax, qword ptr [rsp + 40]
    sub rax, 4
    je LBB51_48
    jmp LBB51_59
LBB51_59:
    mov rax, qword ptr [rsp + 40]
    sub rax, 11
    je LBB51_49
    jmp LBB51_50
LBB51_46:
    mov rax, qword ptr [rsp + 192]
    mov rdx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 184]
    mov rcx, qword ptr [rax + 8]
    call my_strcmp
    cmp eax, 0
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 140], eax
    jmp LBB51_51
LBB51_47:
    mov dword ptr [rsp + 140], 1
    jmp LBB51_51
LBB51_48:
    mov dword ptr [rsp + 140], 1
    jmp LBB51_51
LBB51_49:
    mov rax, qword ptr [rsp + 184]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 192]
    cmp rax, qword ptr [rcx + 8]
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 140], eax
    jmp LBB51_51
LBB51_50:
    mov dword ptr [rsp + 140], 0
LBB51_51:
    jmp LBB51_52
LBB51_52:
    jmp LBB51_53
LBB51_53:
    jmp LBB51_54
LBB51_54:
    jmp LBB51_55
LBB51_55:
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax], 19
    movsxd rcx, dword ptr [rsp + 140]
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax + 8], rcx
LBB51_56:
    add rsp, 200
    ret
runtime_eq ENDP

; runtime_exc_init
runtime_exc_init PROC
    sub rsp, 104
    mov qword ptr [rsp + 96], rdx
    mov qword ptr [rsp + 88], rcx
    cmp qword ptr [rsp + 88], 0
    jne LBB179_2
    jmp LBB179_11
LBB179_2:
    lea rax, [rip + Lstr_0001]
    mov qword ptr [rsp + 80], rax
    cmp qword ptr [rsp + 96], 0
    je LBB179_7
    mov rdx, qword ptr [rsp + 96]
    lea rcx, [rsp + 64]
    call runtime_str
    cmp qword ptr [rsp + 64], 2
    jne LBB179_6
    cmp qword ptr [rsp + 72], 0
    je LBB179_6
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rsp + 80], rax
LBB179_6:
    jmp LBB179_7
LBB179_7:
    mov rax, qword ptr [rsp + 88]
    cmp qword ptr [rax], 11
    jne LBB179_9
    mov qword ptr [rsp + 48], 2
    mov rcx, qword ptr [rsp + 80]
    call my_strdup
    mov qword ptr [rsp + 56], rax
    mov rcx, qword ptr [rsp + 88]
    lea rdx, [rip + Lstr_0181]
    lea r8, [rsp + 48]
    call runtime_set_attr
    jmp LBB179_11
LBB179_9:
    mov rax, qword ptr [rsp + 88]
    cmp qword ptr [rax], 16
    jne LBB179_11
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 40], rax
    mov rcx, qword ptr [rsp + 80]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
LBB179_11:
    add rsp, 104
    ret
runtime_exc_init ENDP

; runtime_exc_match
runtime_exc_match PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov dword ptr [rsp + 36], 0
    cmp dword ptr [rip + exc_active], 0
    je LBB180_15
    cmp qword ptr [rsp + 48], 0
    jne LBB180_3
    mov dword ptr [rsp + 36], 1
    jmp LBB180_14
LBB180_3:
    mov rcx, qword ptr [rsp + 48]
    lea rdx, [rip + Lstr_0104]
    call my_strcmp
    cmp eax, 0
    jne LBB180_5
    mov dword ptr [rsp + 36], 1
    jmp LBB180_13
LBB180_5:
    cmp dword ptr [rip + exc_value_set], 0
    je LBB180_8
    cmp qword ptr [rip + exc_class], 0
    je LBB180_8
    mov rdx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rip + exc_class]
    xor r8d, r8d
    call exc_class_matches
    mov dword ptr [rsp + 36], eax
    jmp LBB180_12
LBB180_8:
    cmp qword ptr [rip + exc_class], 0
    je LBB180_10
    mov rdx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rip + exc_class]
    xor r8d, r8d
    call exc_class_matches
    mov dword ptr [rsp + 36], eax
    jmp LBB180_11
LBB180_10:
    mov rdx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rip + exc_type]
    call my_strcmp
    cmp eax, 0
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 36], eax
LBB180_11:
    jmp LBB180_12
LBB180_12:
    jmp LBB180_13
LBB180_13:
    jmp LBB180_14
LBB180_14:
    jmp LBB180_15
LBB180_15:
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], 19
    movsxd rcx, dword ptr [rsp + 36]
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
    add rsp, 56
    ret
runtime_exc_match ENDP

; runtime_expect_len
runtime_expect_len PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 5
    je LBB164_4
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 14
    je LBB164_4
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 2
    je LBB164_4
    jmp LBB164_9
LBB164_4:
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 2
    jne LBB164_6
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rax + 8]
    call my_strlen
    mov qword ptr [rsp + 40], rax
    jmp LBB164_7
LBB164_6:
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 40], rax
LBB164_7:
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rsp + 48], rax
    mov rax, qword ptr [rsp + 48]
    cmp rax, qword ptr [rsp + 64]
    je LBB164_9
    lea rcx, [rip + Lstr_0165]
    call runtime_raise_error
LBB164_9:
    add rsp, 72
    ret
runtime_expect_len ENDP

; runtime_export_from_wide
runtime_export_from_wide PROC
    sub rsp, 40
    mov qword ptr [rsp + 32], rcx
    mov rcx, qword ptr [rsp + 32]
    call dll_utf16_to_utf8
    add rsp, 40
    ret
runtime_export_from_wide ENDP

; runtime_export_to_wide
runtime_export_to_wide PROC
    sub rsp, 56
    mov qword ptr [rsp + 40], rcx
    cmp qword ptr [rsp + 40], 0
    je LBB210_2
    mov rax, qword ptr [rsp + 40]
    cmp qword ptr [rax], 2
    je LBB210_3
LBB210_2:
    lea rcx, [rip + Lstr_0001]
    call dll_utf8_to_utf16
    mov qword ptr [rsp + 48], rax
    jmp LBB210_4
LBB210_3:
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rax + 8]
    call dll_utf8_to_utf16
    mov qword ptr [rsp + 48], rax
LBB210_4:
    mov rax, qword ptr [rsp + 48]
    add rsp, 56
    ret
runtime_export_to_wide ENDP

; runtime_float
runtime_float PROC
    sub rsp, 104
    mov qword ptr [rsp + 96], rdx
    mov qword ptr [rsp + 88], rcx
    mov rcx, qword ptr [rsp + 96]
    call deref_ptr
    mov qword ptr [rsp + 96], rax
    mov rax, qword ptr [rsp + 96]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 72], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 80], rax
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rax], 1
    cmp qword ptr [rsp + 72], 1
    je LBB62_2
    cmp qword ptr [rsp + 72], 21
    jne LBB62_3
LBB62_2:
    movsd xmm0, qword ptr [rsp + 80]
    mov rax, qword ptr [rsp + 88]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB62_26
LBB62_3:
    cmp qword ptr [rsp + 72], 0
    je LBB62_7
    cmp qword ptr [rsp + 72], 20
    je LBB62_7
    cmp qword ptr [rsp + 72], 22
    je LBB62_7
    cmp qword ptr [rsp + 72], 19
    jne LBB62_8
LBB62_7:
    cvtsi2sd xmm0, qword ptr [rsp + 80]
    mov rax, qword ptr [rsp + 88]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB62_25
LBB62_8:
    cmp qword ptr [rsp + 72], 13
    jne LBB62_16
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rsp + 64], rax
    xorps xmm0, xmm0
    movsd qword ptr [rsp + 56], xmm0
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 16]
    mov qword ptr [rsp + 48], rax
LBB62_10:
    mov rax, qword ptr [rsp + 48]
    mov rcx, rax
    add rcx, -1
    mov qword ptr [rsp + 48], rcx
    cmp rax, 0
    jbe LBB62_12
    movsd xmm0, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 48]
    mov eax, dword ptr [rax + 4*rcx]
    cvtsi2sd xmm1, rax
    movsd xmm2, qword ptr [rip + Lreal_41f0000000000000]
    mulsd xmm0, xmm2
    addsd xmm0, xmm1
    movsd qword ptr [rsp + 56], xmm0
    jmp LBB62_10
LBB62_12:
    mov rax, qword ptr [rsp + 64]
    cmp dword ptr [rax], 0
    jge LBB62_14
    movsd xmm0, qword ptr [rsp + 56]
    movq rax, xmm0
    mov rcx, -9223372036854775808
    xor rax, rcx
    movq xmm0, rax
    movsd qword ptr [rsp + 40], xmm0
    jmp LBB62_15
LBB62_14:
    movsd xmm0, qword ptr [rsp + 56]
    movsd qword ptr [rsp + 40], xmm0
LBB62_15:
    movsd xmm0, qword ptr [rsp + 40]
    mov rax, qword ptr [rsp + 88]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB62_24
LBB62_16:
    cmp qword ptr [rsp + 72], 2
    jne LBB62_22
    call load_ucrt
    cmp eax, 0
    je LBB62_20
    cmp qword ptr [rip + g_strtod], 0
    je LBB62_20
    mov rax, qword ptr [rip + g_strtod]
    mov rcx, qword ptr [rsp + 80]
    xor edx, edx
    call rax
    mov rax, qword ptr [rsp + 88]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB62_21
LBB62_20:
    mov rax, qword ptr [rsp + 88]
    xorps xmm0, xmm0
    movsd qword ptr [rax + 8], xmm0
LBB62_21:
    jmp LBB62_23
LBB62_22:
    mov rax, qword ptr [rsp + 88]
    xorps xmm0, xmm0
    movsd qword ptr [rax + 8], xmm0
LBB62_23:
    jmp LBB62_24
LBB62_24:
    jmp LBB62_25
LBB62_25:
    jmp LBB62_26
LBB62_26:
    add rsp, 104
    ret
runtime_float ENDP

; runtime_floordiv
runtime_floordiv PROC
    sub rsp, 136
    mov qword ptr [rsp + 128], r8
    mov qword ptr [rsp + 120], rdx
    mov qword ptr [rsp + 112], rcx
    mov rcx, qword ptr [rsp + 120]
    call deref_ptr
    mov qword ptr [rsp + 120], rax
    mov rcx, qword ptr [rsp + 128]
    call deref_ptr
    mov qword ptr [rsp + 128], rax
    mov rdx, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 120]
    call reject_unknown
    mov rcx, qword ptr [rsp + 120]
    mov al, 1
    cmp qword ptr [rcx], 21
    mov byte ptr [rsp + 39], al
    je LBB44_2
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 21
    sete al
    mov byte ptr [rsp + 39], al
LBB44_2:
    mov al, byte ptr [rsp + 39]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 108], eax
    mov rcx, qword ptr [rsp + 120]
    mov al, 1
    cmp qword ptr [rcx], 22
    mov byte ptr [rsp + 38], al
    je LBB44_4
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 22
    sete al
    mov byte ptr [rsp + 38], al
LBB44_4:
    mov al, byte ptr [rsp + 38]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 104], eax
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 88], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 96], rax
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 72], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 80], rax
    cmp qword ptr [rsp + 88], 19
    je LBB44_8
    cmp qword ptr [rsp + 88], 20
    je LBB44_8
    cmp qword ptr [rsp + 88], 22
    jne LBB44_9
LBB44_8:
    mov qword ptr [rsp + 88], 0
    jmp LBB44_12
LBB44_9:
    cmp qword ptr [rsp + 88], 21
    jne LBB44_11
    mov qword ptr [rsp + 88], 1
LBB44_11:
    jmp LBB44_12
LBB44_12:
    jmp LBB44_13
LBB44_13:
    jmp LBB44_14
LBB44_14:
    cmp qword ptr [rsp + 72], 19
    je LBB44_17
    cmp qword ptr [rsp + 72], 20
    je LBB44_17
    cmp qword ptr [rsp + 72], 22
    jne LBB44_18
LBB44_17:
    mov qword ptr [rsp + 72], 0
    jmp LBB44_21
LBB44_18:
    cmp qword ptr [rsp + 72], 21
    jne LBB44_20
    mov qword ptr [rsp + 72], 1
LBB44_20:
    jmp LBB44_21
LBB44_21:
    jmp LBB44_22
LBB44_22:
    lea rax, [rsp + 88]
    mov qword ptr [rsp + 120], rax
    lea rax, [rsp + 72]
    mov qword ptr [rsp + 128], rax
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 0
    jne LBB44_25
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax + 8], 0
    jne LBB44_25
    lea rcx, [rip + Lstr_0129]
    call runtime_raise_error
LBB44_25:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 0
    jne LBB44_28
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 0
    jne LBB44_28
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 120]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 128]
    cqo
    idiv qword ptr [rcx + 8]
    mov rcx, rax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    mov edx, dword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 112]
    call i32_finish
    jmp LBB44_39
LBB44_28:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 1
    je LBB44_30
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 1
    jne LBB44_35
LBB44_30:
    mov rcx, qword ptr [rsp + 120]
    call val_double
    movsd qword ptr [rsp + 64], xmm0
    mov rcx, qword ptr [rsp + 128]
    call val_double
    movsd qword ptr [rsp + 56], xmm0
    movsd xmm0, qword ptr [rsp + 56]
    xorps xmm1, xmm1
    ucomisd xmm0, xmm1
    jne LBB44_32
    jp LBB44_32
    lea rcx, [rip + Lstr_0129]
    call runtime_raise_error
LBB44_32:
    movsd xmm0, qword ptr [rsp + 64]
    divsd xmm0, qword ptr [rsp + 56]
    movsd qword ptr [rsp + 48], xmm0
    cvttsd2si rax, qword ptr [rsp + 48]
    mov qword ptr [rsp + 40], rax
    cvtsi2sd xmm0, qword ptr [rsp + 40]
    ucomisd xmm0, qword ptr [rsp + 48]
    jbe LBB44_34
    mov rax, qword ptr [rsp + 40]
    add rax, -1
    mov qword ptr [rsp + 40], rax
LBB44_34:
    mov edx, dword ptr [rsp + 108]
    mov eax, 1
    mov ecx, 21
    cmp edx, 0
    cmovne eax, ecx
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], rcx
    cvtsi2sd xmm0, qword ptr [rsp + 40]
    mov rax, qword ptr [rsp + 112]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB44_39
LBB44_35:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 13
    je LBB44_37
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 13
    jne LBB44_38
LBB44_37:
    lea rcx, [rip + Lstr_0115]
    call runtime_raise_error
    jmp LBB44_39
LBB44_38:
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], 0
LBB44_39:
    add rsp, 136
    ret
runtime_floordiv ENDP

; runtime_free
runtime_free PROC
    sub rsp, 40
    mov qword ptr [rsp + 32], rcx
    mov rcx, qword ptr [rsp + 32]
    call value_destroy
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], 3
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 8], 0
    add rsp, 40
    ret
runtime_free ENDP

; runtime_free_attr
runtime_free_attr PROC
    sub rsp, 104
    mov qword ptr [rsp + 96], rdx
    mov qword ptr [rsp + 88], rcx
    cmp qword ptr [rsp + 88], 0
    jne LBB195_2
    jmp LBB195_15
LBB195_2:
    mov rax, qword ptr [rsp + 88]
    cmp qword ptr [rax], 11
    jne LBB195_10
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 80], rax
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 72], rax
LBB195_4:
    cmp qword ptr [rsp + 72], 0
    je LBB195_9
    mov rdx, qword ptr [rsp + 96]
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rax]
    call my_strcmp
    cmp eax, 0
    jne LBB195_7
    mov rcx, qword ptr [rsp + 72]
    add rcx, 8
    call value_destroy
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], 3
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 16], 0
    jmp LBB195_15
LBB195_7:
    jmp LBB195_8
LBB195_8:
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 72], rax
    jmp LBB195_4
LBB195_9:
    jmp LBB195_15
LBB195_10:
    mov rax, qword ptr [rsp + 88]
    cmp qword ptr [rax], 6
    jne LBB195_14
    mov qword ptr [rsp + 56], 2
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rsp + 64], rax
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 32], rax
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rsp + 40], rax
    lea rdx, [rsp + 32]
    call dict_find
    mov qword ptr [rsp + 48], rax
    cmp qword ptr [rsp + 48], 0
    je LBB195_13
    mov rcx, qword ptr [rsp + 48]
    add rcx, 16
    call value_destroy
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 16], 3
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 24], 0
LBB195_13:
    jmp LBB195_14
LBB195_14:
    jmp LBB195_15
LBB195_15:
    add rsp, 104
    ret
runtime_free_attr ENDP

; runtime_free_item
runtime_free_item PROC
    sub rsp, 104
    mov qword ptr [rsp + 96], rdx
    mov qword ptr [rsp + 88], rcx
    cmp qword ptr [rsp + 88], 0
    je LBB194_2
    cmp qword ptr [rsp + 96], 0
    jne LBB194_3
LBB194_2:
    jmp LBB194_18
LBB194_3:
    mov rax, qword ptr [rsp + 88]
    cmp qword ptr [rax], 5
    je LBB194_5
    mov rax, qword ptr [rsp + 88]
    cmp qword ptr [rax], 14
    jne LBB194_13
LBB194_5:
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 80], rax
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 0
    jne LBB194_12
    mov rax, qword ptr [rsp + 96]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 72], rax
    cmp qword ptr [rsp + 72], 0
    jge LBB194_8
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax]
    add rax, qword ptr [rsp + 72]
    mov qword ptr [rsp + 72], rax
LBB194_8:
    cmp qword ptr [rsp + 72], 0
    jl LBB194_11
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rsp + 80]
    cmp rax, qword ptr [rcx]
    jge LBB194_11
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 72]
    shl rax, 4
    add rcx, rax
    call value_destroy
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 72]
    shl rcx, 4
    add rax, rcx
    mov qword ptr [rax], 3
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 72]
    shl rcx, 4
    add rax, rcx
    mov qword ptr [rax + 8], 0
LBB194_11:
    jmp LBB194_12
LBB194_12:
    jmp LBB194_18
LBB194_13:
    mov rax, qword ptr [rsp + 88]
    cmp qword ptr [rax], 6
    jne LBB194_17
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 64], rax
    mov rax, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 64]
    mov rdx, qword ptr [rax]
    mov qword ptr [rsp + 40], rdx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    lea rdx, [rsp + 40]
    call dict_find
    mov qword ptr [rsp + 56], rax
    cmp qword ptr [rsp + 56], 0
    je LBB194_16
    mov rcx, qword ptr [rsp + 56]
    add rcx, 16
    call value_destroy
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 16], 3
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 24], 0
LBB194_16:
    jmp LBB194_17
LBB194_17:
    jmp LBB194_18
LBB194_18:
    add rsp, 104
    ret
runtime_free_item ENDP

; runtime_func_captures
runtime_func_captures PROC
    sub rsp, 24
    mov qword ptr [rsp + 16], rdx
    mov qword ptr [rsp + 8], rcx
    cmp qword ptr [rsp + 8], 0
    je LBB80_3
    mov rax, qword ptr [rsp + 8]
    cmp qword ptr [rax], 9
    jne LBB80_3
    cmp qword ptr [rsp + 16], 0
    jne LBB80_4
LBB80_3:
    jmp LBB80_7
LBB80_4:
    mov rax, qword ptr [rsp + 16]
    cmp qword ptr [rax], 6
    je LBB80_6
    jmp LBB80_7
LBB80_6:
    mov rax, qword ptr [rsp + 8]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp], rax
    mov rax, qword ptr [rsp + 16]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp]
    mov qword ptr [rax + 48], rcx
LBB80_7:
    add rsp, 24
    ret
runtime_func_captures ENDP

; runtime_func_set_defaults
runtime_func_set_defaults PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 9
    je LBB89_2
    jmp LBB89_8
LBB89_2:
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    mov rax, qword ptr [rsp + 48]
    cmp dword ptr [rax + 16], 0
    jg LBB89_4
    jmp LBB89_8
LBB89_4:
    mov rax, qword ptr [rsp + 48]
    movsxd rcx, dword ptr [rax + 16]
    shl rcx, 4
    call no_crt_alloc
    mov rcx, rax
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 24], rcx
    mov dword ptr [rsp + 44], 0
LBB89_5:
    mov eax, dword ptr [rsp + 44]
    mov rcx, qword ptr [rsp + 48]
    cmp eax, dword ptr [rcx + 16]
    jge LBB89_8
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 24]
    movsxd rcx, dword ptr [rsp + 44]
    shl rcx, 4
    add rax, rcx
    mov rcx, qword ptr [rsp + 64]
    movsxd rdx, dword ptr [rsp + 44]
    shl rdx, 4
    add rcx, rdx
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
    mov eax, dword ptr [rsp + 44]
    add eax, 1
    mov dword ptr [rsp + 44], eax
    jmp LBB89_5
LBB89_8:
    add rsp, 72
    ret
runtime_func_set_defaults ENDP

; runtime_ge
runtime_ge PROC
    sub rsp, 136
    mov qword ptr [rsp + 128], r8
    mov qword ptr [rsp + 120], rdx
    mov qword ptr [rsp + 112], rcx
    mov rcx, qword ptr [rsp + 120]
    call deref_ptr
    mov qword ptr [rsp + 120], rax
    mov rcx, qword ptr [rsp + 128]
    call deref_ptr
    mov qword ptr [rsp + 128], rax
    mov rdx, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 120]
    call reject_unknown
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 96], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 104], rax
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 80], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 88], rax
    cmp qword ptr [rsp + 96], 19
    je LBB58_4
    cmp qword ptr [rsp + 96], 20
    je LBB58_4
    cmp qword ptr [rsp + 96], 22
    jne LBB58_5
LBB58_4:
    mov qword ptr [rsp + 96], 0
    jmp LBB58_8
LBB58_5:
    cmp qword ptr [rsp + 96], 21
    jne LBB58_7
    mov qword ptr [rsp + 96], 1
LBB58_7:
    jmp LBB58_8
LBB58_8:
    jmp LBB58_9
LBB58_9:
    jmp LBB58_10
LBB58_10:
    cmp qword ptr [rsp + 80], 19
    je LBB58_13
    cmp qword ptr [rsp + 80], 20
    je LBB58_13
    cmp qword ptr [rsp + 80], 22
    jne LBB58_14
LBB58_13:
    mov qword ptr [rsp + 80], 0
    jmp LBB58_17
LBB58_14:
    cmp qword ptr [rsp + 80], 21
    jne LBB58_16
    mov qword ptr [rsp + 80], 1
LBB58_16:
    jmp LBB58_17
LBB58_17:
    jmp LBB58_18
LBB58_18:
    lea rax, [rsp + 96]
    mov qword ptr [rsp + 120], rax
    lea rax, [rsp + 80]
    mov qword ptr [rsp + 128], rax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 19
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 2
    jne LBB58_21
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 2
    jne LBB58_21
    mov rax, qword ptr [rsp + 128]
    mov rdx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax + 8]
    call my_strcmp
    cmp eax, 0
    setge al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB58_40
LBB58_21:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 1
    je LBB58_23
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 1
    jne LBB58_30
LBB58_23:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 1
    jne LBB58_25
    mov rax, qword ptr [rsp + 120]
    movsd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 40], xmm0
    jmp LBB58_26
LBB58_25:
    mov rax, qword ptr [rsp + 120]
    cvtsi2sd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 40], xmm0
LBB58_26:
    movsd xmm0, qword ptr [rsp + 40]
    movsd qword ptr [rsp + 72], xmm0
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 1
    jne LBB58_28
    mov rax, qword ptr [rsp + 128]
    movsd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 32], xmm0
    jmp LBB58_29
LBB58_28:
    mov rax, qword ptr [rsp + 128]
    cvtsi2sd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 32], xmm0
LBB58_29:
    movsd xmm0, qword ptr [rsp + 32]
    movsd qword ptr [rsp + 64], xmm0
    movsd xmm0, qword ptr [rsp + 72]
    ucomisd xmm0, qword ptr [rsp + 64]
    setae al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB58_40
LBB58_30:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 13
    je LBB58_32
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 13
    jne LBB58_39
LBB58_32:
    mov rcx, qword ptr [rsp + 120]
    call make_big_from_val
    mov qword ptr [rsp + 56], rax
    mov rcx, qword ptr [rsp + 128]
    call make_big_from_val
    mov qword ptr [rsp + 48], rax
    mov rax, qword ptr [rsp + 56]
    mov eax, dword ptr [rax]
    mov rcx, qword ptr [rsp + 48]
    cmp eax, dword ptr [rcx]
    je LBB58_34
    mov rax, qword ptr [rsp + 56]
    mov eax, dword ptr [rax]
    mov rcx, qword ptr [rsp + 48]
    cmp eax, dword ptr [rcx]
    setg al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB58_38
LBB58_34:
    mov rax, qword ptr [rsp + 56]
    cmp dword ptr [rax], 0
    jne LBB58_36
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], 1
    jmp LBB58_37
LBB58_36:
    mov rax, qword ptr [rsp + 48]
    mov r9, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 48]
    mov r8, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 56]
    mov rdx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rax + 8]
    call cmp_mag
    cmp eax, 0
    setge al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
LBB58_37:
    jmp LBB58_38
LBB58_38:
    jmp LBB58_40
LBB58_39:
    mov rax, qword ptr [rsp + 120]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 128]
    cmp rax, qword ptr [rcx + 8]
    setge al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
LBB58_40:
    add rsp, 136
    ret
runtime_ge ENDP

; runtime_get_attr
runtime_get_attr PROC
    sub rsp, 632
    mov qword ptr [rsp + 624], r8
    mov qword ptr [rsp + 616], rdx
    mov qword ptr [rsp + 608], rcx
    mov rax, qword ptr [rsp + 616]
    cmp qword ptr [rax], 27
    jne LBB100_6
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0099]
    call my_strcmp
    cmp eax, 0
    jne LBB100_3
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 184], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 592]
    lea r8, [rip + iter_method_iter]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 184]
    mov rcx, qword ptr [rsp + 592]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 600]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_3:
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0100]
    call my_strcmp
    cmp eax, 0
    jne LBB100_5
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 176], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 576]
    lea r8, [rip + iter_method_next]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 176]
    mov rcx, qword ptr [rsp + 576]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 584]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_5:
    mov rcx, qword ptr [rsp + 624]
    call is_dunder
    mov edx, eax
    mov eax, 4
    mov ecx, 3
    cmp edx, 0
    cmovne eax, ecx
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax], rcx
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], 0
    jmp LBB100_91
LBB100_6:
    mov rax, qword ptr [rsp + 616]
    cmp qword ptr [rax], 5
    je LBB100_11
    mov rax, qword ptr [rsp + 616]
    cmp qword ptr [rax], 14
    je LBB100_11
    mov rax, qword ptr [rsp + 616]
    cmp qword ptr [rax], 2
    je LBB100_11
    mov rax, qword ptr [rsp + 616]
    cmp qword ptr [rax], 6
    je LBB100_11
    mov rax, qword ptr [rsp + 616]
    cmp qword ptr [rax], 24
    jne LBB100_13
LBB100_11:
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0099]
    call my_strcmp
    cmp eax, 0
    jne LBB100_13
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 168], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 560]
    lea r8, [rip + iter_method_iter]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 168]
    mov rcx, qword ptr [rsp + 560]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 568]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_13:
    mov rax, qword ptr [rsp + 616]
    cmp qword ptr [rax], 25
    jne LBB100_15
    mov r8, qword ptr [rsp + 624]
    mov rdx, qword ptr [rsp + 616]
    mov rcx, qword ptr [rsp + 608]
    call runtime_struct_get_field
    jmp LBB100_91
LBB100_15:
    mov rax, qword ptr [rsp + 616]
    cmp qword ptr [rax], 8
    jne LBB100_19
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0036]
    call my_strcmp
    cmp eax, 0
    jne LBB100_18
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 160], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 544]
    lea r8, [rip + runtime_code_run]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 160]
    mov rcx, qword ptr [rsp + 544]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 552]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_18:
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], 0
    jmp LBB100_91
LBB100_19:
    mov rax, qword ptr [rsp + 616]
    cmp qword ptr [rax], 18
    jne LBB100_24
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax], 2
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0097]
    call my_strcmp
    cmp eax, 0
    jne LBB100_22
    mov rax, qword ptr [rsp + 616]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 152], rax
    jmp LBB100_23
LBB100_22:
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov qword ptr [rsp + 152], rax
LBB100_23:
    mov rcx, qword ptr [rsp + 152]
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_24:
    mov rax, qword ptr [rsp + 616]
    cmp qword ptr [rax], 16
    jne LBB100_32
    mov rax, qword ptr [rsp + 616]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 536], rax
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax], 2
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0093]
    call my_strcmp
    cmp eax, 0
    jne LBB100_27
    mov rax, qword ptr [rsp + 536]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_31
LBB100_27:
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0097]
    call my_strcmp
    cmp eax, 0
    jne LBB100_29
    mov rax, qword ptr [rsp + 536]
    mov rcx, qword ptr [rax]
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_30
LBB100_29:
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], rcx
LBB100_30:
    jmp LBB100_31
LBB100_31:
    jmp LBB100_91
LBB100_32:
    mov rax, qword ptr [rsp + 616]
    cmp qword ptr [rax], 17
    jne LBB100_38
    mov rax, qword ptr [rsp + 616]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 528], rax
    mov rdx, qword ptr [rsp + 624]
    mov rax, qword ptr [rsp + 528]
    mov rcx, qword ptr [rax]
    call find_attr
    mov qword ptr [rsp + 520], rax
    cmp qword ptr [rsp + 520], 0
    je LBB100_35
    mov rax, qword ptr [rsp + 608]
    mov rcx, qword ptr [rsp + 520]
    mov rdx, qword ptr [rcx + 8]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 16]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_35:
    mov rdx, qword ptr [rsp + 624]
    mov rax, qword ptr [rsp + 528]
    mov rcx, qword ptr [rax + 8]
    call find_method
    mov qword ptr [rsp + 512], rax
    cmp qword ptr [rsp + 512], 0
    je LBB100_37
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax], 12
    mov rdx, qword ptr [rsp + 512]
    mov rax, qword ptr [rsp + 528]
    mov rcx, qword ptr [rax]
    call make_bound
    mov rcx, rax
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_37:
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], 0
    jmp LBB100_91
LBB100_38:
    mov rax, qword ptr [rsp + 616]
    cmp qword ptr [rax], 2
    jne LBB100_56
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0069]
    call my_strcmp
    cmp eax, 0
    jne LBB100_41
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 144], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 496]
    lea r8, [rip + str_method_upper]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 144]
    mov rcx, qword ptr [rsp + 496]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 504]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_41:
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0063]
    call my_strcmp
    cmp eax, 0
    jne LBB100_43
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 136], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 480]
    lea r8, [rip + str_method_lower]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 136]
    mov rcx, qword ptr [rsp + 480]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 488]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_43:
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0061]
    call my_strcmp
    cmp eax, 0
    jne LBB100_45
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 128], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 464]
    lea r8, [rip + str_method_strip]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 464]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 472]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_45:
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0059]
    call my_strcmp
    cmp eax, 0
    jne LBB100_47
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 120], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 448]
    lea r8, [rip + str_method_split]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rsp + 448]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 456]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_47:
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0046]
    call my_strcmp
    cmp eax, 0
    jne LBB100_49
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 112], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 432]
    lea r8, [rip + str_method_join]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 112]
    mov rcx, qword ptr [rsp + 432]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 440]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_49:
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0044]
    call my_strcmp
    cmp eax, 0
    jne LBB100_51
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 104], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 416]
    lea r8, [rip + str_method_find]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 416]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 424]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_51:
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0088]
    call my_strcmp
    cmp eax, 0
    jne LBB100_53
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 96], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 400]
    lea r8, [rip + str_method_replace]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 400]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 408]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_53:
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0075]
    call my_strcmp
    cmp eax, 0
    jne LBB100_55
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 88], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 384]
    lea r8, [rip + str_method_format]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 384]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 392]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_55:
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], 0
    jmp LBB100_91
LBB100_56:
    mov rax, qword ptr [rsp + 616]
    cmp qword ptr [rax], 6
    jne LBB100_68
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0031]
    call my_strcmp
    cmp eax, 0
    jne LBB100_59
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 80], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 368]
    lea r8, [rip + dict_method_get]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 368]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 376]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_59:
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0030]
    call my_strcmp
    cmp eax, 0
    jne LBB100_61
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 72], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 352]
    lea r8, [rip + dict_method_has]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rsp + 352]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 360]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_61:
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0052]
    call my_strcmp
    cmp eax, 0
    jne LBB100_63
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 64], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 336]
    lea r8, [rip + dict_method_keys]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 336]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 344]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_63:
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0078]
    call my_strcmp
    cmp eax, 0
    jne LBB100_65
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 56], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 320]
    lea r8, [rip + dict_method_values]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 320]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 328]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_65:
    mov qword ptr [rsp + 304], 2
    mov rax, qword ptr [rsp + 624]
    mov qword ptr [rsp + 312], rax
    mov rax, qword ptr [rsp + 616]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 304]
    mov qword ptr [rsp + 280], rax
    mov rax, qword ptr [rsp + 312]
    mov qword ptr [rsp + 288], rax
    lea rdx, [rsp + 280]
    call dict_find
    mov qword ptr [rsp + 296], rax
    cmp qword ptr [rsp + 296], 0
    je LBB100_67
    mov rax, qword ptr [rsp + 608]
    mov rcx, qword ptr [rsp + 296]
    mov rdx, qword ptr [rcx + 16]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 24]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_67:
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], 0
    jmp LBB100_91
LBB100_68:
    mov rax, qword ptr [rsp + 616]
    cmp qword ptr [rax], 5
    jne LBB100_76
    mov rcx, qword ptr [rsp + 616]
    call deref_ptr
    mov qword ptr [rsp + 616], rax
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0086]
    call my_strcmp
    cmp eax, 0
    jne LBB100_71
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 48], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 264]
    lea r8, [rip + builtin_list_append]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 264]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 272]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_71:
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0038]
    call my_strcmp
    cmp eax, 0
    jne LBB100_73
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 40], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 248]
    lea r8, [rip + builtin_list_pop]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 248]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 256]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_73:
    mov rcx, qword ptr [rsp + 624]
    lea rdx, [rip + Lstr_0066]
    call my_strcmp
    cmp eax, 0
    jne LBB100_75
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rsp + 32], rax
    mov rdx, qword ptr [rsp + 616]
    lea rcx, [rsp + 232]
    lea r8, [rip + builtin_list_clear]
    call make_bound_builtin
    mov rax, qword ptr [rsp + 32]
    mov rcx, qword ptr [rsp + 232]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 240]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_75:
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], 0
    jmp LBB100_91
LBB100_76:
    mov rax, qword ptr [rsp + 616]
    cmp qword ptr [rax], 11
    jne LBB100_84
    mov rax, qword ptr [rsp + 616]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 224], rax
    mov rdx, qword ptr [rsp + 624]
    mov rcx, qword ptr [rsp + 224]
    call find_attr
    mov qword ptr [rsp + 216], rax
    cmp qword ptr [rsp + 216], 0
    je LBB100_79
    mov rax, qword ptr [rsp + 608]
    mov rcx, qword ptr [rsp + 216]
    mov rdx, qword ptr [rcx + 8]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 16]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_79:
    mov rdx, qword ptr [rsp + 624]
    mov rax, qword ptr [rsp + 224]
    mov rcx, qword ptr [rax]
    call find_method
    mov qword ptr [rsp + 208], rax
    cmp qword ptr [rsp + 208], 0
    je LBB100_81
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax], 12
    mov rdx, qword ptr [rsp + 208]
    mov rcx, qword ptr [rsp + 224]
    call make_bound
    mov rcx, rax
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_81:
    mov rcx, qword ptr [rsp + 624]
    call is_dunder
    cmp eax, 0
    je LBB100_83
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax], 3
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], 0
    jmp LBB100_91
LBB100_83:
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], 0
    jmp LBB100_91
LBB100_84:
    mov rax, qword ptr [rsp + 616]
    cmp qword ptr [rax], 10
    jne LBB100_90
    mov rax, qword ptr [rsp + 616]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 200], rax
    mov rdx, qword ptr [rsp + 624]
    mov rcx, qword ptr [rsp + 200]
    call find_method
    mov qword ptr [rsp + 192], rax
    cmp qword ptr [rsp + 192], 0
    je LBB100_87
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax], 9
    mov rax, qword ptr [rsp + 192]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], rcx
    jmp LBB100_91
LBB100_87:
    mov rcx, qword ptr [rsp + 624]
    call is_dunder
    cmp eax, 0
    je LBB100_89
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax], 3
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], 0
    jmp LBB100_91
LBB100_89:
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], 0
    jmp LBB100_91
LBB100_90:
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 608]
    mov qword ptr [rax + 8], 0
LBB100_91:
    add rsp, 632
    ret
runtime_get_attr ENDP

; runtime_get_attr_opt
runtime_get_attr_opt PROC
    sub rsp, 120
    mov qword ptr [rsp + 104], r8
    mov qword ptr [rsp + 96], rdx
    mov qword ptr [rsp + 88], rcx
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 11
    jne LBB168_6
    mov rax, qword ptr [rsp + 96]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 72], rax
    mov rdx, qword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 72]
    call find_attr
    mov qword ptr [rsp + 64], rax
    cmp qword ptr [rsp + 64], 0
    je LBB168_3
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 64]
    mov rdx, qword ptr [rcx + 8]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 16]
    mov qword ptr [rax + 8], rcx
    mov qword ptr [rsp + 112], 1
    jmp LBB168_13
LBB168_3:
    mov rdx, qword ptr [rsp + 104]
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rax]
    call find_method
    mov qword ptr [rsp + 56], rax
    cmp qword ptr [rsp + 56], 0
    je LBB168_5
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rax], 12
    mov rdx, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 72]
    call make_bound
    mov rcx, rax
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rax + 8], rcx
    mov qword ptr [rsp + 112], 1
    jmp LBB168_13
LBB168_5:
    mov qword ptr [rsp + 112], 0
    jmp LBB168_13
LBB168_6:
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 10
    jne LBB168_10
    mov rax, qword ptr [rsp + 96]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    mov rdx, qword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 48]
    call find_method
    mov qword ptr [rsp + 40], rax
    cmp qword ptr [rsp + 40], 0
    je LBB168_9
    mov r8, qword ptr [rsp + 104]
    mov rdx, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 88]
    call runtime_get_attr
    mov qword ptr [rsp + 112], 1
    jmp LBB168_13
LBB168_9:
    mov qword ptr [rsp + 112], 0
    jmp LBB168_13
LBB168_10:
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 17
    jne LBB168_12
    mov r8, qword ptr [rsp + 104]
    mov rdx, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 88]
    call runtime_get_attr
    mov rax, qword ptr [rsp + 88]
    cmp qword ptr [rax], 4
    setne al
    and al, 1
    movzx eax, al
    cdqe
    mov qword ptr [rsp + 112], rax
    jmp LBB168_13
LBB168_12:
    mov qword ptr [rsp + 112], 0
LBB168_13:
    mov rax, qword ptr [rsp + 112]
    add rsp, 120
    ret
runtime_get_attr_opt ENDP

; runtime_get_exc_type
runtime_get_exc_type PROC
    push rax
    mov qword ptr [rsp], rcx
    cmp dword ptr [rip + exc_active], 0
    je LBB183_2
    mov rax, qword ptr [rsp]
    mov qword ptr [rax], 18
    mov rcx, qword ptr [rip + exc_type]
    mov rax, qword ptr [rsp]
    mov qword ptr [rax + 8], rcx
    jmp LBB183_3
LBB183_2:
    mov rax, qword ptr [rsp]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp]
    mov qword ptr [rax + 8], 0
LBB183_3:
    pop rax
    ret
runtime_get_exc_type ENDP

; runtime_get_exc_value
runtime_get_exc_value PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rcx
    cmp dword ptr [rip + exc_value_set], 0
    je LBB182_2
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rip + exc_value]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rip + exc_value+8]
    mov qword ptr [rax + 8], rcx
    jmp LBB182_9
LBB182_2:
    mov ecx, 16
    call no_crt_alloc
    mov qword ptr [rsp + 56], rax
    cmp dword ptr [rip + exc_active], 0
    je LBB182_4
    mov rax, qword ptr [rip + exc_type]
    mov qword ptr [rsp + 48], rax
    jmp LBB182_5
LBB182_4:
    lea rcx, [rip + Lstr_0043]
    call my_strdup
    mov qword ptr [rsp + 48], rax
LBB182_5:
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], rcx
    cmp dword ptr [rip + exc_active], 0
    je LBB182_7
    mov rax, qword ptr [rip + exc_message]
    mov qword ptr [rsp + 40], rax
    jmp LBB182_8
LBB182_7:
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov qword ptr [rsp + 40], rax
LBB182_8:
    mov rcx, qword ptr [rsp + 40]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rax], 16
    mov rcx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rax + 8], rcx
LBB182_9:
    add rsp, 72
    ret
runtime_get_exc_value ENDP

; runtime_get_item
runtime_get_item PROC
    sub rsp, 152
    mov qword ptr [rsp + 144], r8
    mov qword ptr [rsp + 136], rdx
    mov qword ptr [rsp + 128], rcx
    mov rcx, qword ptr [rsp + 136]
    call deref_ptr
    mov qword ptr [rsp + 136], rax
    mov rcx, qword ptr [rsp + 144]
    call deref_ptr
    mov qword ptr [rsp + 144], rax
    mov qword ptr [rsp + 120], 0
    mov rcx, qword ptr [rsp + 144]
    lea rdx, [rsp + 120]
    call value_as_index
    mov dword ptr [rsp + 116], eax
    mov rax, qword ptr [rsp + 136]
    cmp qword ptr [rax], 24
    jne LBB137_8
    cmp dword ptr [rsp + 116], 0
    je LBB137_8
    mov rax, qword ptr [rsp + 136]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 104], rax
    cmp qword ptr [rsp + 120], 0
    jge LBB137_4
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax + 8]
    add rax, qword ptr [rsp + 120]
    mov qword ptr [rsp + 120], rax
LBB137_4:
    cmp qword ptr [rsp + 120], 0
    jl LBB137_6
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rsp + 104]
    cmp rax, qword ptr [rcx + 8]
    jl LBB137_7
LBB137_6:
    lea rcx, [rip + Lstr_0135]
    call runtime_raise_error
LBB137_7:
    mov rax, qword ptr [rsp + 128]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rsp + 120]
    movzx eax, byte ptr [rax + rcx]
    mov ecx, eax
    mov rax, qword ptr [rsp + 128]
    mov qword ptr [rax + 8], rcx
    jmp LBB137_32
LBB137_8:
    mov rax, qword ptr [rsp + 136]
    cmp qword ptr [rax], 2
    jne LBB137_18
    cmp dword ptr [rsp + 116], 0
    je LBB137_18
    call ensure_ascii_table
    mov rax, qword ptr [rsp + 136]
    mov rcx, qword ptr [rax + 8]
    call str_info
    mov qword ptr [rsp + 96], rax
    mov rax, qword ptr [rsp + 96]
    mov rax, qword ptr [rax + 16]
    mov qword ptr [rsp + 88], rax
    cmp qword ptr [rsp + 120], 0
    jge LBB137_12
    mov rax, qword ptr [rsp + 88]
    add rax, qword ptr [rsp + 120]
    mov qword ptr [rsp + 120], rax
LBB137_12:
    cmp qword ptr [rsp + 120], 0
    jl LBB137_14
    mov rax, qword ptr [rsp + 120]
    cmp rax, qword ptr [rsp + 88]
    jl LBB137_15
LBB137_14:
    lea rcx, [rip + Lstr_0136]
    call runtime_raise_error
LBB137_15:
    mov rax, qword ptr [rsp + 96]
    cmp dword ptr [rax + 24], 0
    je LBB137_17
    mov rax, qword ptr [rsp + 128]
    mov qword ptr [rax], 2
    mov rax, qword ptr [rsp + 136]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 120]
    movzx eax, byte ptr [rax + rcx]
    lea rcx, [rip + g_ascii_char]
    shl rax
    add rcx, rax
    mov rax, qword ptr [rsp + 128]
    mov qword ptr [rax + 8], rcx
    jmp LBB137_32
LBB137_17:
    mov rdx, qword ptr [rsp + 120]
    mov rax, qword ptr [rsp + 136]
    mov rcx, qword ptr [rax + 8]
    call utf8_at
    mov qword ptr [rsp + 80], rax
    mov rax, qword ptr [rsp + 128]
    mov qword ptr [rax], 2
    mov rcx, qword ptr [rsp + 80]
    call utf8_seq_len
    mov edx, eax
    mov rcx, qword ptr [rsp + 80]
    call utf8_substr
    mov rcx, rax
    mov rax, qword ptr [rsp + 128]
    mov qword ptr [rax + 8], rcx
    jmp LBB137_32
LBB137_18:
    mov rax, qword ptr [rsp + 136]
    cmp qword ptr [rax], 5
    je LBB137_20
    mov rax, qword ptr [rsp + 136]
    cmp qword ptr [rax], 14
    jne LBB137_27
LBB137_20:
    cmp dword ptr [rsp + 116], 0
    je LBB137_27
    mov rax, qword ptr [rsp + 136]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 72], rax
    cmp qword ptr [rsp + 120], 0
    jge LBB137_23
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax]
    add rax, qword ptr [rsp + 120]
    mov qword ptr [rsp + 120], rax
LBB137_23:
    cmp qword ptr [rsp + 120], 0
    jl LBB137_25
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rsp + 72]
    cmp rax, qword ptr [rcx]
    jl LBB137_26
LBB137_25:
    mov rax, qword ptr [rsp + 136]
    mov rdx, qword ptr [rax]
    lea rcx, [rip + Lstr_0134]
    lea rax, [rip + Lstr_0128]
    cmp rdx, 5
    cmove rcx, rax
    call runtime_raise_error
LBB137_26:
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 72]
    mov rcx, qword ptr [rcx + 16]
    mov rdx, qword ptr [rsp + 120]
    shl rdx, 4
    add rcx, rdx
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
    jmp LBB137_32
LBB137_27:
    mov rax, qword ptr [rsp + 136]
    cmp qword ptr [rax], 6
    jne LBB137_31
    mov rax, qword ptr [rsp + 136]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 64], rax
    mov rax, qword ptr [rsp + 144]
    mov rcx, qword ptr [rsp + 64]
    mov rdx, qword ptr [rax]
    mov qword ptr [rsp + 40], rdx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    lea rdx, [rsp + 40]
    call dict_find
    mov qword ptr [rsp + 56], rax
    cmp qword ptr [rsp + 56], 0
    je LBB137_30
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 56]
    mov rdx, qword ptr [rcx + 16]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 24]
    mov qword ptr [rax + 8], rcx
    jmp LBB137_32
LBB137_30:
    mov rcx, qword ptr [rsp + 144]
    call raise_key_error
    mov rax, qword ptr [rsp + 128]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 128]
    mov qword ptr [rax + 8], 0
    jmp LBB137_32
LBB137_31:
    lea rcx, [rip + Lstr_0159]
    call runtime_raise_error
    mov rax, qword ptr [rsp + 128]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 128]
    mov qword ptr [rax + 8], 0
LBB137_32:
    add rsp, 152
    ret
runtime_get_item ENDP

; runtime_get_iter
runtime_get_iter PROC
    sub rsp, 104
    mov qword ptr [rsp + 96], rdx
    mov qword ptr [rsp + 88], rcx
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rax + 8], 0
    cmp qword ptr [rsp + 96], 0
    jne LBB186_2
    lea rcx, [rip + Lstr_0127]
    call runtime_raise_error
    jmp LBB186_21
LBB186_2:
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 27
    jne LBB186_4
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 96]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
    jmp LBB186_21
LBB186_4:
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 5
    je LBB186_9
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 14
    je LBB186_9
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 2
    je LBB186_9
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 6
    je LBB186_9
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 24
    jne LBB186_10
LBB186_9:
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rax], 27
    mov rcx, qword ptr [rsp + 96]
    call make_native_iter
    mov rcx, rax
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rax + 8], rcx
    jmp LBB186_21
LBB186_10:
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 11
    jne LBB186_15
    mov rdx, qword ptr [rsp + 96]
    lea rcx, [rsp + 72]
    lea r8, [rip + Lstr_0099]
    call runtime_get_attr
    cmp qword ptr [rsp + 72], 3
    je LBB186_13
    cmp qword ptr [rsp + 72], 4
    jne LBB186_14
LBB186_13:
    mov rax, qword ptr [rsp + 96]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 64], rax
    mov rdx, qword ptr [rsp + 64]
    lea rcx, [rip + Lstr_0114]
    lea r8, [rip + Lstr_0122]
    call iter_msg_raise
    jmp LBB186_21
LBB186_14:
    mov rcx, qword ptr [rsp + 88]
    lea rdx, [rsp + 72]
    xor eax, eax
    mov r8d, eax
    xor r9d, r9d
    call runtime_call
    jmp LBB186_21
LBB186_15:
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 18
    jne LBB186_17
    mov rax, qword ptr [rsp + 96]
    mov rdx, qword ptr [rax + 8]
    lea rcx, [rip + Lstr_0180]
    lea r8, [rip + Lstr_0111]
    call iter_msg_raise
    jmp LBB186_21
LBB186_17:
    mov rdx, qword ptr [rsp + 96]
    lea rcx, [rsp + 48]
    call runtime_type
    cmp qword ptr [rsp + 48], 2
    jne LBB186_19
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 40], rax
    jmp LBB186_20
LBB186_19:
    lea rax, [rip + Lstr_0081]
    mov qword ptr [rsp + 40], rax
    jmp LBB186_20
LBB186_20:
    mov rdx, qword ptr [rsp + 40]
    lea rcx, [rip + Lstr_0180]
    lea r8, [rip + Lstr_0111]
    call iter_msg_raise
LBB186_21:
    add rsp, 104
    ret
runtime_get_iter ENDP

; runtime_gt
runtime_gt PROC
    sub rsp, 136
    mov qword ptr [rsp + 128], r8
    mov qword ptr [rsp + 120], rdx
    mov qword ptr [rsp + 112], rcx
    mov rcx, qword ptr [rsp + 120]
    call deref_ptr
    mov qword ptr [rsp + 120], rax
    mov rcx, qword ptr [rsp + 128]
    call deref_ptr
    mov qword ptr [rsp + 128], rax
    mov rdx, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 120]
    call reject_unknown
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 96], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 104], rax
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 80], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 88], rax
    cmp qword ptr [rsp + 96], 19
    je LBB56_4
    cmp qword ptr [rsp + 96], 20
    je LBB56_4
    cmp qword ptr [rsp + 96], 22
    jne LBB56_5
LBB56_4:
    mov qword ptr [rsp + 96], 0
    jmp LBB56_8
LBB56_5:
    cmp qword ptr [rsp + 96], 21
    jne LBB56_7
    mov qword ptr [rsp + 96], 1
LBB56_7:
    jmp LBB56_8
LBB56_8:
    jmp LBB56_9
LBB56_9:
    jmp LBB56_10
LBB56_10:
    cmp qword ptr [rsp + 80], 19
    je LBB56_13
    cmp qword ptr [rsp + 80], 20
    je LBB56_13
    cmp qword ptr [rsp + 80], 22
    jne LBB56_14
LBB56_13:
    mov qword ptr [rsp + 80], 0
    jmp LBB56_17
LBB56_14:
    cmp qword ptr [rsp + 80], 21
    jne LBB56_16
    mov qword ptr [rsp + 80], 1
LBB56_16:
    jmp LBB56_17
LBB56_17:
    jmp LBB56_18
LBB56_18:
    lea rax, [rsp + 96]
    mov qword ptr [rsp + 120], rax
    lea rax, [rsp + 80]
    mov qword ptr [rsp + 128], rax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 19
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 2
    jne LBB56_21
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 2
    jne LBB56_21
    mov rax, qword ptr [rsp + 128]
    mov rdx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax + 8]
    call my_strcmp
    cmp eax, 0
    setg al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB56_40
LBB56_21:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 1
    je LBB56_23
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 1
    jne LBB56_30
LBB56_23:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 1
    jne LBB56_25
    mov rax, qword ptr [rsp + 120]
    movsd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 40], xmm0
    jmp LBB56_26
LBB56_25:
    mov rax, qword ptr [rsp + 120]
    cvtsi2sd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 40], xmm0
LBB56_26:
    movsd xmm0, qword ptr [rsp + 40]
    movsd qword ptr [rsp + 72], xmm0
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 1
    jne LBB56_28
    mov rax, qword ptr [rsp + 128]
    movsd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 32], xmm0
    jmp LBB56_29
LBB56_28:
    mov rax, qword ptr [rsp + 128]
    cvtsi2sd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 32], xmm0
LBB56_29:
    movsd xmm0, qword ptr [rsp + 32]
    movsd qword ptr [rsp + 64], xmm0
    movsd xmm0, qword ptr [rsp + 72]
    ucomisd xmm0, qword ptr [rsp + 64]
    seta al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB56_40
LBB56_30:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 13
    je LBB56_32
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 13
    jne LBB56_39
LBB56_32:
    mov rcx, qword ptr [rsp + 120]
    call make_big_from_val
    mov qword ptr [rsp + 56], rax
    mov rcx, qword ptr [rsp + 128]
    call make_big_from_val
    mov qword ptr [rsp + 48], rax
    mov rax, qword ptr [rsp + 56]
    mov eax, dword ptr [rax]
    mov rcx, qword ptr [rsp + 48]
    cmp eax, dword ptr [rcx]
    je LBB56_34
    mov rax, qword ptr [rsp + 56]
    mov eax, dword ptr [rax]
    mov rcx, qword ptr [rsp + 48]
    cmp eax, dword ptr [rcx]
    setg al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB56_38
LBB56_34:
    mov rax, qword ptr [rsp + 56]
    cmp dword ptr [rax], 0
    jne LBB56_36
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], 0
    jmp LBB56_37
LBB56_36:
    mov rax, qword ptr [rsp + 48]
    mov r9, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 48]
    mov r8, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 56]
    mov rdx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rax + 8]
    call cmp_mag
    cmp eax, 0
    setg al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
LBB56_37:
    jmp LBB56_38
LBB56_38:
    jmp LBB56_40
LBB56_39:
    mov rax, qword ptr [rsp + 120]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 128]
    cmp rax, qword ptr [rcx + 8]
    setg al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
LBB56_40:
    add rsp, 136
    ret
runtime_gt ENDP

; runtime_i32_pair
runtime_i32_pair PROC
    sub rsp, 24
    mov qword ptr [rsp + 16], r8
    mov qword ptr [rsp + 8], rdx
    mov qword ptr [rsp], rcx
    mov rax, qword ptr [rsp]
    cmp qword ptr [rax], 0
    jne LBB26_4
    mov rax, qword ptr [rsp + 8]
    cmp qword ptr [rax], 22
    je LBB26_3
    mov rax, qword ptr [rsp + 16]
    cmp qword ptr [rax], 22
    jne LBB26_4
LBB26_3:
    mov rax, qword ptr [rsp]
    mov qword ptr [rax], 22
    mov rax, qword ptr [rsp]
    mov rax, qword ptr [rax + 8]
    movsxd rcx, eax
    mov rax, qword ptr [rsp]
    mov qword ptr [rax + 8], rcx
LBB26_4:
    add rsp, 24
    ret
runtime_i32_pair ENDP

; runtime_i32_unary
runtime_i32_unary PROC
    sub rsp, 16
    mov qword ptr [rsp + 8], rdx
    mov qword ptr [rsp], rcx
    mov rax, qword ptr [rsp]
    cmp qword ptr [rax], 0
    jne LBB27_3
    mov rax, qword ptr [rsp + 8]
    cmp qword ptr [rax], 22
    jne LBB27_3
    mov rax, qword ptr [rsp]
    mov qword ptr [rax], 22
    mov rax, qword ptr [rsp]
    mov rax, qword ptr [rax + 8]
    movsxd rcx, eax
    mov rax, qword ptr [rsp]
    mov qword ptr [rax + 8], rcx
LBB27_3:
    add rsp, 16
    ret
runtime_i32_unary ENDP

; runtime_int
runtime_int PROC
    sub rsp, 120
    mov qword ptr [rsp + 112], rdx
    mov qword ptr [rsp + 104], rcx
    mov rcx, qword ptr [rsp + 112]
    call deref_ptr
    mov qword ptr [rsp + 112], rax
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax], 0
    je LBB24_4
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax], 20
    je LBB24_4
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax], 22
    je LBB24_4
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax], 19
    jne LBB24_5
LBB24_4:
    mov rax, qword ptr [rsp + 112]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 96], rax
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rax], 0
    mov rcx, qword ptr [rsp + 96]
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rax + 8], rcx
    jmp LBB24_23
LBB24_5:
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax], 1
    je LBB24_7
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax], 21
    jne LBB24_8
LBB24_7:
    mov rax, qword ptr [rsp + 112]
    cvttsd2si rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 88], rax
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rax], 0
    mov rcx, qword ptr [rsp + 88]
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rax + 8], rcx
    jmp LBB24_22
LBB24_8:
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax], 13
    jne LBB24_12
    mov rax, qword ptr [rsp + 104]
    cmp rax, qword ptr [rsp + 112]
    je LBB24_11
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 112]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
LBB24_11:
    jmp LBB24_21
LBB24_12:
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax], 2
    jne LBB24_19
    mov rax, qword ptr [rsp + 112]
    mov rcx, qword ptr [rax + 8]
    lea rdx, [rsp + 56]
    call parse_int_bigint
    cmp eax, 0
    jne LBB24_15
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rax + 8], 0
    lea rcx, [rip + Lstr_0132]
    call runtime_raise_error
    jmp LBB24_23
LBB24_15:
    lea rcx, [rsp + 56]
    call bigint_fits_i64
    cmp eax, 0
    je LBB24_17
    lea rcx, [rsp + 56]
    call bigint_low_i64
    mov qword ptr [rsp + 48], rax
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rax], 0
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rax + 8], rcx
    mov rcx, qword ptr [rsp + 64]
    call no_crt_free
    jmp LBB24_18
LBB24_17:
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 40], rax
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 56]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 64]
    mov qword ptr [rax + 8], rcx
    mov rcx, qword ptr [rsp + 72]
    mov qword ptr [rax + 16], rcx
    mov rcx, qword ptr [rsp + 80]
    mov qword ptr [rax + 24], rcx
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rax], 13
    mov rcx, qword ptr [rsp + 40]
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rax + 8], rcx
LBB24_18:
    jmp LBB24_20
LBB24_19:
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rax + 8], 0
LBB24_20:
    jmp LBB24_21
LBB24_21:
    jmp LBB24_22
LBB24_22:
    jmp LBB24_23
LBB24_23:
    add rsp, 120
    ret
runtime_int ENDP

; runtime_invert
runtime_invert PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov rcx, qword ptr [rsp + 48]
    call deref_ptr
    mov qword ptr [rsp + 48], rax
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 15
    jne LBB31_2
    lea rcx, [rip + Lstr_0162]
    call runtime_raise_error
LBB31_2:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 0
    je LBB31_6
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 20
    je LBB31_6
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 22
    je LBB31_6
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 19
    jne LBB31_7
LBB31_6:
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rax + 8]
    xor rcx, -1
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
    jmp LBB31_8
LBB31_7:
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], 0
LBB31_8:
    add rsp, 56
    ret
runtime_invert ENDP

; runtime_is_type
runtime_is_type PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], r8
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    mov dword ptr [rsp + 44], 0
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0039]
    call my_strcmp
    cmp eax, 0
    jne LBB158_2
    mov dword ptr [rsp + 44], 1
    jmp LBB158_93
LBB158_2:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0087]
    call my_strcmp
    cmp eax, 0
    jne LBB158_4
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 15
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_92
LBB158_4:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0043]
    call my_strcmp
    cmp eax, 0
    jne LBB158_6
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 4
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_91
LBB158_6:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0054]
    call my_strcmp
    cmp eax, 0
    jne LBB158_8
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 3
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_90
LBB158_8:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0032]
    call my_strcmp
    cmp eax, 0
    jne LBB158_12
    mov rcx, qword ptr [rsp + 56]
    mov al, 1
    cmp qword ptr [rcx], 0
    mov byte ptr [rsp + 43], al
    je LBB158_11
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 13
    sete al
    mov byte ptr [rsp + 43], al
LBB158_11:
    mov al, byte ptr [rsp + 43]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_89
LBB158_12:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0028]
    call my_strcmp
    cmp eax, 0
    jne LBB158_14
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 20
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_88
LBB158_14:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0029]
    call my_strcmp
    cmp eax, 0
    jne LBB158_16
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 22
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_87
LBB158_16:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0025]
    call my_strcmp
    cmp eax, 0
    jne LBB158_18
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 13
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_86
LBB158_18:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0055]
    call my_strcmp
    cmp eax, 0
    jne LBB158_20
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 2
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_85
LBB158_20:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0041]
    call my_strcmp
    cmp eax, 0
    jne LBB158_22
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 0
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_84
LBB158_22:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0045]
    call my_strcmp
    cmp eax, 0
    jne LBB158_24
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 19
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_83
LBB158_24:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0065]
    call my_strcmp
    cmp eax, 0
    jne LBB158_26
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 1
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_82
LBB158_26:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0073]
    call my_strcmp
    cmp eax, 0
    jne LBB158_28
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 21
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_81
LBB158_28:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0040]
    call my_strcmp
    cmp eax, 0
    jne LBB158_30
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 2
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_80
LBB158_30:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0047]
    call my_strcmp
    cmp eax, 0
    jne LBB158_32
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 5
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_79
LBB158_32:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0071]
    call my_strcmp
    cmp eax, 0
    jne LBB158_34
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 14
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_78
LBB158_34:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0042]
    call my_strcmp
    cmp eax, 0
    jne LBB158_36
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 6
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_77
LBB158_36:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0056]
    call my_strcmp
    cmp eax, 0
    jne LBB158_38
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 8
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_76
LBB158_38:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0080]
    call my_strcmp
    cmp eax, 0
    jne LBB158_40
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 24
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_75
LBB158_40:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0048]
    call my_strcmp
    cmp eax, 0
    jne LBB158_42
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 26
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_74
LBB158_42:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0095]
    call my_strcmp
    cmp eax, 0
    jne LBB158_44
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 27
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_73
LBB158_44:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0106]
    call my_strcmp
    cmp eax, 0
    jne Lcoroutine_istype_check
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 11
    jne LBB158_47
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    lea rdx, [rip + Lstr_0186]
    call find_method
    cmp rax, 0
    setne al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
LBB158_47:
    jmp LBB158_72
Lcoroutine_istype_check:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lcoroutine_name]
    call my_strcmp
    cmp eax, 0
    jne LBB158_48
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 11
    jne Lcoroutine_istype_done
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    lea rdx, [rip + Lcoroutine_marker]
    call find_method
    cmp rax, 0
    setne al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp Lcoroutine_istype_done
Lcoroutine_istype_done:
    jmp LBB158_72
LBB158_48:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0098]
    call my_strcmp
    cmp eax, 0
    jne LBB158_52
    mov rcx, qword ptr [rsp + 56]
    mov al, 1
    cmp qword ptr [rcx], 9
    mov byte ptr [rsp + 42], al
    je LBB158_51
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 12
    sete al
    mov byte ptr [rsp + 42], al
LBB158_51:
    mov al, byte ptr [rsp + 42]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_71
LBB158_52:
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 11
    jne LBB158_54
    mov rdx, qword ptr [rsp + 64]
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    xor r8d, r8d
    call is_class_a
    mov dword ptr [rsp + 44], eax
    jmp LBB158_70
LBB158_54:
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 10
    jne LBB158_56
    mov rdx, qword ptr [rsp + 64]
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rax + 8]
    xor r8d, r8d
    call is_class_a
    mov dword ptr [rsp + 44], eax
    jmp LBB158_69
LBB158_56:
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 16
    jne LBB158_60
    mov rdx, qword ptr [rsp + 64]
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    call my_strcmp
    mov ecx, eax
    mov al, 1
    cmp ecx, 0
    mov byte ptr [rsp + 41], al
    je LBB158_59
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0104]
    call my_strcmp
    cmp eax, 0
    sete al
    mov byte ptr [rsp + 41], al
LBB158_59:
    mov al, byte ptr [rsp + 41]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_68
LBB158_60:
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 18
    jne LBB158_64
    mov rdx, qword ptr [rsp + 64]
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rax + 8]
    call my_strcmp
    mov ecx, eax
    mov al, 1
    cmp ecx, 0
    mov byte ptr [rsp + 40], al
    je LBB158_63
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0104]
    call my_strcmp
    cmp eax, 0
    sete al
    mov byte ptr [rsp + 40], al
LBB158_63:
    mov al, byte ptr [rsp + 40]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
    jmp LBB158_67
LBB158_64:
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 25
    jne LBB158_66
    mov rdx, qword ptr [rsp + 64]
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    call my_strcmp
    cmp eax, 0
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 44], eax
LBB158_66:
    jmp LBB158_67
LBB158_67:
    jmp LBB158_68
LBB158_68:
    jmp LBB158_69
LBB158_69:
    jmp LBB158_70
LBB158_70:
    jmp LBB158_71
LBB158_71:
    jmp LBB158_72
LBB158_72:
    jmp LBB158_73
LBB158_73:
    jmp LBB158_74
LBB158_74:
    jmp LBB158_75
LBB158_75:
    jmp LBB158_76
LBB158_76:
    jmp LBB158_77
LBB158_77:
    jmp LBB158_78
LBB158_78:
    jmp LBB158_79
LBB158_79:
    jmp LBB158_80
LBB158_80:
    jmp LBB158_81
LBB158_81:
    jmp LBB158_82
LBB158_82:
    jmp LBB158_83
LBB158_83:
    jmp LBB158_84
LBB158_84:
    jmp LBB158_85
LBB158_85:
    jmp LBB158_86
LBB158_86:
    jmp LBB158_87
LBB158_87:
    jmp LBB158_88
LBB158_88:
    jmp LBB158_89
LBB158_89:
    jmp LBB158_90
LBB158_90:
    jmp LBB158_91
LBB158_91:
    jmp LBB158_92
LBB158_92:
    jmp LBB158_93
LBB158_93:
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], 19
    movsxd rcx, dword ptr [rsp + 44]
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], rcx
    add rsp, 72
    ret
runtime_is_type ENDP

; runtime_iter_list
runtime_iter_list PROC
    sub rsp, 168
    mov qword ptr [rsp + 160], rdx
    mov qword ptr [rsp + 152], rcx
    call list_new
    mov qword ptr [rsp + 144], rax
    mov rax, qword ptr [rsp + 160]
    cmp qword ptr [rax], 5
    je LBB160_2
    mov rax, qword ptr [rsp + 160]
    cmp qword ptr [rax], 14
    jne LBB160_7
LBB160_2:
    mov rax, qword ptr [rsp + 160]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 136], rax
    mov qword ptr [rsp + 128], 0
LBB160_3:
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 136]
    cmp rax, qword ptr [rcx]
    jge LBB160_6
    mov rax, qword ptr [rsp + 136]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 128]
    shl rcx, 4
    add rax, rcx
    mov rcx, qword ptr [rsp + 144]
    mov rdx, qword ptr [rax]
    mov qword ptr [rsp + 112], rdx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 120], rax
    lea rdx, [rsp + 112]
    call list_push_raw
    mov rax, qword ptr [rsp + 128]
    add rax, 1
    mov qword ptr [rsp + 128], rax
    jmp LBB160_3
LBB160_6:
    jmp LBB160_25
LBB160_7:
    mov rax, qword ptr [rsp + 160]
    cmp qword ptr [rax], 2
    jne LBB160_9
    mov rax, qword ptr [rsp + 160]
    mov rdx, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 144]
    call push_str_chars
    jmp LBB160_24
LBB160_9:
    mov rax, qword ptr [rsp + 160]
    cmp qword ptr [rax], 6
    jne LBB160_15
    mov rax, qword ptr [rsp + 160]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 104], rax
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 96], rax
LBB160_11:
    cmp qword ptr [rsp + 96], 0
    je LBB160_14
    mov rax, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 144]
    mov rdx, qword ptr [rax]
    mov qword ptr [rsp + 80], rdx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 88], rax
    lea rdx, [rsp + 80]
    call list_push_raw
    mov rax, qword ptr [rsp + 96]
    mov rax, qword ptr [rax + 40]
    mov qword ptr [rsp + 96], rax
    jmp LBB160_11
LBB160_14:
    jmp LBB160_23
LBB160_15:
    mov rax, qword ptr [rsp + 160]
    cmp qword ptr [rax], 24
    jne LBB160_21
    mov rax, qword ptr [rsp + 160]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 72], rax
    mov qword ptr [rsp + 64], 0
LBB160_17:
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 72]
    cmp rax, qword ptr [rcx + 8]
    jge LBB160_20
    mov qword ptr [rsp + 48], 0
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rsp + 64]
    movzx eax, byte ptr [rax + rcx]
    mov qword ptr [rsp + 56], rax
    mov rcx, qword ptr [rsp + 144]
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rsp + 32], rax
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 40], rax
    lea rdx, [rsp + 32]
    call list_push_raw
    mov rax, qword ptr [rsp + 64]
    add rax, 1
    mov qword ptr [rsp + 64], rax
    jmp LBB160_17
LBB160_20:
    jmp LBB160_22
LBB160_21:
    lea rcx, [rip + Lstr_0127]
    call runtime_raise_error
LBB160_22:
    jmp LBB160_23
LBB160_23:
    jmp LBB160_24
LBB160_24:
    jmp LBB160_25
LBB160_25:
    mov rax, qword ptr [rsp + 152]
    mov qword ptr [rax], 5
    mov rcx, qword ptr [rsp + 144]
    mov rax, qword ptr [rsp + 152]
    mov qword ptr [rax + 8], rcx
    add rsp, 168
    ret
runtime_iter_list ENDP

; runtime_iter_next
runtime_iter_next PROC
    sub rsp, 296
    mov qword ptr [rsp + 280], rdx
    mov qword ptr [rsp + 272], rcx
    mov rax, qword ptr [rsp + 272]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 272]
    mov qword ptr [rax + 8], 0
    cmp qword ptr [rsp + 280], 0
    jne LBB189_2
    lea rcx, [rip + Lstr_0131]
    call runtime_raise_error
    mov qword ptr [rsp + 288], 0
    jmp LBB189_48
LBB189_2:
    mov rax, qword ptr [rsp + 280]
    cmp qword ptr [rax], 27
    jne LBB189_35
    mov rax, qword ptr [rsp + 280]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 264], rax
    mov rax, qword ptr [rsp + 264]
    cmp qword ptr [rax], 0
    jne LBB189_7
    mov rax, qword ptr [rsp + 264]
    mov rax, qword ptr [rax + 16]
    mov qword ptr [rsp + 256], rax
    mov rax, qword ptr [rsp + 264]
    mov rax, qword ptr [rax + 24]
    mov rcx, qword ptr [rsp + 256]
    cmp rax, qword ptr [rcx]
    jl LBB189_6
    mov qword ptr [rsp + 288], 0
    jmp LBB189_48
LBB189_6:
    mov rax, qword ptr [rsp + 272]
    mov rcx, qword ptr [rsp + 256]
    mov rcx, qword ptr [rcx + 16]
    mov r8, qword ptr [rsp + 264]
    mov rdx, qword ptr [r8 + 24]
    mov r9, rdx
    add r9, 1
    mov qword ptr [r8 + 24], r9
    shl rdx, 4
    add rcx, rdx
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
    mov qword ptr [rsp + 288], 1
    jmp LBB189_48
LBB189_7:
    mov rax, qword ptr [rsp + 264]
    cmp qword ptr [rax], 1
    jne LBB189_20
    mov rax, qword ptr [rsp + 264]
    cmp qword ptr [rax + 16], 0
    je LBB189_10
    mov rax, qword ptr [rsp + 264]
    mov rax, qword ptr [rax + 16]
    mov qword ptr [rsp + 72], rax
    jmp LBB189_11
LBB189_10:
    lea rax, [rip + Lstr_0001]
    mov qword ptr [rsp + 72], rax
    jmp LBB189_11
LBB189_11:
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rsp + 248], rax
    mov rcx, qword ptr [rsp + 248]
    call utf8_len
    mov qword ptr [rsp + 240], rax
    mov rax, qword ptr [rsp + 264]
    mov rax, qword ptr [rax + 24]
    cmp rax, qword ptr [rsp + 240]
    jl LBB189_13
    mov qword ptr [rsp + 288], 0
    jmp LBB189_48
LBB189_13:
    mov rax, qword ptr [rsp + 264]
    mov rdx, qword ptr [rax + 24]
    mov rcx, qword ptr [rsp + 248]
    call utf8_at
    mov qword ptr [rsp + 232], rax
    cmp qword ptr [rsp + 232], 0
    je LBB189_15
    mov rcx, qword ptr [rsp + 232]
    call utf8_seq_len
    mov dword ptr [rsp + 68], eax
    jmp LBB189_16
LBB189_15:
    xor eax, eax
    mov dword ptr [rsp + 68], eax
    jmp LBB189_16
LBB189_16:
    mov eax, dword ptr [rsp + 68]
    mov dword ptr [rsp + 228], eax
    mov rax, qword ptr [rsp + 272]
    mov qword ptr [rax], 2
    mov eax, dword ptr [rsp + 228]
    mov dword ptr [rsp + 64], eax
    cmp qword ptr [rsp + 232], 0
    je LBB189_18
    mov rax, qword ptr [rsp + 232]
    mov qword ptr [rsp + 56], rax
    jmp LBB189_19
LBB189_18:
    lea rax, [rip + Lstr_0001]
    mov qword ptr [rsp + 56], rax
    jmp LBB189_19
LBB189_19:
    mov edx, dword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 56]
    call utf8_substr
    mov rcx, rax
    mov rax, qword ptr [rsp + 272]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 264]
    mov rcx, qword ptr [rax + 24]
    add rcx, 1
    mov qword ptr [rax + 24], rcx
    mov qword ptr [rsp + 288], 1
    jmp LBB189_48
LBB189_20:
    mov rax, qword ptr [rsp + 264]
    cmp qword ptr [rax], 2
    jne LBB189_30
    mov rax, qword ptr [rsp + 264]
    mov rax, qword ptr [rax + 16]
    mov qword ptr [rsp + 216], rax
    mov rax, qword ptr [rsp + 216]
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 208], rax
    mov qword ptr [rsp + 200], 0
LBB189_22:
    mov rcx, qword ptr [rsp + 200]
    mov rdx, qword ptr [rsp + 264]
    xor eax, eax
    cmp rcx, qword ptr [rdx + 24]
    mov byte ptr [rsp + 55], al
    jge LBB189_24
    cmp qword ptr [rsp + 208], 0
    setne al
    mov byte ptr [rsp + 55], al
LBB189_24:
    mov al, byte ptr [rsp + 55]
    test al, 1
    jne LBB189_25
    jmp LBB189_27
LBB189_25:
    mov rax, qword ptr [rsp + 208]
    mov rax, qword ptr [rax + 40]
    mov qword ptr [rsp + 208], rax
    mov rax, qword ptr [rsp + 200]
    add rax, 1
    mov qword ptr [rsp + 200], rax
    jmp LBB189_22
LBB189_27:
    cmp qword ptr [rsp + 208], 0
    jne LBB189_29
    mov qword ptr [rsp + 288], 0
    jmp LBB189_48
LBB189_29:
    mov rax, qword ptr [rsp + 272]
    mov rcx, qword ptr [rsp + 208]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 264]
    mov rcx, qword ptr [rax + 24]
    add rcx, 1
    mov qword ptr [rax + 24], rcx
    mov qword ptr [rsp + 288], 1
    jmp LBB189_48
LBB189_30:
    mov rax, qword ptr [rsp + 264]
    cmp qword ptr [rax], 3
    jne LBB189_34
    mov rax, qword ptr [rsp + 264]
    mov rax, qword ptr [rax + 16]
    mov qword ptr [rsp + 192], rax
    mov rax, qword ptr [rsp + 264]
    mov rax, qword ptr [rax + 24]
    mov rcx, qword ptr [rsp + 192]
    cmp rax, qword ptr [rcx + 8]
    jl LBB189_33
    mov qword ptr [rsp + 288], 0
    jmp LBB189_48
LBB189_33:
    mov rax, qword ptr [rsp + 272]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 192]
    mov rax, qword ptr [rax]
    mov rdx, qword ptr [rsp + 264]
    mov rcx, qword ptr [rdx + 24]
    mov r8, rcx
    add r8, 1
    mov qword ptr [rdx + 24], r8
    movzx eax, byte ptr [rax + rcx]
    mov ecx, eax
    mov rax, qword ptr [rsp + 272]
    mov qword ptr [rax + 8], rcx
    mov qword ptr [rsp + 288], 1
    jmp LBB189_48
LBB189_34:
    mov qword ptr [rsp + 288], 0
    jmp LBB189_48
LBB189_35:
    mov rdx, qword ptr [rsp + 280]
    lea rcx, [rsp + 176]
    lea r8, [rip + Lstr_0100]
    call runtime_get_attr
    cmp qword ptr [rsp + 176], 3
    je LBB189_37
    cmp qword ptr [rsp + 176], 4
    jne LBB189_41
LBB189_37:
    mov rdx, qword ptr [rsp + 280]
    lea rcx, [rsp + 160]
    call runtime_type
    cmp qword ptr [rsp + 160], 2
    jne LBB189_39
    mov rax, qword ptr [rsp + 168]
    mov qword ptr [rsp + 40], rax
    jmp LBB189_40
LBB189_39:
    lea rax, [rip + Lstr_0081]
    mov qword ptr [rsp + 40], rax
    jmp LBB189_40
LBB189_40:
    mov rdx, qword ptr [rsp + 40]
    lea rcx, [rip + Lstr_0180]
    lea r8, [rip + Lstr_0124]
    call iter_msg_raise
    mov qword ptr [rsp + 288], 0
    jmp LBB189_48
LBB189_41:
    lea rcx, [rsp + 80]
    call runtime_setjmp
    cmp rax, 0
    jne LBB189_43
    lea rcx, [rsp + 80]
    call runtime_push_exception
    mov rcx, qword ptr [rsp + 272]
    lea rdx, [rsp + 176]
    xor eax, eax
    mov r8d, eax
    xor r9d, r9d
    call runtime_call
    call runtime_pop_exception
    mov qword ptr [rsp + 288], 1
    jmp LBB189_48
LBB189_43:
    cmp dword ptr [rip + exc_active], 0
    je LBB189_47
    cmp qword ptr [rip + exc_type], 0
    je LBB189_47
    mov rcx, qword ptr [rip + exc_type]
    lea rdx, [rip + Lstr_0187]
    call my_strcmp
    cmp eax, 0
    jne LBB189_47
    mov dword ptr [rip + exc_active], 0
    call clear_exc_value
    mov qword ptr [rsp + 288], 0
    jmp LBB189_48
LBB189_47:
    call runtime_reraise
    mov qword ptr [rsp + 288], 0
LBB189_48:
    mov rax, qword ptr [rsp + 288]
    add rsp, 296
    ret
runtime_iter_next ENDP

; runtime_le
runtime_le PROC
    sub rsp, 136
    mov qword ptr [rsp + 128], r8
    mov qword ptr [rsp + 120], rdx
    mov qword ptr [rsp + 112], rcx
    mov rcx, qword ptr [rsp + 120]
    call deref_ptr
    mov qword ptr [rsp + 120], rax
    mov rcx, qword ptr [rsp + 128]
    call deref_ptr
    mov qword ptr [rsp + 128], rax
    mov rdx, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 120]
    call reject_unknown
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 96], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 104], rax
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 80], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 88], rax
    cmp qword ptr [rsp + 96], 19
    je LBB57_4
    cmp qword ptr [rsp + 96], 20
    je LBB57_4
    cmp qword ptr [rsp + 96], 22
    jne LBB57_5
LBB57_4:
    mov qword ptr [rsp + 96], 0
    jmp LBB57_8
LBB57_5:
    cmp qword ptr [rsp + 96], 21
    jne LBB57_7
    mov qword ptr [rsp + 96], 1
LBB57_7:
    jmp LBB57_8
LBB57_8:
    jmp LBB57_9
LBB57_9:
    jmp LBB57_10
LBB57_10:
    cmp qword ptr [rsp + 80], 19
    je LBB57_13
    cmp qword ptr [rsp + 80], 20
    je LBB57_13
    cmp qword ptr [rsp + 80], 22
    jne LBB57_14
LBB57_13:
    mov qword ptr [rsp + 80], 0
    jmp LBB57_17
LBB57_14:
    cmp qword ptr [rsp + 80], 21
    jne LBB57_16
    mov qword ptr [rsp + 80], 1
LBB57_16:
    jmp LBB57_17
LBB57_17:
    jmp LBB57_18
LBB57_18:
    lea rax, [rsp + 96]
    mov qword ptr [rsp + 120], rax
    lea rax, [rsp + 80]
    mov qword ptr [rsp + 128], rax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 19
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 2
    jne LBB57_21
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 2
    jne LBB57_21
    mov rax, qword ptr [rsp + 128]
    mov rdx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax + 8]
    call my_strcmp
    cmp eax, 0
    setle al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB57_40
LBB57_21:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 1
    je LBB57_23
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 1
    jne LBB57_30
LBB57_23:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 1
    jne LBB57_25
    mov rax, qword ptr [rsp + 120]
    movsd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 40], xmm0
    jmp LBB57_26
LBB57_25:
    mov rax, qword ptr [rsp + 120]
    cvtsi2sd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 40], xmm0
LBB57_26:
    movsd xmm0, qword ptr [rsp + 40]
    movsd qword ptr [rsp + 72], xmm0
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 1
    jne LBB57_28
    mov rax, qword ptr [rsp + 128]
    movsd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 32], xmm0
    jmp LBB57_29
LBB57_28:
    mov rax, qword ptr [rsp + 128]
    cvtsi2sd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 32], xmm0
LBB57_29:
    movsd xmm0, qword ptr [rsp + 32]
    movsd qword ptr [rsp + 64], xmm0
    movsd xmm1, qword ptr [rsp + 72]
    movsd xmm0, qword ptr [rsp + 64]
    ucomisd xmm0, xmm1
    setae al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB57_40
LBB57_30:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 13
    je LBB57_32
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 13
    jne LBB57_39
LBB57_32:
    mov rcx, qword ptr [rsp + 120]
    call make_big_from_val
    mov qword ptr [rsp + 56], rax
    mov rcx, qword ptr [rsp + 128]
    call make_big_from_val
    mov qword ptr [rsp + 48], rax
    mov rax, qword ptr [rsp + 56]
    mov eax, dword ptr [rax]
    mov rcx, qword ptr [rsp + 48]
    cmp eax, dword ptr [rcx]
    je LBB57_34
    mov rax, qword ptr [rsp + 56]
    mov eax, dword ptr [rax]
    mov rcx, qword ptr [rsp + 48]
    cmp eax, dword ptr [rcx]
    setl al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB57_38
LBB57_34:
    mov rax, qword ptr [rsp + 56]
    cmp dword ptr [rax], 0
    jne LBB57_36
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], 1
    jmp LBB57_37
LBB57_36:
    mov rax, qword ptr [rsp + 48]
    mov r9, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 48]
    mov r8, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 56]
    mov rdx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rax + 8]
    call cmp_mag
    cmp eax, 0
    setle al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
LBB57_37:
    jmp LBB57_38
LBB57_38:
    jmp LBB57_40
LBB57_39:
    mov rax, qword ptr [rsp + 120]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 128]
    cmp rax, qword ptr [rcx + 8]
    setle al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
LBB57_40:
    add rsp, 136
    ret
runtime_le ENDP

; runtime_len
runtime_len PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov rcx, qword ptr [rsp + 48]
    call deref_ptr
    mov qword ptr [rsp + 48], rax
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 2
    jne LBB75_2
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rax + 8]
    call str_info
    mov rcx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
    jmp LBB75_13
LBB75_2:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 5
    je LBB75_4
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 14
    jne LBB75_5
LBB75_4:
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
    jmp LBB75_12
LBB75_5:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 6
    jne LBB75_7
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
    jmp LBB75_11
LBB75_7:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 24
    jne LBB75_9
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
    jmp LBB75_10
LBB75_9:
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], 0
LBB75_10:
    jmp LBB75_11
LBB75_11:
    jmp LBB75_12
LBB75_12:
    jmp LBB75_13
LBB75_13:
    add rsp, 56
    ret
runtime_len ENDP

; runtime_list_append
runtime_list_append PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 5
    je LBB130_2
    jmp LBB130_3
LBB130_2:
    mov rdx, qword ptr [rsp + 64]
    lea rcx, [rsp + 40]
    call value_clone
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rax + 8]
    lea rdx, [rsp + 40]
    call list_push_raw
LBB130_3:
    add rsp, 72
    ret
runtime_list_append ENDP

; runtime_list_append_move
runtime_list_append_move PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 5
    je LBB131_2
    jmp LBB131_3
LBB131_2:
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 56]
    mov rcx, qword ptr [rcx + 8]
    mov rdx, qword ptr [rax]
    mov qword ptr [rsp + 40], rdx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    lea rdx, [rsp + 40]
    call list_push_raw
LBB131_3:
    add rsp, 72
    ret
runtime_list_append_move ENDP

; runtime_list_extend
runtime_list_extend PROC
    sub rsp, 88
    mov qword ptr [rsp + 80], rdx
    mov qword ptr [rsp + 72], rcx
    mov rax, qword ptr [rsp + 72]
    cmp qword ptr [rax], 5
    je LBB162_2
    jmp LBB162_9
LBB162_2:
    mov rax, qword ptr [rsp + 80]
    cmp qword ptr [rax], 5
    je LBB162_5
    mov rax, qword ptr [rsp + 80]
    cmp qword ptr [rax], 14
    je LBB162_5
    lea rcx, [rip + Lstr_0160]
    call runtime_raise_error
    jmp LBB162_9
LBB162_5:
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 64], rax
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 56], rax
    mov qword ptr [rsp + 48], 0
LBB162_6:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 56]
    cmp rax, qword ptr [rcx]
    jge LBB162_9
    mov rax, qword ptr [rsp + 56]
    mov rdx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 48]
    shl rax, 4
    add rdx, rax
    lea rcx, [rsp + 32]
    call value_clone
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rsp + 32]
    call list_push_raw
    mov rax, qword ptr [rsp + 48]
    add rax, 1
    mov qword ptr [rsp + 48], rax
    jmp LBB162_6
LBB162_9:
    add rsp, 88
    ret
runtime_list_extend ENDP

; runtime_list_pop
runtime_list_pop PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov rdx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    call list_pop_impl
    add rsp, 56
    ret
runtime_list_pop ENDP

; runtime_lt
runtime_lt PROC
    sub rsp, 136
    mov qword ptr [rsp + 128], r8
    mov qword ptr [rsp + 120], rdx
    mov qword ptr [rsp + 112], rcx
    mov rcx, qword ptr [rsp + 120]
    call deref_ptr
    mov qword ptr [rsp + 120], rax
    mov rcx, qword ptr [rsp + 128]
    call deref_ptr
    mov qword ptr [rsp + 128], rax
    mov rdx, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 120]
    call reject_unknown
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 96], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 104], rax
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 80], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 88], rax
    cmp qword ptr [rsp + 96], 19
    je LBB55_4
    cmp qword ptr [rsp + 96], 20
    je LBB55_4
    cmp qword ptr [rsp + 96], 22
    jne LBB55_5
LBB55_4:
    mov qword ptr [rsp + 96], 0
    jmp LBB55_8
LBB55_5:
    cmp qword ptr [rsp + 96], 21
    jne LBB55_7
    mov qword ptr [rsp + 96], 1
LBB55_7:
    jmp LBB55_8
LBB55_8:
    jmp LBB55_9
LBB55_9:
    jmp LBB55_10
LBB55_10:
    cmp qword ptr [rsp + 80], 19
    je LBB55_13
    cmp qword ptr [rsp + 80], 20
    je LBB55_13
    cmp qword ptr [rsp + 80], 22
    jne LBB55_14
LBB55_13:
    mov qword ptr [rsp + 80], 0
    jmp LBB55_17
LBB55_14:
    cmp qword ptr [rsp + 80], 21
    jne LBB55_16
    mov qword ptr [rsp + 80], 1
LBB55_16:
    jmp LBB55_17
LBB55_17:
    jmp LBB55_18
LBB55_18:
    lea rax, [rsp + 96]
    mov qword ptr [rsp + 120], rax
    lea rax, [rsp + 80]
    mov qword ptr [rsp + 128], rax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 19
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 2
    jne LBB55_21
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 2
    jne LBB55_21
    mov rax, qword ptr [rsp + 128]
    mov rdx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax + 8]
    call my_strcmp
    cmp eax, 0
    setl al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB55_40
LBB55_21:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 1
    je LBB55_23
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 1
    jne LBB55_30
LBB55_23:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 1
    jne LBB55_25
    mov rax, qword ptr [rsp + 120]
    movsd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 40], xmm0
    jmp LBB55_26
LBB55_25:
    mov rax, qword ptr [rsp + 120]
    cvtsi2sd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 40], xmm0
LBB55_26:
    movsd xmm0, qword ptr [rsp + 40]
    movsd qword ptr [rsp + 72], xmm0
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 1
    jne LBB55_28
    mov rax, qword ptr [rsp + 128]
    movsd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 32], xmm0
    jmp LBB55_29
LBB55_28:
    mov rax, qword ptr [rsp + 128]
    cvtsi2sd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 32], xmm0
LBB55_29:
    movsd xmm0, qword ptr [rsp + 32]
    movsd qword ptr [rsp + 64], xmm0
    movsd xmm1, qword ptr [rsp + 72]
    movsd xmm0, qword ptr [rsp + 64]
    ucomisd xmm0, xmm1
    seta al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB55_40
LBB55_30:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 13
    je LBB55_32
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 13
    jne LBB55_39
LBB55_32:
    mov rcx, qword ptr [rsp + 120]
    call make_big_from_val
    mov qword ptr [rsp + 56], rax
    mov rcx, qword ptr [rsp + 128]
    call make_big_from_val
    mov qword ptr [rsp + 48], rax
    mov rax, qword ptr [rsp + 56]
    mov eax, dword ptr [rax]
    mov rcx, qword ptr [rsp + 48]
    cmp eax, dword ptr [rcx]
    je LBB55_34
    mov rax, qword ptr [rsp + 56]
    mov eax, dword ptr [rax]
    mov rcx, qword ptr [rsp + 48]
    cmp eax, dword ptr [rcx]
    setl al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB55_38
LBB55_34:
    mov rax, qword ptr [rsp + 56]
    cmp dword ptr [rax], 0
    jne LBB55_36
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], 0
    jmp LBB55_37
LBB55_36:
    mov rax, qword ptr [rsp + 48]
    mov r9, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 48]
    mov r8, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 56]
    mov rdx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rax + 8]
    call cmp_mag
    cmp eax, 0
    setl al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
LBB55_37:
    jmp LBB55_38
LBB55_38:
    jmp LBB55_40
LBB55_39:
    mov rax, qword ptr [rsp + 120]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 128]
    cmp rax, qword ptr [rcx + 8]
    setl al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
LBB55_40:
    add rsp, 136
    ret
runtime_lt ENDP

; runtime_match_eq
runtime_match_eq PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], r8
    mov qword ptr [rsp + 40], rdx
    mov qword ptr [rsp + 32], rcx
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], 19
    mov rdx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    call runtime_values_equal
    mov rcx, rax
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 8], rcx
    add rsp, 56
    ret
runtime_match_eq ENDP

; runtime_method_captures
runtime_method_captures PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], r8
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    cmp qword ptr [rsp + 48], 0
    je LBB96_4
    cmp qword ptr [rsp + 56], 0
    je LBB96_4
    cmp qword ptr [rsp + 64], 0
    je LBB96_4
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 6
    je LBB96_5
LBB96_4:
    jmp LBB96_11
LBB96_5:
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 40], rax
LBB96_6:
    cmp qword ptr [rsp + 40], 0
    je LBB96_11
    mov rdx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rax]
    call my_strcmp
    cmp eax, 0
    jne LBB96_9
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 48], rcx
    jmp LBB96_11
LBB96_9:
    jmp LBB96_10
LBB96_10:
    mov rax, qword ptr [rsp + 40]
    mov rax, qword ptr [rax + 40]
    mov qword ptr [rsp + 40], rax
    jmp LBB96_6
LBB96_11:
    add rsp, 72
    ret
runtime_method_captures ENDP

; runtime_mod
runtime_mod PROC
    sub rsp, 136
    mov qword ptr [rsp + 128], r8
    mov qword ptr [rsp + 120], rdx
    mov qword ptr [rsp + 112], rcx
    mov rcx, qword ptr [rsp + 120]
    call deref_ptr
    mov qword ptr [rsp + 120], rax
    mov rcx, qword ptr [rsp + 128]
    call deref_ptr
    mov qword ptr [rsp + 128], rax
    mov rdx, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 120]
    call reject_unknown
    mov rcx, qword ptr [rsp + 120]
    mov al, 1
    cmp qword ptr [rcx], 21
    mov byte ptr [rsp + 39], al
    je LBB45_2
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 21
    sete al
    mov byte ptr [rsp + 39], al
LBB45_2:
    mov al, byte ptr [rsp + 39]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 108], eax
    mov rcx, qword ptr [rsp + 120]
    mov al, 1
    cmp qword ptr [rcx], 22
    mov byte ptr [rsp + 38], al
    je LBB45_4
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 22
    sete al
    mov byte ptr [rsp + 38], al
LBB45_4:
    mov al, byte ptr [rsp + 38]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 104], eax
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 88], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 96], rax
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 72], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 80], rax
    cmp qword ptr [rsp + 88], 19
    je LBB45_8
    cmp qword ptr [rsp + 88], 20
    je LBB45_8
    cmp qword ptr [rsp + 88], 22
    jne LBB45_9
LBB45_8:
    mov qword ptr [rsp + 88], 0
    jmp LBB45_12
LBB45_9:
    cmp qword ptr [rsp + 88], 21
    jne LBB45_11
    mov qword ptr [rsp + 88], 1
LBB45_11:
    jmp LBB45_12
LBB45_12:
    jmp LBB45_13
LBB45_13:
    jmp LBB45_14
LBB45_14:
    cmp qword ptr [rsp + 72], 19
    je LBB45_17
    cmp qword ptr [rsp + 72], 20
    je LBB45_17
    cmp qword ptr [rsp + 72], 22
    jne LBB45_18
LBB45_17:
    mov qword ptr [rsp + 72], 0
    jmp LBB45_21
LBB45_18:
    cmp qword ptr [rsp + 72], 21
    jne LBB45_20
    mov qword ptr [rsp + 72], 1
LBB45_20:
    jmp LBB45_21
LBB45_21:
    jmp LBB45_22
LBB45_22:
    lea rax, [rsp + 88]
    mov qword ptr [rsp + 120], rax
    lea rax, [rsp + 72]
    mov qword ptr [rsp + 128], rax
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 0
    jne LBB45_25
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax + 8], 0
    jne LBB45_25
    lea rcx, [rip + Lstr_0129]
    call runtime_raise_error
LBB45_25:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 0
    jne LBB45_28
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 0
    jne LBB45_28
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 120]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 128]
    cqo
    idiv qword ptr [rcx + 8]
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rdx
    mov edx, dword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 112]
    call i32_finish
    jmp LBB45_39
LBB45_28:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 1
    je LBB45_30
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 1
    jne LBB45_35
LBB45_30:
    mov rcx, qword ptr [rsp + 120]
    call val_double
    movsd qword ptr [rsp + 64], xmm0
    mov rcx, qword ptr [rsp + 128]
    call val_double
    movsd qword ptr [rsp + 56], xmm0
    movsd xmm0, qword ptr [rsp + 56]
    xorps xmm1, xmm1
    ucomisd xmm0, xmm1
    jne LBB45_32
    jp LBB45_32
    lea rcx, [rip + Lstr_0129]
    call runtime_raise_error
LBB45_32:
    movsd xmm0, qword ptr [rsp + 64]
    divsd xmm0, qword ptr [rsp + 56]
    movsd qword ptr [rsp + 48], xmm0
    cvttsd2si rax, qword ptr [rsp + 48]
    mov qword ptr [rsp + 40], rax
    cvtsi2sd xmm0, qword ptr [rsp + 40]
    ucomisd xmm0, qword ptr [rsp + 48]
    jbe LBB45_34
    mov rax, qword ptr [rsp + 40]
    add rax, -1
    mov qword ptr [rsp + 40], rax
LBB45_34:
    mov edx, dword ptr [rsp + 108]
    mov eax, 1
    mov ecx, 21
    cmp edx, 0
    cmovne eax, ecx
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], rcx
    movsd xmm1, qword ptr [rsp + 64]
    cvtsi2sd xmm0, qword ptr [rsp + 40]
    movsd xmm2, qword ptr [rsp + 56]
    movq rax, xmm0
    mov rcx, -9223372036854775808
    xor rax, rcx
    movq xmm0, rax
    mulsd xmm0, xmm2
    addsd xmm0, xmm1
    mov rax, qword ptr [rsp + 112]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB45_39
LBB45_35:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 13
    je LBB45_37
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 13
    jne LBB45_38
LBB45_37:
    lea rcx, [rip + Lstr_0115]
    call runtime_raise_error
    jmp LBB45_39
LBB45_38:
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], 0
LBB45_39:
    add rsp, 136
    ret
runtime_mod ENDP

; runtime_mul
runtime_mul PROC
    sub rsp, 136
    mov qword ptr [rsp + 128], r8
    mov qword ptr [rsp + 120], rdx
    mov qword ptr [rsp + 112], rcx
    mov rcx, qword ptr [rsp + 120]
    call deref_ptr
    mov qword ptr [rsp + 120], rax
    mov rcx, qword ptr [rsp + 128]
    call deref_ptr
    mov qword ptr [rsp + 128], rax
    mov rdx, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 120]
    call reject_unknown
    mov rcx, qword ptr [rsp + 120]
    mov al, 1
    cmp qword ptr [rcx], 21
    mov byte ptr [rsp + 47], al
    je LBB40_2
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 21
    sete al
    mov byte ptr [rsp + 47], al
LBB40_2:
    mov al, byte ptr [rsp + 47]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 108], eax
    mov rcx, qword ptr [rsp + 120]
    mov al, 1
    cmp qword ptr [rcx], 22
    mov byte ptr [rsp + 46], al
    je LBB40_4
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 22
    sete al
    mov byte ptr [rsp + 46], al
LBB40_4:
    mov al, byte ptr [rsp + 46]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 104], eax
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 88], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 96], rax
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 72], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 80], rax
    cmp qword ptr [rsp + 88], 19
    je LBB40_8
    cmp qword ptr [rsp + 88], 20
    je LBB40_8
    cmp qword ptr [rsp + 88], 22
    jne LBB40_9
LBB40_8:
    mov qword ptr [rsp + 88], 0
    jmp LBB40_12
LBB40_9:
    cmp qword ptr [rsp + 88], 21
    jne LBB40_11
    mov qword ptr [rsp + 88], 1
LBB40_11:
    jmp LBB40_12
LBB40_12:
    jmp LBB40_13
LBB40_13:
    jmp LBB40_14
LBB40_14:
    cmp qword ptr [rsp + 72], 19
    je LBB40_17
    cmp qword ptr [rsp + 72], 20
    je LBB40_17
    cmp qword ptr [rsp + 72], 22
    jne LBB40_18
LBB40_17:
    mov qword ptr [rsp + 72], 0
    jmp LBB40_21
LBB40_18:
    cmp qword ptr [rsp + 72], 21
    jne LBB40_20
    mov qword ptr [rsp + 72], 1
LBB40_20:
    jmp LBB40_21
LBB40_21:
    jmp LBB40_22
LBB40_22:
    lea rax, [rsp + 88]
    mov qword ptr [rsp + 120], rax
    lea rax, [rsp + 72]
    mov qword ptr [rsp + 128], rax
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 5
    jne LBB40_25
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 0
    jne LBB40_25
    mov rax, qword ptr [rsp + 128]
    mov r8, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 120]
    mov rdx, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 112]
    call mul_repeat_list
    jmp LBB40_44
LBB40_25:
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 5
    jne LBB40_28
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 0
    jne LBB40_28
    mov rax, qword ptr [rsp + 120]
    mov r8, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 128]
    mov rdx, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 112]
    call mul_repeat_list
    jmp LBB40_44
LBB40_28:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 2
    jne LBB40_31
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 0
    jne LBB40_31
    mov rax, qword ptr [rsp + 128]
    mov r8, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 120]
    mov rdx, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 112]
    call mul_repeat_str
    jmp LBB40_44
LBB40_31:
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 2
    jne LBB40_34
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 0
    jne LBB40_34
    mov rax, qword ptr [rsp + 120]
    mov r8, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 128]
    mov rdx, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 112]
    call mul_repeat_str
    jmp LBB40_44
LBB40_34:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 1
    je LBB40_36
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 1
    jne LBB40_37
LBB40_36:
    mov edx, dword ptr [rsp + 108]
    mov eax, 1
    mov ecx, 21
    cmp edx, 0
    cmovne eax, ecx
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 120]
    call val_double
    movsd qword ptr [rsp + 32], xmm0
    mov rcx, qword ptr [rsp + 128]
    call val_double
    movaps xmm1, xmm0
    movsd xmm0, qword ptr [rsp + 32]
    mulsd xmm0, xmm1
    mov rax, qword ptr [rsp + 112]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB40_44
LBB40_37:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 0
    jne LBB40_40
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 0
    jne LBB40_40
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 128]
    imul rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    mov edx, dword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 112]
    call i32_finish
    jmp LBB40_44
LBB40_40:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 13
    je LBB40_42
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 13
    jne LBB40_43
LBB40_42:
    mov rcx, qword ptr [rsp + 120]
    call make_big_from_val
    mov qword ptr [rsp + 64], rax
    mov rcx, qword ptr [rsp + 128]
    call make_big_from_val
    mov qword ptr [rsp + 56], rax
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 48], rax
    mov rcx, qword ptr [rsp + 48]
    call bi_init
    mov r8, qword ptr [rsp + 56]
    mov rdx, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 48]
    call bi_mul
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 13
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB40_44
LBB40_43:
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], 0
LBB40_44:
    add rsp, 136
    ret
runtime_mul ENDP

; runtime_ne
runtime_ne PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], r8
    mov qword ptr [rsp + 40], rdx
    mov qword ptr [rsp + 32], rcx
    mov rcx, qword ptr [rsp + 40]
    call deref_ptr
    mov qword ptr [rsp + 40], rax
    mov rcx, qword ptr [rsp + 48]
    call deref_ptr
    mov qword ptr [rsp + 48], rax
    mov r8, qword ptr [rsp + 48]
    mov rdx, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 32]
    call runtime_eq
    mov rax, qword ptr [rsp + 32]
    cmp qword ptr [rax + 8], 0
    setne al
    xor al, -1
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 8], rcx
    add rsp, 56
    ret
runtime_ne ENDP

; runtime_neg
runtime_neg PROC
    sub rsp, 88
    mov qword ptr [rsp + 80], rdx
    mov qword ptr [rsp + 72], rcx
    mov rcx, qword ptr [rsp + 80]
    call deref_ptr
    mov qword ptr [rsp + 80], rax
    mov rax, qword ptr [rsp + 80]
    cmp qword ptr [rax], 15
    jne LBB28_2
    lea rcx, [rip + Lstr_0162]
    call runtime_raise_error
LBB28_2:
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 40], rax
    test rax, rax
    je LBB28_3
    jmp LBB28_13
LBB28_13:
    mov rax, qword ptr [rsp + 40]
    sub rax, 1
    je LBB28_4
    jmp LBB28_14
LBB28_14:
    mov rax, qword ptr [rsp + 40]
    sub rax, 13
    je LBB28_6
    jmp LBB28_15
LBB28_15:
    mov rax, qword ptr [rsp + 40]
    add rax, -19
    sub rax, 2
    jb LBB28_3
    jmp LBB28_16
LBB28_16:
    mov rax, qword ptr [rsp + 40]
    sub rax, 21
    je LBB28_5
    jmp LBB28_17
LBB28_17:
    mov rax, qword ptr [rsp + 40]
    sub rax, 22
    jne LBB28_11
    jmp LBB28_3
LBB28_3:
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 80]
    xor ecx, ecx
    sub rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB28_12
LBB28_4:
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax], 1
    mov rax, qword ptr [rsp + 80]
    movsd xmm0, qword ptr [rax + 8]
    movq rax, xmm0
    mov rcx, -9223372036854775808
    xor rax, rcx
    movq xmm0, rax
    mov rax, qword ptr [rsp + 72]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB28_12
LBB28_5:
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax], 21
    mov rax, qword ptr [rsp + 80]
    movsd xmm0, qword ptr [rax + 8]
    movq rax, xmm0
    mov rcx, -9223372036854775808
    xor rax, rcx
    movq xmm0, rax
    mov rax, qword ptr [rsp + 72]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB28_12
LBB28_6:
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 64], rax
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 56], rax
    mov rcx, qword ptr [rsp + 56]
    call bi_init
    mov rax, qword ptr [rsp + 64]
    mov rdx, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 56]
    call bi_reserve
    mov qword ptr [rsp + 48], 0
LBB28_7:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 64]
    cmp rax, qword ptr [rcx + 16]
    jae LBB28_10
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 48]
    mov edx, dword ptr [rax + 4*rcx]
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 48]
    mov dword ptr [rax + 4*rcx], edx
    mov rax, qword ptr [rsp + 48]
    add rax, 1
    mov qword ptr [rsp + 48], rax
    jmp LBB28_7
LBB28_10:
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 16], rcx
    mov rax, qword ptr [rsp + 64]
    xor ecx, ecx
    sub ecx, dword ptr [rax]
    mov rax, qword ptr [rsp + 56]
    mov dword ptr [rax], ecx
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax], 13
    mov rcx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB28_12
LBB28_11:
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], 0
LBB28_12:
    add rsp, 88
    ret
runtime_neg ENDP

; runtime_new_buffer
runtime_new_buffer PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    mov rcx, qword ptr [rsp + 64]
    call dll_to_int
    mov qword ptr [rsp + 48], rax
    cmp qword ptr [rsp + 48], 0
    jg LBB74_2
    mov qword ptr [rsp + 48], 1
LBB74_2:
    mov ecx, 16
    call no_crt_alloc
    mov qword ptr [rsp + 40], rax
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
    mov rcx, qword ptr [rsp + 48]
    call no_crt_alloc
    mov rcx, rax
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], rcx
    mov r8, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rax]
    xor edx, edx
    call memset
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], 24
    mov rcx, qword ptr [rsp + 40]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
    add rsp, 72
    ret
runtime_new_buffer ENDP

; runtime_new_class
runtime_new_class PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov ecx, 104
    call no_crt_alloc
    mov qword ptr [rsp + 32], rax
    mov rcx, qword ptr [rsp + 48]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], rcx
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 8], 0
    mov ecx, 512
    call no_crt_alloc
    mov rcx, rax
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 16], rcx
    mov rax, qword ptr [rsp + 32]
    mov dword ptr [rax + 24], 0
    mov rcx, qword ptr [rsp + 32]
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], rcx
    add rsp, 56
    ret
runtime_new_class ENDP

; runtime_new_code
runtime_new_code PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov ecx, 8
    call no_crt_alloc
    mov qword ptr [rsp + 32], rax
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], rcx
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], 8
    mov rcx, qword ptr [rsp + 32]
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
    add rsp, 56
    ret
runtime_new_code ENDP

; runtime_new_dict
runtime_new_dict PROC
    sub rsp, 40
    mov qword ptr [rsp + 32], rcx
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], 6
    call dict_new
    mov rcx, rax
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 8], rcx
    add rsp, 40
    ret
runtime_new_dict ENDP

; runtime_new_function
runtime_new_function PROC
    sub rsp, 88
    mov qword ptr [rsp + 80], r9
    mov qword ptr [rsp + 72], r8
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    mov ecx, 56
    call no_crt_alloc
    mov qword ptr [rsp + 48], rax
    mov rcx, qword ptr [rsp + 64]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 72]
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], rcx
    cmp qword ptr [rsp + 80], 0
    je LBB79_2
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax]
    mov dword ptr [rsp + 44], eax
    jmp LBB79_3
LBB79_2:
    xor eax, eax
    mov dword ptr [rsp + 44], eax
    jmp LBB79_3
LBB79_3:
    mov ecx, dword ptr [rsp + 44]
    mov rax, qword ptr [rsp + 48]
    mov dword ptr [rax + 16], ecx
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 24], 0
    mov rcx, qword ptr [rsp + 80]
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 32], rcx
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 40], 0
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 48], 0
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], 9
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
    add rsp, 88
    ret
runtime_new_function ENDP

; runtime_new_list
runtime_new_list PROC
    sub rsp, 40
    mov qword ptr [rsp + 32], rcx
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], 5
    call list_new
    mov rcx, rax
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 8], rcx
    add rsp, 40
    ret
runtime_new_list ENDP

; runtime_ord
runtime_ord PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], 0
    mov rcx, qword ptr [rsp + 64]
    call deref_ptr
    mov qword ptr [rsp + 64], rax
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 2
    jne LBB154_2
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax + 8], 0
    jne LBB154_3
LBB154_2:
    lea rcx, [rip + Lstr_0120]
    call runtime_raise_error
    jmp LBB154_15
LBB154_3:
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    mov rax, qword ptr [rsp + 48]
    cmp byte ptr [rax], 0
    jne LBB154_5
    lea rcx, [rip + Lstr_0156]
    call runtime_raise_error
    jmp LBB154_15
LBB154_5:
    mov rcx, qword ptr [rsp + 48]
    call utf8_seq_len
    mov dword ptr [rsp + 44], eax
    cmp dword ptr [rsp + 44], 1
    jne LBB154_7
    mov rax, qword ptr [rsp + 48]
    movzx eax, byte ptr [rax]
    mov qword ptr [rsp + 32], rax
    jmp LBB154_14
LBB154_7:
    cmp dword ptr [rsp + 44], 2
    jne LBB154_9
    mov rax, qword ptr [rsp + 48]
    movzx eax, byte ptr [rax]
    and eax, 31
    cdqe
    shl rax, 6
    mov rcx, qword ptr [rsp + 48]
    movzx ecx, byte ptr [rcx + 1]
    and ecx, 63
    movsxd rcx, ecx
    or rax, rcx
    mov qword ptr [rsp + 32], rax
    jmp LBB154_13
LBB154_9:
    cmp dword ptr [rsp + 44], 3
    jne LBB154_11
    mov rax, qword ptr [rsp + 48]
    movzx eax, byte ptr [rax]
    and eax, 15
    cdqe
    shl rax, 12
    mov rcx, qword ptr [rsp + 48]
    movzx ecx, byte ptr [rcx + 1]
    and ecx, 63
    movsxd rcx, ecx
    shl rcx, 6
    or rax, rcx
    mov rcx, qword ptr [rsp + 48]
    movzx ecx, byte ptr [rcx + 2]
    and ecx, 63
    movsxd rcx, ecx
    or rax, rcx
    mov qword ptr [rsp + 32], rax
    jmp LBB154_12
LBB154_11:
    mov rax, qword ptr [rsp + 48]
    movzx eax, byte ptr [rax]
    and eax, 7
    cdqe
    shl rax, 18
    mov rcx, qword ptr [rsp + 48]
    movzx ecx, byte ptr [rcx + 1]
    and ecx, 63
    movsxd rcx, ecx
    shl rcx, 12
    or rax, rcx
    mov rcx, qword ptr [rsp + 48]
    movzx ecx, byte ptr [rcx + 2]
    and ecx, 63
    movsxd rcx, ecx
    shl rcx, 6
    or rax, rcx
    mov rcx, qword ptr [rsp + 48]
    movzx ecx, byte ptr [rcx + 3]
    and ecx, 63
    movsxd rcx, ecx
    or rax, rcx
    mov qword ptr [rsp + 32], rax
LBB154_12:
    jmp LBB154_13
LBB154_13:
    jmp LBB154_14
LBB154_14:
    mov rcx, qword ptr [rsp + 32]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
LBB154_15:
    add rsp, 72
    ret
runtime_ord ENDP

; runtime_pop_exception
runtime_pop_exception PROC
    cmp dword ptr [rip + exception_depth], 0
    jle LBB185_2
    mov eax, dword ptr [rip + exception_depth]
    add eax, -1
    mov dword ptr [rip + exception_depth], eax
LBB185_2:
    ret
runtime_pop_exception ENDP

; runtime_pow
runtime_pow PROC
    sub rsp, 264
    mov qword ptr [rsp + 256], r8
    mov qword ptr [rsp + 248], rdx
    mov qword ptr [rsp + 240], rcx
    mov rcx, qword ptr [rsp + 248]
    call deref_ptr
    mov qword ptr [rsp + 248], rax
    mov rcx, qword ptr [rsp + 256]
    call deref_ptr
    mov qword ptr [rsp + 256], rax
    mov rdx, qword ptr [rsp + 256]
    mov rcx, qword ptr [rsp + 248]
    call reject_unknown
    mov rcx, qword ptr [rsp + 248]
    mov al, 1
    cmp qword ptr [rcx], 21
    mov byte ptr [rsp + 47], al
    je LBB46_2
    mov rax, qword ptr [rsp + 256]
    cmp qword ptr [rax], 21
    sete al
    mov byte ptr [rsp + 47], al
LBB46_2:
    mov al, byte ptr [rsp + 47]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 236], eax
    mov rcx, qword ptr [rsp + 248]
    mov al, 1
    cmp qword ptr [rcx], 22
    mov byte ptr [rsp + 46], al
    je LBB46_4
    mov rax, qword ptr [rsp + 256]
    cmp qword ptr [rax], 22
    sete al
    mov byte ptr [rsp + 46], al
LBB46_4:
    mov al, byte ptr [rsp + 46]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 232], eax
    mov rcx, qword ptr [rsp + 248]
    mov al, 1
    cmp qword ptr [rcx], 20
    mov byte ptr [rsp + 45], al
    je LBB46_6
    mov rax, qword ptr [rsp + 256]
    cmp qword ptr [rax], 20
    sete al
    mov byte ptr [rsp + 45], al
LBB46_6:
    mov al, byte ptr [rsp + 45]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 228], eax
    mov rax, qword ptr [rsp + 248]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 208], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 216], rax
    mov rax, qword ptr [rsp + 256]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 192], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 200], rax
    cmp qword ptr [rsp + 208], 19
    je LBB46_10
    cmp qword ptr [rsp + 208], 20
    je LBB46_10
    cmp qword ptr [rsp + 208], 22
    jne LBB46_11
LBB46_10:
    mov qword ptr [rsp + 208], 0
    jmp LBB46_14
LBB46_11:
    cmp qword ptr [rsp + 208], 21
    jne LBB46_13
    mov qword ptr [rsp + 208], 1
LBB46_13:
    jmp LBB46_14
LBB46_14:
    jmp LBB46_15
LBB46_15:
    jmp LBB46_16
LBB46_16:
    cmp qword ptr [rsp + 192], 19
    je LBB46_19
    cmp qword ptr [rsp + 192], 20
    je LBB46_19
    cmp qword ptr [rsp + 192], 22
    jne LBB46_20
LBB46_19:
    mov qword ptr [rsp + 192], 0
    jmp LBB46_23
LBB46_20:
    cmp qword ptr [rsp + 192], 21
    jne LBB46_22
    mov qword ptr [rsp + 192], 1
LBB46_22:
    jmp LBB46_23
LBB46_23:
    jmp LBB46_24
LBB46_24:
    lea rax, [rsp + 208]
    mov qword ptr [rsp + 248], rax
    lea rax, [rsp + 192]
    mov qword ptr [rsp + 256], rax
    mov rax, qword ptr [rsp + 248]
    cmp qword ptr [rax], 1
    je LBB46_26
    mov rax, qword ptr [rsp + 256]
    cmp qword ptr [rax], 1
    jne LBB46_39
LBB46_26:
    mov rcx, qword ptr [rsp + 248]
    call val_double
    movsd qword ptr [rsp + 184], xmm0
    mov rcx, qword ptr [rsp + 256]
    call val_double
    movsd qword ptr [rsp + 176], xmm0
    movsd xmm0, qword ptr [rsp + 176]
    movsd xmm1, qword ptr [rip + Lreal_3fe0000000000000]
    ucomisd xmm0, xmm1
    jne LBB46_28
    jp LBB46_28
    mov edx, dword ptr [rsp + 236]
    mov eax, 1
    mov ecx, 21
    cmp edx, 0
    cmovne eax, ecx
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 240]
    mov qword ptr [rax], rcx
    movsd xmm0, qword ptr [rsp + 184]
    call my_sqrt
    mov rax, qword ptr [rsp + 240]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB46_79
LBB46_28:
    cvttsd2si rax, qword ptr [rsp + 176]
    mov qword ptr [rsp + 168], rax
    movsd xmm0, qword ptr [rip + Lreal_3ff0000000000000]
    movsd qword ptr [rsp + 160], xmm0
    cmp qword ptr [rsp + 168], 0
    setl al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 156], eax
    cmp dword ptr [rsp + 156], 0
    je LBB46_30
    xor eax, eax
    sub rax, qword ptr [rsp + 168]
    mov qword ptr [rsp + 168], rax
LBB46_30:
    jmp LBB46_31
LBB46_31:
    cmp qword ptr [rsp + 168], 0
    jle LBB46_35
    mov rax, qword ptr [rsp + 168]
    and rax, 1
    cmp rax, 0
    je LBB46_34
    movsd xmm0, qword ptr [rsp + 184]
    mulsd xmm0, qword ptr [rsp + 160]
    movsd qword ptr [rsp + 160], xmm0
LBB46_34:
    movsd xmm0, qword ptr [rsp + 184]
    mulsd xmm0, qword ptr [rsp + 184]
    movsd qword ptr [rsp + 184], xmm0
    mov rax, qword ptr [rsp + 168]
    sar rax
    mov qword ptr [rsp + 168], rax
    jmp LBB46_31
LBB46_35:
    mov edx, dword ptr [rsp + 236]
    mov eax, 1
    mov ecx, 21
    cmp edx, 0
    cmovne eax, ecx
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 240]
    mov qword ptr [rax], rcx
    cmp dword ptr [rsp + 156], 0
    je LBB46_37
    movsd xmm0, qword ptr [rip + Lreal_3ff0000000000000]
    divsd xmm0, qword ptr [rsp + 160]
    movsd qword ptr [rsp + 32], xmm0
    jmp LBB46_38
LBB46_37:
    movsd xmm0, qword ptr [rsp + 160]
    movsd qword ptr [rsp + 32], xmm0
LBB46_38:
    movsd xmm0, qword ptr [rsp + 32]
    mov rax, qword ptr [rsp + 240]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB46_79
LBB46_39:
    mov rax, qword ptr [rsp + 248]
    cmp qword ptr [rax], 0
    jne LBB46_62
    mov rax, qword ptr [rsp + 256]
    cmp qword ptr [rax], 0
    jne LBB46_62
    mov rax, qword ptr [rsp + 248]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 144], rax
    mov rax, qword ptr [rsp + 256]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 136], rax
    cmp qword ptr [rsp + 136], 0
    jge LBB46_43
    mov rax, qword ptr [rsp + 240]
    mov qword ptr [rax], 1
    mov rax, qword ptr [rsp + 240]
    movsd xmm0, qword ptr [rip + Lreal_3ff0000000000000]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB46_79
LBB46_43:
    cmp dword ptr [rsp + 232], 0
    jne LBB46_56
    cmp dword ptr [rsp + 228], 0
    jne LBB46_56
    mov rcx, qword ptr [rsp + 144]
    call make_big_i64
    mov qword ptr [rsp + 128], rax
    mov ecx, 1
    call make_big_i64
    mov qword ptr [rsp + 120], rax
LBB46_46:
    cmp qword ptr [rsp + 136], 0
    jle LBB46_52
    mov rax, qword ptr [rsp + 136]
    and rax, 1
    cmp rax, 0
    je LBB46_49
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 112], rax
    mov rcx, qword ptr [rsp + 112]
    call bi_init
    mov r8, qword ptr [rsp + 128]
    mov rdx, qword ptr [rsp + 120]
    mov rcx, qword ptr [rsp + 112]
    call bi_mul
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax + 8]
    call no_crt_free
    mov rcx, qword ptr [rsp + 120]
    call no_crt_free
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rsp + 120], rax
LBB46_49:
    mov rax, qword ptr [rsp + 136]
    sar rax
    mov qword ptr [rsp + 136], rax
    cmp qword ptr [rsp + 136], 0
    jle LBB46_51
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 104], rax
    mov rcx, qword ptr [rsp + 104]
    call bi_init
    mov r8, qword ptr [rsp + 128]
    mov rdx, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 104]
    call bi_mul
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rax + 8]
    call no_crt_free
    mov rcx, qword ptr [rsp + 128]
    call no_crt_free
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rsp + 128], rax
LBB46_51:
    jmp LBB46_46
LBB46_52:
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rax + 8]
    call no_crt_free
    mov rcx, qword ptr [rsp + 128]
    call no_crt_free
    mov rcx, qword ptr [rsp + 120]
    call bigint_fits_i64
    cmp eax, 0
    je LBB46_54
    mov rax, qword ptr [rsp + 240]
    mov qword ptr [rax], 0
    mov rcx, qword ptr [rsp + 120]
    call bigint_low_i64
    mov rcx, rax
    mov rax, qword ptr [rsp + 240]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax + 8]
    call no_crt_free
    mov rcx, qword ptr [rsp + 120]
    call no_crt_free
    jmp LBB46_55
LBB46_54:
    mov rax, qword ptr [rsp + 240]
    mov qword ptr [rax], 13
    mov rcx, qword ptr [rsp + 120]
    mov rax, qword ptr [rsp + 240]
    mov qword ptr [rax + 8], rcx
LBB46_55:
    jmp LBB46_79
LBB46_56:
    mov qword ptr [rsp + 96], 1
LBB46_57:
    cmp qword ptr [rsp + 136], 0
    jle LBB46_61
    mov rax, qword ptr [rsp + 136]
    and rax, 1
    cmp rax, 0
    je LBB46_60
    mov rax, qword ptr [rsp + 144]
    imul rax, qword ptr [rsp + 96]
    mov qword ptr [rsp + 96], rax
LBB46_60:
    mov rax, qword ptr [rsp + 144]
    imul rax, qword ptr [rsp + 144]
    mov qword ptr [rsp + 144], rax
    mov rax, qword ptr [rsp + 136]
    sar rax
    mov qword ptr [rsp + 136], rax
    jmp LBB46_57
LBB46_61:
    mov rax, qword ptr [rsp + 240]
    mov qword ptr [rax], 0
    mov rcx, qword ptr [rsp + 96]
    mov rax, qword ptr [rsp + 240]
    mov qword ptr [rax + 8], rcx
    mov edx, dword ptr [rsp + 232]
    mov rcx, qword ptr [rsp + 240]
    call i32_finish
    jmp LBB46_79
LBB46_62:
    mov rax, qword ptr [rsp + 248]
    cmp qword ptr [rax], 13
    je LBB46_64
    mov rax, qword ptr [rsp + 256]
    cmp qword ptr [rax], 13
    jne LBB46_78
LBB46_64:
    mov rcx, qword ptr [rsp + 248]
    call make_big_from_val
    mov qword ptr [rsp + 88], rax
    mov rcx, qword ptr [rsp + 256]
    call make_big_from_val
    mov qword ptr [rsp + 80], rax
    mov rax, qword ptr [rsp + 80]
    cmp dword ptr [rax], 0
    jg LBB46_66
    mov rax, qword ptr [rsp + 240]
    mov qword ptr [rax], 1
    mov rax, qword ptr [rsp + 240]
    movsd xmm0, qword ptr [rip + Lreal_3ff0000000000000]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB46_79
LBB46_66:
    mov rax, qword ptr [rsp + 80]
    cmp qword ptr [rax + 16], 2
    jbe LBB46_68
    lea rcx, [rip + Lstr_0185]
    call runtime_raise_error
LBB46_68:
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 8]
    mov eax, dword ptr [rax]
    mov qword ptr [rsp + 72], rax
    mov rax, qword ptr [rsp + 80]
    cmp qword ptr [rax + 16], 2
    jb LBB46_70
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 8]
    mov eax, dword ptr [rax + 4]
    shl rax, 32
    or rax, qword ptr [rsp + 72]
    mov qword ptr [rsp + 72], rax
LBB46_70:
    mov ecx, 1
    call make_big_i64
    mov qword ptr [rsp + 64], rax
LBB46_71:
    cmp qword ptr [rsp + 72], 0
    jle LBB46_77
    mov rax, qword ptr [rsp + 72]
    and rax, 1
    cmp rax, 0
    je LBB46_74
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 56], rax
    mov rcx, qword ptr [rsp + 56]
    call bi_init
    mov r8, qword ptr [rsp + 88]
    mov rdx, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 56]
    call bi_mul
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 64], rax
LBB46_74:
    mov rax, qword ptr [rsp + 72]
    sar rax
    mov qword ptr [rsp + 72], rax
    cmp qword ptr [rsp + 72], 0
    jle LBB46_76
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 48], rax
    mov rcx, qword ptr [rsp + 48]
    call bi_init
    mov r8, qword ptr [rsp + 88]
    mov rdx, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 48]
    call bi_mul
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rsp + 88], rax
LBB46_76:
    jmp LBB46_71
LBB46_77:
    mov rax, qword ptr [rsp + 240]
    mov qword ptr [rax], 13
    mov rcx, qword ptr [rsp + 64]
    mov rax, qword ptr [rsp + 240]
    mov qword ptr [rax + 8], rcx
    jmp LBB46_79
LBB46_78:
    mov rax, qword ptr [rsp + 240]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 240]
    mov qword ptr [rax + 8], 0
LBB46_79:
    add rsp, 264
    ret
runtime_pow ENDP

; runtime_print
runtime_print PROC
    sub rsp, 40
    mov qword ptr [rsp + 32], rcx
    mov rcx, qword ptr [rsp + 32]
    xor edx, edx
    call print_value_inner
    lea rcx, [rip + Lstr_0004]
    mov edx, 1
    call write_str
    add rsp, 40
    ret
runtime_print ENDP

; runtime_push_exception
runtime_push_exception PROC
    push rax
    mov qword ptr [rsp], rcx
    cmp dword ptr [rip + exception_depth], 32
    jge LBB184_2
    mov rdx, qword ptr [rsp]
    mov eax, dword ptr [rip + exception_depth]
    mov ecx, eax
    add ecx, 1
    mov dword ptr [rip + exception_depth], ecx
    movsxd rcx, eax
    lea rax, [rip + exception_stack]
    mov qword ptr [rax + 8*rcx], rdx
LBB184_2:
    pop rax
    ret
runtime_push_exception ENDP

; runtime_raise_error
runtime_raise_error PROC
    sub rsp, 40
    mov qword ptr [rsp + 32], rcx
    mov rcx, qword ptr [rsp + 32]
    xor eax, eax
    mov edx, eax
    call set_current_exception
    cmp dword ptr [rip + exception_depth], 0
    jle LBB29_2
    mov eax, dword ptr [rip + exception_depth]
    add eax, -1
    mov dword ptr [rip + exception_depth], eax
    movsxd rcx, dword ptr [rip + exception_depth]
    lea rax, [rip + exception_stack]
    mov rcx, qword ptr [rax + 8*rcx]
    mov edx, 1
    call runtime_longjmp
LBB29_2:
    lea rcx, [rip + Lstr_0118]
    mov edx, 21
    call write_str
    call write_pos
    mov rcx, qword ptr [rsp + 32]
    call my_strlen
    mov rdx, rax
    mov rcx, qword ptr [rsp + 32]
    call write_str
    lea rcx, [rip + Lstr_0004]
    mov edx, 1
    call write_str
    call runtime_shutdown
    mov ecx, 1
    call pcrn_os_exit
runtime_raise_error ENDP

; runtime_raise_value
runtime_raise_value PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rcx
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 16
    jne LBB174_2
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 56], rax
    mov rax, qword ptr [rsp + 56]
    mov rdx, qword ptr [rax]
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rax + 8]
    call set_current_exception
    jmp LBB174_18
LBB174_2:
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 18
    jne LBB174_4
    mov rax, qword ptr [rsp + 64]
    mov rdx, qword ptr [rax + 8]
    lea rcx, [rip + Lstr_0001]
    call set_current_exception
    jmp LBB174_17
LBB174_4:
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 11
    jne LBB174_6
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 48], rax
    mov rdx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 64]
    call set_current_instance_exception
    jmp LBB174_16
LBB174_6:
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 10
    jne LBB174_11
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 40], rax
    call clear_exc_value
    cmp qword ptr [rsp + 40], 0
    je LBB174_9
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rax]
    call my_strdup
    mov qword ptr [rsp + 32], rax
    jmp LBB174_10
LBB174_9:
    lea rcx, [rip + Lstr_0104]
    call my_strdup
    mov qword ptr [rsp + 32], rax
LBB174_10:
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rip + exc_type], rax
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov qword ptr [rip + exc_message], rax
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rip + exc_class], rax
    mov dword ptr [rip + exc_active], 1
    jmp LBB174_15
LBB174_11:
    mov rax, qword ptr [rsp + 64]
    cmp qword ptr [rax], 2
    jne LBB174_13
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rax + 8]
    xor eax, eax
    mov edx, eax
    call set_current_exception
    jmp LBB174_14
LBB174_13:
    lea rcx, [rip + Lstr_0104]
    xor eax, eax
    mov edx, eax
    call set_current_exception
LBB174_14:
    jmp LBB174_15
LBB174_15:
    jmp LBB174_16
LBB174_16:
    jmp LBB174_17
LBB174_17:
    jmp LBB174_18
LBB174_18:
    cmp dword ptr [rip + exception_depth], 0
    jle LBB174_20
    mov eax, dword ptr [rip + exception_depth]
    add eax, -1
    mov dword ptr [rip + exception_depth], eax
    movsxd rcx, dword ptr [rip + exception_depth]
    lea rax, [rip + exception_stack]
    mov rcx, qword ptr [rax + 8*rcx]
    mov edx, 1
    call runtime_longjmp
LBB174_20:
    call report_unhandled
    add rsp, 72
    ret
runtime_raise_value ENDP

; runtime_range
runtime_range PROC
    sub rsp, 184
    mov qword ptr [rsp + 176], r9
    mov qword ptr [rsp + 168], r8
    mov qword ptr [rsp + 160], rdx
    mov qword ptr [rsp + 152], rcx
    mov rax, qword ptr [rsp + 160]
    cmp qword ptr [rax], 0
    je LBB152_3
    mov rax, qword ptr [rsp + 160]
    cmp qword ptr [rax], 20
    je LBB152_3
    mov rax, qword ptr [rsp + 160]
    cmp qword ptr [rax], 22
    jne LBB152_4
LBB152_3:
    mov rax, qword ptr [rsp + 160]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 40], rax
    jmp LBB152_5
LBB152_4:
    xor eax, eax
    mov qword ptr [rsp + 40], rax
    jmp LBB152_5
LBB152_5:
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rsp + 144], rax
    mov rax, qword ptr [rsp + 168]
    cmp qword ptr [rax], 0
    je LBB152_8
    mov rax, qword ptr [rsp + 168]
    cmp qword ptr [rax], 20
    je LBB152_8
    mov rax, qword ptr [rsp + 168]
    cmp qword ptr [rax], 22
    jne LBB152_9
LBB152_8:
    mov rax, qword ptr [rsp + 168]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 32], rax
    jmp LBB152_10
LBB152_9:
    xor eax, eax
    mov qword ptr [rsp + 32], rax
    jmp LBB152_10
LBB152_10:
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rsp + 136], rax
    cmp qword ptr [rsp + 176], 0
    jne LBB152_12
    mov qword ptr [rsp + 176], 1
LBB152_12:
    call list_new
    mov qword ptr [rsp + 128], rax
    cmp qword ptr [rsp + 176], 0
    jle LBB152_18
    mov rax, qword ptr [rsp + 144]
    mov qword ptr [rsp + 120], rax
LBB152_14:
    mov rax, qword ptr [rsp + 120]
    cmp rax, qword ptr [rsp + 136]
    jge LBB152_17
    mov qword ptr [rsp + 104], 0
    mov rax, qword ptr [rsp + 120]
    mov qword ptr [rsp + 112], rax
    mov rcx, qword ptr [rsp + 128]
    mov rax, qword ptr [rsp + 104]
    mov qword ptr [rsp + 88], rax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rsp + 96], rax
    lea rdx, [rsp + 88]
    call list_push_raw
    mov rax, qword ptr [rsp + 176]
    add rax, qword ptr [rsp + 120]
    mov qword ptr [rsp + 120], rax
    jmp LBB152_14
LBB152_17:
    jmp LBB152_23
LBB152_18:
    mov rax, qword ptr [rsp + 144]
    mov qword ptr [rsp + 80], rax
LBB152_19:
    mov rax, qword ptr [rsp + 80]
    cmp rax, qword ptr [rsp + 136]
    jle LBB152_22
    mov qword ptr [rsp + 64], 0
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rsp + 72], rax
    mov rcx, qword ptr [rsp + 128]
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rsp + 48], rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rsp + 56], rax
    lea rdx, [rsp + 48]
    call list_push_raw
    mov rax, qword ptr [rsp + 176]
    add rax, qword ptr [rsp + 80]
    mov qword ptr [rsp + 80], rax
    jmp LBB152_19
LBB152_22:
    jmp LBB152_23
LBB152_23:
    mov rax, qword ptr [rsp + 152]
    mov qword ptr [rax], 5
    mov rcx, qword ptr [rsp + 128]
    mov rax, qword ptr [rsp + 152]
    mov qword ptr [rax + 8], rcx
    add rsp, 184
    ret
runtime_range ENDP

; runtime_reraise
runtime_reraise PROC
    sub rsp, 40
    cmp dword ptr [rip + exc_active], 0
    jne LBB178_2
    lea rcx, [rip + Lstr_0155]
    call runtime_raise_error
LBB178_2:
    cmp dword ptr [rip + exception_depth], 0
    jle LBB178_4
    mov eax, dword ptr [rip + exception_depth]
    add eax, -1
    mov dword ptr [rip + exception_depth], eax
    movsxd rcx, dword ptr [rip + exception_depth]
    lea rax, [rip + exception_stack]
    mov rcx, qword ptr [rax + 8*rcx]
    mov edx, 1
    call runtime_longjmp
LBB178_4:
    call report_unhandled
    add rsp, 40
    ret
runtime_reraise ENDP

; runtime_set_attr
runtime_set_attr PROC
    sub rsp, 120
    mov qword ptr [rsp + 112], r8
    mov qword ptr [rsp + 104], rdx
    mov qword ptr [rsp + 96], rcx
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 25
    jne LBB125_2
    mov r8, qword ptr [rsp + 112]
    mov rdx, qword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 96]
    call runtime_struct_set_field
    jmp LBB125_8
LBB125_2:
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 17
    jne LBB125_4
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax], 11
    mov rax, qword ptr [rsp + 96]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax + 8], rcx
LBB125_4:
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 11
    jne LBB125_8
    mov rax, qword ptr [rsp + 96]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 88], rax
    mov rdx, qword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 88]
    call find_attr
    mov qword ptr [rsp + 80], rax
    cmp qword ptr [rsp + 80], 0
    je LBB125_7
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rsp + 40], rax
    mov rdx, qword ptr [rsp + 112]
    lea rcx, [rsp + 64]
    call value_clone
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 64]
    mov qword ptr [rax + 8], rcx
    mov rcx, qword ptr [rsp + 72]
    mov qword ptr [rax + 16], rcx
    jmp LBB125_8
LBB125_7:
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 80], rax
    mov rcx, qword ptr [rsp + 104]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rax], rcx
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rsp + 32], rax
    mov rdx, qword ptr [rsp + 112]
    lea rcx, [rsp + 48]
    call value_clone
    mov rax, qword ptr [rsp + 32]
    mov rcx, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], rcx
    mov rcx, qword ptr [rsp + 56]
    mov qword ptr [rax + 16], rcx
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rax + 24], rcx
    mov rcx, qword ptr [rsp + 80]
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rax + 8], rcx
LBB125_8:
    add rsp, 120
    ret
runtime_set_attr ENDP

; runtime_set_attr_move
runtime_set_attr_move PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], r8
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 25
    jne LBB127_2
    mov r8, qword ptr [rsp + 64]
    mov rdx, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 48]
    call runtime_struct_set_field
    jmp LBB127_8
LBB127_2:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 17
    jne LBB127_4
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], 11
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], rcx
LBB127_4:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 11
    jne LBB127_8
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 40], rax
    mov rdx, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 40]
    call find_attr
    mov qword ptr [rsp + 32], rax
    cmp qword ptr [rsp + 32], 0
    je LBB127_7
    mov rax, qword ptr [rsp + 32]
    mov rcx, qword ptr [rsp + 64]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax + 8], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 16], rcx
    jmp LBB127_8
LBB127_7:
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 32], rax
    mov rcx, qword ptr [rsp + 56]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], rcx
    mov rax, qword ptr [rsp + 32]
    mov rcx, qword ptr [rsp + 64]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax + 8], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 16], rcx
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 24], rcx
    mov rcx, qword ptr [rsp + 32]
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
LBB127_8:
    add rsp, 72
    ret
runtime_set_attr_move ENDP

; runtime_set_attr_share
runtime_set_attr_share PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], r8
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 25
    jne LBB128_2
    mov r8, qword ptr [rsp + 64]
    mov rdx, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 48]
    call runtime_struct_set_field
    jmp LBB128_8
LBB128_2:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 17
    jne LBB128_4
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], 11
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], rcx
LBB128_4:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 11
    jne LBB128_8
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 40], rax
    mov rdx, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 40]
    call find_attr
    mov qword ptr [rsp + 32], rax
    cmp qword ptr [rsp + 32], 0
    je LBB128_7
    mov rax, qword ptr [rsp + 32]
    mov rcx, qword ptr [rsp + 64]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax + 8], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 16], rcx
    jmp LBB128_8
LBB128_7:
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 32], rax
    mov rcx, qword ptr [rsp + 56]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], rcx
    mov rax, qword ptr [rsp + 32]
    mov rcx, qword ptr [rsp + 64]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax + 8], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 16], rcx
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 24], rcx
    mov rcx, qword ptr [rsp + 32]
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
LBB128_8:
    add rsp, 72
    ret
runtime_set_attr_share ENDP

; runtime_set_item
runtime_set_item PROC
    sub rsp, 152
    mov qword ptr [rsp + 144], r8
    mov qword ptr [rsp + 136], rdx
    mov qword ptr [rsp + 128], rcx
    mov rcx, qword ptr [rsp + 128]
    call deref_ptr
    mov qword ptr [rsp + 128], rax
    mov rcx, qword ptr [rsp + 136]
    call deref_ptr
    mov qword ptr [rsp + 136], rax
    mov rcx, qword ptr [rsp + 144]
    call deref_ptr
    mov qword ptr [rsp + 144], rax
    mov qword ptr [rsp + 120], 0
    mov rcx, qword ptr [rsp + 136]
    lea rdx, [rsp + 120]
    call value_as_index
    mov dword ptr [rsp + 116], eax
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 24
    jne LBB143_8
    cmp dword ptr [rsp + 116], 0
    je LBB143_8
    mov rax, qword ptr [rsp + 128]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 104], rax
    cmp qword ptr [rsp + 120], 0
    jge LBB143_4
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax + 8]
    add rax, qword ptr [rsp + 120]
    mov qword ptr [rsp + 120], rax
LBB143_4:
    cmp qword ptr [rsp + 120], 0
    jl LBB143_6
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rsp + 104]
    cmp rax, qword ptr [rcx + 8]
    jl LBB143_7
LBB143_6:
    lea rcx, [rip + Lstr_0161]
    call runtime_raise_error
LBB143_7:
    mov rcx, qword ptr [rsp + 144]
    call dll_to_int
    and rax, 255
    mov dl, al
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rsp + 120]
    mov byte ptr [rax + rcx], dl
    jmp LBB143_19
LBB143_8:
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 5
    jne LBB143_16
    cmp dword ptr [rsp + 116], 0
    je LBB143_16
    mov rax, qword ptr [rsp + 128]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 96], rax
    cmp qword ptr [rsp + 120], 0
    jge LBB143_12
    mov rax, qword ptr [rsp + 96]
    mov rax, qword ptr [rax]
    add rax, qword ptr [rsp + 120]
    mov qword ptr [rsp + 120], rax
LBB143_12:
    cmp qword ptr [rsp + 120], 0
    jl LBB143_14
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rsp + 96]
    cmp rax, qword ptr [rcx]
    jl LBB143_15
LBB143_14:
    lea rcx, [rip + Lstr_0157]
    call runtime_raise_error
LBB143_15:
    mov rax, qword ptr [rsp + 96]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 120]
    shl rcx, 4
    add rax, rcx
    mov qword ptr [rsp + 40], rax
    mov rdx, qword ptr [rsp + 144]
    lea rcx, [rsp + 80]
    call value_clone
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 80]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 88]
    mov qword ptr [rax + 8], rcx
    jmp LBB143_19
LBB143_16:
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 6
    jne LBB143_18
    mov rdx, qword ptr [rsp + 144]
    lea rcx, [rsp + 64]
    call value_clone
    mov rdx, qword ptr [rsp + 136]
    lea rcx, [rsp + 48]
    call value_clone
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rax + 8]
    lea rdx, [rsp + 48]
    lea r8, [rsp + 64]
    call dict_put_raw
    jmp LBB143_19
LBB143_18:
    lea rcx, [rip + Lstr_0167]
    call runtime_raise_error
LBB143_19:
    add rsp, 152
    ret
runtime_set_item ENDP

; runtime_set_item_move
runtime_set_item_move PROC
    sub rsp, 136
    mov qword ptr [rsp + 128], r8
    mov qword ptr [rsp + 120], rdx
    mov qword ptr [rsp + 112], rcx
    mov rcx, qword ptr [rsp + 112]
    call deref_ptr
    mov qword ptr [rsp + 112], rax
    mov rcx, qword ptr [rsp + 120]
    call deref_ptr
    mov qword ptr [rsp + 120], rax
    mov rcx, qword ptr [rsp + 128]
    call deref_ptr
    mov qword ptr [rsp + 128], rax
    mov qword ptr [rsp + 104], 0
    mov rcx, qword ptr [rsp + 120]
    lea rdx, [rsp + 104]
    call value_as_index
    mov dword ptr [rsp + 100], eax
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax], 24
    jne LBB145_8
    cmp dword ptr [rsp + 100], 0
    je LBB145_8
    mov rax, qword ptr [rsp + 112]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 88], rax
    cmp qword ptr [rsp + 104], 0
    jge LBB145_4
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax + 8]
    add rax, qword ptr [rsp + 104]
    mov qword ptr [rsp + 104], rax
LBB145_4:
    cmp qword ptr [rsp + 104], 0
    jl LBB145_6
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 88]
    cmp rax, qword ptr [rcx + 8]
    jl LBB145_7
LBB145_6:
    lea rcx, [rip + Lstr_0161]
    call runtime_raise_error
LBB145_7:
    mov rcx, qword ptr [rsp + 128]
    call dll_to_int
    and rax, 255
    mov dl, al
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rsp + 104]
    mov byte ptr [rax + rcx], dl
    jmp LBB145_19
LBB145_8:
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax], 5
    jne LBB145_16
    cmp dword ptr [rsp + 100], 0
    je LBB145_16
    mov rax, qword ptr [rsp + 112]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 80], rax
    cmp qword ptr [rsp + 104], 0
    jge LBB145_12
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax]
    add rax, qword ptr [rsp + 104]
    mov qword ptr [rsp + 104], rax
LBB145_12:
    cmp qword ptr [rsp + 104], 0
    jl LBB145_14
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 80]
    cmp rax, qword ptr [rcx]
    jl LBB145_15
LBB145_14:
    lea rcx, [rip + Lstr_0157]
    call runtime_raise_error
LBB145_15:
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 104]
    shl rcx, 4
    add rax, rcx
    mov rcx, qword ptr [rsp + 128]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
    jmp LBB145_19
LBB145_16:
    mov rax, qword ptr [rsp + 112]
    cmp qword ptr [rax], 6
    jne LBB145_18
    mov rax, qword ptr [rsp + 128]
    mov qword ptr [rsp + 40], rax
    mov rdx, qword ptr [rsp + 120]
    lea rcx, [rsp + 64]
    call value_clone
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 112]
    mov rcx, qword ptr [rcx + 8]
    mov rdx, qword ptr [rax]
    mov qword ptr [rsp + 48], rdx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 56], rax
    lea rdx, [rsp + 64]
    lea r8, [rsp + 48]
    call dict_put_raw
    jmp LBB145_19
LBB145_18:
    lea rcx, [rip + Lstr_0167]
    call runtime_raise_error
LBB145_19:
    add rsp, 136
    ret
runtime_set_item_move ENDP

; runtime_set_pos
runtime_set_pos PROC
    sub rsp, 16
    mov qword ptr [rsp + 8], rdx
    mov qword ptr [rsp], rcx
    mov rax, qword ptr [rsp]
    mov qword ptr [rip + cur_line], rax
    mov rax, qword ptr [rsp + 8]
    mov qword ptr [rip + cur_col], rax
    add rsp, 16
    ret
runtime_set_pos ENDP

; runtime_shutdown
runtime_shutdown PROC
    sub rsp, 40
    jmp LBB78_1
LBB78_1:
    cmp dword ptr [rip + g_alloc_count], 0
    jle LBB78_3
    mov eax, dword ptr [rip + g_alloc_count]
    sub eax, 1
    movsxd rcx, eax
    lea rax, [rip + g_allocs]
    mov rcx, qword ptr [rax + 8*rcx]
    call no_crt_free
    jmp LBB78_1
LBB78_3:
    add rsp, 40
    ret
runtime_shutdown ENDP

; runtime_store_clone
runtime_store_clone PROC
    sub rsp, 88
    mov qword ptr [rsp + 80], rdx
    mov qword ptr [rsp + 72], rcx
    mov rcx, qword ptr [rsp + 72]
    call deref_ptr
    mov qword ptr [rsp + 64], rax
    mov rax, qword ptr [rsp + 80]
    cmp qword ptr [rax], 3
    jne LBB196_2
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rax], 3
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rax + 8], 0
    jmp LBB196_3
LBB196_2:
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rsp + 40], rax
    mov rdx, qword ptr [rsp + 80]
    lea rcx, [rsp + 48]
    call value_clone
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 48]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
LBB196_3:
    add rsp, 88
    ret
runtime_store_clone ENDP

; runtime_store_move
runtime_store_move PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov rcx, qword ptr [rsp + 40]
    call deref_ptr
    mov qword ptr [rsp + 32], rax
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 3
    jne LBB197_2
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], 3
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 8], 0
    jmp LBB197_3
LBB197_2:
    mov rax, qword ptr [rsp + 32]
    mov rcx, qword ptr [rsp + 48]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
LBB197_3:
    add rsp, 56
    ret
runtime_store_move ENDP

; runtime_store_share
runtime_store_share PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov rcx, qword ptr [rsp + 40]
    call deref_ptr
    mov qword ptr [rsp + 32], rax
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 3
    jne LBB198_2
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax], 3
    mov rax, qword ptr [rsp + 32]
    mov qword ptr [rax + 8], 0
    jmp LBB198_3
LBB198_2:
    mov rax, qword ptr [rsp + 32]
    mov rcx, qword ptr [rsp + 48]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
LBB198_3:
    add rsp, 56
    ret
runtime_store_share ENDP

; runtime_str
runtime_str PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    mov rcx, qword ptr [rsp + 64]
    xor eax, eax
    mov edx, eax
    xor r9d, r9d
    mov r8d, r9d
    call format_value
    mov dword ptr [rsp + 52], eax
    movsxd rcx, dword ptr [rsp + 52]
    add rcx, 1
    call no_crt_alloc
    mov qword ptr [rsp + 40], rax
    cmp qword ptr [rsp + 40], 0
    jne LBB146_2
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], 2
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
    jmp LBB146_3
LBB146_2:
    mov r8d, dword ptr [rsp + 52]
    add r8d, 1
    mov rdx, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 64]
    xor r9d, r9d
    call format_value
    mov rax, qword ptr [rsp + 40]
    movsxd rcx, dword ptr [rsp + 52]
    mov byte ptr [rax + rcx], 0
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], 2
    mov rcx, qword ptr [rsp + 40]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
LBB146_3:
    add rsp, 72
    ret
runtime_str ENDP

; runtime_struct_address
runtime_struct_address PROC
    sub rsp, 24
    mov qword ptr [rsp + 16], rdx
    mov qword ptr [rsp + 8], rcx
    mov rax, qword ptr [rsp + 8]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 8]
    mov qword ptr [rax + 8], 0
    cmp qword ptr [rsp + 16], 0
    je LBB191_3
    mov rax, qword ptr [rsp + 16]
    cmp qword ptr [rax], 25
    jne LBB191_3
    mov rax, qword ptr [rsp + 16]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp], rax
    mov rax, qword ptr [rsp]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 8]
    mov qword ptr [rax + 8], rcx
LBB191_3:
    add rsp, 24
    ret
runtime_struct_address ENDP

; runtime_struct_get_field
runtime_struct_get_field PROC
    sub rsp, 136
    mov qword ptr [rsp + 128], r8
    mov qword ptr [rsp + 120], rdx
    mov qword ptr [rsp + 112], rcx
    mov rcx, qword ptr [rsp + 120]
    call struct_layout
    mov qword ptr [rsp + 104], rax
    cmp qword ptr [rsp + 104], 0
    jne LBB105_2
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], 0
    jmp LBB105_43
LBB105_2:
    mov rdx, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 104]
    call struct_field_index
    mov dword ptr [rsp + 100], eax
    cmp dword ptr [rsp + 100], 0
    jge LBB105_4
    lea rcx, [rip + Lstr_0150]
    call runtime_raise_error
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 4
    jmp LBB105_43
LBB105_4:
    mov rax, qword ptr [rsp + 120]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 88], rax
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 104]
    movsxd rdx, dword ptr [rsp + 100]
    movsxd rcx, dword ptr [rcx + 4*rdx + 2116]
    add rax, rcx
    mov qword ptr [rsp + 80], rax
    mov rax, qword ptr [rsp + 104]
    add rax, 68
    movsxd rcx, dword ptr [rsp + 100]
    shl rcx, 5
    add rax, rcx
    mov qword ptr [rsp + 72], rax
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0045]
    call my_strcmp
    cmp eax, 0
    jne LBB105_6
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 19
    mov rax, qword ptr [rsp + 80]
    cmp dword ptr [rax], 0
    setne al
    and al, 1
    movzx eax, al
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB105_43
LBB105_6:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0029]
    call my_strcmp
    cmp eax, 0
    jne LBB105_8
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 22
    mov rax, qword ptr [rsp + 80]
    movsxd rcx, dword ptr [rax]
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB105_42
LBB105_8:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0028]
    call my_strcmp
    cmp eax, 0
    jne LBB105_10
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 20
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rax]
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB105_41
LBB105_10:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0032]
    call my_strcmp
    cmp eax, 0
    jne LBB105_12
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rax]
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB105_40
LBB105_12:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0065]
    call my_strcmp
    cmp eax, 0
    jne LBB105_14
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 1
    mov rax, qword ptr [rsp + 80]
    movss xmm0, dword ptr [rax]
    cvtss2sd xmm0, xmm0
    mov rax, qword ptr [rsp + 112]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB105_39
LBB105_14:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0073]
    call my_strcmp
    cmp eax, 0
    jne LBB105_16
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 21
    mov rax, qword ptr [rsp + 80]
    movsd xmm0, qword ptr [rax]
    mov rax, qword ptr [rsp + 112]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB105_38
LBB105_16:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0041]
    call my_strcmp
    cmp eax, 0
    jne LBB105_18
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rax]
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB105_37
LBB105_18:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0040]
    call my_strcmp
    cmp eax, 0
    jne LBB105_23
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 64], rax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 2
    cmp qword ptr [rsp + 64], 0
    je LBB105_21
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rsp + 40], rax
    jmp LBB105_22
LBB105_21:
    lea rax, [rip + Lstr_0001]
    mov qword ptr [rsp + 40], rax
    jmp LBB105_22
LBB105_22:
    mov rcx, qword ptr [rsp + 40]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB105_36
LBB105_23:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0048]
    call my_strcmp
    cmp eax, 0
    jne LBB105_25
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 26
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rax]
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB105_35
LBB105_25:
    mov rcx, qword ptr [rsp + 72]
    lea rdx, [rip + Lstr_0055]
    call my_strcmp
    cmp eax, 0
    jne LBB105_30
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 2
    mov rax, qword ptr [rsp + 80]
    cmp qword ptr [rax], 0
    je LBB105_28
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 32], rax
    jmp LBB105_29
LBB105_28:
    lea rax, [rip + Lstr_0001]
    mov qword ptr [rsp + 32], rax
    jmp LBB105_29
LBB105_29:
    mov rcx, qword ptr [rsp + 32]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB105_34
LBB105_30:
    mov rcx, qword ptr [rsp + 72]
    call dll_find_layout
    mov qword ptr [rsp + 56], rax
    cmp qword ptr [rsp + 56], 0
    je LBB105_32
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 48], rax
    mov rcx, qword ptr [rsp + 72]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 80]
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 56]
    movsxd rcx, dword ptr [rax + 2500]
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 16], rcx
    mov rax, qword ptr [rsp + 48]
    mov dword ptr [rax + 24], 0
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 25
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB105_33
LBB105_32:
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], 0
LBB105_33:
    jmp LBB105_34
LBB105_34:
    jmp LBB105_35
LBB105_35:
    jmp LBB105_36
LBB105_36:
    jmp LBB105_37
LBB105_37:
    jmp LBB105_38
LBB105_38:
    jmp LBB105_39
LBB105_39:
    jmp LBB105_40
LBB105_40:
    jmp LBB105_41
LBB105_41:
    jmp LBB105_42
LBB105_42:
    jmp LBB105_43
LBB105_43:
    add rsp, 136
    ret
runtime_struct_get_field ENDP

; runtime_struct_new
runtime_struct_new PROC
    sub rsp, 72
    mov qword ptr [rsp + 64], rdx
    mov qword ptr [rsp + 56], rcx
    mov rcx, qword ptr [rsp + 64]
    call dll_find_layout
    mov qword ptr [rsp + 48], rax
    cmp qword ptr [rsp + 48], 0
    jne LBB202_2
    lea rcx, [rip + Lstr_0119]
    call runtime_raise_error
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], 4
    jmp LBB202_6
LBB202_2:
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 40], rax
    mov rcx, qword ptr [rsp + 64]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], rcx
    mov rax, qword ptr [rsp + 48]
    movsxd rcx, dword ptr [rax + 2500]
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 16], rcx
    mov rax, qword ptr [rsp + 48]
    cmp dword ptr [rax + 2500], 0
    jle LBB202_4
    mov rax, qword ptr [rsp + 48]
    mov eax, dword ptr [rax + 2500]
    mov dword ptr [rsp + 36], eax
    jmp LBB202_5
LBB202_4:
    mov eax, 1
    mov dword ptr [rsp + 36], eax
    jmp LBB202_5
LBB202_5:
    mov eax, dword ptr [rsp + 36]
    movsxd rcx, eax
    call no_crt_alloc
    mov rcx, rax
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 48]
    movsxd r8, dword ptr [rax + 2500]
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rax + 8]
    xor edx, edx
    call memset
    mov rax, qword ptr [rsp + 40]
    mov dword ptr [rax + 24], 1
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax], 25
    mov rcx, qword ptr [rsp + 40]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rax + 8], rcx
LBB202_6:
    add rsp, 72
    ret
runtime_struct_new ENDP

; runtime_struct_set_field
runtime_struct_set_field PROC
    sub rsp, 168
    mov qword ptr [rsp + 160], r8
    mov qword ptr [rsp + 152], rdx
    mov qword ptr [rsp + 144], rcx
    mov rcx, qword ptr [rsp + 144]
    call struct_layout
    mov qword ptr [rsp + 136], rax
    cmp qword ptr [rsp + 136], 0
    jne LBB126_2
    jmp LBB126_50
LBB126_2:
    mov rdx, qword ptr [rsp + 152]
    mov rcx, qword ptr [rsp + 136]
    call struct_field_index
    mov dword ptr [rsp + 132], eax
    cmp dword ptr [rsp + 132], 0
    jge LBB126_4
    lea rcx, [rip + Lstr_0150]
    call runtime_raise_error
    jmp LBB126_50
LBB126_4:
    mov rax, qword ptr [rsp + 144]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 120], rax
    mov rax, qword ptr [rsp + 120]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 136]
    movsxd rdx, dword ptr [rsp + 132]
    movsxd rcx, dword ptr [rcx + 4*rdx + 2116]
    add rax, rcx
    mov qword ptr [rsp + 112], rax
    mov rax, qword ptr [rsp + 136]
    add rax, 68
    movsxd rcx, dword ptr [rsp + 132]
    shl rcx, 5
    add rax, rcx
    mov qword ptr [rsp + 104], rax
    mov rcx, qword ptr [rsp + 104]
    lea rdx, [rip + Lstr_0045]
    call my_strcmp
    cmp eax, 0
    jne LBB126_6
    mov rcx, qword ptr [rsp + 160]
    call dll_to_int
    cmp rax, 0
    setne al
    and al, 1
    movzx ecx, al
    mov rax, qword ptr [rsp + 112]
    mov dword ptr [rax], ecx
    jmp LBB126_50
LBB126_6:
    mov rcx, qword ptr [rsp + 104]
    lea rdx, [rip + Lstr_0029]
    call my_strcmp
    cmp eax, 0
    jne LBB126_8
    mov rcx, qword ptr [rsp + 160]
    call dll_to_int
    mov ecx, eax
    mov rax, qword ptr [rsp + 112]
    mov dword ptr [rax], ecx
    jmp LBB126_49
LBB126_8:
    mov rcx, qword ptr [rsp + 104]
    lea rdx, [rip + Lstr_0028]
    call my_strcmp
    cmp eax, 0
    je LBB126_10
    mov rcx, qword ptr [rsp + 104]
    lea rdx, [rip + Lstr_0032]
    call my_strcmp
    cmp eax, 0
    jne LBB126_11
LBB126_10:
    mov rcx, qword ptr [rsp + 160]
    call dll_to_int
    mov rcx, rax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], rcx
    jmp LBB126_48
LBB126_11:
    mov rcx, qword ptr [rsp + 104]
    lea rdx, [rip + Lstr_0065]
    call my_strcmp
    cmp eax, 0
    jne LBB126_13
    mov rcx, qword ptr [rsp + 160]
    call dll_to_double
    cvtsd2ss xmm0, xmm0
    mov rax, qword ptr [rsp + 112]
    movss dword ptr [rax], xmm0
    jmp LBB126_47
LBB126_13:
    mov rcx, qword ptr [rsp + 104]
    lea rdx, [rip + Lstr_0073]
    call my_strcmp
    cmp eax, 0
    jne LBB126_15
    mov rcx, qword ptr [rsp + 160]
    call dll_to_double
    mov rax, qword ptr [rsp + 112]
    movsd qword ptr [rax], xmm0
    jmp LBB126_46
LBB126_15:
    mov rcx, qword ptr [rsp + 104]
    lea rdx, [rip + Lstr_0041]
    call my_strcmp
    cmp eax, 0
    jne LBB126_17
    mov rcx, qword ptr [rsp + 160]
    call dll_to_int
    mov rcx, rax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], rcx
    jmp LBB126_45
LBB126_17:
    mov rcx, qword ptr [rsp + 104]
    lea rdx, [rip + Lstr_0040]
    call my_strcmp
    cmp eax, 0
    je LBB126_19
    mov rcx, qword ptr [rsp + 104]
    lea rdx, [rip + Lstr_0055]
    call my_strcmp
    cmp eax, 0
    jne LBB126_24
LBB126_19:
    mov rax, qword ptr [rsp + 112]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 96], rax
    mov rcx, qword ptr [rsp + 96]
    call no_crt_free
    cmp qword ptr [rsp + 160], 0
    je LBB126_22
    mov rax, qword ptr [rsp + 160]
    cmp qword ptr [rax], 2
    jne LBB126_22
    mov rax, qword ptr [rsp + 160]
    mov rcx, qword ptr [rax + 8]
    call my_strdup
    mov qword ptr [rsp + 48], rax
    jmp LBB126_23
LBB126_22:
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov qword ptr [rsp + 48], rax
LBB126_23:
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], rcx
    jmp LBB126_44
LBB126_24:
    mov rcx, qword ptr [rsp + 104]
    lea rdx, [rip + Lstr_0048]
    call my_strcmp
    cmp eax, 0
    jne LBB126_43
    mov rax, qword ptr [rsp + 112]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 88], rax
    mov rcx, qword ptr [rsp + 88]
    call no_crt_free
    mov qword ptr [rsp + 80], 0
    cmp qword ptr [rsp + 160], 0
    je LBB126_37
    mov rax, qword ptr [rsp + 160]
    cmp qword ptr [rax], 26
    jne LBB126_37
    mov rax, qword ptr [rsp + 160]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 72], rax
    mov qword ptr [rsp + 64], 0
LBB126_28:
    xor eax, eax
    cmp qword ptr [rsp + 72], 0
    mov byte ptr [rsp + 47], al
    je LBB126_30
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rsp + 64]
    movzx eax, word ptr [rax + 2*rcx]
    cmp eax, 0
    setne al
    mov byte ptr [rsp + 47], al
LBB126_30:
    mov al, byte ptr [rsp + 47]
    test al, 1
    jne LBB126_31
    jmp LBB126_32
LBB126_31:
    mov rax, qword ptr [rsp + 64]
    add rax, 1
    mov qword ptr [rsp + 64], rax
    jmp LBB126_28
LBB126_32:
    mov rcx, qword ptr [rsp + 64]
    add rcx, 1
    shl rcx
    call no_crt_alloc
    mov qword ptr [rsp + 80], rax
    mov qword ptr [rsp + 56], 0
LBB126_33:
    mov rax, qword ptr [rsp + 56]
    cmp rax, qword ptr [rsp + 64]
    jg LBB126_36
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rsp + 56]
    mov dx, word ptr [rax + 2*rcx]
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 56]
    mov word ptr [rax + 2*rcx], dx
    mov rax, qword ptr [rsp + 56]
    add rax, 1
    mov qword ptr [rsp + 56], rax
    jmp LBB126_33
LBB126_36:
    jmp LBB126_42
LBB126_37:
    cmp qword ptr [rsp + 160], 0
    je LBB126_40
    mov rax, qword ptr [rsp + 160]
    cmp qword ptr [rax], 2
    jne LBB126_40
    mov rax, qword ptr [rsp + 160]
    mov rcx, qword ptr [rax + 8]
    call dll_utf8_to_utf16
    mov qword ptr [rsp + 80], rax
    jmp LBB126_41
LBB126_40:
    lea rcx, [rip + Lstr_0001]
    call dll_utf8_to_utf16
    mov qword ptr [rsp + 80], rax
LBB126_41:
    jmp LBB126_42
LBB126_42:
    mov rcx, qword ptr [rsp + 80]
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], rcx
LBB126_43:
    jmp LBB126_44
LBB126_44:
    jmp LBB126_45
LBB126_45:
    jmp LBB126_46
LBB126_46:
    jmp LBB126_47
LBB126_47:
    jmp LBB126_48
LBB126_48:
    jmp LBB126_49
LBB126_49:
    jmp LBB126_50
LBB126_50:
    add rsp, 168
    ret
runtime_struct_set_field ENDP

; runtime_sub
runtime_sub PROC
    sub rsp, 136
    mov qword ptr [rsp + 128], r8
    mov qword ptr [rsp + 120], rdx
    mov qword ptr [rsp + 112], rcx
    mov rcx, qword ptr [rsp + 120]
    call deref_ptr
    mov qword ptr [rsp + 120], rax
    mov rcx, qword ptr [rsp + 128]
    call deref_ptr
    mov qword ptr [rsp + 128], rax
    mov rdx, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 120]
    call reject_unknown
    mov rcx, qword ptr [rsp + 120]
    mov al, 1
    cmp qword ptr [rcx], 21
    mov byte ptr [rsp + 47], al
    je LBB39_2
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 21
    sete al
    mov byte ptr [rsp + 47], al
LBB39_2:
    mov al, byte ptr [rsp + 47]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 108], eax
    mov rcx, qword ptr [rsp + 120]
    mov al, 1
    cmp qword ptr [rcx], 22
    mov byte ptr [rsp + 46], al
    je LBB39_4
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 22
    sete al
    mov byte ptr [rsp + 46], al
LBB39_4:
    mov al, byte ptr [rsp + 46]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 104], eax
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 88], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 96], rax
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 72], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 80], rax
    cmp qword ptr [rsp + 88], 19
    je LBB39_8
    cmp qword ptr [rsp + 88], 20
    je LBB39_8
    cmp qword ptr [rsp + 88], 22
    jne LBB39_9
LBB39_8:
    mov qword ptr [rsp + 88], 0
    jmp LBB39_12
LBB39_9:
    cmp qword ptr [rsp + 88], 21
    jne LBB39_11
    mov qword ptr [rsp + 88], 1
LBB39_11:
    jmp LBB39_12
LBB39_12:
    jmp LBB39_13
LBB39_13:
    jmp LBB39_14
LBB39_14:
    cmp qword ptr [rsp + 72], 19
    je LBB39_17
    cmp qword ptr [rsp + 72], 20
    je LBB39_17
    cmp qword ptr [rsp + 72], 22
    jne LBB39_18
LBB39_17:
    mov qword ptr [rsp + 72], 0
    jmp LBB39_21
LBB39_18:
    cmp qword ptr [rsp + 72], 21
    jne LBB39_20
    mov qword ptr [rsp + 72], 1
LBB39_20:
    jmp LBB39_21
LBB39_21:
    jmp LBB39_22
LBB39_22:
    lea rax, [rsp + 88]
    mov qword ptr [rsp + 120], rax
    lea rax, [rsp + 72]
    mov qword ptr [rsp + 128], rax
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 1
    je LBB39_24
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 1
    jne LBB39_25
LBB39_24:
    mov edx, dword ptr [rsp + 108]
    mov eax, 1
    mov ecx, 21
    cmp edx, 0
    cmovne eax, ecx
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 120]
    call val_double
    movsd qword ptr [rsp + 32], xmm0
    mov rcx, qword ptr [rsp + 128]
    call val_double
    movaps xmm1, xmm0
    movsd xmm0, qword ptr [rsp + 32]
    subsd xmm0, xmm1
    mov rax, qword ptr [rsp + 112]
    movsd qword ptr [rax + 8], xmm0
    jmp LBB39_32
LBB39_25:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 0
    jne LBB39_28
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 0
    jne LBB39_28
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 128]
    sub rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    mov edx, dword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 112]
    call i32_finish
    jmp LBB39_32
LBB39_28:
    mov rax, qword ptr [rsp + 120]
    cmp qword ptr [rax], 13
    je LBB39_30
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 13
    jne LBB39_31
LBB39_30:
    mov rcx, qword ptr [rsp + 120]
    call make_big_from_val
    mov qword ptr [rsp + 64], rax
    mov rcx, qword ptr [rsp + 128]
    call make_big_from_val
    mov qword ptr [rsp + 56], rax
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 48], rax
    mov rcx, qword ptr [rsp + 48]
    call bi_init
    mov rax, qword ptr [rsp + 56]
    xor ecx, ecx
    sub ecx, dword ptr [rax]
    mov rax, qword ptr [rsp + 56]
    mov dword ptr [rax], ecx
    mov r8, qword ptr [rsp + 56]
    mov rdx, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 48]
    call bi_add
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 13
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB39_32
LBB39_31:
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], 0
LBB39_32:
    add rsp, 136
    ret
runtime_sub ENDP

; runtime_to_bi
runtime_to_bi PROC
    sub rsp, 104
    mov qword ptr [rsp + 96], rdx
    mov qword ptr [rsp + 88], rcx
    mov rcx, qword ptr [rsp + 96]
    call deref_ptr
    mov qword ptr [rsp + 96], rax
    mov rax, qword ptr [rsp + 96]
    cmp qword ptr [rax], 13
    jne LBB22_2
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rsp + 40], rax
    mov rdx, qword ptr [rsp + 96]
    lea rcx, [rsp + 72]
    call value_clone
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 72]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 80]
    mov qword ptr [rax + 8], rcx
    jmp LBB22_5
LBB22_2:
    mov rdx, qword ptr [rsp + 96]
    lea rcx, [rsp + 56]
    call runtime_int
    cmp qword ptr [rsp + 56], 13
    jne LBB22_4
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 56]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 64]
    mov qword ptr [rax + 8], rcx
    jmp LBB22_5
LBB22_4:
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 48], rax
    mov rcx, qword ptr [rsp + 48]
    call bi_init
    mov rdx, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 48]
    call bi_set_i64
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rax], 13
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rax + 8], rcx
LBB22_5:
    add rsp, 104
    ret
runtime_to_bi ENDP

; runtime_to_i32
runtime_to_i32 PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov rdx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    call runtime_to_i64
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], 22
    mov rax, qword ptr [rsp + 40]
    mov rax, qword ptr [rax + 8]
    movsxd rcx, eax
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
    add rsp, 56
    ret
runtime_to_i32 ENDP

; runtime_to_i64
runtime_to_i64 PROC
    sub rsp, 88
    mov qword ptr [rsp + 80], rdx
    mov qword ptr [rsp + 72], rcx
    mov rcx, qword ptr [rsp + 80]
    call deref_ptr
    mov qword ptr [rsp + 80], rax
    mov rax, qword ptr [rsp + 80]
    cmp qword ptr [rax], 13
    jne LBB63_2
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax], 20
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rax + 8]
    call bigint_low_i64
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB63_7
LBB63_2:
    mov rax, qword ptr [rsp + 80]
    cmp qword ptr [rax], 2
    jne LBB63_6
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rax + 8]
    lea rdx, [rsp + 40]
    call parse_int_bigint
    cmp eax, 0
    jne LBB63_5
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax], 20
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], 0
    lea rcx, [rip + Lstr_0133]
    call runtime_raise_error
    jmp LBB63_7
LBB63_5:
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax], 20
    lea rcx, [rsp + 40]
    call bigint_low_i64
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    mov rcx, qword ptr [rsp + 48]
    call no_crt_free
    jmp LBB63_7
LBB63_6:
    mov rdx, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 72]
    call runtime_int
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax], 20
LBB63_7:
    add rsp, 88
    ret
runtime_to_i64 ENDP

; runtime_to_tuple
runtime_to_tuple PROC
    sub rsp, 88
    mov qword ptr [rsp + 80], rdx
    mov qword ptr [rsp + 72], rcx
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 64], rax
    call list_new
    mov qword ptr [rsp + 56], rax
    mov qword ptr [rsp + 48], 0
LBB66_1:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 64]
    cmp rax, qword ptr [rcx]
    jge LBB66_4
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 48]
    shl rcx, 4
    add rax, rcx
    mov rcx, qword ptr [rsp + 56]
    mov rdx, qword ptr [rax]
    mov qword ptr [rsp + 32], rdx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 40], rax
    lea rdx, [rsp + 32]
    call list_push_raw
    mov rax, qword ptr [rsp + 48]
    add rax, 1
    mov qword ptr [rsp + 48], rax
    jmp LBB66_1
LBB66_4:
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax], 14
    mov rcx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    add rsp, 88
    ret
runtime_to_tuple ENDP

; runtime_truthy
runtime_truthy PROC
    sub rsp, 72
    mov qword ptr [rsp + 56], rcx
    mov rcx, qword ptr [rsp + 56]
    call deref_ptr
    mov qword ptr [rsp + 56], rax
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 48], rax
    test rax, rax
    je LBB16_1
    jmp LBB16_23
LBB16_23:
    mov rax, qword ptr [rsp + 48]
    sub rax, 1
    je LBB16_4
    jmp LBB16_24
LBB16_24:
    mov rax, qword ptr [rsp + 48]
    sub rax, 2
    je LBB16_6
    jmp LBB16_25
LBB16_25:
    mov rax, qword ptr [rsp + 48]
    sub rax, 3
    je LBB16_14
    jmp LBB16_26
LBB16_26:
    mov rax, qword ptr [rsp + 48]
    sub rax, 4
    je LBB16_15
    jmp LBB16_27
LBB16_27:
    mov rax, qword ptr [rsp + 48]
    sub rax, 5
    je LBB16_17
    jmp LBB16_28
LBB16_28:
    mov rax, qword ptr [rsp + 48]
    sub rax, 6
    je LBB16_19
    jmp LBB16_29
LBB16_29:
    mov rax, qword ptr [rsp + 48]
    sub rax, 13
    je LBB16_20
    jmp LBB16_30
LBB16_30:
    mov rax, qword ptr [rsp + 48]
    sub rax, 14
    je LBB16_18
    jmp LBB16_31
LBB16_31:
    mov rax, qword ptr [rsp + 48]
    sub rax, 15
    je LBB16_16
    jmp LBB16_32
LBB16_32:
    mov rax, qword ptr [rsp + 48]
    sub rax, 19
    je LBB16_3
    jmp LBB16_33
LBB16_33:
    mov rax, qword ptr [rsp + 48]
    sub rax, 20
    je LBB16_2
    jmp LBB16_34
LBB16_34:
    mov rax, qword ptr [rsp + 48]
    sub rax, 21
    je LBB16_5
    jmp LBB16_35
LBB16_35:
    mov rax, qword ptr [rsp + 48]
    sub rax, 22
    je LBB16_2
    jmp LBB16_36
LBB16_36:
    mov rax, qword ptr [rsp + 48]
    sub rax, 24
    je LBB16_9
    jmp LBB16_37
LBB16_37:
    mov rax, qword ptr [rsp + 48]
    sub rax, 25
    je LBB16_10
    jmp LBB16_38
LBB16_38:
    mov rax, qword ptr [rsp + 48]
    sub rax, 26
    je LBB16_11
    jmp LBB16_21
LBB16_1:
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax + 8], 0
    setne al
    and al, 1
    movzx eax, al
    cdqe
    mov qword ptr [rsp + 64], rax
    jmp LBB16_22
LBB16_2:
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax + 8], 0
    setne al
    and al, 1
    movzx eax, al
    cdqe
    mov qword ptr [rsp + 64], rax
    jmp LBB16_22
LBB16_3:
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax + 8], 0
    setne al
    and al, 1
    movzx eax, al
    cdqe
    mov qword ptr [rsp + 64], rax
    jmp LBB16_22
LBB16_4:
    mov rax, qword ptr [rsp + 56]
    movsd xmm0, qword ptr [rax + 8]
    xorps xmm1, xmm1
    ucomisd xmm0, xmm1
    setne al
    setp cl
    or al, cl
    and al, 1
    movzx eax, al
    cdqe
    mov qword ptr [rsp + 64], rax
    jmp LBB16_22
LBB16_5:
    mov rax, qword ptr [rsp + 56]
    movsd xmm0, qword ptr [rax + 8]
    xorps xmm1, xmm1
    ucomisd xmm0, xmm1
    setne al
    setp cl
    or al, cl
    and al, 1
    movzx eax, al
    cdqe
    mov qword ptr [rsp + 64], rax
    jmp LBB16_22
LBB16_6:
    mov rcx, qword ptr [rsp + 56]
    xor eax, eax
    cmp qword ptr [rcx + 8], 0
    mov byte ptr [rsp + 47], al
    je LBB16_8
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    movsx eax, byte ptr [rax]
    cmp eax, 0
    setne al
    mov byte ptr [rsp + 47], al
LBB16_8:
    mov al, byte ptr [rsp + 47]
    and al, 1
    movzx eax, al
    cdqe
    mov qword ptr [rsp + 64], rax
    jmp LBB16_22
LBB16_9:
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax + 8], 0
    setne al
    and al, 1
    movzx eax, al
    cdqe
    mov qword ptr [rsp + 64], rax
    jmp LBB16_22
LBB16_10:
    mov qword ptr [rsp + 64], 1
    jmp LBB16_22
LBB16_11:
    mov rcx, qword ptr [rsp + 56]
    xor eax, eax
    cmp qword ptr [rcx + 8], 0
    mov byte ptr [rsp + 46], al
    je LBB16_13
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    movzx eax, word ptr [rax]
    cmp eax, 0
    setne al
    mov byte ptr [rsp + 46], al
LBB16_13:
    mov al, byte ptr [rsp + 46]
    and al, 1
    movzx eax, al
    cdqe
    mov qword ptr [rsp + 64], rax
    jmp LBB16_22
LBB16_14:
    mov qword ptr [rsp + 64], 0
    jmp LBB16_22
LBB16_15:
    mov qword ptr [rsp + 64], 0
    jmp LBB16_22
LBB16_16:
    mov qword ptr [rsp + 64], 0
    jmp LBB16_22
LBB16_17:
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 0
    setne al
    and al, 1
    movzx eax, al
    cdqe
    mov qword ptr [rsp + 64], rax
    jmp LBB16_22
LBB16_18:
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 0
    setne al
    and al, 1
    movzx eax, al
    cdqe
    mov qword ptr [rsp + 64], rax
    jmp LBB16_22
LBB16_19:
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 0
    setne al
    and al, 1
    movzx eax, al
    cdqe
    mov qword ptr [rsp + 64], rax
    jmp LBB16_22
LBB16_20:
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax + 16], 0
    setne al
    and al, 1
    movzx eax, al
    cdqe
    mov qword ptr [rsp + 64], rax
    jmp LBB16_22
LBB16_21:
    mov qword ptr [rsp + 64], 1
LBB16_22:
    mov rax, qword ptr [rsp + 64]
    add rsp, 72
    ret
runtime_truthy ENDP

; runtime_type
runtime_type PROC
    sub rsp, 88
    mov qword ptr [rsp + 80], rdx
    mov qword ptr [rsp + 72], rcx
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax], 2
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 56], rax
    test rax, rax
    je LBB151_1
    jmp LBB151_34
LBB151_34:
    mov rax, qword ptr [rsp + 56]
    sub rax, 1
    je LBB151_5
    jmp LBB151_35
LBB151_35:
    mov rax, qword ptr [rsp + 56]
    sub rax, 2
    je LBB151_7
    jmp LBB151_36
LBB151_36:
    mov rax, qword ptr [rsp + 56]
    sub rax, 3
    je LBB151_15
    jmp LBB151_37
LBB151_37:
    mov rax, qword ptr [rsp + 56]
    sub rax, 4
    je LBB151_16
    jmp LBB151_38
LBB151_38:
    mov rax, qword ptr [rsp + 56]
    sub rax, 5
    je LBB151_12
    jmp LBB151_39
LBB151_39:
    mov rax, qword ptr [rsp + 56]
    sub rax, 6
    je LBB151_14
    jmp LBB151_40
LBB151_40:
    mov rax, qword ptr [rsp + 56]
    sub rax, 8
    je LBB151_24
    jmp LBB151_41
LBB151_41:
    mov rax, qword ptr [rsp + 56]
    sub rax, 9
    je LBB151_25
    jmp LBB151_42
LBB151_42:
    mov rax, qword ptr [rsp + 56]
    sub rax, 10
    je LBB151_26
    jmp LBB151_43
LBB151_43:
    mov rax, qword ptr [rsp + 56]
    sub rax, 11
    je LBB151_28
    jmp LBB151_44
LBB151_44:
    mov rax, qword ptr [rsp + 56]
    sub rax, 12
    je LBB151_25
    jmp LBB151_45
LBB151_45:
    mov rax, qword ptr [rsp + 56]
    sub rax, 13
    je LBB151_27
    jmp LBB151_46
LBB151_46:
    mov rax, qword ptr [rsp + 56]
    sub rax, 14
    je LBB151_13
    jmp LBB151_47
LBB151_47:
    mov rax, qword ptr [rsp + 56]
    sub rax, 15
    je LBB151_17
    jmp LBB151_48
LBB151_48:
    mov rax, qword ptr [rsp + 56]
    sub rax, 16
    je LBB151_18
    jmp LBB151_49
LBB151_49:
    mov rax, qword ptr [rsp + 56]
    sub rax, 17
    je LBB151_19
    jmp LBB151_50
LBB151_50:
    mov rax, qword ptr [rsp + 56]
    sub rax, 18
    je LBB151_20
    jmp LBB151_51
LBB151_51:
    mov rax, qword ptr [rsp + 56]
    sub rax, 19
    je LBB151_4
    jmp LBB151_52
LBB151_52:
    mov rax, qword ptr [rsp + 56]
    sub rax, 20
    je LBB151_2
    jmp LBB151_53
LBB151_53:
    mov rax, qword ptr [rsp + 56]
    sub rax, 21
    je LBB151_6
    jmp LBB151_54
LBB151_54:
    mov rax, qword ptr [rsp + 56]
    sub rax, 22
    je LBB151_3
    jmp LBB151_55
LBB151_55:
    mov rax, qword ptr [rsp + 56]
    sub rax, 24
    je LBB151_8
    jmp LBB151_56
LBB151_56:
    mov rax, qword ptr [rsp + 56]
    sub rax, 25
    je LBB151_10
    jmp LBB151_57
LBB151_57:
    mov rax, qword ptr [rsp + 56]
    sub rax, 26
    je LBB151_11
    jmp LBB151_58
LBB151_58:
    mov rax, qword ptr [rsp + 56]
    sub rax, 27
    je LBB151_9
    jmp LBB151_32
LBB151_1:
    lea rcx, [rip + Lstr_0032]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_2:
    lea rcx, [rip + Lstr_0028]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_3:
    lea rcx, [rip + Lstr_0029]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_4:
    lea rcx, [rip + Lstr_0045]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_5:
    lea rcx, [rip + Lstr_0065]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_6:
    lea rcx, [rip + Lstr_0073]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_7:
    lea rcx, [rip + Lstr_0040]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_8:
    lea rcx, [rip + Lstr_0080]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_9:
    lea rcx, [rip + Lstr_0095]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_10:
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_11:
    lea rcx, [rip + Lstr_0048]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_12:
    lea rcx, [rip + Lstr_0047]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_13:
    lea rcx, [rip + Lstr_0071]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_14:
    lea rcx, [rip + Lstr_0042]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_15:
    lea rcx, [rip + Lstr_0054]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_16:
    lea rcx, [rip + Lstr_0043]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_17:
    lea rcx, [rip + Lstr_0087]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_18:
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_19:
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_20:
    mov rax, qword ptr [rsp + 80]
    cmp qword ptr [rax + 8], 0
    je LBB151_22
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    jmp LBB151_23
LBB151_22:
    lea rax, [rip + Lstr_0060]
    mov qword ptr [rsp + 48], rax
    jmp LBB151_23
LBB151_23:
    mov rcx, qword ptr [rsp + 48]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_24:
    lea rcx, [rip + Lstr_0056]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_25:
    lea rcx, [rip + Lstr_0098]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_26:
    lea rcx, [rip + Lstr_0060]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_27:
    lea rcx, [rip + Lstr_0025]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_28:
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 64], rax
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lstr_0186]
    call find_method
    cmp rax, 0
    je Lcoroutine_check
    lea rax, [rip + Lstr_0106]
    mov qword ptr [rsp + 40], rax
    jmp LBB151_31
Lcoroutine_check:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rip + Lcoroutine_marker]
    call find_method
    cmp rax, 0
    je LBB151_30
    lea rax, [rip + Lcoroutine_name]
    mov qword ptr [rsp + 40], rax
    jmp LBB151_31
LBB151_30:
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 40], rax
LBB151_31:
    mov rcx, qword ptr [rsp + 40]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    jmp LBB151_33
LBB151_32:
    lea rcx, [rip + Lstr_0087]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
LBB151_33:
    add rsp, 88
    ret
runtime_type ENDP

; runtime_using_enter
runtime_using_enter PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 11
    je LBB166_4
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 10
    je LBB166_4
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 17
    je LBB166_4
    lea rcx, [rip + Lstr_0166]
    call runtime_raise_error
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], 4
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], 0
    jmp LBB166_5
LBB166_4:
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 48]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rax], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rax + 8], rcx
LBB166_5:
    add rsp, 56
    ret
runtime_using_enter ENDP

; runtime_values_equal
runtime_values_equal PROC
    sub rsp, 104
    mov qword ptr [rsp + 88], rdx
    mov qword ptr [rsp + 80], rcx
    mov rax, qword ptr [rsp + 80]
    cmp qword ptr [rax], 15
    je LBB155_2
    mov rax, qword ptr [rsp + 88]
    cmp qword ptr [rax], 15
    jne LBB155_3
LBB155_2:
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rsp + 88]
    cmp rax, qword ptr [rcx]
    sete al
    and al, 1
    movzx eax, al
    cdqe
    mov qword ptr [rsp + 96], rax
    jmp LBB155_9
LBB155_3:
    mov rax, qword ptr [rsp + 80]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rsp + 88]
    cmp rax, qword ptr [rcx]
    jne LBB155_5
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 80]
    mov rdx, qword ptr [rcx]
    mov qword ptr [rsp + 64], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rsp + 72], rcx
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 48], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 56], rax
    lea rcx, [rsp + 64]
    lea rdx, [rsp + 48]
    call value_eq_raw
    cdqe
    mov qword ptr [rsp + 96], rax
    jmp LBB155_9
LBB155_5:
    mov rcx, qword ptr [rsp + 80]
    lea rdx, [rsp + 40]
    call numeric_value
    cmp eax, 0
    je LBB155_8
    mov rcx, qword ptr [rsp + 88]
    lea rdx, [rsp + 32]
    call numeric_value
    cmp eax, 0
    je LBB155_8
    movsd xmm0, qword ptr [rsp + 40]
    ucomisd xmm0, qword ptr [rsp + 32]
    sete al
    setnp cl
    and al, cl
    and al, 1
    movzx eax, al
    cdqe
    mov qword ptr [rsp + 96], rax
    jmp LBB155_9
LBB155_8:
    mov qword ptr [rsp + 96], 0
LBB155_9:
    mov rax, qword ptr [rsp + 96]
    add rsp, 104
    ret
runtime_values_equal ENDP

; runtime_with_enter
runtime_with_enter PROC
    sub rsp, 88
    mov qword ptr [rsp + 80], r8
    mov qword ptr [rsp + 72], rdx
    mov qword ptr [rsp + 64], rcx
    mov rax, qword ptr [rsp + 80]
    cmp qword ptr [rax], 11
    je LBB167_3
    mov rax, qword ptr [rsp + 80]
    cmp qword ptr [rax], 17
    je LBB167_3
    lea rcx, [rip + Lstr_0170]
    call runtime_raise_error
    jmp LBB167_9
LBB167_3:
    mov rdx, qword ptr [rsp + 80]
    lea rcx, [rsp + 48]
    lea r8, [rip + Lstr_0109]
    call runtime_get_attr
    mov rdx, qword ptr [rsp + 80]
    lea rcx, [rsp + 32]
    lea r8, [rip + Lstr_0103]
    call runtime_get_attr
    cmp qword ptr [rsp + 48], 3
    je LBB167_7
    cmp qword ptr [rsp + 48], 4
    je LBB167_7
    cmp qword ptr [rsp + 32], 3
    je LBB167_7
    cmp qword ptr [rsp + 32], 4
    jne LBB167_8
LBB167_7:
    lea rcx, [rip + Lstr_0170]
    call runtime_raise_error
    jmp LBB167_9
LBB167_8:
    mov rcx, qword ptr [rsp + 64]
    lea rdx, [rsp + 48]
    xor eax, eax
    mov r8d, eax
    xor r9d, r9d
    call runtime_call
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rsp + 32]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 40]
    mov qword ptr [rax + 8], rcx
LBB167_9:
    add rsp, 88
    ret
runtime_with_enter ENDP

; runtime_write
runtime_write PROC
    sub rsp, 40
    mov qword ptr [rsp + 32], rcx
    mov rcx, qword ptr [rsp + 32]
    xor edx, edx
    call print_value_inner
    add rsp, 40
    ret
runtime_write ENDP

; runtime_write_space
runtime_write_space PROC
    sub rsp, 40
    lea rcx, [rip + Lstr_0003]
    mov edx, 1
    call write_str
    add rsp, 40
    ret
runtime_write_space ENDP

; set_current_exception
set_current_exception PROC
    sub rsp, 88
    mov qword ptr [rsp + 80], rdx
    mov qword ptr [rsp + 72], rcx
    mov qword ptr [rsp + 64], 0
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rsp + 56], rax
LBB172_1:
    mov rax, qword ptr [rsp + 56]
    cmp byte ptr [rax], 0
    je LBB172_6
    mov rax, qword ptr [rsp + 56]
    movsx eax, byte ptr [rax]
    cmp eax, 58
    jne LBB172_4
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 64], rax
    jmp LBB172_6
LBB172_4:
    jmp LBB172_5
LBB172_5:
    mov rax, qword ptr [rsp + 56]
    add rax, 1
    mov qword ptr [rsp + 56], rax
    jmp LBB172_1
LBB172_6:
    call clear_exc_value
    cmp qword ptr [rsp + 80], 0
    je LBB172_8
    mov rcx, qword ptr [rsp + 80]
    call my_strdup
    mov qword ptr [rip + exc_type], rax
    mov rcx, qword ptr [rsp + 72]
    call my_strdup
    mov qword ptr [rip + exc_message], rax
    jmp LBB172_18
LBB172_8:
    cmp qword ptr [rsp + 64], 0
    je LBB172_16
    mov rax, qword ptr [rsp + 64]
    mov rcx, qword ptr [rsp + 72]
    sub rax, rcx
    mov qword ptr [rsp + 48], rax
    mov rcx, qword ptr [rsp + 48]
    add rcx, 1
    call no_crt_alloc
    mov qword ptr [rip + exc_type], rax
    mov qword ptr [rsp + 40], 0
LBB172_10:
    mov rax, qword ptr [rsp + 40]
    cmp rax, qword ptr [rsp + 48]
    jge LBB172_13
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rsp + 40]
    mov dl, byte ptr [rax + rcx]
    mov rax, qword ptr [rip + exc_type]
    mov rcx, qword ptr [rsp + 40]
    mov byte ptr [rax + rcx], dl
    mov rax, qword ptr [rsp + 40]
    add rax, 1
    mov qword ptr [rsp + 40], rax
    jmp LBB172_10
LBB172_13:
    mov rax, qword ptr [rip + exc_type]
    mov rcx, qword ptr [rsp + 48]
    mov byte ptr [rax + rcx], 0
    mov rax, qword ptr [rsp + 64]
    add rax, 1
    mov qword ptr [rsp + 32], rax
    mov rax, qword ptr [rsp + 32]
    movsx eax, byte ptr [rax]
    cmp eax, 32
    jne LBB172_15
    mov rax, qword ptr [rsp + 32]
    add rax, 1
    mov qword ptr [rsp + 32], rax
LBB172_15:
    mov rcx, qword ptr [rsp + 32]
    call my_strdup
    mov qword ptr [rip + exc_message], rax
    jmp LBB172_17
LBB172_16:
    mov rcx, qword ptr [rsp + 72]
    call my_strdup
    mov qword ptr [rip + exc_type], rax
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov qword ptr [rip + exc_message], rax
LBB172_17:
    jmp LBB172_18
LBB172_18:
    mov dword ptr [rip + exc_active], 1
    add rsp, 88
    ret
set_current_exception ENDP

; set_current_instance_exception
set_current_instance_exception PROC
    sub rsp, 88
    mov qword ptr [rsp + 80], rdx
    mov qword ptr [rsp + 72], rcx
    mov rdx, qword ptr [rsp + 72]
    lea rcx, [rsp + 56]
    call runtime_str
    cmp qword ptr [rsp + 80], 0
    je LBB175_2
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rax]
    call my_strdup
    mov qword ptr [rsp + 48], rax
    jmp LBB175_3
LBB175_2:
    lea rcx, [rip + Lstr_0104]
    call my_strdup
    mov qword ptr [rsp + 48], rax
LBB175_3:
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rip + exc_type], rax
    cmp qword ptr [rsp + 56], 2
    jne LBB175_5
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rsp + 40], rax
    jmp LBB175_6
LBB175_5:
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov qword ptr [rsp + 40], rax
LBB175_6:
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rip + exc_message], rax
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rax]
    mov qword ptr [rip + exc_value], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rip + exc_value+8], rax
    mov dword ptr [rip + exc_value_set], 1
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rip + exc_class], rax
    mov dword ptr [rip + exc_active], 1
    add rsp, 88
    ret
set_current_instance_exception ENDP

; sig_max_args
sig_max_args PROC
    sub rsp, 24
    mov qword ptr [rsp + 8], rcx
    cmp qword ptr [rsp + 8], 0
    jne LBB238_2
    mov dword ptr [rsp + 20], 32
    jmp LBB238_12
LBB238_2:
    mov rax, qword ptr [rsp + 8]
    cmp qword ptr [rax + 24], 0
    jl LBB238_4
    mov dword ptr [rsp + 20], 32
    jmp LBB238_12
LBB238_4:
    mov dword ptr [rsp + 4], 0
    mov dword ptr [rsp], 0
LBB238_5:
    movsxd rax, dword ptr [rsp]
    mov rcx, qword ptr [rsp + 8]
    cmp rax, qword ptr [rcx]
    jge LBB238_11
    movsxd rax, dword ptr [rsp]
    mov rcx, qword ptr [rsp + 8]
    cmp rax, qword ptr [rcx + 32]
    je LBB238_8
    movsxd rax, dword ptr [rsp]
    mov rcx, qword ptr [rsp + 8]
    cmp rax, qword ptr [rcx + 24]
    jne LBB238_9
LBB238_8:
    jmp LBB238_10
LBB238_9:
    mov eax, dword ptr [rsp + 4]
    add eax, 1
    mov dword ptr [rsp + 4], eax
LBB238_10:
    mov eax, dword ptr [rsp]
    add eax, 1
    mov dword ptr [rsp], eax
    jmp LBB238_5
LBB238_11:
    mov eax, dword ptr [rsp + 4]
    mov dword ptr [rsp + 20], eax
LBB238_12:
    mov eax, dword ptr [rsp + 20]
    add rsp, 24
    ret
sig_max_args ENDP

; sig_min_args
sig_min_args PROC
    sub rsp, 40
    mov qword ptr [rsp + 24], rdx
    mov qword ptr [rsp + 16], rcx
    cmp qword ptr [rsp + 16], 0
    jne LBB237_2
    mov dword ptr [rsp + 36], 0
    jmp LBB237_16
LBB237_2:
    mov rax, qword ptr [rsp + 16]
    mov rax, qword ptr [rax + 24]
    mov dword ptr [rsp + 12], eax
    mov rax, qword ptr [rsp + 16]
    mov rax, qword ptr [rax + 32]
    mov dword ptr [rsp + 8], eax
    mov dword ptr [rsp + 4], 0
    mov dword ptr [rsp], 0
LBB237_3:
    movsxd rax, dword ptr [rsp]
    mov rcx, qword ptr [rsp + 16]
    cmp rax, qword ptr [rcx]
    jge LBB237_15
    mov eax, dword ptr [rsp]
    cmp eax, dword ptr [rsp + 12]
    je LBB237_6
    mov eax, dword ptr [rsp]
    cmp eax, dword ptr [rsp + 8]
    jne LBB237_7
LBB237_6:
    jmp LBB237_14
LBB237_7:
    cmp dword ptr [rsp + 12], 0
    jl LBB237_10
    mov eax, dword ptr [rsp]
    cmp eax, dword ptr [rsp + 12]
    jle LBB237_10
    jmp LBB237_14
LBB237_10:
    cmp qword ptr [rsp + 24], 0
    je LBB237_12
    mov rax, qword ptr [rsp + 24]
    movsxd rcx, dword ptr [rsp]
    shl rcx, 4
    add rax, rcx
    cmp qword ptr [rax], -1
    jne LBB237_13
LBB237_12:
    mov eax, dword ptr [rsp + 4]
    add eax, 1
    mov dword ptr [rsp + 4], eax
LBB237_13:
    jmp LBB237_14
LBB237_14:
    mov eax, dword ptr [rsp]
    add eax, 1
    mov dword ptr [rsp], eax
    jmp LBB237_3
LBB237_15:
    mov eax, dword ptr [rsp + 4]
    mov dword ptr [rsp + 36], eax
LBB237_16:
    mov eax, dword ptr [rsp + 36]
    add rsp, 40
    ret
sig_min_args ENDP

; str_info
str_info PROC
    sub rsp, 104
    mov qword ptr [rsp + 88], rcx
    mov rax, qword ptr [rsp + 88]
    shr rax, 4
    and rax, 511
    mov dword ptr [rsp + 84], eax
    mov eax, dword ptr [rsp + 84]
    mov ecx, eax
    lea rax, [rip + g_strinfo]
    shl rcx, 5
    add rax, rcx
    mov qword ptr [rsp + 72], rax
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax]
    cmp rax, qword ptr [rsp + 88]
    jne LBB140_4
    cmp qword ptr [rsp + 88], 0
    je LBB140_4
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 72]
    mov rcx, qword ptr [rcx + 8]
    movsx eax, byte ptr [rax + rcx]
    cmp eax, 0
    jne LBB140_4
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rsp + 96], rax
    jmp LBB140_11
LBB140_4:
    mov qword ptr [rsp + 64], 0
    mov qword ptr [rsp + 56], 0
    mov dword ptr [rsp + 52], 1
    mov rax, qword ptr [rsp + 88]
    mov qword ptr [rsp + 40], rax
LBB140_5:
    mov rax, qword ptr [rsp + 40]
    cmp byte ptr [rax], 0
    je LBB140_10
    mov rax, qword ptr [rsp + 40]
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 39], al
    movzx eax, byte ptr [rsp + 39]
    cmp eax, 128
    jge LBB140_8
    mov rax, qword ptr [rsp + 40]
    add rax, 1
    mov qword ptr [rsp + 40], rax
    mov rax, qword ptr [rsp + 64]
    add rax, 1
    mov qword ptr [rsp + 64], rax
    jmp LBB140_9
LBB140_8:
    mov rcx, qword ptr [rsp + 40]
    call utf8_seq_len
    mov dword ptr [rsp + 32], eax
    mov dword ptr [rsp + 52], 0
    mov ecx, dword ptr [rsp + 32]
    mov rax, qword ptr [rsp + 40]
    movsxd rcx, ecx
    add rax, rcx
    mov qword ptr [rsp + 40], rax
    movsxd rax, dword ptr [rsp + 32]
    add rax, qword ptr [rsp + 64]
    mov qword ptr [rsp + 64], rax
LBB140_9:
    mov rax, qword ptr [rsp + 56]
    add rax, 1
    mov qword ptr [rsp + 56], rax
    jmp LBB140_5
LBB140_10:
    mov rcx, qword ptr [rsp + 88]
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax], rcx
    mov rcx, qword ptr [rsp + 64]
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
    mov rcx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rax + 16], rcx
    mov ecx, dword ptr [rsp + 52]
    mov rax, qword ptr [rsp + 72]
    mov dword ptr [rax + 24], ecx
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rsp + 96], rax
LBB140_11:
    mov rax, qword ptr [rsp + 96]
    add rsp, 104
    ret
str_info ENDP

; str_method_find
str_method_find PROC
    sub rsp, 120
    mov dword ptr [rsp + 116], r8d
    mov qword ptr [rsp + 104], rdx
    mov qword ptr [rsp + 96], rcx
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax], 0
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax + 8], -1
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 2
    jne LBB115_3
    cmp dword ptr [rsp + 116], 2
    jl LBB115_3
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 2
    je LBB115_4
LBB115_3:
    jmp LBB115_16
LBB115_4:
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 88], rax
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 80], rax
    mov rcx, qword ptr [rsp + 88]
    call my_strlen
    mov qword ptr [rsp + 72], rax
    mov rcx, qword ptr [rsp + 80]
    call my_strlen
    mov qword ptr [rsp + 64], rax
    mov qword ptr [rsp + 56], 0
LBB115_5:
    mov rax, qword ptr [rsp + 56]
    add rax, qword ptr [rsp + 64]
    cmp rax, qword ptr [rsp + 72]
    jg LBB115_16
    mov dword ptr [rsp + 52], 1
    mov qword ptr [rsp + 40], 0
LBB115_7:
    mov rax, qword ptr [rsp + 40]
    cmp rax, qword ptr [rsp + 64]
    jge LBB115_12
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 56]
    add rcx, qword ptr [rsp + 40]
    movsx eax, byte ptr [rax + rcx]
    mov rcx, qword ptr [rsp + 80]
    mov rdx, qword ptr [rsp + 40]
    movsx ecx, byte ptr [rcx + rdx]
    cmp eax, ecx
    je LBB115_10
    mov dword ptr [rsp + 52], 0
    jmp LBB115_12
LBB115_10:
    jmp LBB115_11
LBB115_11:
    mov rax, qword ptr [rsp + 40]
    add rax, 1
    mov qword ptr [rsp + 40], rax
    jmp LBB115_7
LBB115_12:
    cmp dword ptr [rsp + 52], 0
    je LBB115_14
    mov rcx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax + 8], rcx
    jmp LBB115_16
LBB115_14:
    jmp LBB115_15
LBB115_15:
    mov rax, qword ptr [rsp + 56]
    add rax, 1
    mov qword ptr [rsp + 56], rax
    jmp LBB115_5
LBB115_16:
    add rsp, 120
    ret
str_method_find ENDP

; str_method_format
str_method_format PROC
    sub rsp, 168
    mov dword ptr [rsp + 164], r8d
    mov qword ptr [rsp + 152], rdx
    mov qword ptr [rsp + 144], rcx
    mov rax, qword ptr [rsp + 152]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 2
    je LBB117_2
    mov rax, qword ptr [rsp + 144]
    mov qword ptr [rax], 4
    jmp LBB117_30
LBB117_2:
    mov rax, qword ptr [rsp + 152]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 136], rax
    mov rcx, qword ptr [rsp + 136]
    call my_strlen
    mov qword ptr [rsp + 128], rax
    mov qword ptr [rsp + 120], 0
    mov qword ptr [rsp + 112], 0
    mov qword ptr [rsp + 104], 0
LBB117_3:
    mov rax, qword ptr [rsp + 104]
    add rax, 1
    cmp rax, qword ptr [rsp + 128]
    jge LBB117_9
    mov rax, qword ptr [rsp + 136]
    mov rcx, qword ptr [rsp + 104]
    movsx eax, byte ptr [rax + rcx]
    cmp eax, 123
    jne LBB117_7
    mov rax, qword ptr [rsp + 136]
    mov rcx, qword ptr [rsp + 104]
    movsx eax, byte ptr [rax + rcx + 1]
    cmp eax, 125
    jne LBB117_7
    mov rax, qword ptr [rsp + 112]
    add rax, 1
    mov qword ptr [rsp + 112], rax
    mov rax, qword ptr [rsp + 104]
    add rax, 1
    mov qword ptr [rsp + 104], rax
LBB117_7:
    jmp LBB117_8
LBB117_8:
    mov rax, qword ptr [rsp + 104]
    add rax, 1
    mov qword ptr [rsp + 104], rax
    jmp LBB117_3
LBB117_9:
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 112]
    shl rcx
    sub rax, rcx
    mov qword ptr [rsp + 120], rax
    mov qword ptr [rsp + 96], 0
LBB117_10:
    mov rcx, qword ptr [rsp + 96]
    xor eax, eax
    cmp rcx, qword ptr [rsp + 112]
    mov byte ptr [rsp + 39], al
    jge LBB117_12
    mov rax, qword ptr [rsp + 96]
    add rax, 1
    movsxd rcx, dword ptr [rsp + 164]
    cmp rax, rcx
    setl al
    mov byte ptr [rsp + 39], al
LBB117_12:
    mov al, byte ptr [rsp + 39]
    test al, 1
    jne LBB117_13
    jmp LBB117_15
LBB117_13:
    mov rax, qword ptr [rsp + 152]
    mov rcx, qword ptr [rsp + 96]
    mov rcx, qword ptr [rax + 8*rcx + 8]
    call value_to_cstr
    mov rcx, rax
    call my_strlen
    add rax, qword ptr [rsp + 120]
    mov qword ptr [rsp + 120], rax
    mov rax, qword ptr [rsp + 96]
    add rax, 1
    mov qword ptr [rsp + 96], rax
    jmp LBB117_10
LBB117_15:
    mov rcx, qword ptr [rsp + 120]
    add rcx, 1
    call no_crt_alloc
    mov qword ptr [rsp + 88], rax
    mov qword ptr [rsp + 80], 0
    mov qword ptr [rsp + 72], 1
    mov qword ptr [rsp + 64], 0
LBB117_16:
    mov rax, qword ptr [rsp + 64]
    cmp rax, qword ptr [rsp + 128]
    jge LBB117_29
    mov rax, qword ptr [rsp + 64]
    add rax, 1
    cmp rax, qword ptr [rsp + 128]
    jge LBB117_27
    mov rax, qword ptr [rsp + 136]
    mov rcx, qword ptr [rsp + 64]
    movsx eax, byte ptr [rax + rcx]
    cmp eax, 123
    jne LBB117_27
    mov rax, qword ptr [rsp + 136]
    mov rcx, qword ptr [rsp + 64]
    movsx eax, byte ptr [rax + rcx + 1]
    cmp eax, 125
    jne LBB117_27
    mov rax, qword ptr [rsp + 72]
    movsxd rcx, dword ptr [rsp + 164]
    cmp rax, rcx
    jge LBB117_26
    mov rax, qword ptr [rsp + 152]
    mov rcx, qword ptr [rsp + 72]
    mov rdx, rcx
    add rdx, 1
    mov qword ptr [rsp + 72], rdx
    mov rcx, qword ptr [rax + 8*rcx]
    call value_to_cstr
    mov qword ptr [rsp + 56], rax
    mov rcx, qword ptr [rsp + 56]
    call my_strlen
    mov qword ptr [rsp + 48], rax
    mov qword ptr [rsp + 40], 0
LBB117_22:
    mov rax, qword ptr [rsp + 40]
    cmp rax, qword ptr [rsp + 48]
    jge LBB117_25
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 40]
    mov dl, byte ptr [rax + rcx]
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 80]
    mov r8, rcx
    add r8, 1
    mov qword ptr [rsp + 80], r8
    mov byte ptr [rax + rcx], dl
    mov rax, qword ptr [rsp + 40]
    add rax, 1
    mov qword ptr [rsp + 40], rax
    jmp LBB117_22
LBB117_25:
    jmp LBB117_26
LBB117_26:
    mov rax, qword ptr [rsp + 64]
    add rax, 2
    mov qword ptr [rsp + 64], rax
    jmp LBB117_28
LBB117_27:
    mov rax, qword ptr [rsp + 136]
    mov rcx, qword ptr [rsp + 64]
    mov rdx, rcx
    add rdx, 1
    mov qword ptr [rsp + 64], rdx
    mov dl, byte ptr [rax + rcx]
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 80]
    mov r8, rcx
    add r8, 1
    mov qword ptr [rsp + 80], r8
    mov byte ptr [rax + rcx], dl
LBB117_28:
    jmp LBB117_16
LBB117_29:
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 80]
    mov byte ptr [rax + rcx], 0
    mov rax, qword ptr [rsp + 144]
    mov qword ptr [rax], 2
    mov rcx, qword ptr [rsp + 88]
    mov rax, qword ptr [rsp + 144]
    mov qword ptr [rax + 8], rcx
LBB117_30:
    add rsp, 168
    ret
str_method_format ENDP

; str_method_join
str_method_join PROC
    sub rsp, 200
    mov dword ptr [rsp + 196], r8d
    mov qword ptr [rsp + 184], rdx
    mov qword ptr [rsp + 176], rcx
    mov rax, qword ptr [rsp + 184]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 2
    je LBB114_2
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax], 4
    jmp LBB114_32
LBB114_2:
    mov rax, qword ptr [rsp + 184]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 168], rax
    cmp dword ptr [rsp + 196], 2
    jge LBB114_4
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax], 2
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax + 8], rcx
    jmp LBB114_32
LBB114_4:
    mov rax, qword ptr [rsp + 184]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 160], rax
    mov qword ptr [rsp + 152], 0
    mov qword ptr [rsp + 144], 0
    mov rax, qword ptr [rsp + 160]
    cmp qword ptr [rax], 5
    je LBB114_6
    mov rax, qword ptr [rsp + 160]
    cmp qword ptr [rax], 14
    jne LBB114_7
LBB114_6:
    mov rax, qword ptr [rsp + 160]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 56], rax
    jmp LBB114_8
LBB114_7:
    xor eax, eax
    mov qword ptr [rsp + 56], rax
    jmp LBB114_8
LBB114_8:
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 136], rax
    cmp qword ptr [rsp + 136], 0
    jne LBB114_10
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax], 2
    lea rcx, [rip + Lstr_0001]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax + 8], rcx
    jmp LBB114_32
LBB114_10:
    mov qword ptr [rsp + 128], 0
LBB114_11:
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 136]
    cmp rax, qword ptr [rcx]
    jge LBB114_14
    mov rax, qword ptr [rsp + 136]
    mov rcx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 128]
    shl rax, 4
    add rcx, rax
    call value_to_cstr
    mov rcx, rax
    call my_strlen
    add rax, qword ptr [rsp + 152]
    mov qword ptr [rsp + 152], rax
    mov rax, qword ptr [rsp + 144]
    add rax, 1
    mov qword ptr [rsp + 144], rax
    mov rax, qword ptr [rsp + 128]
    add rax, 1
    mov qword ptr [rsp + 128], rax
    jmp LBB114_11
LBB114_14:
    cmp qword ptr [rsp + 144], 0
    jle LBB114_16
    mov rax, qword ptr [rsp + 144]
    sub rax, 1
    mov qword ptr [rsp + 48], rax
    jmp LBB114_17
LBB114_16:
    xor eax, eax
    mov qword ptr [rsp + 48], rax
    jmp LBB114_17
LBB114_17:
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rsp + 40], rax
    mov rcx, qword ptr [rsp + 168]
    call my_strlen
    mov rcx, rax
    mov rax, qword ptr [rsp + 40]
    imul rax, rcx
    add rax, qword ptr [rsp + 152]
    mov qword ptr [rsp + 152], rax
    mov rcx, qword ptr [rsp + 152]
    add rcx, 1
    call no_crt_alloc
    mov qword ptr [rsp + 120], rax
    mov qword ptr [rsp + 112], 0
    mov qword ptr [rsp + 104], 0
LBB114_18:
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 136]
    cmp rax, qword ptr [rcx]
    jge LBB114_31
    cmp qword ptr [rsp + 104], 0
    je LBB114_25
    mov rcx, qword ptr [rsp + 168]
    call my_strlen
    mov qword ptr [rsp + 96], rax
    mov qword ptr [rsp + 88], 0
LBB114_21:
    mov rax, qword ptr [rsp + 88]
    cmp rax, qword ptr [rsp + 96]
    jge LBB114_24
    mov rax, qword ptr [rsp + 168]
    mov rcx, qword ptr [rsp + 88]
    mov dl, byte ptr [rax + rcx]
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rsp + 112]
    mov r8, rcx
    add r8, 1
    mov qword ptr [rsp + 112], r8
    mov byte ptr [rax + rcx], dl
    mov rax, qword ptr [rsp + 88]
    add rax, 1
    mov qword ptr [rsp + 88], rax
    jmp LBB114_21
LBB114_24:
    jmp LBB114_25
LBB114_25:
    mov rax, qword ptr [rsp + 136]
    mov rcx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 104]
    shl rax, 4
    add rcx, rax
    call value_to_cstr
    mov qword ptr [rsp + 80], rax
    mov rcx, qword ptr [rsp + 80]
    call my_strlen
    mov qword ptr [rsp + 72], rax
    mov qword ptr [rsp + 64], 0
LBB114_26:
    mov rax, qword ptr [rsp + 64]
    cmp rax, qword ptr [rsp + 72]
    jge LBB114_29
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 64]
    mov dl, byte ptr [rax + rcx]
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rsp + 112]
    mov r8, rcx
    add r8, 1
    mov qword ptr [rsp + 112], r8
    mov byte ptr [rax + rcx], dl
    mov rax, qword ptr [rsp + 64]
    add rax, 1
    mov qword ptr [rsp + 64], rax
    jmp LBB114_26
LBB114_29:
    jmp LBB114_30
LBB114_30:
    mov rax, qword ptr [rsp + 104]
    add rax, 1
    mov qword ptr [rsp + 104], rax
    jmp LBB114_18
LBB114_31:
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rsp + 112]
    mov byte ptr [rax + rcx], 0
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax], 2
    mov rcx, qword ptr [rsp + 120]
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax + 8], rcx
LBB114_32:
    add rsp, 200
    ret
str_method_join ENDP

; str_method_lower
str_method_lower PROC
    sub rsp, 88
    mov dword ptr [rsp + 84], r8d
    mov qword ptr [rsp + 72], rdx
    mov qword ptr [rsp + 64], rcx
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 2
    je LBB111_2
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rax], 4
    jmp LBB111_11
LBB111_2:
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax + 8]
    call my_strlen
    mov qword ptr [rsp + 56], rax
    mov rcx, qword ptr [rsp + 56]
    add rcx, 1
    call no_crt_alloc
    mov qword ptr [rsp + 48], rax
    mov qword ptr [rsp + 40], 0
LBB111_3:
    mov rax, qword ptr [rsp + 40]
    cmp rax, qword ptr [rsp + 56]
    jge LBB111_10
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 40]
    mov al, byte ptr [rax + rcx]
    mov byte ptr [rsp + 39], al
    movsx eax, byte ptr [rsp + 39]
    cmp eax, 65
    jl LBB111_7
    movsx eax, byte ptr [rsp + 39]
    cmp eax, 90
    jg LBB111_7
    movsx eax, byte ptr [rsp + 39]
    add eax, 32
    mov dword ptr [rsp + 32], eax
    jmp LBB111_8
LBB111_7:
    movsx eax, byte ptr [rsp + 39]
    mov dword ptr [rsp + 32], eax
LBB111_8:
    mov eax, dword ptr [rsp + 32]
    mov dl, al
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    mov byte ptr [rax + rcx], dl
    mov rax, qword ptr [rsp + 40]
    add rax, 1
    mov qword ptr [rsp + 40], rax
    jmp LBB111_3
LBB111_10:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 56]
    mov byte ptr [rax + rcx], 0
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rax], 2
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rax + 8], rcx
LBB111_11:
    add rsp, 88
    ret
str_method_lower ENDP

; str_method_replace
str_method_replace PROC
    sub rsp, 200
    mov dword ptr [rsp + 196], r8d
    mov qword ptr [rsp + 184], rdx
    mov qword ptr [rsp + 176], rcx
    mov rax, qword ptr [rsp + 184]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 2
    jne LBB116_4
    cmp dword ptr [rsp + 196], 3
    jl LBB116_4
    mov rax, qword ptr [rsp + 184]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 2
    jne LBB116_4
    mov rax, qword ptr [rsp + 184]
    mov rax, qword ptr [rax + 16]
    cmp qword ptr [rax], 2
    je LBB116_5
LBB116_4:
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax], 4
    jmp LBB116_42
LBB116_5:
    mov rax, qword ptr [rsp + 184]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 168], rax
    mov rax, qword ptr [rsp + 184]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 160], rax
    mov rax, qword ptr [rsp + 184]
    mov rax, qword ptr [rax + 16]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 152], rax
    mov rcx, qword ptr [rsp + 168]
    call my_strlen
    mov qword ptr [rsp + 144], rax
    mov rcx, qword ptr [rsp + 160]
    call my_strlen
    mov qword ptr [rsp + 136], rax
    mov rcx, qword ptr [rsp + 152]
    call my_strlen
    mov qword ptr [rsp + 128], rax
    mov qword ptr [rsp + 120], 0
    cmp qword ptr [rsp + 136], 0
    jle LBB116_19
    mov qword ptr [rsp + 112], 0
LBB116_7:
    mov rax, qword ptr [rsp + 112]
    add rax, qword ptr [rsp + 136]
    cmp rax, qword ptr [rsp + 144]
    jg LBB116_18
    mov dword ptr [rsp + 108], 1
    mov qword ptr [rsp + 96], 0
LBB116_9:
    mov rax, qword ptr [rsp + 96]
    cmp rax, qword ptr [rsp + 136]
    jge LBB116_14
    mov rax, qword ptr [rsp + 168]
    mov rcx, qword ptr [rsp + 112]
    add rcx, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax + rcx]
    mov rcx, qword ptr [rsp + 160]
    mov rdx, qword ptr [rsp + 96]
    movsx ecx, byte ptr [rcx + rdx]
    cmp eax, ecx
    je LBB116_12
    mov dword ptr [rsp + 108], 0
    jmp LBB116_14
LBB116_12:
    jmp LBB116_13
LBB116_13:
    mov rax, qword ptr [rsp + 96]
    add rax, 1
    mov qword ptr [rsp + 96], rax
    jmp LBB116_9
LBB116_14:
    cmp dword ptr [rsp + 108], 0
    je LBB116_16
    mov rax, qword ptr [rsp + 120]
    add rax, 1
    mov qword ptr [rsp + 120], rax
    mov rax, qword ptr [rsp + 136]
    add rax, qword ptr [rsp + 112]
    mov qword ptr [rsp + 112], rax
    jmp LBB116_17
LBB116_16:
    mov rax, qword ptr [rsp + 112]
    add rax, 1
    mov qword ptr [rsp + 112], rax
LBB116_17:
    jmp LBB116_7
LBB116_18:
    jmp LBB116_19
LBB116_19:
    mov rax, qword ptr [rsp + 144]
    mov rcx, qword ptr [rsp + 120]
    mov rdx, qword ptr [rsp + 128]
    sub rdx, qword ptr [rsp + 136]
    imul rcx, rdx
    add rax, rcx
    mov qword ptr [rsp + 88], rax
    cmp qword ptr [rsp + 88], 0
    jge LBB116_21
    mov qword ptr [rsp + 88], 0
LBB116_21:
    mov rcx, qword ptr [rsp + 88]
    add rcx, 1
    call no_crt_alloc
    mov qword ptr [rsp + 80], rax
    mov qword ptr [rsp + 72], 0
    mov qword ptr [rsp + 64], 0
LBB116_22:
    mov rax, qword ptr [rsp + 64]
    cmp rax, qword ptr [rsp + 144]
    jge LBB116_41
    xor eax, eax
    cmp qword ptr [rsp + 136], 0
    mov byte ptr [rsp + 39], al
    jle LBB116_25
    mov rax, qword ptr [rsp + 64]
    add rax, qword ptr [rsp + 136]
    cmp rax, qword ptr [rsp + 144]
    setle al
    mov byte ptr [rsp + 39], al
LBB116_25:
    mov al, byte ptr [rsp + 39]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 60], eax
    cmp dword ptr [rsp + 60], 0
    je LBB116_33
    mov qword ptr [rsp + 48], 0
LBB116_27:
    mov rax, qword ptr [rsp + 48]
    cmp rax, qword ptr [rsp + 136]
    jge LBB116_32
    mov rax, qword ptr [rsp + 168]
    mov rcx, qword ptr [rsp + 64]
    add rcx, qword ptr [rsp + 48]
    movsx eax, byte ptr [rax + rcx]
    mov rcx, qword ptr [rsp + 160]
    mov rdx, qword ptr [rsp + 48]
    movsx ecx, byte ptr [rcx + rdx]
    cmp eax, ecx
    je LBB116_30
    mov dword ptr [rsp + 60], 0
    jmp LBB116_32
LBB116_30:
    jmp LBB116_31
LBB116_31:
    mov rax, qword ptr [rsp + 48]
    add rax, 1
    mov qword ptr [rsp + 48], rax
    jmp LBB116_27
LBB116_32:
    jmp LBB116_33
LBB116_33:
    cmp dword ptr [rsp + 60], 0
    je LBB116_39
    mov qword ptr [rsp + 40], 0
LBB116_35:
    mov rax, qword ptr [rsp + 40]
    cmp rax, qword ptr [rsp + 128]
    jge LBB116_38
    mov rax, qword ptr [rsp + 152]
    mov rcx, qword ptr [rsp + 40]
    mov dl, byte ptr [rax + rcx]
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 72]
    mov r8, rcx
    add r8, 1
    mov qword ptr [rsp + 72], r8
    mov byte ptr [rax + rcx], dl
    mov rax, qword ptr [rsp + 40]
    add rax, 1
    mov qword ptr [rsp + 40], rax
    jmp LBB116_35
LBB116_38:
    mov rax, qword ptr [rsp + 136]
    add rax, qword ptr [rsp + 64]
    mov qword ptr [rsp + 64], rax
    jmp LBB116_40
LBB116_39:
    mov rax, qword ptr [rsp + 168]
    mov rcx, qword ptr [rsp + 64]
    mov rdx, rcx
    add rdx, 1
    mov qword ptr [rsp + 64], rdx
    mov dl, byte ptr [rax + rcx]
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 72]
    mov r8, rcx
    add r8, 1
    mov qword ptr [rsp + 72], r8
    mov byte ptr [rax + rcx], dl
LBB116_40:
    jmp LBB116_22
LBB116_41:
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 72]
    mov byte ptr [rax + rcx], 0
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax], 2
    mov rcx, qword ptr [rsp + 80]
    mov rax, qword ptr [rsp + 176]
    mov qword ptr [rax + 8], rcx
LBB116_42:
    add rsp, 200
    ret
str_method_replace ENDP

; str_method_split
str_method_split PROC
    sub rsp, 248
    mov dword ptr [rsp + 244], r8d
    mov qword ptr [rsp + 232], rdx
    mov qword ptr [rsp + 224], rcx
    mov rax, qword ptr [rsp + 232]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 2
    je LBB113_2
    mov rax, qword ptr [rsp + 224]
    mov qword ptr [rax], 4
    jmp LBB113_34
LBB113_2:
    mov rax, qword ptr [rsp + 232]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 216], rax
    lea rax, [rip + Lstr_0003]
    mov qword ptr [rsp + 208], rax
    cmp dword ptr [rsp + 244], 2
    jl LBB113_5
    mov rax, qword ptr [rsp + 232]
    mov rax, qword ptr [rax + 8]
    cmp qword ptr [rax], 2
    jne LBB113_5
    mov rax, qword ptr [rsp + 232]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 208], rax
LBB113_5:
    mov rcx, qword ptr [rsp + 208]
    call my_strlen
    mov qword ptr [rsp + 200], rax
    call list_new
    mov qword ptr [rsp + 192], rax
    cmp qword ptr [rsp + 200], 0
    jne LBB113_11
    mov rcx, qword ptr [rsp + 216]
    call my_strlen
    mov qword ptr [rsp + 184], rax
    mov qword ptr [rsp + 176], 0
LBB113_7:
    mov rax, qword ptr [rsp + 176]
    cmp rax, qword ptr [rsp + 184]
    jge LBB113_10
    mov ecx, 2
    call no_crt_alloc
    mov qword ptr [rsp + 168], rax
    mov rax, qword ptr [rsp + 216]
    mov rcx, qword ptr [rsp + 176]
    mov cl, byte ptr [rax + rcx]
    mov rax, qword ptr [rsp + 168]
    mov byte ptr [rax], cl
    mov rax, qword ptr [rsp + 168]
    mov byte ptr [rax + 1], 0
    mov rdx, qword ptr [rsp + 168]
    lea rcx, [rsp + 152]
    call make_str_value
    mov rcx, qword ptr [rsp + 192]
    mov rax, qword ptr [rsp + 152]
    mov qword ptr [rsp + 136], rax
    mov rax, qword ptr [rsp + 160]
    mov qword ptr [rsp + 144], rax
    lea rdx, [rsp + 136]
    call list_push_raw
    mov rax, qword ptr [rsp + 176]
    add rax, 1
    mov qword ptr [rsp + 176], rax
    jmp LBB113_7
LBB113_10:
    jmp LBB113_33
LBB113_11:
    mov qword ptr [rsp + 128], 0
    mov rcx, qword ptr [rsp + 216]
    call my_strlen
    mov qword ptr [rsp + 120], rax
    mov qword ptr [rsp + 112], 0
LBB113_12:
    mov rax, qword ptr [rsp + 112]
    cmp rax, qword ptr [rsp + 120]
    jg LBB113_32
    mov rax, qword ptr [rsp + 112]
    add rax, qword ptr [rsp + 200]
    cmp rax, qword ptr [rsp + 120]
    setle al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 108], eax
    cmp dword ptr [rsp + 108], 0
    je LBB113_21
    mov qword ptr [rsp + 96], 0
LBB113_15:
    mov rax, qword ptr [rsp + 96]
    cmp rax, qword ptr [rsp + 200]
    jge LBB113_20
    mov rax, qword ptr [rsp + 216]
    mov rcx, qword ptr [rsp + 112]
    add rcx, qword ptr [rsp + 96]
    movsx eax, byte ptr [rax + rcx]
    mov rcx, qword ptr [rsp + 208]
    mov rdx, qword ptr [rsp + 96]
    movsx ecx, byte ptr [rcx + rdx]
    cmp eax, ecx
    je LBB113_18
    mov dword ptr [rsp + 108], 0
    jmp LBB113_20
LBB113_18:
    jmp LBB113_19
LBB113_19:
    mov rax, qword ptr [rsp + 96]
    add rax, 1
    mov qword ptr [rsp + 96], rax
    jmp LBB113_15
LBB113_20:
    jmp LBB113_21
LBB113_21:
    cmp dword ptr [rsp + 108], 0
    jne LBB113_23
    mov rax, qword ptr [rsp + 112]
    cmp rax, qword ptr [rsp + 120]
    jne LBB113_30
LBB113_23:
    mov rax, qword ptr [rsp + 112]
    sub rax, qword ptr [rsp + 128]
    mov qword ptr [rsp + 88], rax
    mov rcx, qword ptr [rsp + 88]
    add rcx, 1
    call no_crt_alloc
    mov qword ptr [rsp + 80], rax
    mov qword ptr [rsp + 72], 0
LBB113_24:
    mov rax, qword ptr [rsp + 72]
    cmp rax, qword ptr [rsp + 88]
    jge LBB113_27
    mov rax, qword ptr [rsp + 216]
    mov rcx, qword ptr [rsp + 128]
    add rcx, qword ptr [rsp + 72]
    mov dl, byte ptr [rax + rcx]
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 72]
    mov byte ptr [rax + rcx], dl
    mov rax, qword ptr [rsp + 72]
    add rax, 1
    mov qword ptr [rsp + 72], rax
    jmp LBB113_24
LBB113_27:
    mov rax, qword ptr [rsp + 80]
    mov rcx, qword ptr [rsp + 88]
    mov byte ptr [rax + rcx], 0
    mov rdx, qword ptr [rsp + 80]
    lea rcx, [rsp + 56]
    call make_str_value
    mov rcx, qword ptr [rsp + 192]
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 40], rax
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rsp + 48], rax
    lea rdx, [rsp + 40]
    call list_push_raw
    mov rax, qword ptr [rsp + 112]
    cmp rax, qword ptr [rsp + 120]
    jne LBB113_29
    jmp LBB113_32
LBB113_29:
    mov rax, qword ptr [rsp + 200]
    add rax, qword ptr [rsp + 112]
    mov qword ptr [rsp + 112], rax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rsp + 128], rax
    jmp LBB113_31
LBB113_30:
    mov rax, qword ptr [rsp + 112]
    add rax, 1
    mov qword ptr [rsp + 112], rax
LBB113_31:
    jmp LBB113_12
LBB113_32:
    jmp LBB113_33
LBB113_33:
    mov rax, qword ptr [rsp + 224]
    mov qword ptr [rax], 5
    mov rcx, qword ptr [rsp + 192]
    mov rax, qword ptr [rsp + 224]
    mov qword ptr [rax + 8], rcx
LBB113_34:
    add rsp, 248
    ret
str_method_split ENDP

; str_method_strip
str_method_strip PROC
    sub rsp, 120
    mov dword ptr [rsp + 116], r8d
    mov qword ptr [rsp + 104], rdx
    mov qword ptr [rsp + 96], rcx
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 2
    je LBB112_2
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax], 4
    jmp LBB112_17
LBB112_2:
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 88], rax
    mov rcx, qword ptr [rsp + 88]
    call my_strlen
    mov qword ptr [rsp + 80], rax
    mov qword ptr [rsp + 72], 0
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rsp + 64], rax
LBB112_3:
    mov rcx, qword ptr [rsp + 72]
    xor eax, eax
    cmp rcx, qword ptr [rsp + 64]
    mov byte ptr [rsp + 47], al
    jge LBB112_5
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 72]
    mov cl, byte ptr [rax + rcx]
    call is_space_char
    cmp eax, 0
    setne al
    mov byte ptr [rsp + 47], al
LBB112_5:
    mov al, byte ptr [rsp + 47]
    test al, 1
    jne LBB112_6
    jmp LBB112_7
LBB112_6:
    mov rax, qword ptr [rsp + 72]
    add rax, 1
    mov qword ptr [rsp + 72], rax
    jmp LBB112_3
LBB112_7:
    jmp LBB112_8
LBB112_8:
    mov rcx, qword ptr [rsp + 64]
    xor eax, eax
    cmp rcx, qword ptr [rsp + 72]
    mov byte ptr [rsp + 46], al
    jle LBB112_10
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 64]
    sub rcx, 1
    mov cl, byte ptr [rax + rcx]
    call is_space_char
    cmp eax, 0
    setne al
    mov byte ptr [rsp + 46], al
LBB112_10:
    mov al, byte ptr [rsp + 46]
    test al, 1
    jne LBB112_11
    jmp LBB112_12
LBB112_11:
    mov rax, qword ptr [rsp + 64]
    add rax, -1
    mov qword ptr [rsp + 64], rax
    jmp LBB112_8
LBB112_12:
    mov rcx, qword ptr [rsp + 64]
    sub rcx, qword ptr [rsp + 72]
    add rcx, 1
    call no_crt_alloc
    mov qword ptr [rsp + 56], rax
    mov rax, qword ptr [rsp + 72]
    mov qword ptr [rsp + 48], rax
LBB112_13:
    mov rax, qword ptr [rsp + 48]
    cmp rax, qword ptr [rsp + 64]
    jge LBB112_16
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 48]
    mov dl, byte ptr [rax + rcx]
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 48]
    sub rcx, qword ptr [rsp + 72]
    mov byte ptr [rax + rcx], dl
    mov rax, qword ptr [rsp + 48]
    add rax, 1
    mov qword ptr [rsp + 48], rax
    jmp LBB112_13
LBB112_16:
    mov rax, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 64]
    sub rcx, qword ptr [rsp + 72]
    mov byte ptr [rax + rcx], 0
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax], 2
    mov rcx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax + 8], rcx
LBB112_17:
    add rsp, 120
    ret
str_method_strip ENDP

; str_method_upper
str_method_upper PROC
    sub rsp, 88
    mov dword ptr [rsp + 84], r8d
    mov qword ptr [rsp + 72], rdx
    mov qword ptr [rsp + 64], rcx
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax]
    cmp qword ptr [rax], 2
    je LBB110_2
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rax], 4
    jmp LBB110_11
LBB110_2:
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax + 8]
    call my_strlen
    mov qword ptr [rsp + 56], rax
    mov rcx, qword ptr [rsp + 56]
    add rcx, 1
    call no_crt_alloc
    mov qword ptr [rsp + 48], rax
    mov qword ptr [rsp + 40], 0
LBB110_3:
    mov rax, qword ptr [rsp + 40]
    cmp rax, qword ptr [rsp + 56]
    jge LBB110_10
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 40]
    mov al, byte ptr [rax + rcx]
    mov byte ptr [rsp + 39], al
    movsx eax, byte ptr [rsp + 39]
    cmp eax, 97
    jl LBB110_7
    movsx eax, byte ptr [rsp + 39]
    cmp eax, 122
    jg LBB110_7
    movsx eax, byte ptr [rsp + 39]
    sub eax, 32
    mov dword ptr [rsp + 32], eax
    jmp LBB110_8
LBB110_7:
    movsx eax, byte ptr [rsp + 39]
    mov dword ptr [rsp + 32], eax
LBB110_8:
    mov eax, dword ptr [rsp + 32]
    mov dl, al
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    mov byte ptr [rax + rcx], dl
    mov rax, qword ptr [rsp + 40]
    add rax, 1
    mov qword ptr [rsp + 40], rax
    jmp LBB110_3
LBB110_10:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 56]
    mov byte ptr [rax + rcx], 0
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rax], 2
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rsp + 64]
    mov qword ptr [rax + 8], rcx
LBB110_11:
    add rsp, 88
    ret
str_method_upper ENDP

; struct_field_index
struct_field_index PROC
    sub rsp, 72
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    mov dword ptr [rsp + 44], 0
LBB205_1:
    mov eax, dword ptr [rsp + 44]
    mov rcx, qword ptr [rsp + 48]
    cmp eax, dword ptr [rcx + 64]
    jge LBB205_6
    mov rdx, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 48]
    add rcx, 1092
    movsxd rax, dword ptr [rsp + 44]
    shl rax, 5
    add rcx, rax
    call my_strcmp
    cmp eax, 0
    jne LBB205_4
    mov eax, dword ptr [rsp + 44]
    mov dword ptr [rsp + 68], eax
    jmp LBB205_7
LBB205_4:
    jmp LBB205_5
LBB205_5:
    mov eax, dword ptr [rsp + 44]
    add eax, 1
    mov dword ptr [rsp + 44], eax
    jmp LBB205_1
LBB205_6:
    mov dword ptr [rsp + 68], -1
LBB205_7:
    mov eax, dword ptr [rsp + 68]
    add rsp, 72
    ret
struct_field_index ENDP

; struct_layout
struct_layout PROC
    sub rsp, 72
    mov qword ptr [rsp + 56], rcx
    cmp qword ptr [rsp + 56], 0
    je LBB204_2
    mov rax, qword ptr [rsp + 56]
    cmp qword ptr [rax], 25
    je LBB204_3
LBB204_2:
    mov qword ptr [rsp + 64], 0
    jmp LBB204_7
LBB204_3:
    mov rax, qword ptr [rsp + 56]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    cmp qword ptr [rsp + 48], 0
    je LBB204_5
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rax]
    call dll_find_layout
    mov qword ptr [rsp + 40], rax
    jmp LBB204_6
LBB204_5:
    xor eax, eax
    mov qword ptr [rsp + 40], rax
    jmp LBB204_6
LBB204_6:
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rsp + 64], rax
LBB204_7:
    mov rax, qword ptr [rsp + 64]
    add rsp, 72
    ret
struct_layout ENDP

; sub_mag
sub_mag PROC
    sub rsp, 120
    mov rax, qword ptr [rsp + 160]
    mov qword ptr [rsp + 112], r9
    mov qword ptr [rsp + 104], r8
    mov qword ptr [rsp + 96], rdx
    mov qword ptr [rsp + 88], rcx
    mov rdx, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 160]
    call bi_reserve
    mov qword ptr [rsp + 80], 0
    mov qword ptr [rsp + 72], 0
LBB228_1:
    mov rax, qword ptr [rsp + 72]
    cmp rax, qword ptr [rsp + 96]
    jae LBB228_7
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 72]
    mov eax, dword ptr [rax + 4*rcx]
    mov qword ptr [rsp + 64], rax
    mov rax, qword ptr [rsp + 72]
    cmp rax, qword ptr [rsp + 112]
    jae LBB228_4
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rsp + 72]
    mov eax, dword ptr [rax + 4*rcx]
    mov dword ptr [rsp + 44], eax
    jmp LBB228_5
LBB228_4:
    xor eax, eax
    mov dword ptr [rsp + 44], eax
    jmp LBB228_5
LBB228_5:
    mov eax, dword ptr [rsp + 44]
    mov eax, eax
    mov qword ptr [rsp + 56], rax
    mov rax, qword ptr [rsp + 64]
    sub rax, qword ptr [rsp + 56]
    sub rax, qword ptr [rsp + 80]
    mov qword ptr [rsp + 48], rax
    mov rax, 4294967295
    and rax, qword ptr [rsp + 48]
    mov edx, eax
    mov rax, qword ptr [rsp + 160]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 72]
    mov dword ptr [rax + 4*rcx], edx
    mov rax, qword ptr [rsp + 48]
    shr rax, 63
    and rax, 1
    mov qword ptr [rsp + 80], rax
    mov rax, qword ptr [rsp + 72]
    add rax, 1
    mov qword ptr [rsp + 72], rax
    jmp LBB228_1
LBB228_7:
    mov rcx, qword ptr [rsp + 96]
    mov rax, qword ptr [rsp + 160]
    mov qword ptr [rax + 16], rcx
    mov rax, qword ptr [rsp + 160]
    mov dword ptr [rax], 1
    add rsp, 120
    ret
sub_mag ENDP

; utf8_at
utf8_at PROC
    sub rsp, 72
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rsp + 40], rax
    mov qword ptr [rsp + 32], 0
LBB69_1:
    mov rax, qword ptr [rsp + 32]
    cmp rax, qword ptr [rsp + 56]
    jg LBB69_8
    mov rax, qword ptr [rsp + 32]
    cmp rax, qword ptr [rsp + 56]
    jne LBB69_4
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rsp + 64], rax
    jmp LBB69_9
LBB69_4:
    mov rax, qword ptr [rsp + 40]
    cmp byte ptr [rax], 0
    jne LBB69_6
    mov qword ptr [rsp + 64], 0
    jmp LBB69_9
LBB69_6:
    mov rcx, qword ptr [rsp + 40]
    call utf8_seq_len
    mov ecx, eax
    mov rax, qword ptr [rsp + 40]
    movsxd rcx, ecx
    add rax, rcx
    mov qword ptr [rsp + 40], rax
    mov rax, qword ptr [rsp + 32]
    add rax, 1
    mov qword ptr [rsp + 32], rax
    jmp LBB69_1
LBB69_8:
    mov qword ptr [rsp + 64], 0
LBB69_9:
    mov rax, qword ptr [rsp + 64]
    add rsp, 72
    ret
utf8_at ENDP

; utf8_len
utf8_len PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rcx
    mov qword ptr [rsp + 40], 0
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rsp + 32], rax
LBB68_1:
    mov rax, qword ptr [rsp + 32]
    cmp byte ptr [rax], 0
    je LBB68_4
    mov rax, qword ptr [rsp + 40]
    add rax, 1
    mov qword ptr [rsp + 40], rax
    mov rcx, qword ptr [rsp + 32]
    call utf8_seq_len
    mov ecx, eax
    mov rax, qword ptr [rsp + 32]
    movsxd rcx, ecx
    add rax, rcx
    mov qword ptr [rsp + 32], rax
    jmp LBB68_1
LBB68_4:
    mov rax, qword ptr [rsp + 40]
    add rsp, 56
    ret
utf8_len ENDP

; utf8_seq_len
utf8_seq_len PROC
    sub rsp, 24
    mov qword ptr [rsp + 8], rcx
    mov rax, qword ptr [rsp + 8]
    mov al, byte ptr [rax]
    mov byte ptr [rsp + 7], al
    movzx eax, byte ptr [rsp + 7]
    cmp eax, 128
    jge LBB141_2
    mov dword ptr [rsp + 20], 1
    jmp LBB141_9
LBB141_2:
    movzx eax, byte ptr [rsp + 7]
    and eax, 224
    cmp eax, 192
    jne LBB141_4
    mov dword ptr [rsp + 20], 2
    jmp LBB141_9
LBB141_4:
    movzx eax, byte ptr [rsp + 7]
    and eax, 240
    cmp eax, 224
    jne LBB141_6
    mov dword ptr [rsp + 20], 3
    jmp LBB141_9
LBB141_6:
    movzx eax, byte ptr [rsp + 7]
    and eax, 248
    cmp eax, 240
    jne LBB141_8
    mov dword ptr [rsp + 20], 4
    jmp LBB141_9
LBB141_8:
    mov dword ptr [rsp + 20], 1
LBB141_9:
    mov eax, dword ptr [rsp + 20]
    add rsp, 24
    ret
utf8_seq_len ENDP

; utf8_substr
utf8_substr PROC
    sub rsp, 72
    mov dword ptr [rsp + 60], edx
    mov qword ptr [rsp + 48], rcx
    mov eax, dword ptr [rsp + 60]
    add eax, 1
    movsxd rcx, eax
    call no_crt_alloc
    mov qword ptr [rsp + 40], rax
    cmp qword ptr [rsp + 40], 0
    jne LBB70_2
    mov qword ptr [rsp + 64], 0
    jmp LBB70_7
LBB70_2:
    mov dword ptr [rsp + 36], 0
LBB70_3:
    mov eax, dword ptr [rsp + 36]
    cmp eax, dword ptr [rsp + 60]
    jge LBB70_6
    mov rax, qword ptr [rsp + 48]
    movsxd rcx, dword ptr [rsp + 36]
    mov dl, byte ptr [rax + rcx]
    mov rax, qword ptr [rsp + 40]
    movsxd rcx, dword ptr [rsp + 36]
    mov byte ptr [rax + rcx], dl
    mov eax, dword ptr [rsp + 36]
    add eax, 1
    mov dword ptr [rsp + 36], eax
    jmp LBB70_3
LBB70_6:
    mov rax, qword ptr [rsp + 40]
    movsxd rcx, dword ptr [rsp + 60]
    mov byte ptr [rax + rcx], 0
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rsp + 64], rax
LBB70_7:
    mov rax, qword ptr [rsp + 64]
    add rsp, 72
    ret
utf8_substr ENDP

; val_double
val_double PROC
    sub rsp, 48
    mov qword ptr [rsp + 32], rcx
    mov rax, qword ptr [rsp + 32]
    cmp qword ptr [rax], 1
    je LBB34_2
    mov rax, qword ptr [rsp + 32]
    cmp qword ptr [rax], 21
    jne LBB34_3
LBB34_2:
    mov rax, qword ptr [rsp + 32]
    movsd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 40], xmm0
    jmp LBB34_17
LBB34_3:
    mov rax, qword ptr [rsp + 32]
    cmp qword ptr [rax], 0
    je LBB34_7
    mov rax, qword ptr [rsp + 32]
    cmp qword ptr [rax], 20
    je LBB34_7
    mov rax, qword ptr [rsp + 32]
    cmp qword ptr [rax], 22
    je LBB34_7
    mov rax, qword ptr [rsp + 32]
    cmp qword ptr [rax], 19
    jne LBB34_8
LBB34_7:
    mov rax, qword ptr [rsp + 32]
    cvtsi2sd xmm0, qword ptr [rax + 8]
    movsd qword ptr [rsp + 40], xmm0
    jmp LBB34_17
LBB34_8:
    mov rax, qword ptr [rsp + 32]
    cmp qword ptr [rax], 13
    jne LBB34_16
    mov rax, qword ptr [rsp + 32]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 24], rax
    xorps xmm0, xmm0
    movsd qword ptr [rsp + 16], xmm0
    mov rax, qword ptr [rsp + 24]
    mov rax, qword ptr [rax + 16]
    mov qword ptr [rsp + 8], rax
LBB34_10:
    mov rax, qword ptr [rsp + 8]
    mov rcx, rax
    add rcx, -1
    mov qword ptr [rsp + 8], rcx
    cmp rax, 0
    jbe LBB34_12
    movsd xmm0, qword ptr [rsp + 16]
    mov rax, qword ptr [rsp + 24]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 8]
    mov eax, dword ptr [rax + 4*rcx]
    cvtsi2sd xmm1, rax
    movsd xmm2, qword ptr [rip + Lreal_41f0000000000000]
    mulsd xmm0, xmm2
    addsd xmm0, xmm1
    movsd qword ptr [rsp + 16], xmm0
    jmp LBB34_10
LBB34_12:
    mov rax, qword ptr [rsp + 24]
    cmp dword ptr [rax], 0
    jge LBB34_14
    movsd xmm0, qword ptr [rsp + 16]
    movq rax, xmm0
    mov rcx, -9223372036854775808
    xor rax, rcx
    movq xmm0, rax
    movsd qword ptr [rsp], xmm0
    jmp LBB34_15
LBB34_14:
    movsd xmm0, qword ptr [rsp + 16]
    movsd qword ptr [rsp], xmm0
LBB34_15:
    movsd xmm0, qword ptr [rsp]
    movsd qword ptr [rsp + 40], xmm0
    jmp LBB34_17
LBB34_16:
    xorps xmm0, xmm0
    movsd qword ptr [rsp + 40], xmm0
LBB34_17:
    movsd xmm0, qword ptr [rsp + 40]
    add rsp, 48
    ret
val_double ENDP

; value_as_index
value_as_index PROC
    sub rsp, 24
    mov qword ptr [rsp + 8], rdx
    mov qword ptr [rsp], rcx
    mov rax, qword ptr [rsp]
    cmp qword ptr [rax], 0
    je LBB138_4
    mov rax, qword ptr [rsp]
    cmp qword ptr [rax], 20
    je LBB138_4
    mov rax, qword ptr [rsp]
    cmp qword ptr [rax], 22
    je LBB138_4
    mov rax, qword ptr [rsp]
    cmp qword ptr [rax], 19
    jne LBB138_5
LBB138_4:
    mov rax, qword ptr [rsp]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 8]
    mov qword ptr [rax], rcx
    mov dword ptr [rsp + 20], 1
    jmp LBB138_6
LBB138_5:
    mov dword ptr [rsp + 20], 0
LBB138_6:
    mov eax, dword ptr [rsp + 20]
    add rsp, 24
    ret
value_as_index ENDP

; value_clone
value_clone PROC
    sub rsp, 360
    mov qword ptr [rsp + 48], rcx
    mov rax, rcx
    mov qword ptr [rsp + 56], rax
    mov qword ptr [rsp + 352], rcx
    mov qword ptr [rsp + 344], rdx
    mov rax, qword ptr [rsp + 344]
    mov rdx, qword ptr [rax]
    mov qword ptr [rcx], rdx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rcx + 8], rax
    cmp qword ptr [rcx], 5
    je LBB23_2
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 14
    jne LBB23_7
LBB23_2:
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 336], rax
    call list_new
    mov qword ptr [rsp + 328], rax
    mov qword ptr [rsp + 320], 0
LBB23_3:
    mov rax, qword ptr [rsp + 320]
    mov rcx, qword ptr [rsp + 336]
    cmp rax, qword ptr [rcx]
    jge LBB23_6
    mov rax, qword ptr [rsp + 336]
    mov rdx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 320]
    shl rax, 4
    add rdx, rax
    lea rcx, [rsp + 304]
    call value_clone
    mov rcx, qword ptr [rsp + 328]
    mov rax, qword ptr [rsp + 304]
    mov qword ptr [rsp + 288], rax
    mov rax, qword ptr [rsp + 312]
    mov qword ptr [rsp + 296], rax
    lea rdx, [rsp + 288]
    call list_push_raw
    mov rax, qword ptr [rsp + 320]
    add rax, 1
    mov qword ptr [rsp + 320], rax
    jmp LBB23_3
LBB23_6:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 328]
    mov qword ptr [rax + 8], rcx
    jmp LBB23_49
LBB23_7:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 6
    jne LBB23_13
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 280], rax
    call dict_new
    mov qword ptr [rsp + 272], rax
    mov rax, qword ptr [rsp + 280]
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 264], rax
LBB23_9:
    cmp qword ptr [rsp + 264], 0
    je LBB23_12
    mov rdx, qword ptr [rsp + 264]
    lea rcx, [rsp + 248]
    call value_clone
    mov rdx, qword ptr [rsp + 264]
    add rdx, 16
    lea rcx, [rsp + 232]
    call value_clone
    mov rcx, qword ptr [rsp + 272]
    mov rax, qword ptr [rsp + 248]
    mov qword ptr [rsp + 216], rax
    mov rax, qword ptr [rsp + 256]
    mov qword ptr [rsp + 224], rax
    mov rax, qword ptr [rsp + 232]
    mov qword ptr [rsp + 200], rax
    mov rax, qword ptr [rsp + 240]
    mov qword ptr [rsp + 208], rax
    lea rdx, [rsp + 216]
    lea r8, [rsp + 200]
    call dict_put_raw
    mov rax, qword ptr [rsp + 264]
    mov rax, qword ptr [rax + 40]
    mov qword ptr [rsp + 264], rax
    jmp LBB23_9
LBB23_12:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 272]
    mov qword ptr [rax + 8], rcx
    jmp LBB23_48
LBB23_13:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 11
    jne LBB23_19
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 192], rax
    mov ecx, 16
    call no_crt_alloc
    mov qword ptr [rsp + 184], rax
    mov rax, qword ptr [rsp + 192]
    mov rcx, qword ptr [rax]
    mov rax, qword ptr [rsp + 184]
    mov qword ptr [rax], rcx
    mov rax, qword ptr [rsp + 184]
    mov qword ptr [rax + 8], 0
    mov rax, qword ptr [rsp + 192]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 176], rax
LBB23_15:
    cmp qword ptr [rsp + 176], 0
    je LBB23_18
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 168], rax
    mov rax, qword ptr [rsp + 176]
    mov rcx, qword ptr [rax]
    mov rax, qword ptr [rsp + 168]
    mov qword ptr [rax], rcx
    mov rax, qword ptr [rsp + 168]
    mov qword ptr [rsp + 40], rax
    mov rdx, qword ptr [rsp + 176]
    add rdx, 8
    lea rcx, [rsp + 152]
    call value_clone
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 152]
    mov qword ptr [rax + 8], rcx
    mov rcx, qword ptr [rsp + 160]
    mov qword ptr [rax + 16], rcx
    mov rax, qword ptr [rsp + 184]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 168]
    mov qword ptr [rax + 24], rcx
    mov rcx, qword ptr [rsp + 168]
    mov rax, qword ptr [rsp + 184]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 176]
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 176], rax
    jmp LBB23_15
LBB23_18:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 184]
    mov qword ptr [rax + 8], rcx
    jmp LBB23_47
LBB23_19:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 13
    jne LBB23_25
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 144], rax
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 136], rax
    mov rcx, qword ptr [rsp + 136]
    call bi_init
    mov rax, qword ptr [rsp + 144]
    mov ecx, dword ptr [rax]
    mov rax, qword ptr [rsp + 136]
    mov dword ptr [rax], ecx
    mov rax, qword ptr [rsp + 144]
    mov rcx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 136]
    mov qword ptr [rax + 16], rcx
    mov rax, qword ptr [rsp + 144]
    mov rdx, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 136]
    call bi_reserve
    mov qword ptr [rsp + 128], 0
LBB23_21:
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rsp + 144]
    cmp rax, qword ptr [rcx + 16]
    jae LBB23_24
    mov rax, qword ptr [rsp + 144]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 128]
    mov edx, dword ptr [rax + 4*rcx]
    mov rax, qword ptr [rsp + 136]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rsp + 128]
    mov dword ptr [rax + 4*rcx], edx
    mov rax, qword ptr [rsp + 128]
    add rax, 1
    mov qword ptr [rsp + 128], rax
    jmp LBB23_21
LBB23_24:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 144]
    mov rdx, qword ptr [rcx + 16]
    mov rcx, qword ptr [rsp + 136]
    mov qword ptr [rcx + 24], rdx
    mov rcx, qword ptr [rsp + 136]
    mov qword ptr [rax + 8], rcx
    jmp LBB23_46
LBB23_25:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 2
    jne LBB23_27
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rax + 8]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax + 8], rcx
    jmp LBB23_45
LBB23_27:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 24
    jne LBB23_29
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 120], rax
    mov ecx, 16
    call no_crt_alloc
    mov qword ptr [rsp + 112], rax
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax + 8]
    call no_crt_alloc
    mov rcx, rax
    mov rax, qword ptr [rsp + 112]
    mov qword ptr [rax], rcx
    mov rax, qword ptr [rsp + 120]
    mov r8, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 120]
    mov rdx, qword ptr [rax]
    mov rax, qword ptr [rsp + 112]
    mov rcx, qword ptr [rax]
    call memcpy
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 112]
    mov qword ptr [rax + 8], rcx
    jmp LBB23_44
LBB23_29:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 25
    jne LBB23_31
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 104], rax
    mov ecx, 32
    call no_crt_alloc
    mov qword ptr [rsp + 96], rax
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rax]
    call my_strdup
    mov rcx, rax
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax], rcx
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax + 16], rcx
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rax + 16]
    call no_crt_alloc
    mov rcx, rax
    mov rax, qword ptr [rsp + 96]
    mov qword ptr [rax + 8], rcx
    mov rax, qword ptr [rsp + 104]
    mov r8, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 104]
    mov rdx, qword ptr [rax + 8]
    mov rax, qword ptr [rsp + 96]
    mov rcx, qword ptr [rax + 8]
    call memcpy
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 96]
    mov dword ptr [rcx + 24], 1
    mov rcx, qword ptr [rsp + 96]
    mov qword ptr [rax + 8], rcx
    jmp LBB23_43
LBB23_31:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 26
    jne LBB23_42
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 88], rax
    mov qword ptr [rsp + 80], 0
LBB23_33:
    xor eax, eax
    cmp qword ptr [rsp + 88], 0
    mov byte ptr [rsp + 39], al
    je LBB23_35
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 80]
    movzx eax, word ptr [rax + 2*rcx]
    cmp eax, 0
    setne al
    mov byte ptr [rsp + 39], al
LBB23_35:
    mov al, byte ptr [rsp + 39]
    test al, 1
    jne LBB23_36
    jmp LBB23_37
LBB23_36:
    mov rax, qword ptr [rsp + 80]
    add rax, 1
    mov qword ptr [rsp + 80], rax
    jmp LBB23_33
LBB23_37:
    mov rcx, qword ptr [rsp + 80]
    add rcx, 1
    shl rcx
    call no_crt_alloc
    mov qword ptr [rsp + 72], rax
    mov qword ptr [rsp + 64], 0
LBB23_38:
    mov rax, qword ptr [rsp + 64]
    cmp rax, qword ptr [rsp + 80]
    jg LBB23_41
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 64]
    mov dx, word ptr [rax + 2*rcx]
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rsp + 64]
    mov word ptr [rax + 2*rcx], dx
    mov rax, qword ptr [rsp + 64]
    add rax, 1
    mov qword ptr [rsp + 64], rax
    jmp LBB23_38
LBB23_41:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 72]
    mov qword ptr [rax + 8], rcx
LBB23_42:
    jmp LBB23_43
LBB23_43:
    jmp LBB23_44
LBB23_44:
    jmp LBB23_45
LBB23_45:
    jmp LBB23_46
LBB23_46:
    jmp LBB23_47
LBB23_47:
    jmp LBB23_48
LBB23_48:
    jmp LBB23_49
LBB23_49:
    mov rax, qword ptr [rsp + 56]
    add rsp, 360
    ret
value_clone ENDP

; value_destroy
value_destroy PROC
    sub rsp, 136
    mov qword ptr [rsp + 128], rcx
    cmp qword ptr [rsp + 128], 0
    jne LBB193_2
    jmp LBB193_54
LBB193_2:
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 5
    je LBB193_4
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 14
    jne LBB193_11
LBB193_4:
    mov rax, qword ptr [rsp + 128]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 120], rax
    cmp qword ptr [rsp + 120], 0
    jne LBB193_6
    jmp LBB193_54
LBB193_6:
    mov qword ptr [rsp + 112], 0
LBB193_7:
    mov rax, qword ptr [rsp + 112]
    mov rcx, qword ptr [rsp + 120]
    cmp rax, qword ptr [rcx]
    jge LBB193_10
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax + 16]
    mov rax, qword ptr [rsp + 112]
    shl rax, 4
    add rcx, rax
    call value_destroy
    mov rax, qword ptr [rsp + 112]
    add rax, 1
    mov qword ptr [rsp + 112], rax
    jmp LBB193_7
LBB193_10:
    mov rax, qword ptr [rsp + 120]
    mov rcx, qword ptr [rax + 16]
    call no_crt_free
    mov rcx, qword ptr [rsp + 120]
    call no_crt_free
    jmp LBB193_54
LBB193_11:
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 6
    jne LBB193_22
    mov rax, qword ptr [rsp + 128]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 104], rax
    cmp qword ptr [rsp + 104], 0
    jne LBB193_14
    jmp LBB193_54
LBB193_14:
    mov qword ptr [rsp + 96], 0
LBB193_15:
    mov rax, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 104]
    cmp rax, qword ptr [rcx + 8]
    jge LBB193_21
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 96]
    mov rax, qword ptr [rax + 8*rcx]
    mov qword ptr [rsp + 88], rax
LBB193_17:
    cmp qword ptr [rsp + 88], 0
    je LBB193_19
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax + 32]
    mov qword ptr [rsp + 80], rax
    mov rcx, qword ptr [rsp + 88]
    call value_destroy
    mov rcx, qword ptr [rsp + 88]
    add rcx, 16
    call value_destroy
    mov rcx, qword ptr [rsp + 88]
    call no_crt_free
    mov rax, qword ptr [rsp + 80]
    mov qword ptr [rsp + 88], rax
    jmp LBB193_17
LBB193_19:
    jmp LBB193_20
LBB193_20:
    mov rax, qword ptr [rsp + 96]
    add rax, 1
    mov qword ptr [rsp + 96], rax
    jmp LBB193_15
LBB193_21:
    mov rax, qword ptr [rsp + 104]
    mov rcx, qword ptr [rax + 16]
    call no_crt_free
    mov rcx, qword ptr [rsp + 104]
    call no_crt_free
    jmp LBB193_53
LBB193_22:
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 11
    jne LBB193_29
    mov rax, qword ptr [rsp + 128]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 72], rax
    cmp qword ptr [rsp + 72], 0
    jne LBB193_25
    jmp LBB193_54
LBB193_25:
    mov rax, qword ptr [rsp + 72]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 64], rax
LBB193_26:
    cmp qword ptr [rsp + 64], 0
    je LBB193_28
    mov rax, qword ptr [rsp + 64]
    mov rax, qword ptr [rax + 24]
    mov qword ptr [rsp + 56], rax
    mov rcx, qword ptr [rsp + 64]
    add rcx, 8
    call value_destroy
    mov rcx, qword ptr [rsp + 64]
    call no_crt_free
    mov rax, qword ptr [rsp + 56]
    mov qword ptr [rsp + 64], rax
    jmp LBB193_26
LBB193_28:
    mov rcx, qword ptr [rsp + 72]
    call no_crt_free
    jmp LBB193_52
LBB193_29:
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 13
    jne LBB193_33
    mov rax, qword ptr [rsp + 128]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 48], rax
    cmp qword ptr [rsp + 48], 0
    jne LBB193_32
    jmp LBB193_54
LBB193_32:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rax + 8]
    call no_crt_free
    mov rcx, qword ptr [rsp + 48]
    call no_crt_free
    jmp LBB193_51
LBB193_33:
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 2
    jne LBB193_35
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rax + 8]
    call no_crt_free
    jmp LBB193_50
LBB193_35:
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 24
    jne LBB193_39
    mov rax, qword ptr [rsp + 128]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 40], rax
    cmp qword ptr [rsp + 40], 0
    je LBB193_38
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rax]
    call no_crt_free
    mov rcx, qword ptr [rsp + 40]
    call no_crt_free
LBB193_38:
    jmp LBB193_49
LBB193_39:
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 25
    jne LBB193_45
    mov rax, qword ptr [rsp + 128]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 32], rax
    cmp qword ptr [rsp + 32], 0
    je LBB193_44
    mov rax, qword ptr [rsp + 32]
    cmp dword ptr [rax + 24], 0
    je LBB193_43
    mov rax, qword ptr [rsp + 32]
    mov rcx, qword ptr [rax + 8]
    call no_crt_free
LBB193_43:
    mov rax, qword ptr [rsp + 32]
    mov rcx, qword ptr [rax]
    call no_crt_free
    mov rcx, qword ptr [rsp + 32]
    call no_crt_free
LBB193_44:
    jmp LBB193_48
LBB193_45:
    mov rax, qword ptr [rsp + 128]
    cmp qword ptr [rax], 26
    jne LBB193_47
    mov rax, qword ptr [rsp + 128]
    mov rcx, qword ptr [rax + 8]
    call no_crt_free
LBB193_47:
    jmp LBB193_48
LBB193_48:
    jmp LBB193_49
LBB193_49:
    jmp LBB193_50
LBB193_50:
    jmp LBB193_51
LBB193_51:
    jmp LBB193_52
LBB193_52:
    jmp LBB193_53
LBB193_53:
    jmp LBB193_54
LBB193_54:
    add rsp, 136
    ret
value_destroy ENDP

; value_eq_raw
value_eq_raw PROC
    sub rsp, 136
    mov qword ptr [rsp + 40], rdx
    mov qword ptr [rsp + 48], rcx
    mov qword ptr [rsp + 120], rdx
    mov qword ptr [rsp + 112], rcx
    cmp qword ptr [rcx], 19
    je LBB53_3
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 20
    je LBB53_3
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 22
    jne LBB53_4
LBB53_3:
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], 0
LBB53_4:
    mov rax, qword ptr [rsp + 40]
    cmp qword ptr [rax], 19
    je LBB53_7
    mov rax, qword ptr [rsp + 40]
    cmp qword ptr [rax], 20
    je LBB53_7
    mov rax, qword ptr [rsp + 40]
    cmp qword ptr [rax], 22
    jne LBB53_8
LBB53_7:
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], 0
LBB53_8:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 21
    jne LBB53_10
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], 1
LBB53_10:
    mov rax, qword ptr [rsp + 40]
    cmp qword ptr [rax], 21
    jne LBB53_12
    mov rax, qword ptr [rsp + 40]
    mov qword ptr [rax], 1
LBB53_12:
    mov rcx, qword ptr [rsp + 40]
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax]
    cmp rax, qword ptr [rcx]
    je LBB53_14
    mov dword ptr [rsp + 132], 0
    jmp LBB53_29
LBB53_14:
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 32], rax
    test rax, rax
    je LBB53_15
    jmp LBB53_30
LBB53_30:
    mov rax, qword ptr [rsp + 32]
    sub rax, 1
    je LBB53_16
    jmp LBB53_31
LBB53_31:
    mov rax, qword ptr [rsp + 32]
    sub rax, 2
    je LBB53_17
    jmp LBB53_32
LBB53_32:
    mov rax, qword ptr [rsp + 32]
    add rax, -3
    sub rax, 2
    jb LBB53_18
    jmp LBB53_33
LBB53_33:
    mov rax, qword ptr [rsp + 32]
    sub rax, 5
    je LBB53_19
    jmp LBB53_34
LBB53_34:
    mov rax, qword ptr [rsp + 32]
    sub rax, 14
    je LBB53_19
    jmp LBB53_35
LBB53_35:
    mov rax, qword ptr [rsp + 32]
    sub rax, 15
    je LBB53_18
    jmp LBB53_28
LBB53_15:
    mov rcx, qword ptr [rsp + 40]
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    cmp rax, qword ptr [rcx + 8]
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 132], eax
    jmp LBB53_29
LBB53_16:
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 48]
    movsd xmm0, qword ptr [rcx + 8]
    ucomisd xmm0, qword ptr [rax + 8]
    sete al
    setnp cl
    and al, cl
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 132], eax
    jmp LBB53_29
LBB53_17:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    mov rdx, qword ptr [rcx + 8]
    mov rcx, qword ptr [rax + 8]
    call my_strcmp
    cmp eax, 0
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 132], eax
    jmp LBB53_29
LBB53_18:
    mov dword ptr [rsp + 132], 1
    jmp LBB53_29
LBB53_19:
    mov rax, qword ptr [rsp + 40]
    mov rcx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rsp + 104], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 96], rax
    mov rax, qword ptr [rsp + 104]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rsp + 96]
    cmp rax, qword ptr [rcx]
    je LBB53_21
    mov dword ptr [rsp + 132], 0
    jmp LBB53_29
LBB53_21:
    mov qword ptr [rsp + 88], 0
LBB53_22:
    mov rax, qword ptr [rsp + 88]
    mov rcx, qword ptr [rsp + 104]
    cmp rax, qword ptr [rcx]
    jge LBB53_27
    mov rax, qword ptr [rsp + 96]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 88]
    shl rcx, 4
    add rax, rcx
    mov rcx, qword ptr [rsp + 104]
    mov rcx, qword ptr [rcx + 16]
    mov rdx, qword ptr [rsp + 88]
    shl rdx, 4
    add rcx, rdx
    mov rdx, qword ptr [rcx]
    mov qword ptr [rsp + 72], rdx
    mov rcx, qword ptr [rcx + 8]
    mov qword ptr [rsp + 80], rcx
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 56], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 64], rax
    lea rcx, [rsp + 72]
    lea rdx, [rsp + 56]
    call value_eq_raw
    cmp eax, 0
    jne LBB53_25
    mov dword ptr [rsp + 132], 0
    jmp LBB53_29
LBB53_25:
    jmp LBB53_26
LBB53_26:
    mov rax, qword ptr [rsp + 88]
    add rax, 1
    mov qword ptr [rsp + 88], rax
    jmp LBB53_22
LBB53_27:
    mov dword ptr [rsp + 132], 1
    jmp LBB53_29
LBB53_28:
    mov rcx, qword ptr [rsp + 40]
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    cmp rax, qword ptr [rcx + 8]
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 132], eax
LBB53_29:
    mov eax, dword ptr [rsp + 132]
    add rsp, 136
    ret
value_eq_raw ENDP

; value_hash
value_hash PROC
    sub rsp, 120
    mov qword ptr [rsp + 48], rcx
    mov qword ptr [rsp + 104], rcx
    cmp qword ptr [rcx], 19
    je LBB77_3
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 20
    je LBB77_3
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 22
    jne LBB77_4
LBB77_3:
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], 0
LBB77_4:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 21
    jne LBB77_6
    mov rax, qword ptr [rsp + 48]
    mov qword ptr [rax], 1
LBB77_6:
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax]
    mov qword ptr [rsp + 40], rax
    test rax, rax
    je LBB77_7
    jmp LBB77_18
LBB77_18:
    mov rax, qword ptr [rsp + 40]
    sub rax, 1
    je LBB77_8
    jmp LBB77_19
LBB77_19:
    mov rax, qword ptr [rsp + 40]
    sub rax, 2
    je LBB77_9
    jmp LBB77_20
LBB77_20:
    mov rax, qword ptr [rsp + 40]
    add rax, -3
    sub rax, 2
    jb LBB77_10
    jmp LBB77_21
LBB77_21:
    mov rax, qword ptr [rsp + 40]
    sub rax, 14
    je LBB77_11
    jmp LBB77_22
LBB77_22:
    mov rax, qword ptr [rsp + 40]
    sub rax, 15
    je LBB77_10
    jmp LBB77_16
LBB77_7:
    mov rcx, qword ptr [rsp + 48]
    mov rax, qword ptr [rcx + 8]
    mov rcx, qword ptr [rcx + 8]
    sar rcx, 32
    xor rax, rcx
    mov dword ptr [rsp + 116], eax
    jmp LBB77_17
LBB77_8:
    mov rdx, qword ptr [rsp + 48]
    add rdx, 8
    lea rcx, [rsp + 96]
    mov r8d, 8
    call memcpy
    mov rax, qword ptr [rsp + 96]
    mov rcx, qword ptr [rsp + 96]
    shr rcx, 32
    xor rax, rcx
    mov dword ptr [rsp + 116], eax
    jmp LBB77_17
LBB77_9:
    mov rax, qword ptr [rsp + 48]
    mov rcx, qword ptr [rax + 8]
    call hash_str
    mov dword ptr [rsp + 116], eax
    jmp LBB77_17
LBB77_10:
    mov dword ptr [rsp + 116], 0
    jmp LBB77_17
LBB77_11:
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 88], rax
    mov dword ptr [rsp + 84], -2128831035
    mov qword ptr [rsp + 72], 0
LBB77_12:
    mov rax, qword ptr [rsp + 72]
    mov rcx, qword ptr [rsp + 88]
    cmp rax, qword ptr [rcx]
    jge LBB77_15
    mov eax, dword ptr [rsp + 84]
    mov dword ptr [rsp + 36], eax
    mov rax, qword ptr [rsp + 88]
    mov rax, qword ptr [rax + 16]
    mov rcx, qword ptr [rsp + 72]
    shl rcx, 4
    add rax, rcx
    mov rcx, qword ptr [rax]
    mov qword ptr [rsp + 56], rcx
    mov rax, qword ptr [rax + 8]
    mov qword ptr [rsp + 64], rax
    lea rcx, [rsp + 56]
    call value_hash
    mov ecx, eax
    mov eax, dword ptr [rsp + 36]
    xor eax, ecx
    imul eax, eax, 16777619
    mov dword ptr [rsp + 84], eax
    mov rax, qword ptr [rsp + 72]
    add rax, 1
    mov qword ptr [rsp + 72], rax
    jmp LBB77_12
LBB77_15:
    mov eax, dword ptr [rsp + 84]
    mov dword ptr [rsp + 116], eax
    jmp LBB77_17
LBB77_16:
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    shr rax, 3
    mov dword ptr [rsp + 116], eax
LBB77_17:
    mov eax, dword ptr [rsp + 116]
    add rsp, 120
    ret
value_hash ENDP

; value_is_exact_type
value_is_exact_type PROC
    sub rsp, 72
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    cmp qword ptr [rsp + 56], 0
    je LBB239_3
    mov rax, qword ptr [rsp + 56]
    cmp byte ptr [rax], 0
    je LBB239_3
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0039]
    call my_strcmp
    cmp eax, 0
    jne LBB239_4
LBB239_3:
    mov dword ptr [rsp + 68], 1
    jmp LBB239_36
LBB239_4:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0032]
    call my_strcmp
    cmp eax, 0
    jne LBB239_6
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 0
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB239_36
LBB239_6:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0028]
    call my_strcmp
    cmp eax, 0
    jne LBB239_8
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 20
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB239_36
LBB239_8:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0029]
    call my_strcmp
    cmp eax, 0
    jne LBB239_10
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 22
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB239_36
LBB239_10:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0025]
    call my_strcmp
    cmp eax, 0
    jne LBB239_12
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 13
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB239_36
LBB239_12:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0045]
    call my_strcmp
    cmp eax, 0
    jne LBB239_14
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 19
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB239_36
LBB239_14:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0065]
    call my_strcmp
    cmp eax, 0
    jne LBB239_16
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 1
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB239_36
LBB239_16:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0073]
    call my_strcmp
    cmp eax, 0
    jne LBB239_18
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 21
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB239_36
LBB239_18:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0040]
    call my_strcmp
    cmp eax, 0
    je LBB239_20
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0055]
    call my_strcmp
    cmp eax, 0
    jne LBB239_21
LBB239_20:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 2
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB239_36
LBB239_21:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0047]
    call my_strcmp
    cmp eax, 0
    jne LBB239_23
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 5
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB239_36
LBB239_23:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0071]
    call my_strcmp
    cmp eax, 0
    jne LBB239_25
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 14
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB239_36
LBB239_25:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0042]
    call my_strcmp
    cmp eax, 0
    jne LBB239_27
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 6
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB239_36
LBB239_27:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0098]
    call my_strcmp
    cmp eax, 0
    jne LBB239_31
    mov rcx, qword ptr [rsp + 48]
    mov al, 1
    cmp qword ptr [rcx], 9
    mov byte ptr [rsp + 47], al
    je LBB239_30
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 12
    sete al
    mov byte ptr [rsp + 47], al
LBB239_30:
    mov al, byte ptr [rsp + 47]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB239_36
LBB239_31:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 11
    jne LBB239_33
    mov rdx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax]
    call my_strcmp
    cmp eax, 0
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB239_36
LBB239_33:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 25
    jne LBB239_35
    mov rdx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    call my_strcmp
    cmp eax, 0
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB239_36
LBB239_35:
    mov rdx, qword ptr [rsp + 56]
    mov rcx, qword ptr [rsp + 48]
    call value_is_type
    mov dword ptr [rsp + 68], eax
LBB239_36:
    mov eax, dword ptr [rsp + 68]
    add rsp, 72
    ret
value_is_exact_type ENDP

; value_is_type
value_is_type PROC
    sub rsp, 72
    mov qword ptr [rsp + 56], rdx
    mov qword ptr [rsp + 48], rcx
    cmp qword ptr [rsp + 56], 0
    je LBB240_3
    mov rax, qword ptr [rsp + 56]
    cmp byte ptr [rax], 0
    je LBB240_3
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0039]
    call my_strcmp
    cmp eax, 0
    jne LBB240_4
LBB240_3:
    mov dword ptr [rsp + 68], 1
    jmp LBB240_62
LBB240_4:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0032]
    call my_strcmp
    cmp eax, 0
    jne LBB240_6
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 0
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_6:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0028]
    call my_strcmp
    cmp eax, 0
    jne LBB240_10
    mov rcx, qword ptr [rsp + 48]
    mov al, 1
    cmp qword ptr [rcx], 20
    mov byte ptr [rsp + 47], al
    je LBB240_9
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 0
    sete al
    mov byte ptr [rsp + 47], al
LBB240_9:
    mov al, byte ptr [rsp + 47]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_10:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0029]
    call my_strcmp
    cmp eax, 0
    jne LBB240_12
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 22
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_12:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0025]
    call my_strcmp
    cmp eax, 0
    jne LBB240_14
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 13
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_14:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0045]
    call my_strcmp
    cmp eax, 0
    jne LBB240_16
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 19
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_16:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0065]
    call my_strcmp
    cmp eax, 0
    jne LBB240_20
    mov rcx, qword ptr [rsp + 48]
    mov al, 1
    cmp qword ptr [rcx], 1
    mov byte ptr [rsp + 46], al
    je LBB240_19
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 0
    sete al
    mov byte ptr [rsp + 46], al
LBB240_19:
    mov al, byte ptr [rsp + 46]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_20:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0073]
    call my_strcmp
    cmp eax, 0
    jne LBB240_24
    mov rcx, qword ptr [rsp + 48]
    mov al, 1
    cmp qword ptr [rcx], 21
    mov byte ptr [rsp + 45], al
    je LBB240_23
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 0
    sete al
    mov byte ptr [rsp + 45], al
LBB240_23:
    mov al, byte ptr [rsp + 45]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_24:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0040]
    call my_strcmp
    cmp eax, 0
    je LBB240_26
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0055]
    call my_strcmp
    cmp eax, 0
    jne LBB240_27
LBB240_26:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 2
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_27:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0047]
    call my_strcmp
    cmp eax, 0
    jne LBB240_29
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 5
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_29:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0071]
    call my_strcmp
    cmp eax, 0
    jne LBB240_31
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 14
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_31:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0042]
    call my_strcmp
    cmp eax, 0
    jne LBB240_33
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 6
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_33:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0098]
    call my_strcmp
    cmp eax, 0
    jne LBB240_37
    mov rcx, qword ptr [rsp + 48]
    mov al, 1
    cmp qword ptr [rcx], 9
    mov byte ptr [rsp + 44], al
    je LBB240_36
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 12
    sete al
    mov byte ptr [rsp + 44], al
LBB240_36:
    mov al, byte ptr [rsp + 44]
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_37:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0043]
    call my_strcmp
    cmp eax, 0
    jne LBB240_39
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 4
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_39:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0054]
    call my_strcmp
    cmp eax, 0
    jne LBB240_41
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 3
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_41:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0087]
    call my_strcmp
    cmp eax, 0
    jne LBB240_43
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 15
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_43:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0041]
    call my_strcmp
    cmp eax, 0
    jne LBB240_45
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 0
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_45:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0056]
    call my_strcmp
    cmp eax, 0
    jne LBB240_47
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 8
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_47:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0080]
    call my_strcmp
    cmp eax, 0
    jne LBB240_49
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 24
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_49:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0048]
    call my_strcmp
    cmp eax, 0
    jne LBB240_51
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 26
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_51:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0095]
    call my_strcmp
    cmp eax, 0
    jne LBB240_53
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 27
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_53:
    mov rcx, qword ptr [rsp + 56]
    lea rdx, [rip + Lstr_0106]
    call my_strcmp
    cmp eax, 0
    jne LBB240_57
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 11
    jne LBB240_56
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    lea rdx, [rip + Lstr_0186]
    call find_method
    cmp rax, 0
    setne al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_56:
    mov dword ptr [rsp + 68], 0
    jmp LBB240_62
LBB240_57:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 11
    jne LBB240_59
    mov rdx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov rax, qword ptr [rax]
    mov rcx, qword ptr [rax]
    call my_strcmp
    cmp eax, 0
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_59:
    mov rax, qword ptr [rsp + 48]
    cmp qword ptr [rax], 25
    jne LBB240_61
    mov rdx, qword ptr [rsp + 56]
    mov rax, qword ptr [rsp + 48]
    mov rax, qword ptr [rax + 8]
    mov rcx, qword ptr [rax]
    call my_strcmp
    cmp eax, 0
    sete al
    and al, 1
    movzx eax, al
    mov dword ptr [rsp + 68], eax
    jmp LBB240_62
LBB240_61:
    mov dword ptr [rsp + 68], 0
LBB240_62:
    mov eax, dword ptr [rsp + 68]
    add rsp, 72
    ret
value_is_type ENDP

; value_to_cstr
value_to_cstr PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rcx
    mov rdx, qword ptr [rsp + 48]
    lea rcx, [rsp + 32]
    call runtime_str
    mov rax, qword ptr [rsp + 40]
    add rsp, 56
    ret
value_to_cstr ENDP

; write_pos
write_pos PROC
    sub rsp, 72
    cmp qword ptr [rip + cur_line], 0
    jg LBB173_2
    jmp LBB173_3
LBB173_2:
    lea rcx, [rip + Lstr_0082]
    mov edx, 6
    call write_str
    lea rdx, [rsp + 40]
    mov rcx, qword ptr [rip + cur_line]
    call itoa10
    mov dword ptr [rsp + 36], eax
    movsxd rdx, dword ptr [rsp + 36]
    lea rcx, [rsp + 40]
    call write_str
    lea rcx, [rip + Lstr_0084]
    mov edx, 6
    call write_str
    lea rdx, [rsp + 40]
    mov rcx, qword ptr [rip + cur_col]
    call itoa10
    mov dword ptr [rsp + 36], eax
    movsxd rdx, dword ptr [rsp + 36]
    lea rcx, [rsp + 40]
    call write_str
    lea rcx, [rip + Lstr_0024]
    mov edx, 2
    call write_str
LBB173_3:
    add rsp, 72
    ret
write_pos ENDP

; write_str
write_str PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov r8, qword ptr [rsp + 48]
    mov rdx, qword ptr [rsp + 40]
    xor eax, eax
    mov ecx, eax
    call pcrn_os_write
    add rsp, 56
    ret
write_str ENDP

; write_str_err
write_str_err PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov r8, qword ptr [rsp + 48]
    mov rdx, qword ptr [rsp + 40]
    mov ecx, 1
    call pcrn_os_write
    add rsp, 56
    ret
write_str_err ENDP

; write_utf8_as_gbk
write_utf8_as_gbk PROC
    sub rsp, 56
    mov qword ptr [rsp + 48], rdx
    mov qword ptr [rsp + 40], rcx
    mov rdx, qword ptr [rsp + 48]
    mov rcx, qword ptr [rsp + 40]
    call write_str
    add rsp, 56
    ret
write_utf8_as_gbk ENDP

.data
PUBLIC Lreal_3d719799812dea11
ALIGN 8
Lreal_3d719799812dea11:
dq 0x3d719799812dea11

.data
PUBLIC Lreal_3fe0000000000000
ALIGN 8
Lreal_3fe0000000000000:
dq 0x3fe0000000000000

.data
PUBLIC Lreal_3ff0000000000000
ALIGN 8
Lreal_3ff0000000000000:
dq 0x3ff0000000000000

.data
PUBLIC Lreal_4024000000000000
ALIGN 8
Lreal_4024000000000000:
dq 0x4024000000000000

.data
PUBLIC Lreal_41f0000000000000
ALIGN 8
Lreal_41f0000000000000:
dq 0x41f0000000000000

.data
PUBLIC Lreal_4340000000000000
ALIGN 8
Lreal_4340000000000000:
dq 0x4340000000000000

.data
PUBLIC Lstr_0001
Lstr_0001:
db 1 dup (0)

.data
PUBLIC Lstr_0002
ALIGN 4
Lstr_0002:
db 125,0

.data
PUBLIC Lstr_0003
ALIGN 4
Lstr_0003:
db 32,0

.data
PUBLIC Lstr_0004
ALIGN 4
Lstr_0004:
db 10,0

.data
PUBLIC Lstr_0005
ALIGN 4
Lstr_0005:
db 48,0

.data
PUBLIC Lstr_0006
ALIGN 4
Lstr_0006:
db 39,0

.data
PUBLIC Lstr_0007
ALIGN 4
Lstr_0007:
db 123,0

.data
PUBLIC Lstr_0008
ALIGN 4
Lstr_0008:
db 44,0

.data
PUBLIC Lstr_0009
ALIGN 4
Lstr_0009:
db 93,0

.data
PUBLIC Lstr_0010
ALIGN 4
Lstr_0010:
db 60,0

.data
PUBLIC Lstr_0011
ALIGN 4
Lstr_0011:
db 40,0

.data
PUBLIC Lstr_0012
ALIGN 4
Lstr_0012:
db 91,0

.data
PUBLIC Lstr_0013
ALIGN 4
Lstr_0013:
db 41,0

.data
PUBLIC Lstr_0014
ALIGN 4
Lstr_0014:
db 62,0

.data
PUBLIC Lstr_0015
ALIGN 4
Lstr_0015:
db 92,116,0

.data
PUBLIC Lstr_0016
ALIGN 4
Lstr_0016:
db 105,100,0

.data
PUBLIC Lstr_0017
ALIGN 4
Lstr_0017:
db 92,92,0

.data
PUBLIC Lstr_0018
ALIGN 4
Lstr_0018:
db 92,110,0

.data
PUBLIC Lstr_0019
ALIGN 4
Lstr_0019:
db 44,32,0

.data
PUBLIC Lstr_0020
ALIGN 4
Lstr_0020:
db 58,32,0

.data
PUBLIC Lstr_0022
ALIGN 4
Lstr_0022:
db 92,39,0

.data
PUBLIC Lstr_0023
ALIGN 4
Lstr_0023:
db 92,34,0

.data
PUBLIC Lstr_0024
ALIGN 4
Lstr_0024:
db 93,32,0

.data
PUBLIC Lstr_0025
ALIGN 4
Lstr_0025:
db 98,105,0

.data
PUBLIC Lstr_0026
ALIGN 4
Lstr_0026:
db 97,98,115,0

.data
PUBLIC Lstr_0027
ALIGN 4
Lstr_0027:
db 115,117,109,0

.data
PUBLIC Lstr_0028
ALIGN 4
Lstr_0028:
db 105,54,52,0

.data
PUBLIC Lstr_0029
ALIGN 4
Lstr_0029:
db 105,51,50,0

.data
PUBLIC Lstr_0030
ALIGN 4
Lstr_0030:
db 104,97,115,0

.data
PUBLIC Lstr_0031
ALIGN 4
Lstr_0031:
db 103,101,116,0

.data
PUBLIC Lstr_0032
ALIGN 4
Lstr_0032:
db 105,110,116,0

.data
PUBLIC Lstr_0033
ALIGN 4
Lstr_0033:
db 112,111,119,0

.data
PUBLIC Lstr_0035
ALIGN 4
Lstr_0035:
db 109,105,110,0

.data
PUBLIC Lstr_0036
ALIGN 4
Lstr_0036:
db 114,117,110,0

.data
PUBLIC Lstr_0037
ALIGN 4
Lstr_0037:
db 109,97,120,0

.data
PUBLIC Lstr_0038
ALIGN 4
Lstr_0038:
db 112,111,112,0

.data
PUBLIC Lstr_0039
ALIGN 4
Lstr_0039:
db 97,110,121,0

.data
PUBLIC Lstr_0040
ALIGN 4
Lstr_0040:
db 115,116,114,0

.data
PUBLIC Lstr_0041
ALIGN 4
Lstr_0041:
db 112,116,114,0

.data
PUBLIC Lstr_0042
ALIGN 4
Lstr_0042:
db 100,105,99,116,0

.data
PUBLIC Lstr_0043
ALIGN 4
Lstr_0043:
db 110,111,110,101,0

.data
PUBLIC Lstr_0044
ALIGN 4
Lstr_0044:
db 102,105,110,100,0

.data
PUBLIC Lstr_0045
ALIGN 4
Lstr_0045:
db 98,111,111,108,0

.data
PUBLIC Lstr_0046
ALIGN 4
Lstr_0046:
db 106,111,105,110,0

.data
PUBLIC Lstr_0047
ALIGN 4
Lstr_0047:
db 108,105,115,116,0

.data
PUBLIC Lstr_0048
ALIGN 4
Lstr_0048:
db 119,115,116,114,0

.data
PUBLIC Lstr_0049
ALIGN 4
Lstr_0049:
db 115,113,114,116,0

.data
PUBLIC Lstr_0050
ALIGN 4
Lstr_0050:
db 99,101,105,108,0

.data
PUBLIC Lstr_0051
ALIGN 4
Lstr_0051:
db 84,114,117,101,0

.data
PUBLIC Lstr_0052
ALIGN 4
Lstr_0052:
db 107,101,121,115,0

.data
PUBLIC Lstr_0053
ALIGN 4
Lstr_0053:
db 101,120,105,116,0

.data
PUBLIC Lstr_0054
ALIGN 4
Lstr_0054:
db 110,117,108,108,0

.data
PUBLIC Lstr_0055
ALIGN 4
Lstr_0055:
db 99,115,116,114,0

.data
PUBLIC Lstr_0056
ALIGN 4
Lstr_0056:
db 99,111,100,101,0

.data
PUBLIC Lstr_0057
ALIGN 4
Lstr_0057:
db 104,97,115,104,0

.data
PUBLIC Lstr_0058
ALIGN 4
Lstr_0058:
db 105,110,112,117,116,0

.data
PUBLIC Lstr_0059
ALIGN 4
Lstr_0059:
db 115,112,108,105,116,0

.data
PUBLIC Lstr_0060
ALIGN 4
Lstr_0060:
db 99,108,97,115,115,0

.data
PUBLIC Lstr_0061
ALIGN 4
Lstr_0061:
db 115,116,114,105,112,0

.data
PUBLIC Lstr_0062
ALIGN 4
Lstr_0062:
db 115,108,105,99,101,0

.data
PUBLIC Lstr_0063
ALIGN 4
Lstr_0063:
db 108,111,119,101,114,0

.data
PUBLIC Lstr_0064
ALIGN 4
Lstr_0064:
db 99,108,111,110,101,0

.data
PUBLIC Lstr_0065
ALIGN 4
Lstr_0065:
db 102,108,111,97,116,0

.data
PUBLIC Lstr_0066
ALIGN 4
Lstr_0066:
db 99,108,101,97,114,0

.data
PUBLIC Lstr_0067
ALIGN 4
Lstr_0067:
db 114,111,117,110,100,0

.data
PUBLIC Lstr_0068
ALIGN 4
Lstr_0068:
db 70,97,108,115,101,0

.data
PUBLIC Lstr_0069
ALIGN 4
Lstr_0069:
db 117,112,112,101,114,0

.data
PUBLIC Lstr_0070
ALIGN 4
Lstr_0070:
db 119,114,105,116,101,0

.data
PUBLIC Lstr_0071
ALIGN 4
Lstr_0071:
db 116,117,112,108,101,0

.data
PUBLIC Lstr_0072
ALIGN 4
Lstr_0072:
db 102,108,111,111,114,0

.data
PUBLIC Lstr_0073
ALIGN 4
Lstr_0073:
db 100,111,117,98,108,101,0

.data
PUBLIC Lstr_0074
ALIGN 4
Lstr_0074:
db 60,99,111,100,101,62,0

.data
PUBLIC Lstr_0075
ALIGN 4
Lstr_0075:
db 102,111,114,109,97,116,0

.data
PUBLIC Lstr_0076
ALIGN 4
Lstr_0076:
db 60,98,97,115,101,32,0

.data
PUBLIC Lstr_0077
ALIGN 4
Lstr_0077:
db 115,105,122,101,111,102,0

.data
PUBLIC Lstr_0078
ALIGN 4
Lstr_0078:
db 118,97,108,117,101,115,0

.data
PUBLIC Lstr_0079
ALIGN 4
Lstr_0079:
db 101,112,114,105,110,116,0

.data
PUBLIC Lstr_0080
ALIGN 4
Lstr_0080:
db 98,117,102,102,101,114,0

.data
PUBLIC Lstr_0081
ALIGN 4
Lstr_0081:
db 111,98,106,101,99,116,0

.data
PUBLIC Lstr_0082
ALIGN 4
Lstr_0082:
db 91,76,105,110,101,32,0

.data
PUBLIC Lstr_0083
ALIGN 4
Lstr_0083:
db 99,108,97,115,115,32,0

.data
PUBLIC Lstr_0084
ALIGN 4
Lstr_0084:
db 44,32,67,111,108,32,0

.data
PUBLIC Lstr_0085
ALIGN 4
Lstr_0085:
db 114,97,110,100,111,109,0

.data
PUBLIC Lstr_0086
ALIGN 4
Lstr_0086:
db 97,112,112,101,110,100,0

.data
PUBLIC Lstr_0087
ALIGN 8
Lstr_0087:
db 117,110,107,110,111,119,110,0

.data
PUBLIC Lstr_0088
ALIGN 8
Lstr_0088:
db 114,101,112,108,97,99,101,0

.data
PUBLIC Lstr_0089
ALIGN 8
Lstr_0089:
db 79,83,69,114,114,111,114,0

.data
PUBLIC Lstr_0090
ALIGN 8
Lstr_0090:
db 60,99,108,97,115,115,32,0

.data
PUBLIC Lstr_0091
ALIGN 8
Lstr_0091:
db 60,118,97,108,117,101,62,0

.data
PUBLIC Lstr_0092
ALIGN 8
Lstr_0092:
db 95,95,115,116,114,95,95,0

.data
PUBLIC Lstr_0093
ALIGN 8
Lstr_0093:
db 109,101,115,115,97,103,101,0

.data
PUBLIC Lstr_0094
ALIGN 8
Lstr_0094:
db 95,95,105,110,105,116,95,95,0

.data
PUBLIC Lstr_0095
ALIGN 8
Lstr_0095:
db 105,116,101,114,97,116,111,114,0

.data
PUBLIC Lstr_0096
ALIGN 8
Lstr_0096:
db 32,111,98,106,101,99,116,62,0

.data
PUBLIC Lstr_0097
ALIGN 8
Lstr_0097:
db 101,120,99,95,116,121,112,101,0

.data
PUBLIC Lstr_0098
ALIGN 8
Lstr_0098:
db 102,117,110,99,116,105,111,110,0

.data
PUBLIC Lstr_0099
ALIGN 8
Lstr_0099:
db 95,95,105,116,101,114,95,95,0

.data
PUBLIC Lstr_0100
ALIGN 8
Lstr_0100:
db 95,95,110,101,120,116,95,95,0

.data
PUBLIC Lstr_0101
ALIGN 8
Lstr_0101:
db 75,101,121,69,114,114,111,114,0

.data
PUBLIC Lstr_0102
ALIGN 8
Lstr_0102:
db 60,98,117,102,102,101,114,32,0

.data
PUBLIC Lstr_0103
ALIGN 8
Lstr_0103:
db 95,95,108,101,97,118,101,95,95,0

.data
PUBLIC Lstr_0104
ALIGN 8
Lstr_0104:
db 69,120,99,101,112,116,105,111,110,0

.data
PUBLIC Lstr_0105
ALIGN 8
Lstr_0105:
db 78,97,109,101,69,114,114,111,114,0

.data
PUBLIC Lstr_0106
ALIGN 8
Lstr_0106:
db 103,101,110,101,114,97,116,111,114,0

.data
PUBLIC Lstr_0108
ALIGN 8
Lstr_0108:
db 84,121,112,101,69,114,114,111,114,0

.data
PUBLIC Lstr_0109
ALIGN 8
Lstr_0109:
db 95,95,101,110,116,101,114,95,95,0

.data
PUBLIC Lstr_0110
ALIGN 8
Lstr_0110:
db 68,108,108,78,111,116,70,111,117,110,100,69,114,114,111,114,0

.data
PUBLIC Lstr_0111
ALIGN 8
Lstr_0111:
db 32,105,115,32,110,111,116,32,105,116,101,114,97,98,108,101,0

.data
PUBLIC Lstr_0112
ALIGN 8
Lstr_0112:
db 90,101,114,111,68,105,118,105,115,105,111,110,69,114,114,111,114,0

.data
PUBLIC Lstr_0113
ALIGN 8
Lstr_0113:
db 67,111,110,115,116,67,104,97,110,103,105,110,103,69,114,114,111,114,0

.data
PUBLIC Lstr_0114
ALIGN 8
Lstr_0114:
db 84,121,112,101,69,114,114,111,114,58,32,111,98,106,101,99,116,32,39,0

.data
PUBLIC Lstr_0115
ALIGN 8
Lstr_0115:
db 78,111,116,73,109,112,108,101,109,101,110,116,101,100,69,114,114,111,114,0

.data
PUBLIC Lstr_0116
ALIGN 8
Lstr_0116:
db 49,48,48,48,48,48,48,48,48,48,48,48,48,48,48,48,48,48,48,48,0

.data
PUBLIC Lstr_0117
ALIGN 8
Lstr_0117:
db 45,49,48,48,48,48,48,48,48,48,48,48,48,48,48,48,48,48,48,48,48,0

.data
PUBLIC Lstr_0118
ALIGN 8
Lstr_0118:
db 85,110,104,97,110,100,108,101,100,32,69,120,99,101,112,116,105,111,110,58,32,0

.data
PUBLIC Lstr_0119
ALIGN 8
Lstr_0119:
db 84,121,112,101,69,114,114,111,114,58,32,117,110,107,110,111,119,110,32,115,116,114,117,99,116,32,116,121,112,101,0

.data
PUBLIC Lstr_0120
ALIGN 8
Lstr_0120:
db 84,121,112,101,69,114,114,111,114,58,32,111,114,100,40,41,32,114,101,113,117,105,114,101,115,32,97,32,115,116,114,0

.data
PUBLIC Lstr_0121
ALIGN 8
Lstr_0121:
db 73,110,100,101,120,69,114,114,111,114,58,32,112,111,112,32,102,114,111,109,32,101,109,112,116,121,32,108,105,115,116,0

.data
PUBLIC Lstr_0122
ALIGN 8
Lstr_0122:
db 39,32,105,115,32,110,111,116,32,105,116,101,114,97,98,108,101,32,40,110,111,32,95,95,105,116,101,114,95,95,41,0

.data
PUBLIC Lstr_0123
ALIGN 8
Lstr_0123:
db 83,116,111,112,73,116,101,114,97,116,105,111,110,58,32,105,116,101,114,97,116,111,114,32,101,120,104,97,117,115,116,101,100,0

.data
PUBLIC Lstr_0124
ALIGN 8
Lstr_0124:
db 32,105,115,32,110,111,116,32,97,110,32,105,116,101,114,97,116,111,114,32,40,110,111,32,95,95,110,101,120,116,95,95,41,0

.data
PUBLIC Lstr_0125
ALIGN 8
Lstr_0125:
db 84,121,112,101,69,114,114,111,114,58,32,99,97,110,110,111,116,32,99,111,110,118,101,114,116,32,116,111,32,100,105,99,116,0

.data
PUBLIC Lstr_0126
ALIGN 8
Lstr_0126:
db 84,121,112,101,69,114,114,111,114,58,32,111,98,106,101,99,116,32,105,115,32,110,111,116,32,99,97,108,108,97,98,108,101,0

.data
PUBLIC Lstr_0127
ALIGN 8
Lstr_0127:
db 84,121,112,101,69,114,114,111,114,58,32,111,98,106,101,99,116,32,105,115,32,110,111,116,32,105,116,101,114,97,98,108,101,0

.data
PUBLIC Lstr_0128
ALIGN 8
Lstr_0128:
db 73,110,100,101,120,69,114,114,111,114,58,32,108,105,115,116,32,105,110,100,101,120,32,111,117,116,32,111,102,32,114,97,110,103,101,0

.data
PUBLIC Lstr_0129
ALIGN 8
Lstr_0129:
db 90,101,114,111,68,105,118,105,115,105,111,110,69,114,114,111,114,58,32,100,105,118,105,115,105,111,110,32,98,121,32,122,101,114,111,0

.data
PUBLIC Lstr_0130
ALIGN 8
Lstr_0130:
db 84,121,112,101,69,114,114,111,114,58,32,99,104,114,40,41,32,114,101,113,117,105,114,101,115,32,97,110,32,105,110,116,101,103,101,114,0

.data
PUBLIC Lstr_0131
ALIGN 8
Lstr_0131:
db 84,121,112,101,69,114,114,111,114,58,32,111,98,106,101,99,116,32,105,115,32,110,111,116,32,97,110,32,105,116,101,114,97,116,111,114,0

.data
PUBLIC Lstr_0132
ALIGN 8
Lstr_0132:
db 84,121,112,101,69,114,114,111,114,58,32,99,97,110,110,111,116,32,99,111,110,118,101,114,116,32,115,116,114,32,116,111,32,105,110,116,0

.data
PUBLIC Lstr_0133
ALIGN 8
Lstr_0133:
db 84,121,112,101,69,114,114,111,114,58,32,99,97,110,110,111,116,32,99,111,110,118,101,114,116,32,115,116,114,32,116,111,32,105,54,52,0

.data
PUBLIC Lstr_0134
ALIGN 8
Lstr_0134:
db 73,110,100,101,120,69,114,114,111,114,58,32,116,117,112,108,101,32,105,110,100,101,120,32,111,117,116,32,111,102,32,114,97,110,103,101,0

.data
PUBLIC Lstr_0135
ALIGN 8
Lstr_0135:
db 73,110,100,101,120,69,114,114,111,114,58,32,98,117,102,102,101,114,32,105,110,100,101,120,32,111,117,116,32,111,102,32,114,97,110,103,101,0

.data
PUBLIC Lstr_0136
ALIGN 8
Lstr_0136:
db 73,110,100,101,120,69,114,114,111,114,58,32,115,116,114,105,110,103,32,105,110,100,101,120,32,111,117,116,32,111,102,32,114,97,110,103,101,0

.data
PUBLIC Lstr_0138
ALIGN 8
Lstr_0138:
db 82,117,110,116,105,109,101,69,114,114,111,114,58,32,115,116,114,32,114,101,112,101,116,105,116,105,111,110,32,116,111,111,32,108,97,114,103,101,0

.data
PUBLIC Lstr_0139
ALIGN 8
Lstr_0139:
db 82,117,110,116,105,109,101,69,114,114,111,114,58,32,117,110,107,110,111,119,110,32,98,117,105,108,116,105,110,32,102,117,110,99,116,105,111,110,0

.data
PUBLIC Lstr_0140
ALIGN 8
Lstr_0140:
db 84,121,112,101,69,114,114,111,114,58,32,112,111,112,32,105,115,32,109,105,115,115,105,110,103,32,105,116,115,32,97,114,103,117,109,101,110,116,0

.data
PUBLIC Lstr_0142
ALIGN 8
Lstr_0142:
db 82,117,110,116,105,109,101,69,114,114,111,114,58,32,109,101,109,111,114,121,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,0

.data
PUBLIC Lstr_0143
ALIGN 8
Lstr_0143:
db 86,97,108,117,101,69,114,114,111,114,58,32,99,104,114,40,41,32,97,114,103,117,109,101,110,116,32,111,117,116,32,111,102,32,114,97,110,103,101,0

.data
PUBLIC Lstr_0144
ALIGN 8
Lstr_0144:
db 84,121,112,101,69,114,114,111,114,58,32,42,42,32,117,110,112,97,99,107,105,110,103,32,114,101,113,117,105,114,101,115,32,97,32,100,105,99,116,0

.data
PUBLIC Lstr_0145
ALIGN 8
Lstr_0145:
db 84,121,112,101,69,114,114,111,114,58,32,42,42,32,117,110,112,97,99,107,101,100,32,107,101,121,115,32,109,117,115,116,32,98,101,32,115,116,114,0

.data
PUBLIC Lstr_0146
ALIGN 8
Lstr_0146:
db 82,117,110,116,105,109,101,69,114,114,111,114,58,32,108,105,115,116,32,114,101,112,101,116,105,116,105,111,110,32,116,111,111,32,108,97,114,103,101,0

.data
PUBLIC Lstr_0147
ALIGN 8
Lstr_0147:
db 84,121,112,101,69,114,114,111,114,58,32,108,105,115,116,32,112,111,105,110,116,101,114,32,102,111,114,32,112,111,112,32,105,115,32,110,117,108,108,0

.data
PUBLIC Lstr_0149
ALIGN 8
Lstr_0149:
db 86,97,108,117,101,69,114,114,111,114,58,32,115,116,114,95,102,114,111,109,95,112,116,114,32,97,100,100,114,101,115,115,32,105,115,32,110,117,108,108,0

.data
PUBLIC Lstr_0150
ALIGN 8
Lstr_0150:
db 65,116,116,114,105,98,117,116,101,69,114,114,111,114,58,32,115,116,114,117,99,116,32,104,97,115,32,110,111,32,115,117,99,104,32,102,105,101,108,100,0

.data
PUBLIC Lstr_0151
ALIGN 8
Lstr_0151:
db 84,121,112,101,69,114,114,111,114,58,32,112,111,112,32,105,115,32,111,110,108,121,32,115,117,112,112,111,114,116,101,100,32,111,110,32,108,105,115,116,115,0

.data
PUBLIC Lstr_0152
ALIGN 8
Lstr_0152:
db 86,97,108,117,101,69,114,114,111,114,58,32,115,116,114,117,99,116,32,109,105,115,115,105,110,103,32,114,101,113,117,105,114,101,100,32,102,105,101,108,100,32,0

.data
PUBLIC Lstr_0153
ALIGN 8
Lstr_0153:
db 84,121,112,101,69,114,114,111,114,58,32,99,108,101,97,114,32,105,115,32,111,110,108,121,32,115,117,112,112,111,114,116,101,100,32,111,110,32,108,105,115,116,115,0

.data
PUBLIC Lstr_0154
ALIGN 8
Lstr_0154:
db 84,121,112,101,69,114,114,111,114,58,32,109,105,115,115,105,110,103,32,97,114,103,117,109,101,110,116,32,105,110,32,102,117,110,99,116,105,111,110,32,99,97,108,108,0

.data
PUBLIC Lstr_0155
ALIGN 8
Lstr_0155:
db 82,117,110,116,105,109,101,69,114,114,111,114,58,32,110,111,32,97,99,116,105,118,101,32,101,120,99,101,112,116,105,111,110,32,116,111,32,114,101,114,97,105,115,101,0

.data
PUBLIC Lstr_0156
ALIGN 8
Lstr_0156:
db 84,121,112,101,69,114,114,111,114,58,32,111,114,100,40,41,32,114,101,113,117,105,114,101,115,32,97,32,115,116,114,105,110,103,32,111,102,32,108,101,110,103,116,104,32,49,0

.data
PUBLIC Lstr_0157
ALIGN 8
Lstr_0157:
db 73,110,100,101,120,69,114,114,111,114,58,32,108,105,115,116,32,97,115,115,105,103,110,109,101,110,116,32,105,110,100,101,120,32,111,117,116,32,111,102,32,114,97,110,103,101,0

.data
PUBLIC Lstr_0158
ALIGN 8
Lstr_0158:
db 84,121,112,101,69,114,114,111,114,58,32,116,111,111,32,109,97,110,121,32,97,114,103,117,109,101,110,116,115,32,105,110,32,102,117,110,99,116,105,111,110,32,99,97,108,108,0

.data
PUBLIC Lstr_0159
ALIGN 8
Lstr_0159:
db 84,121,112,101,69,114,114,111,114,58,32,111,98,106,101,99,116,32,100,111,101,115,32,110,111,116,32,115,117,112,112,111,114,116,32,115,117,98,115,99,114,105,112,116,105,110,103,0

.data
PUBLIC Lstr_0160
ALIGN 8
Lstr_0160:
db 84,121,112,101,69,114,114,111,114,58,32,42,32,117,110,112,97,99,107,105,110,103,32,114,101,113,117,105,114,101,115,32,97,32,108,105,115,116,32,111,114,32,116,117,112,108,101,0

.data
PUBLIC Lstr_0161
ALIGN 8
Lstr_0161:
db 73,110,100,101,120,69,114,114,111,114,58,32,98,117,102,102,101,114,32,97,115,115,105,103,110,109,101,110,116,32,105,110,100,101,120,32,111,117,116,32,111,102,32,114,97,110,103,101,0

.data
PUBLIC Lstr_0162
ALIGN 8
Lstr_0162:
db 84,121,112,101,69,114,114,111,114,58,32,117,110,107,110,111,119,110,32,99,97,110,110,111,116,32,98,101,32,117,115,101,100,32,105,110,32,97,110,32,111,112,101,114,97,116,105,111,110,0

.data
PUBLIC Lstr_0163
ALIGN 8
Lstr_0163:
db 84,121,112,101,69,114,114,111,114,58,32,115,116,114,95,102,114,111,109,95,112,116,114,32,108,101,110,103,116,104,32,109,117,115,116,32,98,101,32,97,110,32,105,110,116,101,103,101,114,0

.data
PUBLIC Lstr_0164
ALIGN 8
Lstr_0164:
db 84,121,112,101,69,114,114,111,114,58,32,115,116,114,95,102,114,111,109,95,112,116,114,32,97,100,100,114,101,115,115,32,109,117,115,116,32,98,101,32,97,110,32,105,110,116,101,103,101,114,0

.data
PUBLIC Lstr_0165
ALIGN 8
Lstr_0165:
db 86,97,108,117,101,69,114,114,111,114,58,32,102,105,120,101,100,45,108,101,110,103,116,104,32,108,105,115,116,32,101,108,101,109,101,110,116,32,99,111,117,110,116,32,109,105,115,109,97,116,99,104,0

.data
PUBLIC Lstr_0166
ALIGN 8
Lstr_0166:
db 84,121,112,101,69,114,114,111,114,58,32,117,115,105,110,103,32,116,97,114,103,101,116,32,109,117,115,116,32,98,101,32,97,110,32,105,110,115,116,97,110,99,101,32,111,114,32,99,108,97,115,115,0

.data
PUBLIC Lstr_0167
ALIGN 8
Lstr_0167:
db 84,121,112,101,69,114,114,111,114,58,32,111,98,106,101,99,116,32,100,111,101,115,32,110,111,116,32,115,117,112,112,111,114,116,32,115,117,98,115,99,114,105,112,116,32,97,115,115,105,103,110,109,101,110,116,0

.data
PUBLIC Lstr_0168
ALIGN 8
Lstr_0168:
db 82,117,110,116,105,109,101,69,114,114,111,114,58,32,102,97,105,108,101,100,32,116,111,32,99,111,110,118,101,114,116,32,115,116,114,117,99,116,32,115,116,114,32,102,105,101,108,100,32,116,111,32,85,84,70,45,49,54,0

.data
PUBLIC Lstr_0170
ALIGN 8
Lstr_0170:
db 84,121,112,101,69,114,114,111,114,58,32,119,105,116,104,32,116,97,114,103,101,116,32,109,117,115,116,32,105,109,112,108,101,109,101,110,116,32,95,95,101,110,116,101,114,95,95,32,97,110,100,32,95,95,108,101,97,118,101,95,95,0

.data
PUBLIC Lstr_0171
ALIGN 16
Lstr_0171:
db 78,111,116,73,109,112,108,101,109,101,110,116,101,100,69,114,114,111,114,58,32,100,121,110,97,109,105,99,32,99,111,100,101,40,41,32,105,115,32,110,111,116,32,115,117,112,112,111,114,116,101,100,32,105,110,32,65,79,84,32,109,111,100,101,0

.data
PUBLIC Lstr_0172
ALIGN 16
Lstr_0172:
db 86,97,108,117,101,69,114,114,111,114,58,32,99,104,114,40,48,41,32,105,115,32,110,111,116,32,115,117,112,112,111,114,116,101,100,32,105,110,32,65,79,84,32,40,115,116,114,105,110,103,115,32,97,114,101,32,78,85,76,45,116,101,114,109,105,110,97,116,101,100,41,0

.data
PUBLIC Lstr_0173
ALIGN 8
Lstr_0173:
db 75,101,121,69,114,114,111,114,58,32,0

.data
PUBLIC Lstr_0174
ALIGN 8
Lstr_0174:
db 60,105,116,101,114,97,116,111,114,62,0

.data
PUBLIC Lstr_0175
ALIGN 8
Lstr_0175:
db 110,101,119,95,98,117,102,102,101,114,0

.data
PUBLIC Lstr_0176
ALIGN 8
Lstr_0176:
db 60,102,117,110,99,116,105,111,110,62,0

.data
PUBLIC Lstr_0177
ALIGN 8
Lstr_0177:
db 73,110,100,101,120,69,114,114,111,114,0

.data
PUBLIC Lstr_0178
ALIGN 8
Lstr_0178:
db 86,97,108,117,101,69,114,114,111,114,0

.data
PUBLIC Lstr_0179
ALIGN 8
Lstr_0179:
db 83,121,110,116,97,120,69,114,114,111,114,0

.data
PUBLIC Lstr_0180
ALIGN 8
Lstr_0180:
db 84,121,112,101,69,114,114,111,114,58,32,0

.data
PUBLIC Lstr_0181
ALIGN 8
Lstr_0181:
db 95,95,101,120,99,95,116,101,120,116,95,95,0

.data
PUBLIC Lstr_0182
ALIGN 8
Lstr_0182:
db 115,116,114,95,102,114,111,109,95,112,116,114,0

.data
PUBLIC Lstr_0183
ALIGN 8
Lstr_0183:
db 82,117,110,116,105,109,101,69,114,114,111,114,0

.data
PUBLIC Lstr_0185
ALIGN 8
Lstr_0185:
db 79,118,101,114,102,108,111,119,69,114,114,111,114,0

.data
PUBLIC Lstr_0186
ALIGN 8
Lstr_0186:
db 95,95,103,101,110,101,114,97,116,111,114,95,95,0

.data
PUBLIC Lstr_0187
ALIGN 8
Lstr_0187:
db 83,116,111,112,73,116,101,114,97,116,105,111,110,0

.data
PUBLIC Lstr_0188
ALIGN 8
Lstr_0188:
db 95,95,99,108,97,115,115,95,98,111,100,121,95,95,0

.data
PUBLIC Lstr_0189
ALIGN 8
Lstr_0189:
db 60,98,111,117,110,100,32,109,101,116,104,111,100,62,0

.data
PUBLIC Lstr_0190
ALIGN 8
Lstr_0190:
db 65,116,116,114,105,98,117,116,101,69,114,114,111,114,0

.bss
PUBLIC _fltused
ALIGN 4
_fltused:
db 4 dup (?)

.bss
PUBLIC cur_col
ALIGN 8
cur_col:
db 8 dup (?)

.bss
PUBLIC cur_line
ALIGN 8
cur_line:
db 8 dup (?)

.bss
PUBLIC dll_layout_count
ALIGN 4
dll_layout_count:
db 4 dup (?)

.bss
PUBLIC dll_layouts
ALIGN 16
dll_layouts:
db 161024 dup (?)

.bss
PUBLIC exc_active
ALIGN 4
exc_active:
db 4 dup (?)

.bss
PUBLIC exc_class
ALIGN 8
exc_class:
db 8 dup (?)

.bss
PUBLIC exc_message
ALIGN 8
exc_message:
db 8 dup (?)

.bss
PUBLIC exc_type
ALIGN 8
exc_type:
db 8 dup (?)

.bss
PUBLIC exc_value
ALIGN 8
exc_value:
db 16 dup (?)

.bss
PUBLIC exc_value_set
ALIGN 4
exc_value_set:
db 4 dup (?)

.bss
PUBLIC exception_depth
ALIGN 4
exception_depth:
db 4 dup (?)

.bss
PUBLIC exception_stack
ALIGN 16
exception_stack:
db 256 dup (?)

.bss
PUBLIC g_alloc_count
ALIGN 4
g_alloc_count:
db 4 dup (?)

.bss
PUBLIC g_allocs
ALIGN 16
g_allocs:
db 524288 dup (?)

.bss
PUBLIC g_ascii_char
ALIGN 16
g_ascii_char:
db 512 dup (?)

.bss
PUBLIC g_ascii_ready
ALIGN 4
g_ascii_ready:
db 4 dup (?)

.bss
PUBLIC g_cap_stack
ALIGN 16
g_cap_stack:
db 2048 dup (?)

.bss
PUBLIC g_cap_top
ALIGN 4
g_cap_top:
db 4 dup (?)

.bss
PUBLIC g_crt_state
ALIGN 4
g_crt_state:
db 4 dup (?)

.bss
PUBLIC g_gcvt
ALIGN 8
g_gcvt:
db 8 dup (?)

.bss
PUBLIC g_sqrt_fn
ALIGN 8
g_sqrt_fn:
db 8 dup (?)

.bss
PUBLIC g_strinfo
ALIGN 16
g_strinfo:
db 16384 dup (?)

.bss
PUBLIC g_strtod
ALIGN 8
g_strtod:
db 8 dup (?)

.data
PUBLIC get_var_slot_exc_names
ALIGN 16
get_var_slot_exc_names:
dq Lstr_0104
dq Lstr_0178
dq Lstr_0108
dq Lstr_0177
dq Lstr_0101
dq Lstr_0112
dq Lstr_0183
dq Lstr_0105
dq Lstr_0190
dq Lstr_0113
dq Lstr_0179
dq Lstr_0110
dq Lstr_0089
dq Lstr_0187
dq 0

.data
PUBLIC get_var_slot_type_names
ALIGN 16
get_var_slot_type_names:
dq Lstr_0040
dq Lstr_0032
dq Lstr_0065
dq Lstr_0073
dq Lstr_0045
dq Lstr_0028
dq Lstr_0029
dq Lstr_0025
dq Lstr_0047
dq Lstr_0071
dq Lstr_0042
dq Lstr_0080
dq Lstr_0048
dq Lstr_0056
dq Lstr_0098
dq Lstr_0106
dq 0

.bss
PUBLIC hash_table
ALIGN 16
hash_table:
db 2048 dup (?)

.bss
PUBLIC pcrn_xmm0_result
ALIGN 8
pcrn_xmm0_result:
db 8 dup (?)

.data
PUBLIC runtime_builtin_call_seed
ALIGN 8
runtime_builtin_call_seed:
dq 88172645463325252

.bss
PUBLIC value_pool
ALIGN 16
value_pool:
db 16777216 dup (?)

.bss
PUBLIC value_pool_count
ALIGN 4
value_pool_count:
db 4 dup (?)

.data
Lcoroutine_marker db 95,95,99,111,114,111,117,116,105,110,101,95,95,0
Lcoroutine_name db 99,111,114,111,117,116,105,110,101,0

END
