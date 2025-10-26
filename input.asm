# handles user input
.data
input_buffer:   .space 10   # 8 chars and '\n\0'

.text
.globl get_input_int
.globl get_input_string
.globl start_game
.globl clear_input_buffer

# reads user input as integer
# returns integer in $v0
get_input_int:
    li  $v0, 5      # read integer syscall
    syscall
    jr  $ra


# reads user input as string
# returns address of string in $v0
get_input_string:
    li  $v0, 8              # read string syscall
    la  $a0, input_buffer   # address of input buffer
    li  $a1, 10             # syscall reads $a1 to know how much space is required
    syscall
    la  $v0, input_buffer   # v0 stores address of input string
    jr  $ra
    

# prompts user to start game, reads input but does nothing with value
start_game:
    addi $sp, $sp, -4
    sw  $ra, 0($sp)
    jal display_start_prompt
    
    li  $v0, 8                  # read string syscall
    la  $a0, input_buffer       
    li  $a1, 10                 # max length of input
    syscall

    lw  $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra


# reads chars until newline to clear input buffer
clear_input_buffer:
    li  $v0, 12             #  read char syscall
    clear_buffer_loop:
        syscall                             # $v0 = input char
        li  $t0, 10                         # ASCII for '\n'
        beq $v0, $t0, clear_buffer_done     # if $v0 = '\n', done
        j clear_buffer_loop
    
    clear_buffer_done:
        jr $ra