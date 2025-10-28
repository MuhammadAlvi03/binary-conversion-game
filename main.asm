# game controller
.data


.text
.globl main
main:

    jal set_rng_seed
    jal start_game
    li  $s0, 1      # $s0 = current level

    level_loop:
        move $a0, $s0           # $a0 = current level
        jal generate_level
        jal display_level

    game_loop:
        jal check_level_complete       # $v0 = 1 if complete, 0 if incomplete
        bne $v0, $zero, level_done

        jal get_current_index           # $v0 = active index
        move $t0, $v0                   # $t0 = active index
        move $a0, $t0
        jal get_line                    # $v0 = VALUE, $v1 = MODE, $a1 = COMPLETED
        move $t1, $v0                   # $t1 = VALUE
        move $t2, $v1                   # $t2 = MODE

        beq $t2, $zero, mode_dec_to_bin

        mode_bin_to_dec:
            jal get_input_int           
            move $t3, $v0               # $t0 = user decimal input
            jal clear_input_buffer
            
            move $a0, $t1               # $a0 = VALUE (expected correct value)
            jal int_to_binary           
            move $a1, $v0               # $a1 = expected binary string
            move $a0, $t3               # $a0 = user decimal input
            jal validate_decimal_input  # $v0 = 1 on correct, 0 on incorrect, -1 on invalid
            j handle_result

        mode_dec_to_bin:
            jal get_input_string        
            move $t3, $v0               # $t3 = address of user string input
            jal clear_input_buffer

            move $a0, $t3               # $a0 = address of user string input
            move $a1, $t1               # $a1 = expected decimal value
            jal validate_binary_input   # $v0 = 1 on correct, 0 on incorrect, -1 on invalid
            j handle_result


        handle_result:
            move $t4, $v0                       # $t4 = 1 on correct, 0 on incorrect, -1 on invalid
            beq $t4, 1, handle_correct
            beq $t4, $zero, handle_incorrect
            j handle_invalid

        handle_correct:
            jal display_correct
            jal set_line_complete               # set current line complete
            jal display_level
            j game_loop
        
        handle_incorrect: 
            jal display_incorrect
            jal display_level
            j game_loop

        handle_invalid:
            jal display_invalid
            jal display_level
            j game_loop


    level_done:
        addi $s0, $s0, 1            # level++
        ble $s0, 10, level_loop     # if level <= 10, loop again

        jal display_game_done
        li  $v0, 10                 # exit
        syscall