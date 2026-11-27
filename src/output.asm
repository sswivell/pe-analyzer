BITS 64
DEFAULT REL
section .text
extern g_outbuf

global print_buf
global print_nl
global print_hex32
global print_hex64
global print_dec32
global print_str

print_buf:
    mov     rax, 1
    mov     rdi, 1
    syscall
    ret

print_nl:
    lea     rsi, [rel nlbyte]
    mov     rdx, 1
    call    print_buf
    ret
nlbyte: db 10

print_str:
    mov     rdx, 0
.loop:
    cmp     byte [rsi + rdx], 0
    je      .done
    inc     rdx
    jmp     .loop
.done:
    call    print_buf
    ret

print_hex32:
    lea     rdi, [g_outbuf]
    mov     ecx, 8
    mov     edx, eax
.h_loop32:
    mov     eax, edx
    and     eax, 0xf
    cmp     al, 10
    jb      .h_dig32
    add     al, 'a' - 10
    jmp     .h_store32
.h_dig32:
    add     al, '0'
.h_store32:
    mov     [rdi + rcx - 1], al
    shr     edx, 4
    loop    .h_loop32
    lea     rsi, [g_outbuf]
    mov     rdx, 8
    call    print_buf
    ret

print_hex64:
    lea     rdi, [g_outbuf]
    mov     rcx, 16
.h_loop64:
    mov     rdx, rax
    and     rdx, 0xf
    cmp     dl, 10
    jb      .h_dig64
    add     dl, 'a' - 10
    jmp     .h_store64
.h_dig64:
    add     dl, '0'
.h_store64:
    mov     [rdi + rcx - 1], dl
    shr     rax, 4
    loop    .h_loop64
    lea     rsi, [rdi]
    mov     rdx, 16
    call    print_buf
    ret

print_dec32:
    lea     rdi, [g_outbuf + 24]
    mov     r8, rax
    xor     r9, r9
    mov     rbx, 10
.d_loop:
    xor     rdx, rdx
    mov     rax, r8
    div     rbx
    add     dl, '0'
    dec     rdi
    mov     [rdi], dl
    inc     r9
    mov     r8, rax
    test    r8, r8
    jnz     .d_loop
    mov     rsi, rdi
    mov     rdx, r9
    call    print_buf
    ret
