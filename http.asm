%ifndef HTTP_ASM
%define HTTP_ASM

section .data
    HTTP_HEADER_NOT_ALLOWED db 'HTTP/1.1 405 Method Not Allowed', 0x0D, 0x0A
    %define HTTP_HEADER_NOT_ALLOWED_LENGTH 33

    HTTP_HEADER_OK db 'HTTP/1.1 200 Ok', 0x0D, 0x0A
    %define HTTP_HEADER_OK_LENGTH 17

    HTTP_HEADER_NOT_FOUND db 'HTTP/1.1 404 Not Found', 0x0D, 0x0A
    %define HTTP_HEADER_NOT_FOUND_LENGTH 24

    HTTP_HEADER_CONTENT_TYPE_KEY db 'Content-Type: '
    %define HTTP_HEADER_CONTENT_TYPE_KEY_LENGTH 14

    HTTP_HEADER_CONNECTION_CLOSE db 'Connection: close', 0X0D, 0X0A
    %define HTTP_HEADER_CONNECTION_CLOSE_LENGTH 19

    CRLF db 0x0D, 0x0A

    DEBUG_MSG_SERVE DB "Request served ", 0    

    CRLFT db 0X0D, 0X0A, 0X00

section .text

;int->fd, *->buffer pointer, *->size
%macro write 3  ;Well, nothing is stoing this this call from writing less bytes than the send buffer Hopefully, it sends everything, which is in most of the case.
    mov rdi, %1 ;fd
    mov rsi, %2 ;pointer
    mov rdx,  %3 ;length
    
    mov r10,0
    mov r8,0
    mov r9,0 

    mov rax, SYS_SENDTO
    syscall

    cmp rax, 0
    jle .close
%endmacro

section .text

; ----------------------------------------------------------------------------
; There is an active feature: if someone connects using raw TCP and does not send anything (meaning a valid HTTP request), it will block other normal clients until that malicious client disconnects.
; ----------------------------------------------------------------------------

;r13 -> rd
;r12 -> accumulate reqline


;int->fd <> !->parses HTTP request line, finds file in hash table, and sends response <> r12, r13, r14, rdi, rsi, rdx, rcx, rax
reqline_d:
    mov r13, rdi
    mov r12, SPARE_BUFF_4096BYTE ;accumulate reqline
    xor r14, r14

.read_loop:
    cmp r14, MAXIMUM_ALLOWED_CHARACTER_LENGTH_IN_REQ_LINE ;There is a way to bypass this limit, but since, allowed length is lower than the actual buffer it should be fine
    je .close
    
    mov rdi, r13
    mov rsi,  PATH ;let’s use that memory that is no longer used.
    mov rdx,  MAXIMUM_ALLOWED_CHARACTER_LENGTH_IN_REQ_LINE
    mov r10, 0
    mov r8, 0
    mov r14, 0
    mov rax, SYS_RECVFROM
    syscall

    cmp rax, 0
    jle .close

    xor rcx, rcx

.look_cr:  ;ignore lf, cr dentoes the end.
    cmp rcx, rax ; processed all the buffer that was in PATH
    je .copy_path_and_jmp_to_read
    
    cmp byte [rsi], 0x0D ;look for cr
    je .end_of_reqline ;found cr

    inc rsi ;increment pointer
    inc rcx ;increment no. of buffer read

    jmp .look_cr

.copy_path_and_jmp_to_read:
    lea rdi, [SPARE_BUFF_4096BYTE+r14]
    mov rsi, PATH
    mov rdx, rcx
    call mcpy

    add r14, rdx
    jmp  .read_loop

