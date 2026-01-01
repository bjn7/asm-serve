%ifndef STANDARD_ASM
%define STANDARD_ASM

%include "string.asm"
%include "syscall.asm"

section .text

; *string <> ! -> prints given string in stdout <> rdi, rsi, rdx, rax
print:
    call strlen ;get the string length (doesn't override rdi)
    
    mov rsi, rdi ;move string buffer pointer to arg2 for syscall
    mov rdi, OPTION_STDOUT
    mov rdx, rax
    mov rax, SYS_WRITE
    syscall

    ret

; * -> buffer to write into, int -> no. of char to write <> ! -> invokes stdin <> rdi, rsi, rdx, rax
input:
    mov rdx, rsi
    mov rsi, rdi
    mov rdi, OPTION_STDIN
    mov rax, SYS_READ ;read
    syscall
    
    ret

; *string <> ! -> prints given string in stderr <> rdi, rsi, rdx, rax
error:
    call strlen ;get the string length (doesn't override rdi)
    
    mov rsi, rdi ;move string buffer pointer to arg2 for syscall
    mov rdi, 2 ;stderr
    mov rdx, rax
    mov rax, SYS_WRITE ;write
    syscall

    ret
%endif
