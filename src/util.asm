BITS 64
DEFAULT REL
section .text
extern g_base, g_num_sect, g_opt_size, g_sect_off
extern print_buf, print_hex32, print_nl
extern s_vaddr, s_vaddr_l

global rva_to_off
global get_section_ptr
global get_machine_name
global get_machine_len

; rdi = RVA; returns rax = file offset (0 if not found)
rva_to_off:
    mov     rbx, [g_sect_off]
    movzx   ecx, word [g_num_sect]
.loop:
    test    ecx, ecx
    jz      .fail
    mov     eax, [rbx + 12]
    mov     edx, [rbx + 8]
    mov     r8d, edx
    cmp     edi, eax
    jb      .next
    lea     edx, [eax + r8d]
    cmp     edi, edx
    ja      .next
    sub     edi, eax
    mov     eax, [rbx + 20]
    add     eax, edi
    ret
.next:
    add     rbx, 40
    dec     ecx
    jmp     .loop
.fail:
    xor     eax, eax
    ret

; rdi = index; returns rax = section header ptr
get_section_ptr:
    mov     rax, [g_sect_off]
    imul    rdi, rdi, 40
    add     rax, rdi
    ret

; rdi = machine code; returns rax = ptr to name, rdx = length
get_machine_name:
    lea     rax, [rel m_x64]
    mov     rdx, m_x64_l
    cmp     edi, 0x8664
    je      .ret
    lea     rax, [rel m_x86]
    mov     rdx, m_x86_l
    cmp     edi, 0x14c
    je      .ret
    lea     rax, [rel m_arm]
    mov     rdx, m_arm_l
    cmp     edi, 0x1c0
    je      .ret
    lea     rax, [rel m_arm64]
    mov     rdx, m_arm64_l
    cmp     edi, 0xaa64
    je      .ret
    lea     rax, [rel m_unk]
    mov     rdx, m_unk_l
.ret:
    ret

get_machine_len:
    mov     rdx, m_unk_l
    ret

section .rodata
m_x64:    db "x86-64"
m_x64_l   equ $ - m_x64
m_x86:    db "x86"
m_x86_l   equ $ - m_x86
m_arm:    db "ARM"
m_arm_l   equ $ - m_arm
m_arm64:  db "ARM64"
m_arm64_l equ $ - m_arm64
m_unk:    db "unknown"
m_unk_l   equ $ - m_unk