.end_of_reqline:
    lea rdi, [SPARE_BUFF_4096BYTE+r14]
    mov rsi, PATH
    mov rdx, rcx
    call mcpy

    add r14, rdx

    mov edi, "GET "
    mov rsi, SPARE_BUFF_4096BYTE
    ; If the first 4 bytes aren't "GET ", it is an unsupported protocol.
    cmp [rsi], edi
    jne .not_allowed

    ; Leftover structure: /(path) protocol version\r    
    lea rdi, [rel SPARE_BUFF_4096BYTE+4] ;skip "GET "
    mov rsi, BASE_DIRECTORY_PATH ;Using unused memory to store the captured path
    
.capture_path:
    mov dl, [rdi]

    cmp dl, 0x20; Look for space character
    je .send  ; caputred->/(path)

    mov [rsi], dl

    inc rdi
    inc rsi

    jmp .capture_path

.send:
    mov byte [rsi], 0x0 ;null term the captured path
    mov rdi, BASE_DIRECTORY_PATH
    cmp word [rdi], 0x002F ;Check if path is just "/"
    jne .send_data


.normalize:
    mov rbx, 0x682e7865646e692f ; "/index.h"
    mov [rdi], rbx
    mov rbx, 0x006c6d74 ; "tml\0"
    mov [rdi+8], rbx; Full string: "/index.html"

.send_data:
    call hget
    test r12, r12
    je .not_found

    ;Send status line
    write r13, HTTP_HEADER_OK, HTTP_HEADER_OK_LENGTH

    write r13, HTTP_HEADER_CONTENT_TYPE_KEY, HTTP_HEADER_CONTENT_TYPE_KEY_LENGTH

    ; Figures out mine type, should have cached this in the map.
    mov rdi, BASE_DIRECTORY_PATH
    call mintype

    ; Send Content-Type value (mimetype)
    write r13, rax, rcx

    ; Line break after header
    write r13, CRLF, 2
    
    ; Send Connection: close
    write r13, HTTP_HEADER_CONNECTION_CLOSE, HTTP_HEADER_CONNECTION_CLOSE_LENGTH

    ; End of headers line break
    write r13, CRLF, 2

    ; Send actual file content
    write r13, r12, r14

.close:
    mov rdi, r13
    ; Program will crash if fsclose fails.
    call fsclose
    
    mov rdi, DEBUG_MSG_SERVE
    call print
    mov rdi, BASE_DIRECTORY_PATH
    call print
    mov rdi, CRLFT
    call print

    ret


.not_found:
    mov rdi, BASE_DIRECTORY_PATH
    ; Override BASE_DIRECTORY_PATH with "/404.html"
    ; Last time \0 didn't work as expected, and a bit skeptical it will not work.
    ; Doing raw is more predictable: 0x6d74682e3430342f => "/404.htm"

    mov rbx, 0x6d74682e3430342f
    mov [rdi], rbx
    mov word [rdi+8], 0x006c ; "l\0"
    call hget ;look for 404.html

    ;show custom 404 error
    ;send 404
    write r13, HTTP_HEADER_NOT_FOUND, HTTP_HEADER_NOT_FOUND_LENGTH
    write r13, HTTP_HEADER_CONNECTION_CLOSE, HTTP_HEADER_CONNECTION_CLOSE_LENGTH
    write r13, HTTP_HEADER_CONTENT_TYPE_KEY, HTTP_HEADER_CONTENT_TYPE_KEY_LENGTH
    write r13, HTTP_HEADER_CONTENT_TYPE_HTML, HTTP_HEADER_CONTENT_TYPE_HTML_LENGTH
    
    ; CRLF to end headers
    write r13, CRLF, 2
    write r13, CRLF, 2

    test r12, r12
    je .close

    ; Send custom 404 page content if found 
    write r13, r12, r14

    jmp .close

.not_allowed:
    write r13, HTTP_HEADER_NOT_ALLOWED, HTTP_HEADER_NOT_ALLOWED_LENGTH
    write r13, HTTP_HEADER_CONNECTION_CLOSE, HTTP_HEADER_CONNECTION_CLOSE_LENGTH
    write r13, CRLF, 2
    jmp .close

%endif