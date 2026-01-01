%ifndef PATH_ASM
%define PATH_ASM

%include "fs.asm"

%define MAXIMUM_FILE_EXT_LENGTH 8
section .bss
    FILE_EXT resb MAXIMUM_FILE_EXT_LENGTH

section .data
    HTTP_HEADER_CONTENT_TYPE_CSS db 'text/css; charset=utf-8'
    %define HTTP_HEADER_CONTENT_TYPE_CSS_LENGTH 23

    HTTP_HEADER_CONTENT_TYPE_HTML db 'text/html; charset=utf-8'
    %define HTTP_HEADER_CONTENT_TYPE_HTML_LENGTH 24

    HTTP_HEADER_CONTENT_TYPE_PLAIN_TEXT db 'text/plain; charset=utf-8'
    %define HTTP_HEADER_CONTENT_TYPE_PLAIN_TEXT_LENGTH 25

    HTTP_HEADER_CONTENT_TYPE_JSON db 'application/json'
    %define HTTP_HEADER_CONTENT_TYPE_JSON_LENGTH 16

    HTTP_HEADER_CONTENT_TYPE_XML db 'application/xml'
    %define HTTP_HEADER_CONTENT_TYPE_XML_LENGTH 15

    HTTP_HEADER_CONTENT_TYPE_JAVASCRIPT db 'application/javascript; charset=utf-8'
    %define HTTP_HEADER_CONTENT_TYPE_JAVASCRIPT_LENGTH 37

    HTTP_HEADER_CONTENT_TYPE_OCTET_STREAM db 'application/octet-stream'
    %define HTTP_HEADER_CONTENT_TYPE_OCTET_STREAM_LENGTH 24

    HTTP_HEADER_CONTENT_TYPE_PDF db 'application/pdf'
    %define HTTP_HEADER_CONTENT_TYPE_PDF_LENGTH 15

    HTTP_HEADER_CONTENT_TYPE_PNG db 'image/png'
    %define HTTP_HEADER_CONTENT_TYPE_PNG_LENGTH 9

    HTTP_HEADER_CONTENT_TYPE_JPEG db 'image/jpeg'
    %define HTTP_HEADER_CONTENT_TYPE_JPEG_LENGTH 10

    HTTP_HEADER_CONTENT_TYPE_GIF db 'image/gif'
    %define HTTP_HEADER_CONTENT_TYPE_GIF_LENGTH 9

    HTTP_HEADER_CONTENT_TYPE_SVG db 'image/svg+xml'
    %define HTTP_HEADER_CONTENT_TYPE_SVG_LENGTH 13
    HTTP_HEADER_CONTENT_TYPE_WEBP db 'image/webp'
    %define HTTP_HEADER_CONTENT_TYPE_WEBP_LENGTH 10


    ; Escaped null terminator i.e. "\0" (e.g., "CSS\0") mentioned in the NASM docs https://www.nasm.us/doc/nasm03.html
    ; didn't work, good old manually typing the bytes.

	%define FILE_EXT_CSS 0X0000000000737363
	%define FILE_EXT_HTML 0X000000006C6D7468
	%define FILE_EXT_PLAIN_TEXT 0X0000000000747874
	%define FILE_EXT_JSON 0X000000006E6F736A
	%define FILE_EXT_XML 0X00000000006C6D78
	%define FILE_EXT_JAVASCRIPT 0X000000000000736A
	%define FILE_EXT_PDF 0X0000000000666470
	%define FILE_EXT_PNG 0X0000000000676E70
	%define FILE_EXT_JPEG 0X000000000067706A
	%define FILE_EXT_JPG 0X000000000067706A
    %define FILE_EXT_GIF 0X0000000000666967
	%define FILE_EXT_SVG 0X0000000000677673
	%define FILE_EXT_WEBP 0X0000000070626577

section .text

;<> !->calculates relative path by removing BASE_DIRECTORY_PATH from PATH <> rdi, rsi, rdx, rax
subtract_base: ;append path
    mov rdi, SPARE_BUFF_4096BYTE
    mov rsi, PATH
    mov rdx, SUBTRACTED_DIRECTORY_PATH_BUFFER_SIZE ;path and SUBTRACTED_DIRECTORY_PATH are same doesn'ttt matter
    call mcpy

    mov rdi, BASE_DIRECTORY_PATH
    call strlen

    lea rsi,  [SPARE_BUFF_4096BYTE+rax] 
    mov rdi, SUBTRACTED_DIRECTORY_PATH
    mov rdx, SUBTRACTED_DIRECTORY_PATH_BUFFER_SIZE
    call mcpy

    ret

.append: ;the pointer now points to null term
    mov byte [rdi], '/' ; add slash
    inc rdi
    jmp .loop_append_source

.loop_append_source:
    cmp byte [rsi], 0
    je .break
    mov r10b, [rsi]
    mov [rdi], r10b
    inc rsi
    inc rdi
    jmp .loop_append_source

.break:
    mov byte [rdi], 0 ; null term at the end
    ret

;*->dest, *->source <> !->appends source string to dest with a leading slash <> r10b, rdi, rsi
apath:
    cmp byte [rdi], 0
    je .append
    inc rdi
    jmp apath

.append: ;pointer now points to the null term
    mov byte [rdi], '/' ; add forward slash
    inc rdi
    jmp .loop_append_source

