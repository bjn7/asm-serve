%ifndef CODE_ASM
%define CODE_ASM
section .data
    hyellow db 27, "[93m", 0
    lblue db 27, "[36m", 0
    hgreen db 27, "[92m", 0
    hpurple db 27, "[95m", 0
    reset db 27, "[0m", 0  ; ANSI code to reset color
%endif