# validates inputs to be correct or incorrect
.data
.text
.globl validate_binary_input
.globl validate_decimal_input

# $a0 = user input binary string
# $a1 = expected integer answer
# returns $v0 = 1 on correct, 0 on incorrect, -1 on invalid
validate_binary_input:
    addi $sp, $sp, -4       # allocate space for $ra
    sw   $ra, 0($sp)

    jal binary_to_int       # $a0 is converted from binary to decimal and stored in $v0
    
    lw $ra, 0($sp)          # restore #ra
    addi $sp, $sp, 4        # deallocate space

    bltz $v0, bin_invalid       # if $v0 < 0 error has occured
    bne $v0, $a1, bin_incorrect # if user input != expected go to incorrect
    li $v0, 1                   # 1 = correct answer    
    jr $ra

    bin_incorrect:
    li $v0, 0      # 0 = incorrect answer
    jr $ra

    bin_invalid:
    li $v0, -1     # -1 = invalid answer
    jr $ra


# $a0 = user input decimal string
# $a1 = expected binary string
# returns $v0 = 1 on correct, 0 on incorrect, -1 on invalid
validate_decimal_input:
    
    addi $sp, $sp, -8       # allocate space for $ra and $a1
    sw   $ra, 0($sp)
    sw   $a1, 4($sp)        # store expected binary string

    move $t7, $a0            # $t7 = pointer to user input decimal string
    li  $t1, 0               # $t1 = total decimal value
    li  $t2, 0               # $t2 = digit seen flag

    parse_decimal_input_loop:
        lbu $t0, 0($t7)
        beq $t0, $zero, parse_decimal_input_done  # if $t0 == '\0', done
        beq $t0, 10, parse_decimal_input_done     # if $t0 == '\n', done

        li $t3, '0'
        li $t4, '9'
        blt $t0, $t3, dec_invalid       # if $t0 < '0', invalid
        bgt $t0, $t4, dec_invalid       # if $t0 > '9', invalid

        addi $t0, $t0, -48              # convert ASCII to integer
        li  $t5, 10
        mul $t6, $t1, $t5               # multiply total by 10
        addu $t6, $t6, $t0              # add digit to total
        li  $t5, 255
        bgt $t6, $t5, dec_invalid       # if $t6 > 255, invalid
        move $t1, $t6                   # update total
        li  $t2, 1                      # set digit seen flag
        addi $t7, $t7, 1                # increment pointer
        j parse_decimal_input_loop

    parse_decimal_input_done:
        beq $t2, $zero, dec_invalid     # if no digits seen, invalid
        move $t8, $t1                   # $t8 = user decimal input
        
        lw  $a0, 4($sp)                 # restore expected binary string
        jal binary_to_int               # expected decimal in $v0
        bltz $v0, dec_invalid           # if $v0 < 0 error has occured
        bne $v0, $t8, dec_incorrect     # if user input != expected go to incorrect
        li $v0, 1                       # $v0 =1 = correct answer
        
        lw   $ra, 0($sp)         
        addi $sp, $sp, 8         
        jr $ra
    
    dec_incorrect:
        li $v0, 0                # $v0 = 0 = incorrect
        lw   $ra, 0($sp)         
        addi $sp, $sp, 8         
        jr $ra

        dec_invalid:
        li $v0, -1               # $v0 = -1 = invalid answer
        lw   $ra, 0($sp)         
        addi $sp, $sp, 8         
        jr $ra