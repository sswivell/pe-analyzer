BITS 64
DEFAULT REL
section .rodata
global s_usage, s_usage_l
global s_usage2, s_usage2_l
global s_err, s_err_l
global s_notpe, s_notpe_l
global s_nofile, s_nofile_l
global s_nomem, s_nomem_l
global s_hdr, s_hdr_l
global s_mach, s_mach_l
global s_nsect, s_nsect_l
global s_ts, s_ts_l
global s_optm, s_optm_l
global s_entry, s_entry_l
global s_base, s_base_l
global s_sec, s_sec_l
global s_vaddr, s_vaddr_l
global s_vsz, s_vsz_l
global s_rsz, s_rsz_l
global s_raw, s_raw_l
global s_chars, s_chars_l
global s_imp, s_imp_l
global s_exp, s_exp_l
global s_rel, s_rel_l
global s_dll, s_dll_l
global s_name2, s_name2_l
global s_at, s_at_l
global s_nl, s_nl_l

s_usage:  db "usage: pe-analyzer <file.exe>", 10
s_usage_l equ $ - s_usage
s_usage2: db "by swivel (@emptyworth on discord)", 10
s_usage2_l equ $ - s_usage2
s_err:    db "error: ", 0
s_err_l   equ $ - s_err
s_notpe:  db "not a PE file", 10
s_notpe_l equ $ - s_notpe
s_nofile: db "cannot open", 10
s_nofile_l equ $ - s_nofile
s_nomem:  db "cannot mmap", 10
s_nomem_l equ $ - s_nomem
s_hdr:    db "== PE Header ==", 10
s_hdr_l   equ $ - s_hdr
s_mach:   db "  machine:      0x"
s_mach_l  equ $ - s_mach
s_nsect:  db "  sections:     "
s_nsect_l equ $ - s_nsect
s_ts:     db "  timestamp:    0x"
s_ts_l    equ $ - s_ts
s_optm:   db "  opt magic:    0x"
s_optm_l  equ $ - s_optm
s_entry:  db "  entry RVA:    0x"
s_entry_l equ $ - s_entry
s_base:   db "  image base:   0x"
s_base_l  equ $ - s_base
s_sec:    db "== Sections ==", 10
s_sec_l   equ $ - s_sec
s_vaddr:  db "  VA=0x"
s_vaddr_l equ $ - s_vaddr
s_vsz:    db "  VSZ=0x"
s_vsz_l   equ $ - s_vsz
s_rsz:    db "  RSZ=0x"
s_rsz_l   equ $ - s_rsz
s_raw:    db "  RAW=0x"
s_raw_l   equ $ - s_raw
s_chars:  db "  CH=0x"
s_chars_l equ $ - s_chars
s_imp:    db "== Imports ==", 10
s_imp_l   equ $ - s_imp
s_exp:    db "== Exports ==", 10
s_exp_l   equ $ - s_exp
s_rel:    db "== Relocations ==", 10
s_rel_l   equ $ - s_rel
s_dll:    db "  dll: "
s_dll_l   equ $ - s_dll
s_name2:  db "    "
s_name2_l equ $ - s_name2
s_at:     db " @ "
s_at_l    equ $ - s_at
s_nl:     db 10
s_nl_l    equ $ - s_nl

section .bss
global g_base, g_size, g_dos_lfanew, g_num_sect, g_opt_size
global g_image_base, g_entry_rva, g_dir_export, g_dir_import, g_dir_reloc
global g_fileptr, g_sect_off, g_opt_off, g_is_pe32p
global g_outbuf
g_base:       resq 1
g_size:       resq 1
g_dos_lfanew: resd 1
g_num_sect:   resw 1
g_opt_size:   resw 1
g_image_base: resq 1
g_entry_rva:  resd 1
g_dir_export: resq 1
g_dir_import: resq 1
g_dir_reloc:  resq 1
g_fileptr:    resq 1
g_sect_off:   resq 1
g_opt_off:    resq 1
g_is_pe32p:   resb 1
g_outbuf:     resb 256
