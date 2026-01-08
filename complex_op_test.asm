section .text
global _start

extern print_f
extern prod_c_in
extern prod_c_in
extern prod_c_ext
extern add_in
extern add_ext
extern prod_in
extern prod_ext
extern c_abs_sq
extern print_c

struc Complex
    .re: resd 1
    .im: resd 1
endstruc

_start:

    ;;; 
    ; PASS
    mov dword [z1 + Complex.re], 0x00010000
    mov dword [z1 + Complex.im], 0x00020000
    push z1
    call print_c
    ;;;

    ;;;
    ; PASS
    mov dword [z2 + Complex.re], 0xFFFD0000 ; -3
    mov dword [z2 + Complex.im], 0x00040000
    push z2
    call prod_c_in
    call print_c
    ;;;

    ;;;
    ; PASS
    mov dword [z2 + Complex.re], 0xFFFD0000 ; -3
    mov dword [z2 + Complex.im], 0x00040000
    push z3
    call prod_c_ext
    call print_c
    ;;;

    ;;;
    ; PASS
    push z1
    call add_in
    call print_c
    ;;;

    push newline
    call print_f
    add esp, 4

    ;;;
    ; PASS
    mov dword [z2 + Complex.re], 0xFFFD0000 ; -3
    mov dword [z2 + Complex.im], 0x00040000
    push z2
    push z3
    call add_ext
    call print_c
    ;;;    

    ;;;
    ; PASS
    push 0x00111000 ; 17.0625
    push z3
    call prod_in
    call print_c
    ;;;

    ;;;
    ; PASS
    push 0x00111000 ; 17.0625
    push z3
    push z1
    call prod_ext
    call print_c
    ;;;

    ;;;
    ; PASS
    mov dword [z2 + Complex.re], 0xFFFD0000 ; -3
    mov dword [z2 + Complex.im], 0x00111000 ; 17.0625
    push z2
    push f1
    call c_abs_sq
    push dword [f1]
    push sqrt
    call print_f
    ;;;

    push newline
    call print_f
    add esp, 4

    add esp, 60

    mov eax, 1
    xor ebx, ebx
    int 0x80

section .bss
    z1 resb 8
    z2 resb 8
    z3 resb 8
    f1 resd 1

section .data
    newline db "--------------------------", 0x0A, 0
    sqrt db "L1²: %", 0x0A, 0