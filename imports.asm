BITS 64
DEFAULT REL
section .text
extern g_base, g_dir_import
extern print_buf, print_nl, print_hex32, print_str
extern rva_to_off
extern s_imp, s_imp_l, s_dll, s_dll_l, s_name2, s_name2_l, s_at, s_at_l

global dump_imports
dump_imports:
    push    rbx
    push    r12
    push    r13

    mov     eax, [g_dir_import]
    test    eax, eax
    jz      .done

    mov     edi, eax
    call    rva_to_off
    test    rax, rax
    jz      .done
    mov     rbx, [g_base]
    add     rbx, rax

    lea     rsi, [s_imp]
    mov     rdx, s_imp_l
    call    print_buf

.dll_loop:
    mov     eax, [rbx]
    test    eax, eax
    jz      .done_dll

    ; dll name RVA at +12
    mov     edi, [rbx + 12]
    call    rva_to_off
    test    rax, rax
    jz      .next_dll
    lea     rsi, [s_dll]
    mov     rdx, s_dll_l
    call    print_buf
    mov     rsi, [g_base]
    add     rsi, rax
    call    print_str
    call    print_nl

    ; thunk table (OriginalFirstThunk at +0, FirstThunk at +16)
    mov     edi, [rbx]
    call    rva_to_off
    test    rax, rax
    jz      .next_dll
    mov     r12, [g_base]
    add     r12, rax

.thunk_loop:
    mov     rax, [r12]
    test    rax, rax
    jz      .next_dll

    ; high bit set = import by ordinal
    bt      rax, 63
    jc      .by_ord
    ; by name: RVA in low 31 bits
    and     rax, 0x7fffffff
    mov     edi, eax
    call    rva_to_off
    test    rax, rax
    jz      .next_thunk
    mov     rsi, [g_base]
    add     rsi, rax
    add     rsi, 2
    lea     rsi, [s_name2]
    mov     rdx, s_name2_l
    call    print_buf
    mov     rsi, [g_base]
    add     rsi, rax
    add     rsi, 2
    call    print_str
    call    print_nl
    jmp     .next_thunk
.by_ord:
    and     rax, 0xffff
    lea     rsi, [s_name2]
    mov     rdx, s_name2_l
    call    print_buf
    lea     rsi, [s_at]
    mov     rdx, s_at_l
    call    print_buf
    mov     eax, eax
    call    print_hex32
    call    print_nl

.next_thunk:
    add     r12, 8
    jmp     .thunk_loop

.next_dll:
    add     rbx, 20
    jmp     .dll_loop

.done_dll:
    call    print_nl
.done:
    pop     r13
    pop     r12
    pop     rbx
    ret
