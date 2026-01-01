%ifndef ERROR_ASM
%define ERROR_ASM

%include "syscall.asm"

section .data
    ERROR_MSG_CLI_UNKNOWN_ARG db "Unknown argument was passed", 0x0A, 0
    ERROR_MSG_CLI_INVALID_PORT db "Invalid Port", 0x0A, 0

    ERROR_MSG_TCP_PORT_REQUIRED db "TCP Port is required", 0x0A, 0
    ERROR_MSG_TCP_PORT_INVALID db "Invalid TCP Port", 0x0A, 0
    ERROR_MSG_TCP_PORT_ALREADY_IN_USE db "TCP Port already in use", 0x0A, 0
    ERROR_MSG_TCP_PORT_CREATION_FAILED db "Failed to create TCP Port", 0x0A, 0
    ERROR_MSG_TCP_PORT_NOT_FOUND db "TCP Port not found", 0x0A, 0
    ERROR_MSG_TCP_PORT_ACCESS_DENIED db "Access denied to TCP Port", 0x0A, 0

    ERROR_MSG_DIRECTORY_REQUIRED db "Directory path is required", 0x0A, 0
    ERROR_MSG_FILE_TOO_LARGE db "File size exceeds the maximum allowed", 0x0A, 0

    ERROR_MSG_ALLOC_FAILED        db "Memory allocation failed", 0x0A, 0
    ERROR_MSG_ALLOC_OVERFLOW      db "Allocation size too large", 0x0A, 0

    ERROR_MSG_FS_EACCES       db "Permission denied (EACCES)", 0x0A, 0
    ERROR_MSG_FS_EFAULT       db "Bad address (EFAULT)", 0x0A, 0
    ERROR_MSG_FS_EINVAL       db "Invalid argument (EINVAL)", 0x0A, 0
    ERROR_MSG_FS_EMFILE       db "Too many open files (EMFILE)", 0x0A, 0
    ERROR_MSG_FS_ENFILE       db "Too many open files in system (ENFILE)", 0x0A, 0
    ERROR_MSG_FS_ENOENT       db "No such file or directory (ENOENT)", 0x0A, 0
    ERROR_MSG_FS_ENOTDIR      db "The specified path must be a directory. Not a directory (ENOTDIR).", 0x0A, 0
    ERROR_MSG_FS_EISDIR       db "Is a directory (EISDIR)", 0x0A, 0
    ERROR_MSG_FS_ELOOP        db "Too many symbolic links (ELOOP)", 0x0A, 0
    ERROR_MSG_FS_ENAMETOOLONG db "Filename too long (ENAMETOOLONG)", 0x0A, 0
    ERROR_MSG_FS_EROFS        db "Read-only filesystem (EROFS)", 0x0A, 0
    ERROR_MSG_FS_ENOSPC       db "No space left on device (ENOSPC)", 0x0A, 0
    ERROR_MSG_FS_EDQUOT       db "Disk quota exceeded (EDQUOT)", 0x0A, 0
    ERROR_MSG_FS_ETXTBSY      db "Text file busy (ETXTBSY)", 0x0A, 0
    ERROR_MSG_FS_ENODEV       db "No such device (ENODEV)", 0x0A, 0
    ERROR_MSG_FS_EOVERFLOW    db "File too large (EOVERFLOW)", 0x0A, 0
    ERROR_MSG_FS_ENXIO        db "No such device or address (ENXIO)", 0x0A, 0
    ERROR_MSG_FS_UNKNOWN      db "Unknown error in fs", 0x0A, 0


    ERROR_MSG_BIND_EADDRINUSE   db "Address already in use (EADDRINUSE)", 0x0A, 0
    ERROR_MSG_BIND_EADDRNOTAVAIL db "Cannot assign requested address (EADDRNOTAVAIL)", 0x0A, 0
    ERROR_MSG_BIND_EAFNOSUPPORT  db "Address family not supported by protocol (EAFNOSUPPORT)", 0x0A, 0
    ERROR_MSG_BIND_EINVAL        db "Invalid argument (EINVAL)", 0x0A, 0
    ERROR_MSG_BIND_ENOTSOCK     db "Socket operation on non-socket (ENOTSOCK)", 0x0A, 0
    ERROR_MSG_BIND_EOPNOTSUPP    db "Operation not supported (EOPNOTSUPP)", 0x0A, 0
    ERROR_MSG_BIND_EPERM         db "Operation not permitted (EPERM)", 0x0A, 0
    ERROR_MSG_BIND_UNKNOWN      db "Unknown error in socket binding", 0x0A, 0

    ERROR_MSG_LISTEN_GEN      db "Error while, listening to socket", 0x0A, 0
    ERROR_MSG_ACCEPT_GEN      db "Error while, accepting to request", 0x0A, 0



section .text

%macro show_error 1
    mov rdi, %1
    call print
%endmacro

%macro show_error_and_exit 1
    show_error %1
    mov rdi, 1
    jmp exit
%endmacro

; showq refers show error and quit

showq_err_cli_unknown_arg:
    show_error_and_exit ERROR_MSG_CLI_UNKNOWN_ARG

