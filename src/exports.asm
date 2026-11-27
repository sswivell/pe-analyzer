BITS 64
DEFAULT REL
section .text
extern g_base, g_dir_export
extern print_buf, print_nl, print_hex32, print_str
extern rva_to_off
extern s_exp, s_exp_l, s_name2, s_name2_l, s_at, s_at_l

global dump_exports
dump_exports:
    push    rbx
    push    r12
    push    r13
    push    r14
    push    r15

    mov     eax, [g_dir_export]
    test    eax, eax
    jz      .done

    mov     edi, eax
    call    rva_to_off
    test    rax, rax
    jz      .done
    mov     rbx, [g_base]
    add     rbx, rax

    lea     rsi, [s_exp]
    mov     rdx, s_exp_l
    call    print_buf

    ; NumberOfNames at +24, AddressOfNames at +32, AddressOfNameOrdinals at +36
    mov     r15d, [rbx + 24]
    mov     r14d, [rbx + 32]
    mov     r13d, [rbx + 36]

    ; resolve name table
    mov     edi, r14d
    call    rva_to_off
    test    rax, rax
    jz      .done
    mov     r14, [g_base]
    add     r14, rax

    ; resolve ordinal table
    mov     edi, r13d
    call    rva_to_off
    test    rax, rax
    jz      .done
    mov     r13, [g_base]
    add     r13, rax

    xor     r12, r12
.loop:
    cmp     r12d, r15d
    jae     .done_loop

    mov     edi, [r14 + r12*4]
    call    rva_to_off
    test    rax, rax
    jz      .next
    lea     rsi, [s_name2]
    mov     rdx, s_name2_l
    call    print_buf
    mov     rsi, [g_base]
    add     rsi, rax
    call    print_str

    movzx   edi, word [r13 + r12*2]
    lea     rsi, [s_at]
    mov     rdx, s_at_l
    call    print_buf
    mov     eax, edi
    call    print_hex32
    call    print_nl

.next:
    inc     r12
    jmp     .loop

.done_loop:
    call    print_nl
.done:
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
