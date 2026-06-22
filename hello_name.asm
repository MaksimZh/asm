SYS_READ equ 0
SYS_WRITE equ 1
SYS_EXIT equ 60
STDIN equ 0
STDOUT equ 1
ENDL equ 10
NAME_BUFFER_SIZE equ 64

section .data
  prompt db "Enter your name:", ENDL
  prompt_len equ $-prompt
  msg_prefix db "Hello, "
  msg_prefix_len equ $-msg_prefix
  msg_suffix db "!", ENDL
  msg_suffix_len equ $-msg_suffix

section .bss
  name resb NAME_BUFFER_SIZE

section .text
  global _start

_start:
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, prompt
  mov rdx, prompt_len
  syscall

  mov rax, SYS_READ
  mov rdi, STDIN
  mov rsi, name
  mov rdx, NAME_BUFFER_SIZE
  syscall
  mov r8, rax  ; number of bytes read

  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, msg_prefix
  mov rdx, msg_prefix_len
  syscall

  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, name
  mov rdx, r8
  syscall

  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, msg_suffix
  mov rdx, msg_suffix_len
  syscall

  mov rax, SYS_EXIT
  mov rdi, 0
  syscall
