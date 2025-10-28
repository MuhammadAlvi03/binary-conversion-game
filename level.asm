# creates the lines for a level
.data
# line table needs fields for: line value, completed, mode
.eqv VALUE_OFFSET, 0        # decimal value of line
.eqv MODE_OFFSET, 4         # 0 = decimal -> binary, 1 = binary -> decimal
.eqv COMPLETED_OFFSET, 8    # 0 = incomplete, 1 = complete
.eqv LINE_SIZE, 12
.eqv MAX_LINES, 10

.align 2                  # ensures word alignment
line_table: .space 120    # table used to store lines for levels
line_count: .word 0
line_remaining: .word 0
current_level: .word 0

.globl line_table
.globl line_count
.globl line_remaining
.globl current_level

.text
.globl generate_level
.globl get_line
.globl get_current_index
.globl set_line_complete
.globl check_level_complete

# generates a table of lines for the current level
# $a0 = current level
generate_level:
    addi $sp, $sp, -4
    sw  $ra, 0($sp)                 

    move $t1, $a0                   # $t1 = current level
    la  $t2, current_level              
    sw  $t1, 0($t2)                 # update current_level
    la  $t2, line_count                
    sw  $t1, 0($t2)                 # update line_count
    la  $t2, line_remaining
    sw  $t1, 0($t2)                 # update line_remaining



    li  $t0, 0                      # $t0 = i
    gen_level_loop:
        beq $t0, $t1, gen_level_done        # if i == level, done

        jal generate_int
        move $t6, $v0                       # $t6 = VALUE (0-255)
        jal generate_int
        andi $t7, $v0, 1                    # MODE = (0 or 1)

        la  $t2, line_table                 # $t2 = ptr to base address of line_table
        li  $t5, LINE_SIZE                  # $t5 = line size (12)
        mul $t3, $t0, $t5                   # $t3 = i * 12 (offset)
        addu $t4, $t2, $t3                  # $t4 = ptr to line_table[i]


        sw  $t6, VALUE_OFFSET($t4)          # line[i].VALUE = $t6
        sw  $t7, MODE_OFFSET($t4)           # line[i].MODE = $t7
        sw  $zero, COMPLETED_OFFSET($t4)    # line[i].COMPLETED = 0

        addi $t0, $t0, 1                    # i++
        j gen_level_loop
    
    gen_level_done:
        lw  $ra, 0($sp)    
        addi $sp, $sp, 4
        jr $ra


# gets line attributes from a given index
# $a0 = index
# returns:
# $v0 = VALUE
# $v1 = MODE
# $a1 = COMPLETED
get_line:
    la  $t0, line_table
    li  $t1, LINE_SIZE          # $t1 = LINE_SIZE = 12
    mul $t2, $a0, $t1           # $t2 = offset = i * LINE_SIZE
    addu $t3, $t0, $t2          # $t3 = ptr to line[i]

    lw  $v0, VALUE_OFFSET($t3)  # $v0 = VALUE
    lw  $v1, MODE_OFFSET($t3)  # $v1 = MODE
    lw  $a1, COMPLETED_OFFSET($t3)  # $a1 = COMPLETED

    jr $ra

# gets the index of the current line that user is solving
# returns index in $v0
# returns -1 if all lines are solved
get_current_index:
    la  $t0, line_remaining
    lw  $t1, 0($t0)                 # $t1 = lines remaining
    addi $v0, $t1, -1               # index = remaining - 1
    
    jr $ra


set_line_complete:
    addi $sp, $sp, -4
    sw  $ra, 0($sp)

    jal get_current_index
    bltz $v0, set_complete_done     # if index < 0, go to done
    move $t0, $v0                   # $t0 = index
    
    
    la $t1, line_table      
    li $t2, LINE_SIZE
    mul $t3, $t0, $t2
    addu $t4, $t1, $t3              # $t4 = ptr to line[i]

    li  $t5, 1
    sw  $t5, COMPLETED_OFFSET($t4)  # update COMPLETED = 1

    la  $t6, line_remaining
    lw  $t7, 0($t6)
    addi $t7, $t7, -1               # decrement lines remaining
    sw  $t7, 0($t6)

    set_complete_done:
        lw  $ra, 0($sp)             
        addi $sp, $sp, 4
        jr $ra


# checks if current level has been completed
# returns $v0 = 1 if complete, 0 if incomplete
check_level_complete:
    la  $t0, line_remaining
    lw  $t1, 0($t0)                     # $t1 = lines remaining
    beq $t1, $zero, level_complete      # if 0 lines remain, done
    li  $v0, 0                     
    jr $ra

    level_complete:
        li $v0, 1
        jr $ra