showq_err_dir_required:
    show_error_and_exit ERROR_MSG_DIRECTORY_REQUIRED

showq_alloc_failed:
    show_error_and_exit ERROR_MSG_ALLOC_FAILED

showq_alloc_overflow:
    show_error_and_exit ERROR_MSG_ALLOC_OVERFLOW

showq_fs_eacces:
    show_error_and_exit ERROR_MSG_FS_EACCES

showq_fs_efault:
    show_error_and_exit ERROR_MSG_FS_EFAULT

showq_fs_einval:
    show_error_and_exit ERROR_MSG_FS_EINVAL

showq_fs_emfile:
    show_error_and_exit ERROR_MSG_FS_EMFILE

showq_fs_enfile:
    show_error_and_exit ERROR_MSG_FS_ENFILE

showq_fs_enoent:
    show_error_and_exit ERROR_MSG_FS_ENOENT

showq_fs_enotdir:
    show_error_and_exit ERROR_MSG_FS_ENOTDIR

showq_fs_eisdir:
    show_error_and_exit ERROR_MSG_FS_EISDIR

showq_fs_eloop:
    show_error_and_exit ERROR_MSG_FS_ELOOP

showq_fs_enametoolong:
    show_error_and_exit ERROR_MSG_FS_ENAMETOOLONG

showq_fs_erofs:
    show_error_and_exit ERROR_MSG_FS_EROFS

showq_fs_enospc:
    show_error_and_exit ERROR_MSG_FS_ENOSPC

showq_fs_edquot:
    show_error_and_exit ERROR_MSG_FS_EDQUOT

showq_fs_etxtbsy:
    show_error_and_exit ERROR_MSG_FS_ETXTBSY

showq_fs_enodev:
    show_error_and_exit ERROR_MSG_FS_ENODEV

showq_fs_eoverflow:
    show_error_and_exit ERROR_MSG_FS_EOVERFLOW

showq_fs_enxio:
    show_error_and_exit ERROR_MSG_FS_ENXIO

showq_fs_unknown:
    show_error_and_exit ERROR_MSG_FS_UNKNOWN

showq_fs_error:
    cmp rax, OPTION_ERROR_EACCES
    je showq_fs_eacces

    cmp rax, OPTION_ERROR_EFAULT
    je showq_fs_efault

    cmp rax, OPTION_ERROR_EMFILE
    je showq_fs_emfile

    cmp rax, OPTION_ERROR_ENFILE
    je showq_fs_enfile

    cmp rax, OPTION_ERROR_ENOENT
    je showq_fs_enoent

    cmp rax, OPTION_ERROR_ENOTDIR
    je showq_fs_enotdir

    cmp rax, OPTION_ERROR_EISDIR
    je showq_fs_eisdir
    
 ;   cmp rax, OPTION_ERROR_EBADF
 ;   je showq_fs_ebadf

    cmp rax, OPTION_ERROR_ELOOP
    je showq_fs_eloop

    cmp rax, OPTION_ERROR_ENAMETOOLONG
    je showq_fs_enametoolong

    cmp rax, OPTION_ERROR_EROFS
    je showq_fs_erofs

    cmp rax, OPTION_ERROR_ETXTBSY
    je showq_fs_etxtbsy

    jmp showq_fs_unknown ; default case
 
 showq_bind_eaddrinuse:
    show_error_and_exit ERROR_MSG_BIND_EADDRINUSE

 showq_bind_eaddrnotavail:
    show_error_and_exit ERROR_MSG_BIND_EADDRNOTAVAIL

 showq_bind_eafnosupport:
    show_error_and_exit ERROR_MSG_BIND_EAFNOSUPPORT

 showq_bind_einval:
    show_error_and_exit ERROR_MSG_BIND_EINVAL

 showq_bind_enotsock:
    show_error_and_exit ERROR_MSG_BIND_ENOTSOCK

 showq_bind_eopnotsupp:
    show_error_and_exit ERROR_MSG_BIND_EOPNOTSUPP

 showq_bind_eperm:
    show_error_and_exit ERROR_MSG_BIND_EPERM

 showq_bind_unknown:
    show_error_and_exit ERROR_MSG_BIND_EPERM

 showq_bind_error:
    cmp rax, OPTION_ERROR_EADDRINUSE
    je showq_bind_eaddrinuse

    cmp rax, OPTION_ERROR_EADDRNOTAVAIL
    je showq_bind_eaddrnotavail

    cmp rax, OPTION_ERROR_EAFNOSUPPORT
    je showq_bind_eafnosupport

    cmp rax, OPTION_ERROR_EINVAL
    je showq_bind_einval

    cmp rax, OPTION_ERROR_ENOTSOCK
    je showq_bind_enotsock

    cmp rax, OPTION_ERROR_EOPNOTSUPP
    je showq_bind_eopnotsupp

    cmp rax, OPTION_ERROR_EPERM
    je showq_bind_eperm

    show_error_and_exit ERROR_MSG_BIND_UNKNOWN

showq_listen_error:
    show_error_and_exit ERROR_MSG_LISTEN_GEN
    
show_accept_error:
    show_error ERROR_MSG_ACCEPT_GEN
    ret
    
%endif

