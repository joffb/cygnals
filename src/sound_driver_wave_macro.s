
# Cygnals - Joe Kennedy 2025

#include <wonderful.h>
#include <ws.h>
#include "cygnals.h"

.code16
.arch i186
.intel_syntax noprefix

.global sound_update_wave_macro
.global sound_wavetable_change

#ifdef __IA16_CMODEL_IS_FAR_TEXT
.section .fartext.sound_driver, "ax"
#else
.section .text.sound_driver, "ax"
#endif


# al: wavetable number
sound_wavetable_change:

	# store latest wavetable num
	mov [si + CHANNEL_WAVETABLE_NUM], al

    # don't change wavetable if channel is currently muted
    test byte ptr [si + CHANNEL_FLAGS], CHAN_FLAG_MUTED
    jnz swc_muted

	# don't change wavetable if the wave number is 0xff
	cmp al, 0xff
	jz swc_wave_0xff

	push bp
	push si

    # get address of wave ram for this channel into bx
    mov dl, [si + CHANNEL_NUMBER]
    shl dl, 4
    xor dh, dh
	mov bp, [sound_wavetable_ram_ptr]
    add bp, dx

    # get source address of wavetable
    xor ah, ah
    shl ax, 4
    add ax, es:[SONG_HEADER_WAVETABLES_PTR]
    mov si, ax

	# copy wave table
	mov ax, es:[si + 0]
	mov [bp + 0], ax
	mov ax, es:[si + 2]
	mov [bp + 2], ax
	mov ax, es:[si + 4]
	mov [bp + 4], ax
	mov ax, es:[si + 6]
	mov [bp + 6], ax
	mov ax, es:[si + 8]
	mov [bp + 8], ax
	mov ax, es:[si + 10]
	mov [bp + 10], ax
	mov ax, es:[si + 12]
	mov [bp + 12], ax
	mov ax, es:[si + 14]
	mov [bp + 14], ax

	pop si
	pop bp

	swc_muted:
	swc_wave_0xff:
    ret


sound_update_wave_macro:

	# macro pos in dl, number in dh
	mov dx, [si + CHANNEL_WAVE_MACRO_POS]

	# get pointer to macro in bx
	mov al, dh
	mov bl, MACRO_SIZE
	mul bl
	add ax, es:[SONG_HEADER_WAVE_MACRO_PTRS]
	mov bx, ax

	# macro pos in ax
	mov al, dl
	xor ah, ah

	# MACRO_LEN in dl and MACRO_LOOP in dh
	mov dx, es:[bx + MACRO_LEN]

	# macro_pos == macro_len ?
	cmp al, dl
	jz wm_macro_end

		# get pointer to macro
		mov bx, es:[bx + MACRO_DATA_PTR]
		add bx, ax

		# get value
		mov al, es:[bx]

		# move on pos
		inc byte ptr [si + CHANNEL_WAVE_MACRO_POS]

		jmp suwm_done

	# end reached
	wm_macro_end:

		# 0xff means there's no loop
		cmp dh, 0xff
		jz wm_macro_no_loop

			# current pos = loop
			mov al, dh

			# get pointer to macro
			mov bx, es:[bx + MACRO_DATA_PTR]
			add bx, ax

			# get new value
			mov al, es:[bx]

			# move on pos
			inc dh
			mov [si + CHANNEL_WAVE_MACRO_POS], dh

			jmp suwm_done

		wm_macro_no_loop:

			ret

	suwm_done:

	# only update the waveform if it's different
	cmp al, [si + CHANNEL_WAVETABLE_NUM]
	jz suwm_same_wave

		call sound_wavetable_change

	suwm_same_wave:

	ret
