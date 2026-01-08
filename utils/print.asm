section .text
global print_f

print_f:
    push ebp
    push ebx
    push esi
    push edi

    mov esi, [esp + 20] ; Pointeur Chaîne
    lea edi, [esp + 24] ; Pointeur Premier Argument
    
_loop:
    cmp byte [esi], 0
    je _end
    cmp byte [esi], '%'
    je pre_arg
    
    mov eax, 4
    mov ebx, 1
    mov ecx, esi
    mov edx, 1
    int 0x80
    
    inc esi
    jmp _loop

_end:
    pop edi
    pop esi
    pop ebx
    pop ebp
    ret

pre_arg:
    mov eax, [edi]      ; Charge l'argument
    add edi, 4          ; Passe au suivant
    inc esi             ; Saute le '%'
    
    bt eax, 31          ; Test bit de signe
    jnc .positive
    
    ; Cas Négatif
    push eax            ; Sauvegarde EAX
    push '-'
    mov eax, 4
    mov ebx, 1
    mov ecx, esp
    mov edx, 1
    int 0x80
    pop eax             ; Nettoie le '-'
    pop eax             ; Restaure EAX
    
    neg eax             ; Devient positif pour l'affichage

.positive:   
    push eax            ; Sauvegarde pour la partie décimale

_arg:
    shr eax, 16         ; Partie Entière
    mov ebx, 10
    xor ecx, ecx

boucle_itoa:
    xor edx, edx
    div ebx
    add edx, '0'
    push edx
    inc ecx
    cmp eax, 0
    jne boucle_itoa

    mov ebp, ecx

boucle_affichage:
    cmp ebp, 0
    je fin_partie_entiere
    
    mov ecx, esp
    mov edx, 1
    mov ebx, 1
    mov eax, 4
    int 0x80
    
    pop eax
    dec ebp
    jmp boucle_affichage

fin_partie_entiere:
    push '.'
    mov ecx, esp
    mov ebx, 1
    mov edx, 1
    mov eax, 4
    int 0x80
    pop eax

partie_decimale:
    pop eax             ; Récupère le nombre original (positif)
    and eax, 0xFFFF     ; Garde la fraction
    
    mov ebp, 5          ; Précision
    
.loop_dec:
    mov ebx, 10 
    mul ebx
    
    mov edx, eax
    shr edx, 16
    
    add edx, '0'
    push edx
    
    push eax            ; Sauvegarde le reste
    
    mov ecx, esp
    add ecx, 4
    
    mov ebx, 1
    mov eax, 4
    mov edx, 1
    int 0x80
    
    pop eax
    pop edx
    
    and eax, 0xFFFF
    dec ebp
    cmp ebp, 0
    jne .loop_dec

    jmp _loop           ; Retour à la boucle principale