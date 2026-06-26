
# Cygnals - Joe Kennedy 2025

#include <wonderful.h>
#include <ws.h>
#include "cygnals.h"

.code16
.arch i186
.intel_syntax noprefix

.global sound_update_arpeggio

#ifdef __IA16_CMODEL_IS_FAR_TEXT
.section .fartext.sound_driver, "ax"
#else
.section .text.sound_driver, "ax"
#endif

# bx - current pitch
sound_update_arpeggio:

	# load CHANNEL_ARPEGGIO_POS into al and CHANNEL_ARPEGGIO into ah
	# increment arpeggio position and see if it's == 3
	mov ax, [si + CHANNEL_ARP_VIB_POS]
	inc al
	cmp al, 3
	jnz arp_update_not_3

		# reset back to 0
		xor al, al

	arp_update_not_3:

	# update value in channel
	mov [si + CHANNEL_ARP_VIB_POS], al

	# return different things in ax depending on arp_pos
	or al, al
	jnz arp_update_not_zero

		# arp_pos == 0, do nothing
		ret

	arp_update_not_zero:
	dec al
	jnz arp_update_not_one

		# arp_pos == 1
		and ah, 0xf0
		shr ah, 4
		add bh, ah
		
		ret

	arp_update_not_one:

		# arp_pos == 2
		and ah, 0xf
		add bh, ah

		ret
