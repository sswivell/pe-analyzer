BITS 64
DEFAULT REL
section .text
extern g_base, g_num_sect, g_opt_size, g_sect_off
extern print_buf, print_nl, print_hex32, print_dec32, print_str
extern get_section_ptr
extern s_sec, s_sec_l, s_vaddr, s_vaddr_l, s_vsz, s_vsz_l
extern s_rsz, s_rsz_l, s_raw, s_raw_l, s_chars, s_chars_l

global dump_sections
dump_sections:
    push    rbx
    push    r12
    push    r13
    lea     rsi, [s_sec]
    mov     rdx, s_sec_l
    call    print_buf

    xor     r12, r12
    movzx   r13, word [g_num_sect]
.loop:
    cmp     r12, r13
    jae     .done
    mov     rdi, r12
    call    get_section_ptr
    mov     rbx, rax

    ; name
    mov     rsi, rbx
    call    print_str
    call    print_nl

    lea     rsi, [s_vaddr]
    mov     rdx, s_vaddr_l
    call    print_buf
    mov     eax, [rbx + 12]
    call    print_hex32

    lea     rsi, [s_vsz]
    mov     rdx, s_vsz_l
    call    print_buf
    mov     eax, [rbx + 8]
    call    print_hex32

    lea     rsi, [s_rsz]
    mov     rdx, s_rsz_l
    call    print_buf
    mov     eax, [rbx + 16]
    call    print_hex32

    lea     rsi, [s_raw]
    mov     rdx, s_raw_l
    call    print_buf
    mov     eax, [rbx + 20]
    call    print_hex32

    lea     rsi, [s_chars]
    mov     rdx, s_chars_l
    call    print_buf
    mov     eax, [rbx + 36]
    call    print_hex32
    call    print_nl

    inc     r12
    jmp     .loop
.done:
    call    print_nl
    pop     r13
    pop     r12
    pop     rbx
    ret
