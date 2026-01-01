%ifndef FS_ASM
%define FS_ASM

%include "memory.asm"
%include "syscall.asm"
%include "path.asm"
%include "utils.asm"
%include "error.asm"

%define BASE_ACCUMULATOR_BUFFER_MANUAL_SIZE 8192;for fsgetdents
%define BASE_WRITE_BUFFER_BY_KERNEL_SIZE 5120 ; for fsgetdents
%define STAT_STRUCT_SIZE 144

%define PATH_BUFFER_SIZE 4096
%define BASE_DIRECTORY_PATH_BUFFER_SIZE 4096
%define SUBTRACTED_DIRECTORY_PATH_BUFFER_SIZE 4096


%define READ_BUFFER_SIZE 1024 ;for reading file contents, writes by kernel

section .bss
    AT_HOW resq 3
    DENTSBUFF resb 1024

    ; It was a single dir, with a filo using apath and ppath.
    ; However, later realized, that i need relative path too for hashing.
    ; Now it is held by a duct tape 👍

    ; Bascially, just gonna copy PATH into SUBTRACTED_DIRECTORY_PATH_BUFFER_SIZE,then, shift the buffer to reight by BASE_DIRECTORY_PATH, it will give relative path
    ;These all paths are gonna leak, afterusage
    PATH resb PATH_BUFFER_SIZE
    BASE_DIRECTORY_PATH resb BASE_DIRECTORY_PATH_BUFFER_SIZE
    SUBTRACTED_DIRECTORY_PATH resb SUBTRACTED_DIRECTORY_PATH_BUFFER_SIZE
    SPARE_BUFF_4096BYTE resb SUBTRACTED_DIRECTORY_PATH_BUFFER_SIZE


section .text
mov rsi, rdi
mov rdi, -100 ;AT_FDCWD
mov rax, SYS_OPENAT

;int->dfd, *->pathname, *->open_how, *->size <> rax->fd <> rax
fsopen:
    mov rax, SYS_OPENAT2
    syscall
    
    cmp rax, -1        ; error handling
    jle showq_fs_error  ; handled all fs error case by error.asm

    ret

;int->fd <> !->closes file descriptor <> rax
fsclose:
    mov rax, SYS_CLOSE
    syscall
    
    cmp rax, -1        ; error handling
    jle showq_fs_error  ; handled all fs error case by error.asm

    ret

;int->fd <> rax->number of bytes written, r14->stat buffer pointer <> rax, rbx, rdi, rsi, rdx, r14
fsfstat:
    mov rbx, rdi

    mov rdi, STAT_STRUCT_SIZE
    call allocate
    
    mov r14, rax ;pointer

    mov rdi, rbx; fd
    mov rsi, rax ; buffer pointer 
    mov rax, SYS_FSTAT

    syscall

    cmp rax, -1
    jle showq_fs_error

    ret

;int->fd, *->buf, *->count <> rax->bytes read <> rax
fsread:
    mov rax, SYS_READ
    syscall

    cmp rax, -1 ; error handling
    jle showq_fs_error ; handled all fs error case by error.asm

    ret


;<> !->opens directory at PATH with O_RDONLY|O_DIRECTORY flags <> rdi, rsi, rdx, r10, rax
fsopen_dir_d:
    mov rdi, AT_HOW
    mov qword [rdi], OPTION_O_RDONLY | OPTION_O_DIRECTORY ; flags - 20000;
    mov qword [rdi+8], 0 ; mode = 0
    mov qword [rdi+16], 0 ; resolve = 0

    mov rsi, PATH 
    mov rdi, OPTION_AT_FDCWD
    mov rdx, AT_HOW
    mov r10, 24
    call fsopen
    ret

;<> !->opens file at PATH with O_RDONLY flag <> rdi, rsi, rdx, r10, rax
fsopen_file_d:
    mov rdi, AT_HOW
    mov qword [rdi], OPTION_O_RDONLY ; flags=0;
    mov qword [rdi+8], 0 ; mode = 0
    mov qword [rdi+16], 0 ; resolve = 0

    mov rsi,PATH 
    mov rdi, OPTION_AT_FDCWD
    mov rdx, AT_HOW
    mov r10, 24
    call fsopen
    ret




;int->fd <> r15->accumulated buffer pointer, r14->buffer size <> rax, rbx, rdi, rsi, rdx, r10, r12, r13, r14, r15

; ---
; get dents and proceeds to process the files including sub dirs
; r15 => copy of original fd
; r14 =>  writer buffer
; r13 => accumulator buffer
; r10 => counter to total accumulated buffer (only meant to be used at .accumulaccumulatorator)
; rbx => loower Bit -> current loop read byte, upper 32 bit -> resize factor
; ---

