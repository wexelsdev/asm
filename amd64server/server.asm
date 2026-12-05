global _start
section .text

_start:
    mov rax, 41
    mov rdi, 2
    mov rsi, 1
    mov rdx, 0
    syscall

    mov r12, rax

    mov rax, 49
    mov rdi, r12
    mov rsi, addr
    mov rdx, 16
    syscall

    mov rax, 50
    mov rdi, r12
    mov rsi, 16
    syscall

    loop:
        mov rax, 43
        mov rdi, r12
        mov rsi, 0
        mov rdx, 0
        syscall

        mov r13, rax

        mov rax, 1
        mov rdi, r13
        mov rsi, msg
        mov rdx, msglen
        syscall

        mov rax, 3
        mov rdi, r13
        syscall

        jmp loop

section .data
msg: db "HTTP/1.0 200 OK", 13, 10, 13, 10, "Hello, World!", 10
msglen equ $ - msg
addr: dw 2
      db 0x1F, 0x90
      db 127, 0, 0, 1
      dq 0
