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
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, hello_message
  mov rdx, hello_message_LEN
  syscall

  call new_line

  call query_num_base
  test rax, rax
  jz end
  mov [num_base], rax

  dec rax
  call query_digits_count
  test rax, rax
  jz end
  mov [digits_number], rax

  call new_line

  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, start_message_1
  mov rdx, start_message_1_LEN
  syscall
  mov rax, [num_base]
  call print_dec_number
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, start_message_2
  mov rdx, start_message_2_LEN
  syscall
  mov rax, [digits_number]
  call print_dec_number

  mov rax, [digits_number]
  mov rdx, [num_base]
  dec rdx
  mov rdi, secret_buffer
  call gen_secret

  call new_line
  mov rcx, [digits_number]
  mov rsi, secret_buffer
  mov rdi, io_buffer
foo:
  xor rax, rax
  mov al, byte [rsi]
  mov dl, [digit_asset + rax]
  mov byte [rdi], dl
  inc rsi
  inc rdi
  loop foo
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, io_buffer
  mov rdx, [digits_number]
  syscall

game_loop:
  mov rax, [digits_number]
  mov rdx, [num_base]
  dec rdx
  mov rdi, guess_buffer
  call query_guess
  test rax, rax
  jz end

  mov rax, [digits_number]
  mov rdx, [num_base]
  dec rdx
  mov rsi, secret_buffer
  mov rdi, guess_buffer
  call check_guess
  mov r12, rax
  mov r13, rdx

  mov rax, r12
  call print_dec_number
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, guess_message_1
  mov rdx, guess_message_1_LEN
  syscall
  mov rax, r13
  call print_dec_number
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, guess_message_2
  mov rdx, guess_message_2_LEN
  syscall

  cmp r12, [digits_number]
  je win

  jmp game_loop

win:
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, win_message
  mov rdx, win_message_LEN
  syscall
end:
  mov rax, SYS_EXIT
  mov rdi, 0
  syscall

;;
;; new_line - prints ENDL to stdout
;;
new_line:
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, endl
  mov rdx, 1
  syscall
  ret

;;
;; query_num_base - get numeral system base from user
;; output: rax = numeral system base or 0 if quit requested
;;
query_num_base:
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, base_prompt
  mov rdx, base_prompt_LEN
  syscall
  call read_pos_number
  test rax, rax
  jz query_num_base_end
  cmp rax, MIN_NUM_BASE
  jb query_num_base
  cmp rax, MAX_NUM_BASE
  ja query_num_base
query_num_base_end:
  ret

;;
;; query_digits_count - get digits count from user
;; input: rax = max number of digits
;; output: rax = digits count or 0 if quit requested
;;
query_digits_count:
  push rbx
  mov rbx, rax

query_digits_count_prompt:
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, digits_prompt_1
  mov rdx, digits_prompt_1_LEN
  syscall
  mov rax, rbx
  call print_dec_number
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, digits_prompt_2
  mov rdx, digits_prompt_2_LEN
  syscall

  call read_pos_number
  test rax, rax
  jz query_digits_count_end
  cmp rax, 1
  jb query_digits_count_prompt
  cmp rax, rbx
  ja query_digits_count_prompt

query_digits_count_end:
  pop rbx
  ret

;;
;; query_guess - get sequence of different digits from user
;; input: rax = number of digits
;;        rdx = max digit
;;        rdi = buffer start
;; output: [rdi]..[rdi+rax] = input
;;         rax = number of digits or 0 on if quit requested
query_guess:
  push rbx
  push r12
  mov rbx, rax
  mov r12, rdx

query_guess_prompt:
  push rdi
  call new_line
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, guess_prompt_1
  mov rdx, guess_prompt_1_LEN
  syscall
  mov rax, rbx
  call print_dec_number
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, guess_prompt_2
  mov rdx, guess_prompt_2_LEN
  syscall
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  lea rsi, [digit_asset + r12 - 1]
  mov rdx, 1
  syscall
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, guess_prompt_3
  mov rdx, guess_prompt_3_LEN
  syscall
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rsi, mask_asset
  mov rdx, rbx
  syscall
  call new_line
  mov rax, SYS_READ
  mov rdi, STDIN
  mov rsi, io_buffer
  mov rdx, IO_BUFFER_SIZE
  syscall
  pop rdi

  test rax, rax
  jz query_guess_prompt
  cmp byte [io_buffer + rax - 1], ENDL
  jne query_guess_process
  dec rax
query_guess_process:
  cmp rax, 1
  ja query_guess_scan
  cmp byte [io_buffer], '0'
  je query_guess_quit
  cmp rax, rbx
  jne query_guess_prompt

query_guess_scan:
  mov rdx, r12
  lea rsi, [io_buffer]
  push rdi
  call convert_digit_buffer
  pop rdi
  test rax, rax
  jz query_guess_prompt
  jmp query_guess_end

query_guess_quit:
  xor rax, rax
