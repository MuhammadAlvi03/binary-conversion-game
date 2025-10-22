# converts binary -> decimal and decimal -> binary
# should also validate
.data

.text

binary_to_int:
    li  $v0, 0              # holds total
    addi $a0, $a0, -1
    li  $t1, '1'

    binary_to_int_loop:
        addi $a0, $a0, 1
        lb  $t0, 0($a0)         # loads one byte (one char) from input string stored in $a0
        beq $t0, $zero, binary_to_int_done  # if $t0 == '\0' we are finished
        sll $v0, $v0, 1
        beq $t0, $t1, binary_to_int_add_one # adds 1 to $v0
        j binary_to_int_loop


    binary_to_int_add_one:
        addi $v0, $v0, 1
        j binary_to_int_loop

    binary_to_int_done: 
        jr  $ra



int_to_binary:
    # $a0 arg register will hold an integer value
    add $t0, $t0, $a0

    # output syscall
    addi $v0, 11
    syscall
    






validate_binary:

validate_int: