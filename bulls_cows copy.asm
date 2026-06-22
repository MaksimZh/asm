DEFAULT REL

IO_BUFFER_SIZE equ 64
DIGIT_BUFFER_SIZE equ 64
MIN_NUM_BASE equ 3
MAX_NUM_BASE equ 36

SYS_READ equ 0
SYS_WRITE equ 1
SYS_EXIT equ 60
STDIN equ 0
STDOUT equ 1
ENDL equ 10

section .data
  endl db ENDL
  hello_message db "Bulls and Cows is a number guessing game.", ENDL,
                db "I generate a random number with fixed amount of digits (all different and non-zero).", ENDL,
                db "We can use any numeral system with base from 3 to 36.", ENDL,
                db "If the base is above 10, then the lowercase letters a-z will be used for digits above 9.", ENDL,
                db "You try to guess the number. I answer the amount of Bulls and Cows.", ENDL,
                db "Bulls are digits you've put at correct positions.", ENDL
                db "Cows are digits you've guessed but put on incorrect positions.", ENDL
  hello_message_LEN equ $-hello_message

  base_prompt db "Enter the numeral system base (3-35) or 0 to quit: ", ENDL
  base_prompt_LEN equ $-base_prompt

  digits_prompt_1 db "Enter the number of digits (1-"
  digits_prompt_1_LEN equ $-digits_prompt_1
  digits_prompt_2 db "): ", ENDL
  digits_prompt_2_LEN equ $-digits_prompt_2

  start_message_1 db "Starting game: base = "
  start_message_1_LEN equ $-start_message_1
  start_message_2 db ", digits = "
  start_message_2_LEN equ $-start_message_2

  guess_prompt_1 db "Enter your guess ("
  guess_prompt_1_LEN equ $-guess_prompt_1
  guess_prompt_2 db " digits 1-"
  guess_prompt_2_LEN equ $-guess_prompt_2
  guess_prompt_3 db ") or 0 to quit:", ENDL
  guess_prompt_3_LEN equ $-guess_prompt_3

  digit_asset db '123456789abcdefghijklmnopqrstuvwxyz'
  mask_asset times MAX_NUM_BASE db '.'

  guess_message_1 db " bulls, "
  guess_message_1_LEN equ $-guess_message_1
  guess_message_2 db " cows", ENDL
  guess_message_2_LEN equ $-guess_message_2

  win_message db "YOU WIN!", ENDL
  win_message_LEN equ $-win_message

section .bss
  num_base resq 1
  digits_number resq 1
  io_buffer resb IO_BUFFER_SIZE
  secret_buffer resb DIGIT_BUFFER_SIZE
  guess_buffer resb DIGIT_BUFFER_SIZE

section .text
  global _start

_start:
  mov rax, 4
  mov rdx, 10
  dec rdx
  mov rdi, secret_buffer
  call gen_secret

end:
  mov rax, SYS_EXIT
  mov rdi, 0
  syscall

;;
;; gen_secret - generate random sequence of distinct digits
;; input: rax - buffer size
;;        rdx - max digit allowed
;;        rdi - dest buffer
;;
gen_secret:
  push rbx
  push r12
  push r13
  mov rbx, rax
  mov r12, rdx
  ; allocate aligned local buffer of at least rdx cells and put pointer to r13
  add rdx, 15
  mov rax, 15
  not rax
  and rdx, rax
  push rbp
  mov rbp, rsp
  sub rsp, rdx
  mov r13, rsp
  ; zero local buffer
  push rdi
  mov rdi, r13
  mov rcx, rbx
  xor al, al
  rep stosb
  pop rdi

  mov rcx, rbx
  rdtsc
  mov edx, eax
  xor rax, rax
  mov eax, edx
gen_secret_loop:
  call next_random
  push rax
  xor rdx, rdx
  div r12
  push rcx
  mov rax, rbx
  mov rsi, r13
  call find_free_digit
  mov byte [rsi + rcx], 1
  mov byte [rdi], cl
  inc rdi
  pop rcx
  pop rax
  loop gen_secret_loop

  mov rsp, rbp
  pop rbp
  pop r13
  pop r12
  pop rbx
  ret

;;
;; next_random - generate next 32bit random number
;; input: eax = seed
;; output: eax = next random number
;;
next_random:
  imul eax, 1103515245
  add eax, 12345
  and eax, 0x7FFFFFFF
  ret

;;
;; find_free_digit - cyclically search for zero byte in buffer
;; input: rax - buffer size
;;        rdx - index of zero
;;        rsi - buffer
;; output: rcx - index of zero found
find_free_digit:
  xor rcx, rcx
find_free_digit_loop:
  cmp byte [rsi + rcx], 0
  jne find_free_digit_next
  test rdx, rdx
  jz find_free_digit_finish
  dec rdx
find_free_digit_next:
  inc rcx
  cmp rcx, rax
  jb find_free_digit_loop
  jmp find_free_digit
find_free_digit_finish:
  ret

