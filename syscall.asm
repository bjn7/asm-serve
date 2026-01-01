%ifndef SYSCALL_ASM
%define SYSCALL_ASM


; --------------------------------------------------
;
; Syscall numbers and few partial options
; Linux x86-64
; Took quite a bit fo time to write this whole thing
;
; ---------------------------------------------------

%define SYS_READ 0
%define OPTION_STDIN  0   ; Standard input
%define OPTION_STDOUT 1   ; Standard output
%define OPTION_STDERR 2   ; Standard error

%define SYS_WRITE 1
%define SYS_OPEN 2
%define SYS_CLOSE 3
%define SYS_STAT 4
%define SYS_FSTAT 5
%define SYS_LSTAT 6
%define SYS_POLL 7
%define SYS_LSEEK 8
%define SYS_MMAP 9
%define SYS_MPROTECT 10
%define SYS_MUNMAP 11
%define SYS_BRK 12
%define SYS_RT_SIGACTION 13
%define SYS_RT_SIGPROCMASK 14
%define SYS_RT_SIGRETURN 15
%define SYS_IOCTL 16
%define SYS_PREAD64 17
%define SYS_PWRITE64 18
%define SYS_READV 19
%define SYS_WRITEV 20
%define SYS_ACCESS 21
%define SYS_PIPE 22
%define SYS_SELECT 23
%define SYS_SCHED_YIELD 24
%define SYS_MREMAP 25
%define SYS_MSYNC 26
%define SYS_MINCORE 27
%define SYS_MADVISE 28
%define SYS_SHMGET 29
%define SYS_SHMAT 30
%define SYS_SHMCTL 31
%define SYS_DUP 32
%define SYS_DUP2 33
%define SYS_PAUSE 34
%define SYS_NANOSLEEP 35
%define SYS_GETITIMER 36
%define SYS_ALARM 37
%define SYS_SETITIMER 38
%define SYS_GETPID 39
%define SYS_SENDFILE 40
%define SYS_SOCKET 41
%define SYS_CONNECT 42
%define SYS_ACCEPT 43
%define SYS_SENDTO 44
%define SYS_RECVFROM 45
%define SYS_SENDMSG 46
%define SYS_RECVMSG 47
%define SYS_SHUTDOWN 48
%define SYS_BIND 49
%define SYS_LISTEN 50
%define SYS_GETSOCKNAME 51
%define SYS_GETPEERNAME 52
%define SYS_SOCKETPAIR 53
%define SYS_SETSOCKOPT 54
%define SYS_GETSOCKOPT 55
%define SYS_CLONE 56
%define SYS_FORK 57
%define SYS_VFORK 58
%define SYS_EXECVE 59
%define SYS_EXIT 60
%define SYS_WAIT4 61
%define SYS_KILL 62
%define SYS_UNAME 63
%define SYS_SEMGET 64
%define SYS_SEMOP 65
%define SYS_SEMCTL 66
%define SYS_SHMDT 67
%define SYS_MSGGET 68
%define SYS_MSGSND 69
%define SYS_MSGRCV 70
%define SYS_MSGCTL 71
%define SYS_FCNTL 72
%define SYS_FLOCK 73
%define SYS_FSYNC 74
%define SYS_FDATASYNC 75
%define SYS_TRUNCATE 76
%define SYS_FTRUNCATE 77
%define SYS_GETDENTS 78
%define SYS_GETCWD 79
%define SYS_CHDIR 80
%define SYS_FCHDIR 81
%define SYS_RENAME 82
%define SYS_MKDIR 83
%define SYS_RMDIR 84
%define SYS_CREAT 85
%define SYS_LINK 86
%define SYS_UNLINK 87
%define SYS_SYMLINK 88
%define SYS_READLINK 89
%define SYS_CHMOD 90
%define SYS_FCHMOD 91
%define SYS_CHOWN 92
%define SYS_FCHOWN 93
%define SYS_LCHOWN 94
%define SYS_UMASK 95
%define SYS_GETTIMEOFDAY 96
%define SYS_GETRLIMIT 97
%define SYS_GETRUSAGE 98
%define SYS_SYSINFO 99
%define SYS_TIMES 100
%define SYS_PTRACE 101
%define SYS_GETUID 102
%define SYS_SYSLOG 103
%define SYS_GETGID 104
%define SYS_SETUID 105
%define SYS_SETGID 106
%define SYS_GETEUID 107
%define SYS_GETEGID 108
%define SYS_SETPGID 109
%define SYS_GETPPID 110
%define SYS_GETPGRP 111
%define SYS_SETSID 112
%define SYS_SETREUID 113
%define SYS_SETREGID 114
%define SYS_GETGROUPS 115
%define SYS_SETGROUPS 116
%define SYS_SETRESUID 117
%define SYS_GETRESUID 118
%define SYS_SETRESGID 119
%define SYS_GETRESGID 120
%define SYS_GETPGID 121
%define SYS_SETFSUID 122
%define SYS_SETFSGID 123
%define SYS_GETSID 124
%define SYS_CAPGET 125
%define SYS_CAPSET 126
%define SYS_RT_SIGPENDING 127
%define SYS_RT_SIGTIMEDWAIT 128
%define SYS_RT_SIGQUEUEINFO 129
%define SYS_RT_SIGSUSPEND 130
%define SYS_SIGALTSTACK 131
%define SYS_UTIME 132
%define SYS_MKNOD 133
%define SYS_USELIB 134
%define SYS_PERSONALITY 135
%define SYS_USTAT 136
%define SYS_STATFS 137
%define SYS_FSTATFS 138
%define SYS_SYSFS 139
%define SYS_GETPRIORITY 140
%define SYS_SETPRIORITY 141
%define SYS_SCHED_SETPARAM 142
%define SYS_SCHED_GETPARAM 143
%define SYS_SCHED_SETSCHEDULER 144
%define SYS_SCHED_GETSCHEDULER 145
%define SYS_SCHED_GET_PRIORITY_MAX 146
%define SYS_SCHED_GET_PRIORITY_MIN 147
%define SYS_SCHED_RR_GET_INTERVAL 148
%define SYS_MLOCK 149
%define SYS_MUNLOCK 150
%define SYS_MLOCKALL 151
%define SYS_MUNLOCKALL 152
%define SYS_VHANGUP 153
%define SYS_MODIFY_LDT 154
%define SYS_PIVOT_ROOT 155
%define SYS_SYSCTL 156
%define SYS_PRCTL 157
%define SYS_ARCH_PRCTL 158
%define SYS_ADJTIMEX 159
%define SYS_SETRLIMIT 160
%define SYS_CHROOT 161
%define SYS_SYNC 162
%define SYS_ACCT 163
%define SYS_SETTIMEOFDAY 164
%define SYS_MOUNT 165
%define SYS_UMOUNT2 166
%define SYS_SWAPON 167
%define SYS_SWAPOFF 168
%define SYS_REBOOT 169
%define SYS_SETHOSTNAME 170
%define SYS_SETDOMAINNAME 171
%define SYS_IOPL 172
%define SYS_IOPERM 173
%define SYS_CREATE_MODULE 174
%define SYS_INIT_MODULE 175
%define SYS_DELETE_MODULE 176
%define SYS_GET_KERNEL_SYMS 177
%define SYS_QUERY_MODULE 178
%define SYS_QUOTACTL 179
%define SYS_NFSSERVCTL 180
%define SYS_GETPMSG 181
%define SYS_PUTPMSG 182
%define SYS_AFS_SYSCALL 183
%define SYS_TUXCALL 184
%define SYS_SECURITY 185
%define SYS_GETTID 186
%define SYS_READAHEAD 187
%define SYS_SETXATTR 188
%define SYS_LSETXATTR 189
%define SYS_FSETXATTR 190
%define SYS_GETXATTR 191
%define SYS_LGETXATTR 192
%define SYS_FGETXATTR 193
%define SYS_LISTXATTR 194
%define SYS_LLISTXATTR 195
%define SYS_FLISTXATTR 196
%define SYS_REMOVEXATTR 197
%define SYS_LREMOVEXATTR 198
%define SYS_FREMOVEXATTR 199
%define SYS_TKILL 200
%define SYS_TIME 201
%define SYS_FUTEX 202
%define SYS_SCHED_SETAFFINITY 203
%define SYS_SCHED_GETAFFINITY 204
%define SYS_SET_THREAD_AREA 205
%define SYS_IO_SETUP 206
%define SYS_IO_DESTROY 207
%define SYS_IO_GETEVENTS 208
%define SYS_IO_SUBMIT 209
%define SYS_IO_CANCEL 210
%define SYS_GET_THREAD_AREA 211
%define SYS_LOOKUP_DCOOKIE 212
%define SYS_EPOLL_CREATE 213
%define SYS_EPOLL_CTL_OLD 214
%define SYS_EPOLL_WAIT_OLD 215
%define SYS_REMAP_FILE_PAGES 216
%define SYS_GETDENTS64 217
%define SYS_SET_TID_ADDRESS 218
%define SYS_RESTART_SYSCALL 219
%define SYS_SEMTIMEDOP 220
%define SYS_FADVISE64 221
%define SYS_TIMER_CREATE 222
%define SYS_TIMER_SETTIME 223
%define SYS_TIMER_GETTIME 224
%define SYS_TIMER_GETOVERRUN 225
%define SYS_TIMER_DELETE 226
%define SYS_CLOCK_SETTIME 227
%define SYS_CLOCK_GETTIME 228
%define SYS_CLOCK_GETRES 229
%define SYS_CLOCK_NANOSLEEP 230
%define SYS_EXIT_GROUP 231
%define SYS_EPOLL_WAIT 232
%define SYS_EPOLL_CTL 233
%define SYS_TGKILL 234
%define SYS_UTIMES 235
%define SYS_VSERVER 236
%define SYS_MBIND 237
%define SYS_SET_MEMPOLICY 238
%define SYS_GET_MEMPOLICY 239
%define SYS_MQ_OPEN 240
%define SYS_MQ_UNLINK 241
%define SYS_MQ_TIMEDSEND 242
%define SYS_MQ_TIMEDRECEIVE 243
%define SYS_MQ_NOTIFY 244
%define SYS_MQ_GETSETATTR 245
%define SYS_KEXEC_LOAD 246
%define SYS_WAITID 247
%define SYS_ADD_KEY 248
%define SYS_REQUEST_KEY 249
%define SYS_KEYCTL 250
%define SYS_IOPRIO_SET 251
%define SYS_IOPRIO_GET 252
%define SYS_INOTIFY_INIT 253
%define SYS_INOTIFY_ADD_WATCH 254
%define SYS_INOTIFY_RM_WATCH 255
%define SYS_MIGRATE_PAGES 256
%define SYS_OPENAT 257
%define SYS_MKDIRAT 258
%define SYS_MKNODAT 259
%define SYS_FCHOWNAT 260
%define SYS_FUTIMESAT 261
%define SYS_NEWFSTATAT 262
%define SYS_UNLINKAT 263
%define SYS_RENAMEAT 264
%define SYS_LINKAT 265
%define SYS_SYMLINKAT 266
%define SYS_READLINKAT 267
%define SYS_FCHMODAT 268
%define SYS_FACCESSAT 269
%define SYS_PSELECT6 270
%define SYS_PPOLL 271
%define SYS_UNSHARE 272
%define SYS_SET_ROBUST_LIST 273
%define SYS_GET_ROBUST_LIST 274
%define SYS_SPLICE 275
%define SYS_TEE 276
%define SYS_SYNC_FILE_RANGE 277
%define SYS_VMSPLICE 278
%define SYS_MOVE_PAGES 279
%define SYS_UTIMENSAT 280
%define SYS_EPOLL_PWAIT 281
%define SYS_SIGNALFD 282
%define SYS_TIMERFD_CREATE 283
%define SYS_EVENTFD 284
%define SYS_FALLOCATE 285
%define SYS_TIMERFD_SETTIME 286
%define SYS_TIMERFD_GETTIME 287
%define SYS_ACCEPT4 288
%define SYS_SIGNALFD4 289
%define SYS_EVENTFD2 290
%define SYS_EPOLL_CREATE1 291
%define SYS_DUP3 292
%define SYS_PIPE2 293
%define SYS_INOTIFY_INIT1 294
%define SYS_PREADV 295
%define SYS_PWRITEV 296
%define SYS_RT_TGSIGQUEUEINFO 297
%define SYS_PERF_EVENT_OPEN 298
%define SYS_RECVMMSG 299
%define SYS_FANOTIFY_INIT 300
%define SYS_FANOTIFY_MARK 301
%define SYS_PRLIMIT64 302
%define SYS_NAME_TO_HANDLE_AT 303
%define SYS_OPEN_BY_HANDLE_AT 304
%define SYS_CLOCK_ADJTIME 305
%define SYS_SYNCFS 306
%define SYS_SENDMMSG 307
%define SYS_SETNS 308
%define SYS_GETCPU 309
%define SYS_PROCESS_VM_READV 310
%define SYS_PROCESS_VM_WRITEV 311
%define SYS_KCMP 312
%define SYS_FINIT_MODULE 313
%define SYS_SCHED_SETATTR 314
%define SYS_SCHED_GETATTR 315
%define SYS_RENAMEAT2 316
%define SYS_SECCOMP 317
%define SYS_GETRANDOM 318
%define SYS_MEMFD_CREATE 319
%define SYS_KEXEC_FILE_LOAD 320
%define SYS_BPF 321
%define SYS_EXECVEAT 322
%define SYS_USERFAULTFD 323
%define SYS_MEMBARRIER 324
%define SYS_MLOCK2 325
%define SYS_COPY_FILE_RANGE 326
%define SYS_PREADV2 327
%define SYS_PWRITEV2 328
%define SYS_PKEY_MPROTECT 329
%define SYS_PKEY_ALLOC 330
%define SYS_PKEY_FREE 331
%define SYS_STATX 332
%define SYS_IO_PGETEVENTS 333
%define SYS_RSEQ 334
%define SYS_URETPROBE 335
%define SYS_PIDFD_SEND_SIGNAL 424
%define SYS_IO_URING_SETUP 425
%define SYS_IO_URING_ENTER 426
%define SYS_IO_URING_REGISTER 427
%define SYS_OPEN_TREE 428
%define SYS_MOVE_MOUNT 429
%define SYS_FSOPEN 430
%define SYS_FSCONFIG 431
%define SYS_FSMOUNT 432
%define SYS_FSPICK 433
%define SYS_PIDFD_OPEN 434
%define SYS_CLONE3 435
%define SYS_CLOSE_RANGE 436
%define SYS_OPENAT2 437
%define SYS_PIDFD_GETFD 438
%define SYS_FACCESSAT2 439
%define SYS_PROCESS_MADVISE 440
%define SYS_EPOLL_PWAIT2 441
%define SYS_MOUNT_SETATTR 442
%define SYS_QUOTACTL_FD 443
%define SYS_LANDLOCK_CREATE_RULESET 444
%define SYS_LANDLOCK_ADD_RULE 445
%define SYS_LANDLOCK_RESTRICT_SELF 446
%define SYS_MEMFD_SECRET 447
%define SYS_PROCESS_MRELEASE 448
%define SYS_FUTEX_WAITV 449
%define SYS_SET_MEMPOLICY_HOME_NODE 450
%define SYS_CACHESTAT 451
%define SYS_FCHMODAT2 452
%define SYS_MAP_SHADOW_STACK 453
%define SYS_FUTEX_WAKE 454
%define SYS_FUTEX_WAIT 455
%define SYS_FUTEX_REQUEUE 456
%define SYS_STATMOUNT 457
%define SYS_LISTMOUNT 458
%define SYS_LSM_GET_SELF_ATTR 459
%define SYS_LSM_SET_SELF_ATTR 460
%define SYS_LSM_LIST_MODULES 461
%define SYS_MSEAL 462
%define SYS_SETXATTRAT 463
%define SYS_GETXATTRAT 464
%define SYS_LISTXATTRAT 465
%define SYS_REMOVE_XATTRAT 466
%define SYS_OPEN_TREE_ATTR 467


