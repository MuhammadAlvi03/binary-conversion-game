# game controller
.data


.text
.globl main
main:
    # currently just using this for unit tests
    # init rng
    jal set_rng_seed

    # generate random bit string and print
    jal generate_binary
    move  $a0, $v0
    move  $s0, $a0
    li  $v0, 4
    syscall

    # newline
    li  $v0, 11
    li  $a0, 10
    syscall

    # convert to int
    move $a0, $s0
    jal binary_to_int
    move $a0, $v0
    li  $v0, 1
    syscall

    # exit
    li  $v0, 10
    syscall