.loop_append_source:
    cmp byte [rsi], 0
    je .break
    mov r10b, [rsi]
    mov [rdi], r10b
    inc rsi
    inc rdi
    jmp .loop_append_source

.break:
    mov byte [rdi], 0 ; null term the end
    ret

;*->source <> !->removes the last path component <> rdi
ppath: ;pops last path
    cmp byte [rdi], 0
    je .pop
    inc rdi
    jmp ppath

.pop: ;rdi is pointing at the null term here.
    dec rdi
    cmp byte [rdi], '/'
    je .break
    mov byte [rdi], 0 ;adding zeros till '/'
    jmp .pop

.break: ; no, rdi points to '/'
    mov byte [rdi], 0 ;replace '/' by null term
    ret

;*->file_path <> rax->minetype_ptr, rcx->minetype_len <> rdi, rsi, rdx, r10
mintype: ;removed the 'e' from mimetype because why not
    mov rsi, FILE_EXT
    mov qword [rsi], 0x0
    mov rcx, MAXIMUM_FILE_EXT_LENGTH

.find_null_term:
    cmp byte [rdi], 0
    je .find_dot
    inc rdi
    jmp .find_null_term

.find_dot:
    test rcx, rcx 
    je .break  ; Dot not found within MAXIMUM_FILE_EXT_LENGTH, that extension is unsupported or missing
    cmp byte [rdi], '.'
    je .write_ext
    dec rdi
    dec rcx

    jmp .find_dot

.write_ext:
    inc rdi ; skip the dot 

.write_ext_loop:
    mov al, [rdi]
    
    cmp byte al, 0
    je .break   
     
    mov [rsi], al
    
    inc rsi
    inc rdi
    jmp .write_ext_loop

.break:
    mov rdi, FILE_EXT
    mov rsi, [rdi] ;Load extension into rsi for comparison
    
    ; manye should write a jump table instead of doing so many compressions.
    cmp rsi, FILE_EXT_HTML
    je .html
    cmp rsi, FILE_EXT_CSS
    je .css
    cmp rsi, FILE_EXT_PLAIN_TEXT
    je .plain_text
    cmp rsi, FILE_EXT_JSON
    je .json
    cmp rsi, FILE_EXT_XML
    je .xml
    cmp rsi, FILE_EXT_JAVASCRIPT
    je .javascript
    cmp rsi, FILE_EXT_PDF
    je .pdf
    cmp rsi, FILE_EXT_PNG
    je .png
    cmp rsi, FILE_EXT_JPEG
    je .jpeg
    cmp rsi, FILE_EXT_GIF
    je .gif
    cmp rsi, FILE_EXT_SVG
    je .svg
    cmp rsi, FILE_EXT_WEBP
    je .webp
    
    jmp .octet_stream ; fallback

.html:
    mov rax, HTTP_HEADER_CONTENT_TYPE_HTML
    mov rcx, HTTP_HEADER_CONTENT_TYPE_HTML_LENGTH
    ret

.css:
    mov rax, HTTP_HEADER_CONTENT_TYPE_CSS
    mov rcx, HTTP_HEADER_CONTENT_TYPE_CSS_LENGTH
    ret

.plain_text:
    mov rax, HTTP_HEADER_CONTENT_TYPE_PLAIN_TEXT
    mov rcx, HTTP_HEADER_CONTENT_TYPE_PLAIN_TEXT_LENGTH
    ret

.json:
    mov rax, HTTP_HEADER_CONTENT_TYPE_JSON
    mov rcx, HTTP_HEADER_CONTENT_TYPE_JSON_LENGTH
    ret

.xml:
    mov rax, HTTP_HEADER_CONTENT_TYPE_XML
    mov rcx, HTTP_HEADER_CONTENT_TYPE_XML_LENGTH
    ret

.javascript:
    mov rax, HTTP_HEADER_CONTENT_TYPE_JAVASCRIPT
    mov rcx, HTTP_HEADER_CONTENT_TYPE_JAVASCRIPT_LENGTH
    ret

.octet_stream:
    mov rax, HTTP_HEADER_CONTENT_TYPE_OCTET_STREAM
    mov rcx, HTTP_HEADER_CONTENT_TYPE_OCTET_STREAM_LENGTH
    ret

.pdf:
    mov rax, HTTP_HEADER_CONTENT_TYPE_PDF
    mov rcx, HTTP_HEADER_CONTENT_TYPE_PDF_LENGTH
    ret

.png:
    mov rax, HTTP_HEADER_CONTENT_TYPE_PNG
    mov rcx, HTTP_HEADER_CONTENT_TYPE_PNG_LENGTH
    ret

.jpeg:
    mov rax, HTTP_HEADER_CONTENT_TYPE_JPEG
    mov rcx, HTTP_HEADER_CONTENT_TYPE_JPEG_LENGTH
    ret

.gif:
    mov rax, HTTP_HEADER_CONTENT_TYPE_GIF
    mov rcx, HTTP_HEADER_CONTENT_TYPE_GIF_LENGTH
    ret

.svg:
    mov rax, HTTP_HEADER_CONTENT_TYPE_SVG
    mov rcx, HTTP_HEADER_CONTENT_TYPE_SVG_LENGTH
    ret

.webp:
    mov rax, HTTP_HEADER_CONTENT_TYPE_WEBP
    mov rcx, HTTP_HEADER_CONTENT_TYPE_WEBP_LENGTH
    ret

%endif