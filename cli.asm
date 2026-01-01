%ifndef CLI_ASM
%define CLI_ASM
%include "syscall.asm"

;section .data
    ; args_jump_table dq showq_err_dir_required, args.parse_file, showq_err_cli_unknown_arg, args.parse_port
    
section .text

;<> !->extracts directory path passed <> rdi, rcx, r15, r14
args:
    push rbp
    mov rbp, rsp
    mov rdi, [rbp+16] ; getting argc
    ;cmp rdi, 4
    ;jg showq_err_cli_unknown_arg

    xor rcx, rcx ;counts number of bytes in dir

    cmp rdi, 2
    jl showq_err_dir_required
    je .parse_path
    jg showq_err_cli_unknown_arg

    ; sub rdi, 1 ; normalizing index
    ; shl rdi, 3 ; multiply by 2^3=8 byte, calculating the pointer offset for the jump
    ; add rdi, args_jump_table
    ; jmp [rdi];

.parse_path:
    mov rdi, [rbp+32] ; Getting argv[1] pointer -> path of the directory.
                      ; The second pointer, located 32 bytes from the bottom of the stack,
                      ; represents a directory (including the path of the executable itself).
.loop:
    cmp byte [rdi], 0x0 ;look for null term
    je .hash_slash
    inc rdi
    inc rcx
    jmp .loop

.hash_slash:       
    cmp byte [rdi-1], "/" ; look for forward slash
    jne .break

.normalize:
    mov byte [rdi-1], 0x0 ;remove forward slash

.break:
    mov r15, [rbp+32]
    mov r14, rcx
    pop rbp
    ret
    
%endif