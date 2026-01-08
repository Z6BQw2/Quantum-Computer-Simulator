section .text
global prod_c_in
global prod_c_ext
global add_in
global add_ext
global prod_in
global prod_ext
global c_abs_sq
global print_c
extern print_f


struc Complex
    .re:    resd 1
    .im:    resd 1
endstruc


; Complex self, arg_2
prod_c_in:
    push ebx
    push esi
    push edi

    mov edi, [esp + 16]                 ; self
    mov esi, [esp + 20]                 ; arg_2

    ;;;
    ; self.im
    ;;;

    mov eax, [edi + Complex.re]
    mov ecx, [esi + Complex.im]

    imul ecx                           ; gauche
    shrd eax, edx, 16

    push eax                           ; pour le mul de droite

    mov eax, [edi + Complex.im]
    mov ebx, [esi + Complex.re]         

    imul ebx                           ; droit
    shrd eax, edx, 16

    pop edx

    add eax, edx

    push eax

    ;;;
    ;;;
    ;;;

    ;;;
    ; self.re
    ;;;

    mov eax, [edi + Complex.re]        ; ebx vaut toujours p.re

    imul ebx                           ; gauche
    shrd eax, edx, 16

    push eax                           ; pour le mul de droite

    mov eax, [edi + Complex.im]        ; ecx vaut toujours p.im

    imul ecx                           ; droit
    shrd eax, edx, 16

    push eax

    pop edx
    pop eax

    sub eax, edx

    ;;;
    ;;;
    ;;;

    mov [edi + Complex.re], eax
    pop eax
    mov [edi + Complex.im], eax

    pop edi
    pop esi
    pop ebx

    ret

; Complex place_holder, self, arg_2
prod_c_ext:
    push ebx
    push esi
    push edi

    mov edi, [esp + 20]                 ; self
    mov esi, [esp + 24]                ; arg_2

    ;;;
    ; self.im
    ;;;

    mov eax, [edi + Complex.re]
    mov ecx, [esi + Complex.im]

    imul ecx                           ; gauche
    shrd eax, edx, 16

    push eax                           ; pour le mul de droite

    mov eax, [edi + Complex.im]
    mov ebx, [esi + Complex.re]         

    imul ebx                           ; droit
    shrd eax, edx, 16

    pop edx

    add eax, edx

    push eax

    ;;;
    ;;;
    ;;;

    ;;;
    ; self.re
    ;;;

    mov eax, [edi + Complex.re]        ; ebx vaut toujours p.re

    imul ebx                           ; gauche
    shrd eax, edx, 16

    push eax                           ; pour le mul de droite

    mov eax, [edi + Complex.im]        ; ecx vaut toujours p.im

    imul ecx                           ; droit
    shrd eax, edx, 16

    push eax

    pop edx
    pop eax

    sub eax, edx

    ;;;
    ;;;
    ;;;

    mov edx, [esp + 20] 
    mov [edx + Complex.re], eax
    pop eax
    mov [edx + Complex.im], eax

    pop edi
    pop esi
    pop ebx

    ret

; Complex self, arg_2
add_in:
    push esi
    push edi

    mov edi, [esp + 12]                 ; self
    mov esi, [esp + 16]                 ; arg_2

    mov eax, [edi + Complex.re]
    add eax, [esi + Complex.re]
    mov [edi + Complex.re], eax

    mov eax, [edi + Complex.im]
    add eax, [esi + Complex.im]
    mov [edi + Complex.im], eax

    pop edi
    pop esi

    ret

; Complex place_holder, self, arg_2
add_ext:
    push esi
    push edi

    mov edx, [esp + 12]                  ; place_holder
    mov edi, [esp + 16]                  ; self
    mov esi, [esp + 20]                 ; arg_2

    mov eax, [edi + Complex.re]
    add eax, [esi + Complex.re]
    mov [edx + Complex.re], eax

    mov eax, [edi + Complex.im]
    add eax, [esi + Complex.im]
    mov [edx + Complex.im], eax

    pop edi
    pop esi

    ret

; Complex self, f_float arg_2
prod_in:
    push esi
    push edi

    mov edi, [esp + 12]                 ; self
    mov esi, [esp + 16]                 ; arg_2

    mov eax, [edi + Complex.re]
    imul esi
    shrd eax, edx, 16
    mov [edi + Complex.re], eax

    mov eax, [edi + Complex.im]
    imul esi
    shrd eax, edx, 16
    mov [edi + Complex.im], eax

    pop edi
    pop esi

    ret

; Complex place_holder, self, f_float arg_2
prod_ext:
    push esi
    push edi

    mov ecx, [esp + 12]                  ; place_holder
    mov edi, [esp + 16]                  ; self
    mov esi, [esp + 20]                 ; arg_2

    mov eax, [edi + Complex.re]
    imul esi
    shrd eax, edx, 16
    mov [ecx + Complex.re], eax

    mov eax, [edi + Complex.im]
    imul esi
    shrd eax, edx, 16
    mov [ecx + Complex.im], eax

    pop edi
    pop esi

    ret

; f_float place_holder, Complex self
c_abs_sq:
    push esi
    push edi

    mov edi, [esp + 12]                  ; place_holder
    mov esi, [esp + 16]                  ; self

    mov eax, [esi + Complex.re]
    imul eax
    shrd eax, edx, 16
    push eax

    mov eax, [esi + Complex.im]
    imul eax
    shrd eax, edx, 16

    pop edx
    add eax, edx
    mov [edi], eax

    pop edi
    pop esi

    ret

print_c:
    mov edx, [esp + 4]

    push dword [edx + Complex.im]
    push dword [edx + Complex.re]

    push message

    call print_f

    add esp, 12

    ret

section .data
    message db "Re: %, Im: %", 0x0A, 0