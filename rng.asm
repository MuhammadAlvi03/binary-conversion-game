# generates random decimal numbers and binary strings
.data

.text
.globl generate_int
.globl generate_binary


generate_int:
    li  $v0, 30     # get system time for seed, result in $a0
    syscall
    move $a1, $a0   # $a1 = $a0
    
    li  $v0, 40     # set giseed (seed in $a0)
    syscall

    li  $v0, 42     # random int syscall, result in $a0
    li  $a1, 255    # upper bound = 255
    syscall
    move $v0, $a0   # store result in $v0

    jr $ra


generate_binary:
    li  $v0, 30     # get system time for seed, result in $a0
    syscall
    move $a1, $a0   # $a1 = $a0
    
    li  $v0, 40     # set seed (seed in $a0)
    syscall

    li  $v0, 42     # random int syscall, result in $a0
    li  $a1, 1    # upper bound = 1
    syscall