;fs
%define OPTION_O_RDONLY     0x0          ; Read-only access
%define OPTION_O_WRONLY     0x1          ; Write-only access
%define OPTION_O_RDWR       0x2          ; Read and write access
%define OPTION_O_CREAT      0x40         ; Create the file if it doesn't exist
%define OPTION_O_EXCL       0x80         ; Fail if file exists when using O_CREAT
%define OPTION_O_NOCTTY     0x100        ; Don't make the file a controlling terminal
%define OPTION_O_TRUNC      0x200        ; Truncate file to zero length on open
%define OPTION_O_APPEND     0x400        ; Open file in append mode
%define OPTION_O_NONBLOCK   0x800        ; Non-blocking mode
%define OPTION_O_SYNC       0x101000       ; Data and metadata synchronization (flush both)
%define OPTION_O_NOFOLLOW   0x20000      ; Don't follow symlinks
%define OPTION_O_DIRECTORY  0x10000     ; Open file only if it is a directory

; https://github.com/torvalds/linux/blob/master/include/uapi/linux/fcntl.h

%define OPTION_AT_FDCWD         -100          ; Current working directory (AT_FDCWD)
%define OPTION_AT_SYMLINK_NOFOLLOW  0x100    ; Don't follow symlinks (openat(), fstatat())
%define OPTION_AT_REMOVEDIR      0x200       ; Remove directory (unlinkat())
%define OPTION_AT_EMPTY_PATH     0x1000      ; Use empty path (unlinkat())
%define OPTION_AT_EACCESS        0x2000      ; Check permissions using effective UID/GID (accessat())


