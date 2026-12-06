.global _main
.p2align 2

_main:
    adrp x0, helMsg@PAGE
    add x0, x0, helMsg@PAGEOFF
    bl print

    adrp x0, sep@PAGE
    add x0, x0, sep@PAGEOFF
    bl print

    bl read

    adrp x0, input@PAGE
    add x0, x0, input@PAGEOFF

    bl atoi
    cbz x0, bad

    mov x20, x0
    mov x21, #0

    loop:
        add x21, x21, #1

        adrp x11, digit@PAGE
        add x11, x11, digit@PAGEOFF

        add x10, x21, #'0'
        strb w10, [x11]

        mov x0, x11
        bl print

        adrp x0, sep@PAGE
        add x0, x0, sep@PAGEOFF
        bl print

        adrp x0, msg@PAGE
        add x0, x0, msg@PAGEOFF
        bl print

        adrp x0, endl@PAGE
        add x0, x0, endl@PAGEOFF
        bl print

        subs x20, x20, #1
        b.ne loop

    b exit

atoi:
    mov x9, #0
    atoiloop:
        ldrb w10, [x0]
        cbz w10, atoidone

        cmp x10, #'0'
        b.lt atoibad

        cmp x10, #'9'
        b.gt atoibad

        sub x10, x10, #'0'

        mov x11, #10
        mul x9, x9, x11
        add x9, x10, x9
        add x0, x0, #1

        b atoiloop

    atoidone:
        mov x0, x9
        ret

    atoibad:
        mov x0, #0
        ret

print:
    mov x2, #0

    prntloop:
        ldrb w9, [x0, x2]
        cbz w9, prntdone
        add x2, x2, #1
        b prntloop

    prntdone:
        mov x1, x0
        mov x0, #1
        mov x16, #4
        svc #0x80
        ret

read:
    mov x9, #0
    adrp x10, input@PAGE
    add x10, x10, input@PAGEOFF

    readloop:
        mov x0, #0
        add x1, x10, x9
        mov x2, #1
        mov x16, #3
        svc #0x80

        cbz x0, readdone
        ldrb w11, [x10, x9]
        cmp w11, #'\n'
        b.eq readdone

        cmp x9, #127
        b.eq readloop

        add x9, x9, #1
        b readloop

    readdone:
        strb wzr, [x10, x9]
        mov x0, x9
        ret

bad:
    adrp x0, input@PAGE
    add x0, x0, input@PAGEOFF
    bl print

    adrp x0, errMsg@PAGE
    add x0, x0, errMsg@PAGEOFF
    bl print

    adrp x0, endl@PAGE
    add x0, x0, endl@PAGEOFF
    bl print

exit:
    mov x0, #0
    mov x16, #1
    svc #0x80

.data
msg: .asciz "Hello, World!"
errMsg: .asciz " is not a number or not supported right now, :("
helMsg: .asciz "Enter number"
sep: .asciz ": "
endl: .asciz "\n"
digit: .asciz "0"
input: .space 128
; numbuf: .space 18446744073709551615
