RAND_MAX equ 100
NUM_COUNT equ 15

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
  a resb NUM_COUNT
  b resb NUM_COUNT
  chunk_size resw 1

section .text
  global _start

_start:
  mov rax, a
  call fill_array
  mov rax, a
  call print_array

  mov [chunk_size], 1
  mov r9, a
  mov r10, b

merge_all:
  mov r11, r9
  add r11, NUM_COUNT   ; r11 = source stop
  mov r12, r9          ; r12 = first chunk start
config_chunks:
  cmp r12, r11
  jge merge_finished
  mov r13, r12
  add r13, [chunk_size]  ; r13 = second chunk start
  cmp r13, r11
  mov r14, r13           ; r14 = first chunk stop
  cmp r14, r11
  jle second_stop
  mov r14, r11           ; r14 = end of source
second_stop:
  mov r15, r13
  add r15, [chunk_size]  ; r15 = second chunk stop
  cmp r15, r11
  jle merge_chunks
  mov r15, r11           ; r15 = end of source
merge_chunks:
  cmp r12, r14
  jge take_second
  cmp r13, r15
  jge take_first
  mov al, [r12]
  cmp al, [r13]
  jg take_second
take_first:
  cmp r12, r14
  jge chunks_merged
  mov al, [r12]
  mov [r10], al
  inc r12
  inc r10
  jmp merge_chunks
take_second:
  cmp r13, r15
  jge chunks_merged
  mov al, [r13]
  mov [r10], al
  inc r13
  inc r10
  jmp merge_chunks
chunks_merged:
  mov r12, r15
  jmp config_chunks

merge_finished:
  sub r10, NUM_COUNT
  mov rax, r10
  call print_array
  mov ax, [chunk_size]
  shl ax, 1
  cmp ax, NUM_COUNT
  jge finish
  mov [chunk_size], ax
  xchg r9, r10
  jmp merge_all

finish:
  mov rax, SYS_EXIT
  mov rdi, 0
  syscall

fill_array:
  mov ebx, RAND_MAX
  mov rcx, NUM_COUNT
  mov rsi, rax
  rdtsc
rand:
  mov r8, rax
  xor rdx, rdx
  div ebx
  xor rax, rax
  mov eax, edx
  mov [rsi], al
  inc rsi
  mov rax, r8
  imul rax, RAND_MULTIPLIER
  add rax, RAND_INCREMENT
  and rax, RAND_MASK
  loop rand
  ret

print_array:
  mov r8, rax
  mov rcx, NUM_COUNT
show:
  xor rax, rax
  mov al, [r8]
  inc r8
  call print_num
  loop show
  mov rsi, num_buf + NUM_BUF_SIZE
  dec rsi
  mov byte [rsi], ENDL
  call print
  ret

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
