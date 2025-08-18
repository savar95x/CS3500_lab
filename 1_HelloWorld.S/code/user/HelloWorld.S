.section .text
.global	main
main:
        li a0, 1
        la a1, hello
        li a2, 33
        li a7, 16
        ecall

        li a7, 2
        ecall

.section .data
hello: .ascii "Hello EE22B142! Welcome to CS3500"
