; HAMMER.COM source
; -- TomGoodIdea 2026

buffer_size equ 8000h ; 32 kB

input_handle equ buffer + buffer_size
output_handle equ input_handle + 2

.186
.model tiny
.code
org 100h

; The final embeddable version pushes a BOM on the stack, because I figured out
; it's the simplest way to make this program writable by VBScript without binary
; file I/O capabilities. push happens to be compiled as "h", so we can write it
; as ASCII, and then the rest of the program can be embedded as UTF-16 chars.
; Comment this part if you want to compile a clean version. It shouldn't change
; the behavior of the program (other than label addresses) because ax is
; overwritten at the beginning when opening the input file anyway.
push 0FEFFh
pop ax

; Terminate the cmd tail (input file path) with a null as required by DOS for
; opening files. The tail is followed by a CR, so we can safely do this.
xor bx, bx
mov bl, [ds : 80h]
mov byte ptr [ds : 81h + bx], 0

; Open the input file.
mov ax, 3D00h ; read only
mov dx, 82h ; Skip the first char (most likely a space) from the cmd tail.
int 21h
jnc short input_ok
mov ah, 4Ch
int 21h
input_ok:
mov word ptr [ds : input_handle], ax

; Set the output filename extension.
mov byte ptr [ds : 81h + bx - 3], "B"
mov word ptr [ds : 81h + bx - 2], "NI" ; endianness

mov bx, ax

; Open the output file.
mov ah, 3Ch
xor cx, cx ; normal file
int 21h
jc short cleanup_input_if_bx_is_input
mov word ptr [ds : output_handle], ax

mov dx, offset buffer

rw_begin:

; Read from the input file.
mov ah, 3Fh
mov cx, buffer_size
int 21h
jc short cleanup_both_if_bx_is_input

test ax, ax
jz short rw_end

; Loop over the buffer and write hammered data in-place.
mov si, dx
mov di, dx
mov cx, dx
add cx, ax

; Hex bytes and cx bytes are swapped because of endianness.
hammer_begin:

mov ax, [ds : si]

cmp al, 41h
jb short hex_high_nonalpha
sub al, 41h - 10
jmp short hex_high_ok
hex_high_nonalpha:
sub al, 30h
hex_high_ok:
shl al, 4

cmp ah, 41h
jb short hex_low_nonalpha
sub ah, 41h - 10
jmp short hex_low_ok
hex_low_nonalpha:
sub ah, 30h
hex_low_ok:
or al, ah

mov [ds : di], al

inc di
inc si
inc si ; Double inc has better code size.
cmp si, cx
jae short hammer_end
jmp short hammer_begin
hammer_end:

; Write to the output file.
mov ah, 40h
mov bx, word ptr [ds : output_handle]
mov cx, di
sub cx, dx
int 21h
jc short cleanup_both_if_bx_is_output
mov bx, word ptr [ds : input_handle]

jmp short rw_begin
rw_end:

; Close files and exit.
mov al, 0
cleanup_both_if_bx_is_input:
mov bx, word ptr [ds : output_handle]
cleanup_both_if_bx_is_output:
mov ah, 3Eh
int 21h
mov bx, word ptr [ds : input_handle]
cleanup_input_if_bx_is_input:
mov ah, 3Eh
int 21h
mov ah, 4Ch
int 21h

; Imagine a 32 kB buffer here.
buffer label byte

end
