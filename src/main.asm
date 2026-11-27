BITS 64
DEFAULT REL
section .text
extern parse_pe, not_pe
extern g_fileptr, g_base, g_size
extern s_usage, s_usage_l, s_usage2, s_usage2_l
extern s_nofile, s_nofile_l, s_nomem, s_nomem_l

global _start
_start:
    mov     r12, [rsp]
    lea     r13, [rsp + 8]
    cmp     r12, 2
    jl      .usage

    mov     rdi, [r13 + 8]
    mov     rax, 2
    mov     rsi, 0
    xor     rdx, rdx
    syscall
    cmp     rax, -1
    je      .nofile
    mov     [g_fileptr], rax

    ; mmap
    mov     r15, rax
    mov     rax, 9
    xor     rdi, rdi
    mov     rsi, 16 * 1024 * 1024
    mov     rdx, 1
    mov     r10, 2
    mov     r8, r15
    xor     r9, r9
    syscall
    cmp     rax, -4096
    jg      .nomem
    mov     [g_base], rax

    mov     rdi, rax
    call    parse_pe

    mov     rax, 3
    mov     rdi, [g_fileptr]
    syscall

    mov     rax, 60
    xor     rdi, rdi
    syscall

.usage:
    mov     rax, 1
    mov     rdi, 1
    lea     rsi, [s_usage]
    mov     rdx, s_usage_l
    syscall
    mov     rax, 1
    mov     rdi, 1
    lea     rsi, [s_usage2]
    mov     rdx, s_usage2_l
    syscall
    mov     rax, 60
    mov     rdi, 1
    syscall

.nofile:
    mov     rax, 1
    mov     rdi, 2
    lea     rsi, [s_nofile]
    mov     rdx, s_nofile_l
    syscall
    mov     rax, 60
    mov     rdi, 1
    syscall

.nomem:
    mov     rax, 1
    mov     rdi, 2
    lea     rsi, [s_nomem]
    mov     rdx, s_nomem_l
    syscall
    mov     rax, 60
    mov     rdi, 1
    syscall
