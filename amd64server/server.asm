default rel
global _start
section .text

_start:
    mov rdi, 1
    mov rsi, msg
    call print

    mov rax, 41
    mov rdi, 2
    mov rsi, 1
    mov rdx, 0
    syscall

    mov r12, rax

    mov rax, 54
    mov rdi, r12
    mov rsi, 1
    mov rdx, 2
    mov r10, one
    mov r8, 4
    syscall

    mov rax, 49
    mov rdi, r12
    mov rsi, addr
    mov rdx, 16
    syscall
    test rax, rax
    js fail

    mov rax, 50
    mov rdi, r12
    mov rsi, 16
    syscall

    myloop:
        mov dword [clilen], 16
        mov rax, 43
        mov rdi, r12
        mov rsi, cli
        mov rdx, clilen
        syscall
        test rax, rax
        js myloop
        mov r13, rax

        mov r13, rax

        mov rax, 0
        mov rdi, r13
        mov rsi, buf
        mov rdx, 4095
        syscall

        test rax, rax
        jle phnxcli
        mov byte [buf + rax], 0
        mov rdi, buf
        mov rsi, needle
        call find

        cmp rax, 0
        je direct

        add rax, 11
        mov rdi, rax
        mov rsi, out
        mov rdx, stops
        call copyline
        mov byte [out + rax], 10
        mov byte [out + rax + 1], 0
        jmp send

direct:
    mov r14, 0

    movzx rdi, byte [cli + 4]
    lea rsi, [out + r14]
    call itoa
    add r14, rax
    mov byte [out + r14], '.'
    add r14, 1

    movzx rdi, byte [cli + 5]
    lea rsi, [out + r14]
    call itoa
    add r14, rax
    mov byte [out + r14], '.'
    add r14, 1

    movzx rdi, byte [cli + 6]
    lea rsi, [out + r14]
    call itoa
    add r14, rax
    mov byte [out + r14], '.'
    add r14, 1

    movzx rdi, byte [cli + 7]
    lea rsi, [out + r14]
    call itoa
    add r14, rax
    mov byte [out + r14], 10
    add r14, 1
    mov byte [out + r14], 0

send:
    mov rdi, r13
    mov rsi, webhdr
    call print

    mov rdi, r13
    mov rsi, out
    call print

phnxcli:
    mov rax, 3
    mov rdi, r13
    syscall
    jmp myloop

print:
    mov rdx, 0
    .loop:
        cmp byte [rsi + rdx], 0
        je .done

        add rdx, 1
        jmp .loop
    .done:
        mov rax, 1
        syscall
        ret

fail:
    neg rax
    mov rdi, rax
    call exit

exit:
    mov rax, 60
    syscall

copyline:
    mov rcx, 0
    .loop:
        mov al, byte [rdi + rcx]
        cmp al, 0
        je .done

        mov r8, 0
    .check:
        mov r9b, byte [rdx + r8]
        cmp r9b, 0
        je .store

        cmp al, r9b
        je .done

        add r8, 1
        jmp .check
    .store:
        mov byte [rsi + rcx], al
        add rcx, 1
        jmp .loop
    .done:
        mov byte [rsi + rcx], 0
        mov rax, rcx
        ret

find:
    mov r8, 0
    .outer:
        cmp byte [rdi + r8], 0
        je .notfound
        mov r9, 0
        lea r10, [rdi + r8]
    .inner:
        mov al, byte [rsi + r9]
        cmp al, 0
        je .found

        cmp al, byte [r10 + r9]
        jne .next

        add r9, 1
        jmp .inner
    .next:
        add r8, 1
        jmp .outer
    .found:
        lea rax, [rdi + r8]
        ret
    .notfound:
        mov rax, 0
        ret

itoa:
    mov rax, rdi
    mov r8, 10
    mov rcx, 0
    .digits:
        mov rdx, 0
        div r8
        push rdx
        add rcx, 1
        cmp rax, 0
        jne .digits

        mov r9, 0
    .write:
        pop rax
        add al, '0'
        mov [rsi + r9], al
        add r9, 1
        cmp r9, rcx
        jne .write

        mov byte [rsi + r9], 0
        mov rax, r9
        ret

section .data
    one: dd 1
    stops: db 13, 10, 0
    needle: db "X-Real-Ip: ", 0
    msg: db "Hello, World!", 10, 0
    webhdr: db "HTTP/1.0 200 OK", 13, 10, 13, 10, 0
    addr: dw 2
          db 0x1F, 0x90
          db 0, 0, 0, 0
          dq 0

section .bss
    cli: resb 16
    clilen: resd 1
    out: resb 64
    buf: resb 4096
