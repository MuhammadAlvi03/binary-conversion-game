# converts and validates:  binary -> decimal and decimal -> binary

.data
int_to_binary_buffer:   .space 9    # reserves 9 bytes of space for binary string

.text
.globl binary_to_int
.globl int_to_binary

# $a0 = binary string
# validates and converts binary string in $a0 to an integer value
# returns integer value in $v0
# returns -1 on input character error
# returns -2 on input length error
binary_to_int:
    li   $v0, 0              # accumulator
    addi $a0, $a0, -1        # pre-decrement byte pointer so that loop can increment
    li   $t1, '1'            # ASCII value of '1'
    li   $t2, '0'            # ASCII value of '0'
    li   $t4, 10             # ASCII value of '\n'
    li   $t3, 0              # tracks how many digits have been read

    binary_to_int_loop:
        addi $a0, $a0, 1                             # increment byte pointer
        lbu  $t0, 0($a0)                             # loads one byte (one char) from input string stored in $a0
        beq  $t0, $zero, binary_to_int_done          # if $t0 == '\0' done
        beq $t0, $t4, binary_to_int_done             # if $t0 == '\n' done
        addi $t3, $t3, 1                             # increment digit counter
        sll  $v0, $v0, 1                             # v0 *= 2

        beq  $t0, $t1, binary_to_int_add_one         # jump to add '1'
        bne  $t0, $t2, binary_to_int_error_char      # jump to error, since t0 is neither '1' or '0'
        j binary_to_int_loop                         # repeat loop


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


# $a0 = integer
# validates and converts integer (0-255) in $a0 to an 8-bit binary string
# returns binary string address in $v0
# returns -1 on error
int_to_binary:
    bltz $a0, int_to_binary_error        # if $a0 < 0, go to error
    li   $t0, 256
    bge  $a0, $t0, int_to_binary_error    # if $a0 >= 256, go to error


    la   $t1, int_to_binary_buffer     # $t1 is used as an index to write to memory
    li   $t2, 7                        # $t2 is used as an index to read, starting at 7 (MSB) and ending at 0 (LSB)
    

    int_to_binary_loop:
        srlv $t4, $a0, $t2              # shift target bit to LSB and store in $t4
        andi $t4, $t4, 1                # isolate bit
        addi $t4, $t4, '0'              # make $t4 '0' or '1' since we either add 0 or 1 to ASCII value of '0'
        sb   $t4, 0($t1)                # store $t4 at index $t1
        addi $t1, $t1, 1                # increment write index
        addi $t2, $t2, -1               # decrement read index

        bgez $t2, int_to_binary_loop    # if $t2 >= 0, loop again
        sb   $zero, 0($t1)              # write null terminator to last index
        la   $v0, int_to_binary_buffer  # $v0 = pointer to string
        jr   $ra

    int_to_binary_error:
        li $v0, -1      # v0 = -1 signifying error: out of bounds
        jr $ra