%ifndef MEMORY_ASM
%define MEMORY_ASM

%include "syscall.asm"

;int->length <> rax->pointer to allocated memory <> rdi, rsi, rdx, r10, r8, r9, rax
allocate:    
    mov rsi, rdi ; Second argument: length
        
    ;first arg
    mov rdi, 0
    
    ;3rd
    mov rdx, 0x1 | 0x2

    ;4th
    mov r10, 0x20 | 0x02
    
    ;5th
    mov r8, -1
    
    ;6th
    mov r9, 0

    mov rax, SYS_MMAP
    syscall

    cmp rax, -1
    jle showq_alloc_failed

    ret

;*->pointer, int->length <> !->releases memory mapping <> rax
free:
    mov rax, SYS_MUNMAP
    syscall
    ret

; *->dest, *->source, int->count <> !->copies bytes from source to destination <> rcx, rdi, rsi, rax
mcpy:
    mov rcx, 0

.loop:
    cmp rcx, rdx
    je .break
    mov al, byte [rsi] ;copy one byte at a time
    mov byte [rdi], al
    inc rdi
    inc rsi
    inc rcx
    jmp .loop

.break:
    ret

; *->ptr, int->byte, int->count <> !->fills memory with a specific byte <> rcx, rdi
mset:
    mov rcx, 0
.loop:
    cmp rcx, rdx
    je .break
    mov [rdi], sil ; Write the byte to memory
    inc rdi
    inc rcx
    jmp .loop

.break:
    ret
    
%endif
