.data
v: .word 1
w: .word 2
x: .word 3
y: .word 4
z: .word 5

message: .asciiz "Result: "

.text

lw $t0, v
lw $t1, w
lw $t2, x
lw $t3, y
lw $t4, z

add $t5, $t0, $t1
add $t5, $t5, $t2
add $t5, $t5, $t3
add $t5, $t5, $t4

li $v0, 4
la $a0, message
syscall

move $a0, $t5
li $v0, 1
syscall
