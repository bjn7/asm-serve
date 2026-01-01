%ifndef STRING_ASM
%define STRING_ASM

section .text
add_numbers:
    add eax, ebx
    ret
; *string
strlen:
    mov rcx, 0

.loop:
    cmp byte [rdi + rcx], 0
    je .break
    inc rcx
    jmp .loop

.break:
    mov rax, rcx
    ret

; *string
uppercase:
.loop:
    mov al, [rdi]
    cmp al, 0x0
    je .break

    cmp al, 0x61
    jl .next

    cmp al, 0x7A
    jg .next

    and al, 0xDF ;~32
    mov [rdi], al

.next:
    inc rdi
    jmp .loop

.break:
    ret

; *string
lowercase:
.loop:
    mov al, [rdi]
    cmp al, 0x0
    je .break

    cmp al, 0x41
    jl .next

    cmp al, 0x5A
    jg .next

    or al, 0x20 ;32
    mov [rdi], al

.next:
    inc rdi
    jmp .loop

.break:
    ret

; *string
reverse:
    call strlen
    lea rsi, [rdi + rax - 1 ]

.loop:
    cmp rdi, rsi
    jge .break
    
    mov bl, [rdi]
    mov dl, [rsi]

    mov [rdi], dl
    mov [rsi], bl

    inc rdi
    dec rsi

    jmp .loop

.break:
    ret

%endif