fsgetdents:
    mov r15, rdi ;copy of origial fd
    xor r13, r13 ;making r13 null pointer
    xor r10, r10

    mov rbx, 1 ; resize factor for accumulator buffer, increases with leftover read
    shl rbx, 32 ; bit is shifted to upper 32, so lower bit is safe to use 

    mov r12, r10
    mov rdi, BASE_WRITE_BUFFER_BY_KERNEL_SIZE ;buffer for kernel to write directory entries
    call allocate ; overrides rax with pointer 
    mov r10, r12
    mov r14, rax ; copy to write buffer.

.prepare_syscall:
    mov rdi, r15 ;passing fd
    mov rsi, r14 ;passing buffer
    mov rdx, BASE_WRITE_BUFFER_BY_KERNEL_SIZE ;passing buffer size
    mov rax, SYS_GETDENTS64
    
    syscall ;rax is overriden here.

    cmp rax, 0
    jg .some
    je .none
    jl showq_fs_error


.none:
    ; free the writer buffer.
    mov rdi, r14
    mov rsi, BASE_WRITE_BUFFER_BY_KERNEL_SIZE
    call free

    mov r15, r13
    mov r14, r10
    ret

.some: ; will accumulate all entries
    or rbx, rax ; tracking number of bytes read and putting it into low 32 bits
    
    test r13, r13
    jne .resize_accumalator ; no need to create a buffer if already exits

; Buffer size needs to be computed at every step, 
; as there is no guarantee for previous steps to have run.
; Safe to assume no step has knowledge of previous step calculations.

.setup_new_accumulator:
    ; Here, new buffer(size) = base buffer size * Factor(rbx)
    mov rcx, rbx
    shr rcx, 32 ;Multiply factor

    mov rax, BASE_ACCUMULATOR_BUFFER_MANUAL_SIZE ; buffer to accumulate entries from kernel
    mul rcx

    mov r12, r10
    mov rdi, rax
    call allocate ;new pointer in rax
    mov r13, rax ; replace with new pointer
    mov r10, r12

    ; No resizing needed, so skip resize
    jmp .accumulator

.resize_accumalator:
    ; Here, new buffer(size) = base buffer size * Factor(rbx)
    
    mov rcx, rbx
    shr rcx, 32 ;Multiply factor

    mov rax, BASE_ACCUMULATOR_BUFFER_MANUAL_SIZE ; buffer to accumulate entries from kernel
    mul rcx
    
    mov rdx, rax ; copy to rdx
    
    mov r12, r10
    mov rdi, rax
    call allocate ;new pointer in rax
    mov r10, r12

    mov r12, rax ; copy to r12


    ; Here, previous buffer(size) = new buffer size / ( Factor(rbx) - 1 )
    mov rax, rdx ;rdx has the new buffer size, copy to rax for division
    
    ; rax already contains new buffer size
    xor rdx, rdx
    sub rcx, 1 ; decrease by 1
    div rcx ; now rax contains previous buffer size

    ; mcpy's register signature is rbx, rdi, rsi, so it messes with the rbx register
    mov r8, rbx ; Copy to r8 register
    
    ; From this point:
    ; We know the previous pointer size (stored in rax) and previous pointer (stored in r13).
    ; We know the new buffer pointer (stored in r12), but its size information is lost.

    mov rdi, r12 ; dest
    mov rsi, r13 ;soruce
    mov rdx, rax ;number of bytes to copy = previous pointer size
    call mcpy

    mov rbx, r8 ; recover rbx register

    ; At this point:
    ; The previous buffer is copied to the new resized buffer,
    ; and the previous buffer needs to be freed, 
    ; while the new buffer takes the place of the previous one.

    ; Signature of mcpy is:
    ; *->dest, *->source, int -> number of bytes to copy <> ! <> rbx, rdi, rsi, rax
    ; Since it doesn't mess with rdx, the previous pointer size is still there.

    mov rdi, rdx ; previous pointer
    mov rsi, rax ; pointer size
    call free ; free the pointer

    ; Previous buffer is freed.
    ; Now the previous pointer's place must be taken by the new pointer.
    mov r13, r12 ; now previus pointer = new pointer
   
.accumulator:
    
    ; At this point:
    ; r10 contains the number of bytes used before resizing.
    ; Low rbx contains the number of bytes written by the kernel.
    ; So, r10 => offset where new data is to be written.
    ; ebx => 0 up to ebx offset, where data needs to be copied.

    ;mcpy overrides rbx registe
    mov r8, rbx ; copy to r8 regiter

    lea rdi, [r13 + r10] ;dest(accumulator buffer)
    mov rsi, r14 ; soruce (writer buffer)
    movzx rdx, ebx
    call mcpy


    mov rbx, r8 ; recover rbx regiter

    movzx rcx, ebx
    add r10, rcx  ;update r10 with new added bytes

    shr rbx, 32  ; upper bits overrides lower bits
    inc rbx ; increase by one
    shl rbx, 32 ; Shift back to upper 32 bits

    ; Now, rbx holds the updated size factor only.
    ; The next system call will fill ebx.

    inc rbx ; increase factor by one
    jmp .prepare_syscall ; read again until nothing is left.

