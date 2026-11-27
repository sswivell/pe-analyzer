BITS 64
DEFAULT REL
section .text
extern g_base, g_dos_lfanew, g_num_sect, g_opt_size, g_image_base
extern g_entry_rva, g_dir_export, g_dir_import, g_dir_reloc
extern g_sect_off, g_is_pe32p
extern print_buf, print_nl, print_hex32, print_hex64, print_dec32, print_str
extern get_machine_name, get_machine_len
extern dump_sections, dump_imports, dump_exports, dump_relocs
extern s_hdr, s_hdr_l, s_mach, s_mach_l, s_nsect, s_nsect_l
extern s_ts, s_ts_l, s_optm, s_optm_l, s_entry, s_entry_l, s_base, s_base_l
extern s_notpe, s_notpe_l

global parse_pe
global not_pe

parse_pe:
    push    rbx
    push    r12
    push    r13
    mov     rbx, rdi
    mov     [g_base], rdi

    movzx   eax, word [rbx]
    cmp     eax, 0x5A4D
    jne     not_pe

    mov     eax, [rbx + 0x3c]
    mov     [g_dos_lfanew], eax
    mov     r12d, eax
    add     r12, rbx

    mov     eax, [r12]
    cmp     eax, 0x00004550
    jne     not_pe

    ; FILE HEADER
    lea     rsi, [s_hdr]
    mov     rdx, s_hdr_l
    call    print_buf

    movzx   edi, word [r12 + 4]
    call    get_machine_name
    lea     rsi, [s_mach]
    mov     rdx, s_mach_l
    call    print_buf
    ; print machine name
    mov     rsi, rax
    call    print_str
    call    print_nl

    mov     eax, [r12 + 8]
    lea     rsi, [s_ts]
    mov     rdx, s_ts_l
    call    print_buf
    call    print_hex32
    call    print_nl

    movzx   eax, word [r12 + 6]
    mov     [g_num_sect], ax
    lea     rsi, [s_nsect]
    mov     rdx, s_nsect_l
    call    print_buf
    movzx   eax, word [g_num_sect]
    call    print_dec32
    call    print_nl

    movzx   eax, word [r12 + 20]
    mov     [g_opt_size], ax

    ; OPTIONAL HEADER
    lea     r13, [r12 + 24]
    mov     [g_opt_off], r13
    movzx   eax, word [r13]
    cmp     eax, 0x20b
    jne     .notpe32p
    mov     byte [g_is_pe32p], 1
    jmp     .base_do
.notpe32p:
    mov     byte [g_is_pe32p], 0
.base_do:
    mov     eax, [r13]
    lea     rsi, [s_optm]
    mov     rdx, s_optm_l
    call    print_buf
    call    print_hex32
    call    print_nl

    mov     eax, [r13 + 16]
    mov     [g_entry_rva], eax
    lea     rsi, [s_entry]
    mov     rdx, s_entry_l
    call    print_buf
    mov     eax, [g_entry_rva]
    call    print_hex32
    call    print_nl

    ; image base
    cmp     byte [g_is_pe32p], 1
    jne     .ib32
    mov     rax, [r13 + 24]
    jmp     .ibdone
.ib32:
    mov     eax, [r13 + 28]
.ibdone:
    mov     [g_image_base], rax
    lea     rsi, [s_base]
    mov     rdx, s_base_l
    call    print_buf
    call    print_hex64
    call    print_nl

    ; data directories
    cmp     byte [g_is_pe32p], 1
    jne     .d32
    lea     r14, [r13 + 112]
    jmp     .dok
.d32:
    lea     r14, [r13 + 96]
.dok:
    mov     eax, [r14 + 8 * 0]
    mov     [g_dir_export], eax
    mov     eax, [r14 + 8 * 0 + 4]
    mov     [g_dir_export + 4], eax
    mov     eax, [r14 + 8 * 1]
    mov     [g_dir_import], eax
    mov     eax, [r14 + 8 * 1 + 4]
    mov     [g_dir_import + 4], eax
    mov     eax, [r14 + 8 * 5]
    mov     [g_dir_reloc], eax
    mov     eax, [r14 + 8 * 5 + 4]
    mov     [g_dir_reloc + 4], eax

    ; sections
    movzx   eax, word [g_opt_size]
    lea     rax, [r13 + rax]
    mov     [g_sect_off], rax

    call    dump_sections
    call    dump_imports
    call    dump_exports
    call    dump_relocs

    pop     r13
    pop     r12
    pop     rbx
    ret

not_pe:
    mov     rax, 1
    mov     rdi, 2
    lea     rsi, [s_notpe]
    mov     rdx, s_notpe_l
    syscall
    mov     rax, 60
    mov     rdi, 1
    syscall