%define OPTION_SUCCESS       0x0          ; Success: rax = 0 (successful syscall, e.g., unlinkat() successful)
%define OPTION_SUCCESS_FD    0x1          ; Success: rax = positive integer (file descriptor, e.g., openat() success)

%define OPTION_ERROR_ENOENT  -0x2         ; Error: No such file or directory (ENOENT)
%define OPTION_ERROR_EIO  -0x5       ; Error: Input/output error (EIO)
%define OPTION_ERROR_EACCES  -0x13        ; Error: Permission denied (EACCES)
%define OPTION_ERROR_EBADF   -0x9         ; Error: Bad file descriptor (EBADF)
%define OPTION_ERROR_EPERM   -0x1         ; Error: Operation not permitted (EPERM)
%define OPTION_ERROR_EISDIR  -0x15        ; Error: Is a directory (EISDIR)
%define OPTION_ERROR_EBUSY   -0x10        ; Error: Resource is busy (EBUSY)
%define OPTION_ERROR_EINVAL  -0x16        ; Error: Invalid argument (EINVAL)
%define OPTION_ERROR_EEXIST  -0x11        ; Error: File exists (EEXIST)
%define OPTION_ERROR_EFAULT  -0xE        ; Error: Bad address (EFAULT)
%define OPTION_ERROR_ENOMEM  -0xC       ; Error: Out of memory (ENOMEM)
%define OPTION_ERROR_EAGAIN  -0xB       ; Error: Resource temporarily unavailable (EAGAIN)
%define OPTION_ERROR_EMFILE  -0x18   ; Error: Too many open files (EMFILE)
%define OPTION_ERROR_ENFILE  -0x19   ; Error: Too many open files in system (ENFILE)
%define OPTION_ERROR_ENOTDIR -0x14    ; Error: Not a directory (ENOTDIR)
%define OPTION_ERROR_ELOOP   -0x28   ; Error: Too many symbolic links (ELOOP)
%define OPTION_ERROR_ENAMETOOLONG -0xF4 ; Error: Filename too long (ENAMETOOLONG)
%define OPTION_ERROR_EROFS   -0x7    ; Error: Read-only filesystem (EROFS)
%define OPTION_ERROR_ENOSPC  -0x28   ; Error: No space left on device (ENOSPC)
%define OPTION_ERROR_EDQUOT  -0x6    ; Error: Disk quota exceeded (EDQUOT)
%define OPTION_ERROR_ETXTBSY -0x20   ; Error: Text file busy (ETXTBSY)
%define OPTION_ERROR_ENODEV  -0x13   ; Error: No such device (ENODEV)
%define OPTION_ERROR_EOVERFLOW -0x24 ; Error: File too large (EOVERFLOW)
%define OPTION_ERROR_ENXIO   -0x6    ; Error: No such device or address (ENXIO)