;*->entry buffer, int->buffer size <> !->recursively processes directory entries (files/subdirs) <> r15, r14, r13, r12, r11, r10, r9, r8, rbx, rax

;----
;r15 => contains entry pointer
;r14 => current loop, can be overridden after loop end
;r13 => 32 => size of a entry pointer, low32 => file loop counter
;r12 => accumulator buffer(file), well accumulator buffer isn't really needed, but whatever

fsentry_d :
    mov r15, rdi
    mov r13, rsi; stored size
    shl r13, 32 ; Shifted to upper 32 bits
    xor rbx, rbx ;zeroed rbx
    or r13, rbx  ;added current loop entry offset

.loop:
    mov rbx, r13 ;if upper 32 == lower 32, end of entries
    shr rbx, 32
    movzx rax, r13d

    cmp rbx, rax
    je .break

    
    lea r14, [r15+rax] ;Current entry pointer
    
    ; Store d_reclen (2 bytes) located at offset 8+8
    movzx eax, word [r14+8+8]
    mov r11d, r13d
    add r11d, eax
    
    shr r13, 32
    shl r13, 32 ;removes the lowr bit

    or r13, r11 ; fill lower bit with updated offset

    ; get d_type located at offset 8+8+2
    mov al, [r14+8+8+2]

    cmp al, OPTION_DT_DIR
    je .dir

    cmp al, OPTION_DT_REG
    je .file

    jmp .loop

.dir:
    ; Check d_name for "." and ".." to skip special directory entries
    mov ebx, [r14+8+8+2+1]
    cmp ebx, 0x0000002E
    je .loop
    cmp ebx, 0x00002E2E
    je .loop

    mov rdi,PATH
    lea rsi, [r14+8+8+2+1]
    call apath ; Append name to PATH

    call fsopen_dir_d

    pushr ;push all the registers into the stack.

    mov rdi, rax
    call fsgetdents;

    mov rdi, r15
    mov rsi, r14
    call fsentry_d;

    mov rdi, PATH
    call ppath ;pop path from PATH

    ;recover all the register from the stack.
    popr
    mov rdi, rax
    call fsclose

    jmp .loop

.file:
    mov rdi,PATH
    lea rsi, [r14+8+8+2+1]
    call apath ;append path to PATH

    call fsopen_file_d
    mov r12, rax ; copy of fd as fsfstat overrides rax
    
    mov rdi, rax ; fd
    call fsfstat ; returns stat buffer pointer in r14
    
    mov rbx, r12

    mov rdi, [r14 + 48] ;read st_size from stat struct
    add rdi, 1 ; +1 for null term
    call allocate ; mem to store file content
    mov r12, rax

    mov rdi, [r14 + 48] ;read st_size
    mov [r12+rdi], 0x0 ;null term the buffer.

    mov rdi, READ_BUFFER_SIZE ;Buffer for kernel to write into
    call allocate ; memeory to store all those file content
    
    ; After allocate, r8, r9, and r10 are free to use within the file_loop
    mov r10, rax ; r10 holds the kernel read buffer    
    mov r8, rbx ; r8 holds the file descriptor
    
    call subtract_base

    mov rdi, SUBTRACTED_DIRECTORY_PATH
    mov rsi, r12
    mov rdx, [r14 + 48]

    call hset
    mov rbx, r8 ;remover the fd

    xor r9, r9  ; accumulator offset/length

.file_loop:
    mov rdi, r8 ;fd
    mov rsi, r10 ; kernel buffer
    mov rdx, READ_BUFFER_SIZE
    call fsread

    test rax, rax
    je .file_loop_break

    ; Copy data to the accumulator buffer
    lea rdi, [r12 + r9]
    mov rsi, r10
    mov rdx, rax
    call mcpy

    ; rdx holds the number of bytes written, used to calculate the next offset
    add r9, rdx
    
    test rax, rax
    je .file_loop_break

    jmp .file_loop

.file_loop_break:
    mov rdi, r10
    mov rsi, READ_BUFFER_SIZE
    call free

    mov rdi,PATH
    call ppath ;Pop path    

    mov rdi, r8 ;close the file
    call fsclose
    
    jmp .loop

.break:
    shr r13, 32
    mov rdi, r15
    mov rsi, r13
    call free

    ret

%endif