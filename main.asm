%define DEFAULT_PORT 500 ;int
%define MAXIMUM_ALLOWED_FILE_SIZE 1048576 ;bytes

%include "standard.asm"
%include "error.asm"
%include "cli.asm"
%include "hash.asm"
%include "path.asm"
%include "fs.asm"
%include "socket.asm"
%include "http.asm"
%include "color.asm"


section .data
    PORT dw DEFAULT_PORT; range from 0 to 65535, 16 bit unsigned

    DEBUG_MSG_SOCKET_CREATE DB "Socket created", 0x0A, 0
    
    DEBUG_MSG_ATTEMPT_BIND_SOCKET DB "Attempting to bind the socket.", 0x0A, 0    
    DEBUG_MSG_BIND_SOCKET DB "Socket has been bound to ",27, "[1m", "port 3009", 27, "[0m", " on all available interfaces.", 0x0A, 0
    
    DEBUG_MSG_ATTEMPT_LISTEN_SOCKET DB "Attempting to listen on the socket.", 0x0A, 0
    DEBUG_MSG_LISTEN DB "Socket is listening on http://localhost:3009", 0x0A, 0    
    
section .text
    global _start

;<> !->initializes server: parses args, indexes directory, binds socket, and enters accept loop <> rdi, rsi, rdx, r15, r14, rax
_start:
    ; parse command line arguments
    call args

    ;copy provided path from args into PATH buffer
    mov rdi, PATH
    mov rsi, r15
    mov rdx, r14
    call mcpy

    ;copy provided path from args into BASE_DIRECTORY_PATH buffer
    mov rdi, BASE_DIRECTORY_PATH
    mov rsi, r15
    mov rdx, r14
    call mcpy

    ;open the target directory
    mov rdi, PATH
    call fsopen_dir_d

    ;read directory entries
    mov rdi, rax
    call fsgetdents
    
    ; Process entries and index files into the hash table
    mov rdi, r15
    mov rsi, r14
    call fsentry_d

    ; initialize the network socket
    call socket
    mov r15, rax ; save socket descriptor in r15
    
    mov rdi, hyellow
    call print

    mov rdi,  DEBUG_MSG_SOCKET_CREATE
    call print

    mov rdi, DEBUG_MSG_ATTEMPT_BIND_SOCKET
    call print
    
    mov rdi, reset
    call print

    ; Bind socket to port
    mov rdi, r15
    call bind

    mov rdi, DEBUG_MSG_BIND_SOCKET
    call print

    mov rdi, hyellow
    call print
    mov rdi, DEBUG_MSG_ATTEMPT_LISTEN_SOCKET
    call print

    ; Start listening for incoming connections
    mov rdi, r15
    call listen

    mov rdi, hgreen
    call print
    mov rdi, DEBUG_MSG_LISTEN
    call print
    mov rdi,lblue
    call print
        
.loop:
    ; Accept a new client connection
    mov rdi, r15
    call accept

    ; Handle the HTTP request for the new client FD (returned in rax)
    mov rdi, rax
    call reqline_d
    
    jmp .loop

;int->error_code <> !->terminates the process via sys_exit <> rax
exit:
    mov rax, 60
    syscall