%define OPTION_DT_UNKNOWN  0x00   ; Unknown file type
%define OPTION_DT_FIFO 0x01   ; Named pipe (FIFO)
%define OPTION_DT_CHR 0x02   ; Character device
%define OPTION_DT_DIR 0x04   ; Directory
%define OPTION_DT_BLK 0x06   ; Block device
%define OPTION_DT_REG 0x08   ; Regular file
%define OPTION_DT_LNK 0x0A   ; Symbolic link
%define OPTION_DT_SOCK 0x0C  ; Socket

%define OPTION_ERROR_EAFNOSUPPORT -0x64  ; Error: Address family not supported (EAFNOSUPPORT)
%define OPTION_ERROR_ENOBUFS     -0x7f   ; Error: No buffer space available (ENOBUFS)
%define OPTION_ERROR_EPROTONOSUPPORT -0x6f ; Error: Protocol not supported (EPROTONOSUPPORT)


%define OPTION_AF_INET   0x2   ; Address family: IPv4 (AF_INET)
%define OPTION_AF_INET6  0xa  ; Address family: IPv6 (AF_INET6)

%define OPTION_SOCK_STREAM        0x1          ; Socket type: Reliable, connection-oriented (SOCK_STREAM)
%define OPTION_SOCK_DGRAM         0x2          ; Socket type: Connectionless, unreliable (SOCK_DGRAM)
%define OPTION_SOCK_SEQPACKET     0x5          ; Socket type: Reliable, connection-oriented, fixed-size packets (SOCK_SEQPACKET)
%define OPTION_SOCK_RAW           0x3          ; Socket type: Raw protocol access (SOCK_RAW)
%define OPTION_SOCK_RDM           0x4          ; Socket type: Reliable datagram (SOCK_RDM)
%define OPTION_SOCK_PACKET        0x12         ; Socket type: Obsolete packet type (SOCK_PACKET)
%define OPTION_SOCK_NONBLOCK      0x4000       ; Non-blocking I/O (SOCK_NONBLOCK)
%define OPTION_SOCK_CLOEXEC       0x8000       ; Close-on-exec flag (SOCK_CLOEXEC)
%define OPTION_SO_KEEPALIVE       0x8          ; Keep connection alive (SO_KEEPALIVE)
%define OPTION_SO_RCVBUF          0x1002       ; Receive buffer size (SO_RCVBUF)
%define OPTION_SO_RCVBUF          0x1002       ; Receive buffer size (SO_RCVBUF)
%define OPTION_SO_RCVBUF          0x1002       ; Receive buffer size (SO_RCVBUF)

%define OPTION_IPPROTO_TCP 0x06

%define OPTION_ERROR_EADDRINUSE   -98  ; Error: Address already in use (EADDRINUSE)
%define OPTION_ERROR_EADDRNOTAVAIL -0x20 ; Error: Cannot assign requested address (EADDRNOTAVAIL)
%define OPTION_ERROR_EAFNOSUPPORT  -0xA  ; Error: Address family not supported by protocol (EAFNOSUPPORT)
%define OPTION_ERROR_EINVAL        -0x16 ; Error: Invalid argument (EINVAL)
%define OPTION_ERROR_ENOTSOCK     -0x8  ; Error: Socket operation on non-socket (ENOTSOCK)
%define OPTION_ERROR_EOPNOTSUPP    -0x6  ; Error: Operation not supported (EOPNOTSUPP)
%define OPTION_ERROR_EPERM         -0x1  ; Error: Operation not permitted (EPERM)


%endif