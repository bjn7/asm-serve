; --------------------------------------------------
; THIS IS *NOT* A GENERIC HASH TABLE.
; IT IS DESIGNED ONLY TO STORE A FILE NAME AND 
; POINTERS TO THE START AND FILE BYTE
; 
; This implementation does not handle hash collisions.
; ----------------------------------------------------

%define HASH_TABLE_SIZE 1000


section .bss
	FILE_HASH_TABLE resq HASH_TABLE_SIZE*2  ; key = pointer_start, file_byte

section .text

; googled hashing functions and found https://en.wikipedia.org/wiki/List_of_hash_functions
; ctrl+f(search), type 64bit and found Fowler–Noll–Vo hash functions
; https://en.wikipedia.org/wiki/Fowler%E2%80%93Noll%E2%80%93Vo_hash_function
; That is the story behind this magic number lol.

;*->string <> rax->hash value <> rbx, rdi, rax, rdx
hash:
	mov rax, 0xCBF29CE484222325 ;FNV1a offset basis

.loop:
    movzx rbx, byte [rdi]
    test rbx, rbx ;look for null term
    je .break ; if null term break;
	xor rax, rbx
	mov rdx, 0x100000001b3
	mul rdx ;FNV1a prime number
    inc rdi
    jmp .loop

.break:
	mov rbx, HASH_TABLE_SIZE
	xor rdx, rdx
	div rbx
	mov rax, rdx ; return the remainder as the hash index
	ret

;*->string_key, *->start_pointer, int->file_bytes <> !->stores pointers in hash table <> rbx, rdi, rax, rdx, rcx
hset:
	mov rcx, rdx ; rdx will be overridden by the hash function, so copy it before calling
	call hash ; hash index is returned in rax
 	mov [FILE_HASH_TABLE+rax*8], rsi ; start pointer
	mov [FILE_HASH_TABLE+rax*8+8], rcx ; total file byte
	ret

;*->string_key <> r12->start_pointer, r14->file_bytes <> rbx, rdi, rax, rdx, r12, r14
hget:
	call hash
	mov r12, [FILE_HASH_TABLE+rax*8] ;start pointer
	mov r14, [FILE_HASH_TABLE+rax*8+8] ;size
	ret