query_guess_end:
  pop r12
  pop rbx
  ret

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
  mov rax, r12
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
;; check_guess - check guess against secret
;; input: rax = buffer size
;;        rdx = max digit
;;        rsi = secret buffer
;;        rdi = guess buffer
;; output: rax = "bulls" count
;;         rdx = "cows" count
check_guess:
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
  mov rcx, r12
  xor al, al
  rep stosb
  pop rdi

  mov rcx, rbx
check_guess_fill_loop:
  xor rax, rax
  mov al, byte [rsi + rcx - 1]
  mov byte [r13 + rax], 1
  loop check_guess_fill_loop

  xor r8, r8
  xor r9, r9
  mov rcx, rbx
check_guess_scan_loop:
  xor rax, rax
  mov al, byte [rdi]
  cmp al, byte [rsi]
  je check_guess_scan_bull
  cmp byte [r13 + rax], 0
  jne check_guess_scan_cow
  jmp check_guess_scan_loop_continue
check_guess_scan_bull:
  inc r8
  jmp check_guess_scan_loop_continue
check_guess_scan_cow:
  inc r9
check_guess_scan_loop_continue:
  inc rsi
  inc rdi
  loop check_guess_scan_loop
  mov rax, r8
  mov rdx, r9

  mov rsp, rbp
  pop rbp
  pop r13
  pop r12
  pop rbx
  ret

;;
;; read_pos_number - reads positive (non-zero) decimal number from stdin
;; output: rax = number obtained (-1 on error)
;;
read_pos_number:
  mov rax, SYS_READ
  mov rdi, STDIN
  mov rsi, io_buffer
  mov rdx, IO_BUFFER_SIZE
  syscall
  test rax, rax
  jz read_pos_number_error
  cmp byte [io_buffer + rax - 1], ENDL
  jne read_pos_number_process
  dec rax
read_pos_number_process:
  mov rcx, rax
  xor rax, rax
  mov rsi, io_buffer
read_pos_number_loop:
  xor rdx, rdx
  mov dl, byte [rsi]
  cmp dl, ENDL
  je read_pos_number_end
  cmp dl, '0'
  jb read_pos_number_error
  cmp dl, '9'
  ja read_pos_number_error
  sub dl, '0'
  imul rax, 10
  add rax, rdx
  inc rsi
  loop read_pos_number_loop
  jmp read_pos_number_end
read_pos_number_error:
  mov rax, -1
read_pos_number_end:
  ret

;;
;; print_dec_number - prints decimal number to stdout
;; input: rax = number to print
;;
print_dec_number:
  mov rsi, io_buffer + IO_BUFFER_SIZE
  test rax, rax
  jz print_dec_number_zero
  mov rcx, 10
print_dec_number_loop:
  xor rdx, rdx
  div rcx
  add dl, '0'
  dec rsi
  mov byte [rsi], dl
  test rsi, io_buffer
  jz print_dec_number_print
  test rax, rax
  jnz print_dec_number_loop
  jmp print_dec_number_print
print_dec_number_zero:
  dec rsi
  mov byte [rsi], '0'
print_dec_number_print:
  mov rax, SYS_WRITE
  mov rdi, STDOUT
  mov rdx, io_buffer + IO_BUFFER_SIZE
  sub rdx, rsi
  syscall
  ret

;;
;; convert_digit_buffer - check digit buffer and convert to index buffer
;; input: rax - buffer size
;;        rdx - max digit allowed
;;        rsi - source buffer
;;        rdi - dest buffer
;; output: [rdi]..[rdi+rax] = indices
;;         rax = number of digits or 0 on error
;;
convert_digit_buffer:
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
  mov rcx, r12
  xor al, al
  rep stosb
  pop rdi

  mov rcx, rbx
convert_digit_buffer_loop:
  xor rax, rax
  mov al, byte [rsi]
  push rcx
  call digit_to_index
  pop rcx
  cmp rax, 0
  jb convert_digit_buffer_error
  cmp rax, r12
  jge convert_digit_buffer_error
  mov rdx, r13
  add rdx, rax
  cmp byte [rdx], 0
  jne convert_digit_buffer_error
  mov byte [rdi], al
  mov byte [rdx], 1
  inc rsi
  inc rdi
  loop convert_digit_buffer_loop
  mov rax, rbx
  jmp convert_digit_buffer_end
convert_digit_buffer_error:
  xor rax, rax
convert_digit_buffer_end:
  mov rsp, rbp
  pop rbp
  pop r13
  pop r12
  pop rbx
  ret

;;
;; digit_to_index - converts digit character to index
;; input: al = digit
;; output: rax = index or -1 on error
;;
digit_to_index:
  mov cl, '1'
  cmp al, cl
  jb digit_to_index_error
  cmp al, '9'
  jle digit_to_index_eval
  mov cl, 'a'
  cmp al, cl
  jb digit_to_index_error
  cmp al, 'z'
  ja digit_to_index_error
digit_to_index_eval:
  xor rdx, rdx
  mov dl, al
  sub dl, cl
  mov rax, rdx
  jmp digit_to_index_end
digit_to_index_error:
  mov rax, -1
digit_to_index_end:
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
