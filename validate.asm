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


# $a0 = user input decimal
# $a1 = expected binary string
# returns $v0 = 1 on correct, 0 on incorrect, -1 on invalid
validate_decimal_input:


    li  $t1, 256
    bltz $a0, dec_incorrect         # if $a0 < 0
    bge $a0, $t1, dec_incorrect     # if $a0 > 255

    addi $sp, $sp, -8       # allocate space for $ra and $a0
    sw   $ra, 0($sp)
    sw   $a0, 4($sp)
    
    move $a0, $a1           # move expected string to $a0 for conversion
    jal binary_to_int       # expected decimal in $v0
    lw  $a0, 4($sp)         # restore user input back in $a0
    
    lw  $ra, 0($sp)         # restore $ra
    addi $sp, $sp, 8        # deallocate space

    bltz $v0, dec_invalid       # if $v0 < 0 error has occured
    bne $v0, $a0, dec_incorrect # if user input != expected go to incorrect
    li $v0, 1                   # 1 = correct answer    
    jr $ra

    dec_incorrect:
    li $v0, 0      # 0 = incorrect answer
    jr $ra

    dec_invalid:
    li $v0, -1     # -1 = invalid answer
    jr $ra