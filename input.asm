# handles user input
.data
input_buffer:   .space 10   # 8 chars and '\n\0'

.text
.globl get_input_int
.globl get_input_string

get_input_int:
    li  $v0, 5      # read integer syscall
    syscall
    jr  $ra


get_input_string:
    li  $v0, 8              # read string syscall
    la  $a0, input_buffer   # address of input buffer
    li  $a1, 10             # syscall reads $a1 to know how much space is required
    syscall
    la  $v0, input_buffer   # v0 stores address of input string
    jr  $ra
    
