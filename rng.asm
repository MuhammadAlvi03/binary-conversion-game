# generates random decimal numbers and binary strings
.data

.text
.globl set_rng_seed
.globl generate_int
.globl generate_binary


set_rng_seed:
    li  $v0, 30     # get system time for seed, result in $a0
    syscall
    
    li  $v0, 40     # set seed (seed in $a0)
    syscall
    jr $ra


generate_int:
    li  $v0, 42     # random int syscall, result in $a0
    li  $a1, 256    # upper bound = 256 exclusive
    syscall
    move $v0, $a0   # store result in $v0

    jr $ra


generate_binary:
    addi $sp, $sp, -4       # allocate space for $ra
    sw   $ra, 0($sp)        # save $ra

    jal generate_int
    move $a0, $v0           # store int in $a0 to use in conversion
    jal int_to_binary       # convert int to binary string

    lw  $ra, 0($sp)         # restore $ra
    addi $sp, $sp, 4        # deallocate space
    jr  $ra                 # return address of binary string in $v0
