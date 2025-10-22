# converts binary -> decimal and decimal -> binary
# should also validate
.data

.text

binary_to_int:
    li  $v0, 0              # accumulator
    addi $a0, $a0, -1       # pre-decrement byte pointer so that loop can increment
    li  $t1, '1'            # value used to compare ASCII value of '1'
    li  $t2, '0'            # value used to compare ASCII value of '0'
    li  $t3, 0              # tracks how many digits have been passed read

    binary_to_int_loop:
        addi $a0, $a0, 1                            # increment byte pointer
        lbu  $t0, 0($a0)                            # loads one byte (one char) from input string stored in $a0
        beq $t0, $zero, binary_to_int_done          # if $t0 == '\0' we are finished
        addi $t3, $t3, 1                            # increment digit counter
        sll $v0, $v0, 1                             # v0 *= 2
        beq $t0, $t1, binary_to_int_add_one         # jump to add '1'
        bne $t0, $t2, binary_to_int_error_char      # jump to error, since t0 is neither '1' or '0'

        j binary_to_int_loop                        # repeat loop


    binary_to_int_add_one:
        addi $v0, $v0, 1        # v0 += 1
        j   binary_to_int_loop

    binary_to_int_done:
        li  $t5, 8                                  
        bne $t3, $t5, binary_to_int_error_length  # error if # of digits != 8
        jr  $ra

    binary_to_int_error_char:
        li  $v0, -1     # v0 = -1 signifying error: invalid char in input string
        jr  $ra

    binary_to_int_error_length:
        li $v0, -2      # v0 = -2 signifying error: invalid length
        jr $ra



int_to_binary:
    # $a0 arg register will hold an integer value
    add $t0, $t0, $a0

    # output syscall
    addi $v0, 11
    syscall
    






validate_binary:

validate_int: