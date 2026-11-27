BITS 64
DEFAULT REL
section .text
extern g_base, g_dir_reloc
extern print_buf, print_nl, print_hex32, print_str
extern rva_to_off
extern s_rel, s_rel_l, s_name2, s_name2_l

global dump_relocs
dump_relocs:
    push    rbx
    push    r12
    push    r13
    push    r14

    mov     eax, [g_dir_reloc]
    test    eax, eax
    jz      .done

    mov     edi, eax
    call    rva_to_off
    test    rax, rax
    jz      .done
    mov     rbx, [g_base]
    add     rbx, rax

    mov     r13d, [g_dir_reloc + 4]  ; size

    lea     rsi, [s_rel]
    mov     rdx, s_rel_l
    call    print_buf

    xor     r12, r12
.block_loop:
    cmp     r12d, r13d
    jae     .done_loop

    mov     eax, [rbx + r12]
    mov     r14d, [rbx + r12 + 4]
    test    r14d, r14d
    jz      .block_done

    lea     rsi, [s_name2]
    mov     rdx, s_name2_l
    call    print_buf
    mov     eax, [rbx + r12]
    call    print_hex32
    call    print_nl

    ; 8-byte entries after header
    lea     r15, [r12 + 8]
    mov     eax, [rbx + r12 + 4]
    mov     r13d, eax
    sub     r13d, 8
    xor     rcx, rcx
.entry_loop:
    cmp     rcx, r13
    jae     .next_block
    movzx   eax, word [rbx + r12 + 8 + rcx]
    mov     edx, eax
    and     eax, 0xfff
    shr     edx, 12
    lea     rsi, [s_name2]
    mov     rdx, s_name2_l
    call    print_buf
    mov     eax, eax
    call    print_hex32
    call    print_nl
    add     rcx, 2
    jmp     .entry_loop

.next_block:
    mov     eax, [rbx + r12 + 4]
    add     r12d, eax
    jmp     .block_loop

.block_done:
.done_loop:
    call    print_nl
.done:
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
