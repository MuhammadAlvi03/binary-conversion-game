# plays sounds for correct and incorrect answers
.data

.text
.globl play_correct_sound
.globl play_incorrect_sound
.globl play_invalid_sound
# $a0 = note frequency
# $a1 = duration
# $a2 = instrument
# $a3 = volume
play_note:
    li  $v0, 31      # play note syscall
    syscall
    jr $ra


pause_note:
    li  $a0, 100      # duration in ms
    li  $v0, 32      # sleep syscall
    syscall
    jr $ra


# plays C E G chord for correct answer
play_correct_sound:
    addi $sp, $sp, -4        
    sw   $ra, 0($sp)

    li  $t2, 0       # instrument
    li  $t3, 75      # volume
    li  $t4, 200     # note duration

    li  $a0, 60      # C4
    move $a1, $t4    
    move $a2, $t2
    move $a3, $t3
    jal play_note
    jal pause_note

    li  $a0, 64      # E4 
    move $a1, $t4    
    move $a2, $t2
    move $a3, $t3
    jal play_note
    jal pause_note

    li  $a0, 67      # G4
    li  $a1, 300    
    move $a2, $t2
    move $a3, $t3
    jal play_note
    jal pause_note
    
    lw  $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra


# plays C# C chord for incorrect answer
play_incorrect_sound:
    addi $sp, $sp, -4        
    sw   $ra, 0($sp)

    li  $t2, 0       # instrument
    li  $t3, 75      # volume
    li  $t4, 200     # note duration

    li  $a0, 61      # C#4 
    move $a1, $t4    
    move $a2, $t2
    move $a3, $t3
    jal play_note
    jal pause_note

    li  $a0, 60      # C4
    li  $a1, 300    
    move $a2, $t2
    move $a3, $t3
    jal play_note
    jal pause_note
    
    lw  $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra


# plays G F# F chord for invalid answer
play_invalid_sound:
    addi $sp, $sp, -4        
    sw   $ra, 0($sp)

    li  $t2, 0       # instrument
    li  $t3, 75      # volume
    li  $t4, 200     # note duration

    li  $a0, 67      # G4
    move $a1, $t4    
    move $a2, $t2
    move $a3, $t3
    jal play_note
    jal pause_note

    li  $a0, 66      # F#4 
    move $a1, $t4    
    move $a2, $t2
    move $a3, $t3
    jal play_note
    jal pause_note

    li  $a0, 65      # F4
    li  $a1, 300    
    move $a2, $t2
    move $a3, $t3
    jal play_note
    jal pause_note
    
    lw  $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra