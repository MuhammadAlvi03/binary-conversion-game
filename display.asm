# displays lines of each level
.data
blank_binary: .asciiz "____ ____ |  "
blank_decimal: .asciiz " | ___\n"
level_prompt: .asciiz "Level: "
start_prompt: .asciiz "\n------------------------------\n>>> Binary Conversion Game <<<\n------------------------------\nPress Enter to start.\n"
correct_prompt: .asciiz "CORRECT!\n"
incorrect_prompt: .asciiz "INCORRECT\n"
invalid_prompt: .asciiz "INVALID\n"
game_done_prompt: .asciiz "All levels complete!\n"

.text
.globl display_level
.globl print_bin_line
.globl display_start_prompt
.globl display_correct
.globl display_incorrect
.globl display_invalid

# prints all incomplete lines for level top to bottom
display_level:
    addi $sp, $sp, -12
    sw  $ra, 0($sp)
    sw  $s2, 4($sp)
    sw  $s1, 8($sp)

    li  $v0, 4                  # print string syscall
    la  $a0, level_prompt       # $a0 = "Level: "
    syscall
    li  $v0, 1                  # print int syscall
    la  $t4, current_level      
    lw  $a0, 0($t4)             # $a0 = current level
    syscall
    li  $v0, 11                 # print char syscall
    li  $a0, 10                 # ASCII for '\n'
    syscall

    la  $t0, line_count
    lw  $s2, 0($t0)         # $s2 = line count
    li  $s1, 0              # $s1 = i = 0

    display_level_loop:
        beq $s1, $s2, display_level_done    # if i == line count, done

        move $a0, $s1                       # index in $a0 to call get_line function
        jal get_line                        # $v0 = VALUE, $v1 = MODE, $a1 = COMPLETED
        bne $a1, $zero, next_line           # if COMPLETED == 1, go to next line
        beq $v1, $zero, display_dec_to_bin  # if MODE == 0, go to dec to bin printer

        display_bin_to_dec:                 # MODE = 1, bin to dec
            move $a0, $v0                   # $a0 = $v0 = VALUE
            jal int_to_binary               # $v0 = address of string
            move $a0, $v0
            jal print_bin_line              # print binary string
            li  $v0, 4                      # print string syscall
            la  $a0, blank_decimal          # print blank
            syscall
            j next_line

        display_dec_to_bin:                 # MODE = 0, dec to bin
            move $t3, $v0                   # $t3 = VALUE
            li  $v0, 4                      # print string syscall
            la  $a0, blank_binary
            syscall
            li  $v0, 1                      # print int syscall
            move $a0, $t3
            syscall
            li $v0, 11
            li $a0, 10                      # ASCII code of '\n'
            syscall
            j next_line

        next_line:
            addi $s1, $s1, 1                # i++
            j display_level_loop

        display_level_done:
            lw  $ra, 0($sp)
            lw  $s2, 4($sp)
            lw  $s1, 8($sp)
            addi $sp, $sp, 12
            jr  $ra


# $a0 = address of binary string
# prints binary string with spaces after each bit
print_bin_line:
    addi $sp, $sp, -8
    sw  $ra, 0($sp)
    sw  $a0, 4($sp)

    li $t0, 0                           # $t0 = i

    print_bin_line_loop:    
        beq $t0, 8, print_bin_done      # if i == 8, done

        lw  $t1, 4($sp)                 # $t1 = base address of string
        addu $t2, $t1, $t0              # $t2 = address of string[i]
        lbu $t3, 0($t2)                 # $t3 = string[i]

        li  $v0, 11                     # print char syscall
        move $a0, $t3                   # $a0 = string[i]
        syscall
        
        addi $t0, $t0, 1                # i++
        beq  $t0, 4, print_space        # if i == 4, print space
        j   print_bin_line_loop

    print_space:
        li  $v0, 11                      # print char syscall
        li  $a0, 32                      # ASCII for space
        syscall
        j   print_bin_line_loop

    print_bin_done:
        lw  $ra, 0($sp)
        addi $sp, $sp, 8
        jr  $ra
    



display_start_prompt:
    li  $v0, 4
    la  $a0, start_prompt
    syscall
    jr $ra


display_correct:
    li  $v0, 4
    la  $a0, correct_prompt
    syscall
    jr $ra


display_incorrect:
    li  $v0, 4
    la  $a0, incorrect_prompt
    syscall
    jr $ra

display_invalid:
    li  $v0, 4
    la  $a0, invalid_prompt
    syscall
    jr $ra

display_game_done:
    li  $v0, 4
    la  $a0, game_done_prompt
    syscall
    jr $ra

# example level display
# Level: 3
# ____ ____ | 225
# 1011 0001 | ___
# ____ ____ | 23
# 1111 1001 | ___        