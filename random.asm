RAND_MAX equ 100
NUM_COUNT equ 20

SYS_WRITE equ 1
SYS_EXIT equ 60
STDOUT equ 1
ENDL equ 10

RAND_MULTIPLIER equ 1103515245
RAND_INCREMENT equ 12345
RAND_MASK equ 0x7FFFFFFF
NUM_BUF_SIZE equ 8

section .bss
  num_buf resb NUM_BUF_SIZE

section .text
  global _start

_start:
  rdtsc
  mov rcx, NUM_COUNT
rand:
  mov r8, rax
  xor rdx, rdx
  mov ebx, RAND_MAX
  div ebx
  xor rax, rax
  mov eax, edx
  call print_num
  mov rax, r8
  imul rax, RAND_MULTIPLIER
  add rax, RAND_INCREMENT
  and rax, RAND_MASK
  loop rand

  mov rax, SYS_EXIT
  mov rdi, 0
  syscall

print_num:
  mov rsi, num_buf + NUM_BUF_SIZE
  dec rsi
  mov byte [rsi], ' '
  mov rbx, 10
  test rax, rax
  jnz get_digit
  dec rsi
  mov byte [rsi], '0'
  jmp print

get_digit:
  test rax, rax
  jz print
  xor rdx, rdx
  div rbx
  add dl, '0'
  dec rsi
  mov [rsi], dl
  jnz get_digit

print:
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rdx, num_buf + NUM_BUF_SIZE
  sub rdx, rsi
  syscall
  ret
