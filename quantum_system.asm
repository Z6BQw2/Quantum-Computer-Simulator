section .text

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

struc Quantumystem
    .num_qbit: resd 1
    .state_vector_size: resd 1
    .state_vector: resd 1
endStruc

; int N -> Qbit* state_vector
create_state_vector:
    push ebx

    mov cl, [esp + 8]

    mov edx, 8                                     ; 2^3 pour complexe octet
    shl edx, cl                                    ; 2^N pour taille vecteur

    mov eax, 45
    mov ebx, 0
    int 0x80

    mov ecx, eax
    mov ebx, eax
    add ebx, edx

    mov eax, 45
    int 0x80

    mov dword [ecx + Complex.re], 0x00010000       ; sys_brk ini à 0, donc ||.|| = 1

    mov eax, ecx

    pop ebx

    ret

; int N, Qbit* state_vector, int q_bit_concerné, Complex** gate
apply_gate:
    push ebx
    push edi
    push esi

    mov esi, [esp + 20]                 ; state_vector
    mov ecx, [esp + 24]                 ; q_bit_concerné
    mov ebx, [esp + 28]                 ; gate
    
    mov eax, [esp + 16]                 ; N
    mov edx, 1
    mov cl, al
    shl edx, cl                         ; 2**N
    mov [limit_loop], edx

    mov eax, 0                          ; Compteur états traversés/Etat actuel
    
    mov ecx, [esp + 24]                 ; q_bit_concerné
    mov edx, 1
    shl edx, cl                         ; Masque delta_{i == q_bit_concerné}
    mov [current_mask], edx

loop:
    mov edx, [current_mask]             ; Récup masque
    test eax, edx
    jnz skip                            ; (q_bit_concerné == 1) ?? skip : apply
    
    lea edi, [esi + eax*8]              ; edi = &alpha (state_vector[i])

    ; déterminer la paire
    ; récupérer alpha = state_vector[q_bit_concerné], beta = state_vector[pair]
    ; appliquer la porte sur la paire (donc porte * (alpha beta))

    ;;;;; a_00 * alpha && a_10 * alpha
    push eax

    push edi                            ; alpha
    push ebx                            ; a_00
    push temp_output_1
    call prod_c_ext                     ; a_00 * alpha

    add esp, 12

    lea ecx, [ebx + 16]                 ; Calcul adresse a_10
    
    push edi                            ; alpha
    push ecx                            ; a_10
    push temp_output_2
    call prod_c_ext                     ; a_10 * alpha

    add esp, 12

    pop eax
    ;;;;;

    mov edx, eax                        ; i
    xor edx, [current_mask]             ; j = i ^ mask
    lea edi, [esi + edx*8]              ; edi = &beta (state_vector[j])

    ;;;;; a_01 * beta && a_11 * beta
    push eax
    
    lea ecx, [ebx + 8]                  ; adresse a_01

    push edi                            ; beta
    push ecx                            ; a_01
    push temp_output_3
    call prod_c_ext                     ; a_01 * beta

    add esp, 12

    lea ecx, [ebx + 24]                 ; adresse a_11
    
    push edi                            ; beta
    push ecx                            ; a_11
    push temp_output_4
    call prod_c_ext                     ; a_11 * beta

    add esp, 12

    pop eax
    ;;;;;

    ;;; Calcul des sommes (Nouvelles amplitudes)
    
    push eax
    push temp_output_3
    push temp_output_1                  ; temp_output_1 va recevoir le résultat
    call add_in
    add esp, 8
    pop eax

    push eax
    push temp_output_4
    push temp_output_2                  ; temp_output_2 va recevoir le résultat
    call add_in
    add esp, 8
    pop eax
    
    ;;;

    lea edi, [esi + eax*8]              ; &alpha
    
    mov edx, [temp_output_1]            ; Partie Réelle
    mov [edi], edx
    mov edx, [temp_output_1 + 4]        ; Partie Imaginaire
    mov [edi + 4], edx

    mov ecx, eax
    xor ecx, [current_mask]
    lea edi, [esi + ecx*8]              ; &beta

    mov edx, [temp_output_2]            ; Partie Réelle
    mov [edi], edx
    mov edx, [temp_output_2 + 4]        ; Partie Imaginaire
    mov [edi + 4], edx   

skip:
    inc eax
    cmp eax, [limit_loop]
    jl loop

.end:
    pop esi
    pop edi
    pop ebx

    ret

section .bss
    limit_loop   resd 1
    current_mask resd 1
    
    temp_output_1 resb 8
    temp_output_2 resb 8
    temp_output_3 resb 8
    temp_output_4 resb 8

; This function implements the application of arbitrary Single-Qubit Gates 
; (2x2 matrices) to a target qubit within an N-qubit system using entangled pairs without constructing the full 
; matrix (unlike the .py, for ex.).
; To achieve a Universal Quantum Simulator, only a CNOT gate is missing (cf Barenco et al.)
; Since the core architectural complexity (Q15.16 arithmetic, manual memory 
; management, bitwise pair identification, gate application's logic) is done, and that a full version 
; (albeit using a suboptimal algorithm compared to the new version above)
; is available in q_operations.py, the implementation of the CNOT was ignored as it would not teach me anything 
; I haven't already learned during this project.
; I prefer focusing on my new projet over chasing a 100% functional simulator that nobody will use anyway.