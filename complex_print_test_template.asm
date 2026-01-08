section .text
global _start

extern print_f
extern prod_c_in

struc Complex
    .re: resd 1
    .im: resd 1
endstruc

_start:
    mov dword [z1 + Complex.re], 0x00010000
    mov dword [z1 + Complex.im], 0x00010000

    mov dword [z2 + Complex.re], 0x00010000
    mov dword [z2 + Complex.im], 0x00010000

    push dword [z1 + Complex.im]
    push dword [z1 + Complex.re]
    push z2
    push z1

    call prod_c_in

    add esp, 8

    push dword [z1 + Complex.im]
    push dword [z1 + Complex.re]

    push message

    call print_f

    add esp, 20

    mov eax, 1
    xor ebx, ebx
    int 0x80

section .bss
    z1 resb 8
    z2 resb 8

section .data
    message db "Après: Re: %, Im: %, Avant: Re: %, Im: %", 0x0A, 0