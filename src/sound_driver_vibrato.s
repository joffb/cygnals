
# Cygnals - Joe Kennedy 2025

#include <wonderful.h>
#include <ws.h>
#include "cygnals.h"

.code16
.arch i186
.intel_syntax noprefix

.global sound_update_vibrato

#ifdef __IA16_CMODEL_IS_FAR_TEXT
.section .fartext.sound_driver, "ax"
#else
.section .text.sound_driver, "ax"
#endif

# bx - current pitch 
sound_update_vibrato:

    push bx

	# update vibrato counter - has 64 steps from 0-63
	# load CHANNEL_VIBRATO_COUNTER into al and CHANNEL_VIBRATO into ah
	# CHANNEL_VIBRATO has depth in upper nibble and add amount in lower nibble
	# so keep it in dl too for later
	mov ax, [si + CHANNEL_ARP_VIB_POS]
	mov dl, ah
	and ah, 0xf
	add ah, al
	and ah, 0x3f
	mov [si + CHANNEL_ARP_VIB_POS], ah

	# turning the 0-63 range of the counter
	# into a 0-15 range, depending on the quadrant

	# keep full value in ah to test against
	# restrict al to 0-15
	mov al, ah
	and al, 0xf

	# counter's 16 bit set? reverse the lookup index
	test ah, 0x10
	jz suv_no_reverse

		neg al
		add al, 15

	suv_no_reverse:

	# get vibrato table row using the depth
	# and combine with the index
	and dl, 0xf0
	or dl, al
	xor dh, dh

	# get address of vibrato value into bx
	# index it and get the value
	lea bx, [music_vibrato_table]
	add bx, dx
	mov al, cs:[bx]

	# counter >= 32? make value negative
	test ah, 0x20
	mov ah, dh
	jz suv_no_invert

		neg ax

	suv_no_invert:

    pop bx

	# add vibrato value to bx
    add bx, ax

	ret

/*
define = ""
for (i = 0; i < 16; i++) {
    out = [];
    for (j = 0; j < 16; j++) {
        out.push(Math.floor(Math.sin((Math.PI/32) * j) * (i + 1) * 16));
    }
    define += "\t.byte " + out.join(",") + "\n";
}
console.log(define);
*/

# quarter of sine table
# 16 rows, one for each vibrato amplitude
# 16 values per row, other quadrants of sine are calculated
music_vibrato_table:
	.byte 0,1,3,4,6,7,8,10,11,12,13,14,14,15,15,15
	.byte 0,3,6,9,12,15,17,20,22,24,26,28,29,30,31,31
	.byte 0,4,9,13,18,22,26,30,33,37,39,42,44,45,47,47
	.byte 0,6,12,18,24,30,35,40,45,49,53,56,59,61,62,63
	.byte 0,7,15,23,30,37,44,50,56,61,66,70,73,76,78,79
	.byte 0,9,18,27,36,45,53,60,67,74,79,84,88,91,94,95
	.byte 0,10,21,32,42,52,62,71,79,86,93,98,103,107,109,111
	.byte 0,12,24,37,48,60,71,81,90,98,106,112,118,122,125,127
	.byte 0,14,28,41,55,67,80,91,101,111,119,126,133,137,141,143
	.byte 0,15,31,46,61,75,88,101,113,123,133,141,147,153,156,159
	.byte 0,17,34,51,67,82,97,111,124,136,146,155,162,168,172,175
	.byte 0,18,37,55,73,90,106,121,135,148,159,169,177,183,188,191
	.byte 0,20,40,60,79,98,115,131,147,160,172,183,192,199,204,206
	.byte 0,21,43,65,85,105,124,142,158,173,186,197,206,214,219,222
	.byte 0,23,46,69,91,113,133,152,169,185,199,211,221,229,235,238
	.byte 0,25,49,74,97,120,142,162,181,197,212,225,236,244,251,254

# following code is not in use
# didn't seem much faster
# despite using about 768 extra bytes

/*
.global sound_update_vibrato_full

sound_update_vibrato_full:

    push bx

	# update vibrato counter - has 64 steps from 0-63
	# CHANNEL_VIBRATO has depth in upper nibble and add amount in lower nibble
	# so keep it in dl too for later
	mov al, [si + CHANNEL_VIBRATO]
	mov dl, al
	and al, 0xf
	add al, [si + CHANNEL_VIBRATO_COUNTER]
	and al, 0x3f
	mov [si + CHANNEL_VIBRATO_COUNTER], al

	# get vibrato table row using the depth << 2
	# and combine with the index
	and dl, 0xf0
	xor dh, dh
	shl dx, 2
	or dl, al

	# get address of vibrato value into bx
	# index it and get the value
	lea bx, [music_vibrato_table_full]
	add bx, dx
	mov al, cs:[bx]

    # sign extend al into ah
    cbw

    pop bx

	# return value in ax

	ret

*/

/*
define = ""
for (i = 0; i < 16; i++) {
    out = [];
    for (j = 0; j < 64; j++) {
        out.push(Math.floor(Math.sin((Math.PI/32) * j) * (i + 1) * 2));
    }
    define += "\t.byte " + out.join(",") + "\n";
}
console.log(define);
*/

/*
music_vibrato_table_full:
	.byte 0,0,0,0,0,0,1,1,1,1,1,1,1,1,1,1,2,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,-1,-1,-1,-1,-1,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2,-1,-1,-1,-1,-1
	.byte 0,0,0,1,1,1,2,2,2,3,3,3,3,3,3,3,4,3,3,3,3,3,3,3,2,2,2,1,1,1,0,0,0,-1,-1,-2,-2,-2,-3,-3,-3,-4,-4,-4,-4,-4,-4,-4,-4,-4,-4,-4,-4,-4,-4,-4,-3,-3,-3,-2,-2,-2,-1,-1
	.byte 0,0,1,1,2,2,3,3,4,4,4,5,5,5,5,5,6,5,5,5,5,5,4,4,4,3,3,2,2,1,1,0,0,-1,-2,-2,-3,-3,-4,-4,-5,-5,-5,-6,-6,-6,-6,-6,-6,-6,-6,-6,-6,-6,-5,-5,-5,-4,-4,-3,-3,-2,-2,-1
	.byte 0,0,1,2,3,3,4,5,5,6,6,7,7,7,7,7,8,7,7,7,7,7,6,6,5,5,4,3,3,2,1,0,0,-1,-2,-3,-4,-4,-5,-6,-6,-7,-7,-8,-8,-8,-8,-8,-8,-8,-8,-8,-8,-8,-7,-7,-6,-6,-5,-4,-4,-3,-2,-1
	.byte 0,0,1,2,3,4,5,6,7,7,8,8,9,9,9,9,10,9,9,9,9,8,8,7,7,6,5,4,3,2,1,0,0,-1,-2,-3,-4,-5,-6,-7,-8,-8,-9,-9,-10,-10,-10,-10,-10,-10,-10,-10,-10,-9,-9,-8,-8,-7,-6,-5,-4,-3,-2,-1
	.byte 0,1,2,3,4,5,6,7,8,9,9,10,11,11,11,11,12,11,11,11,11,10,9,9,8,7,6,5,4,3,2,1,0,-2,-3,-4,-5,-6,-7,-8,-9,-10,-10,-11,-12,-12,-12,-12,-12,-12,-12,-12,-12,-11,-10,-10,-9,-8,-7,-6,-5,-4,-3,-2
	.byte 0,1,2,4,5,6,7,8,9,10,11,12,12,13,13,13,14,13,13,13,12,12,11,10,9,8,7,6,5,4,2,1,0,-2,-3,-5,-6,-7,-8,-9,-10,-11,-12,-13,-13,-14,-14,-14,-14,-14,-14,-14,-13,-13,-12,-11,-10,-9,-8,-7,-6,-5,-3,-2
	.byte 0,1,3,4,6,7,8,10,11,12,13,14,14,15,15,15,16,15,15,15,14,14,13,12,11,10,8,7,6,4,3,1,0,-2,-4,-5,-7,-8,-9,-11,-12,-13,-14,-15,-15,-16,-16,-16,-16,-16,-16,-16,-15,-15,-14,-13,-12,-11,-9,-8,-7,-5,-4,-2
	.byte 0,1,3,5,6,8,10,11,12,13,14,15,16,17,17,17,18,17,17,17,16,15,14,13,12,11,10,8,6,5,3,1,0,-2,-4,-6,-7,-9,-11,-12,-13,-14,-15,-16,-17,-18,-18,-18,-18,-18,-18,-18,-17,-16,-15,-14,-13,-12,-11,-9,-7,-6,-4,-2
	.byte 0,1,3,5,7,9,11,12,14,15,16,17,18,19,19,19,20,19,19,19,18,17,16,15,14,12,11,9,7,5,3,1,0,-2,-4,-6,-8,-10,-12,-13,-15,-16,-17,-18,-19,-20,-20,-20,-20,-20,-20,-20,-19,-18,-17,-16,-15,-13,-12,-10,-8,-6,-4,-2
	.byte 0,2,4,6,8,10,12,13,15,17,18,19,20,21,21,21,22,21,21,21,20,19,18,17,15,13,12,10,8,6,4,2,0,-3,-5,-7,-9,-11,-13,-14,-16,-18,-19,-20,-21,-22,-22,-22,-22,-22,-22,-22,-21,-20,-19,-18,-16,-14,-13,-11,-9,-7,-5,-3
	.byte 0,2,4,6,9,11,13,15,16,18,19,21,22,22,23,23,24,23,23,22,22,21,19,18,16,15,13,11,9,6,4,2,0,-3,-5,-7,-10,-12,-14,-16,-17,-19,-20,-22,-23,-23,-24,-24,-24,-24,-24,-23,-23,-22,-20,-19,-17,-16,-14,-12,-10,-7,-5,-3
	.byte 0,2,5,7,9,12,14,16,18,20,21,22,24,24,25,25,26,25,25,24,24,22,21,20,18,16,14,12,9,7,5,2,0,-3,-6,-8,-10,-13,-15,-17,-19,-21,-22,-23,-25,-25,-26,-26,-26,-26,-26,-25,-25,-23,-22,-21,-19,-17,-15,-13,-10,-8,-6,-3
	.byte 0,2,5,8,10,13,15,17,19,21,23,24,25,26,27,27,28,27,27,26,25,24,23,21,19,17,15,13,10,8,5,2,0,-3,-6,-9,-11,-14,-16,-18,-20,-22,-24,-25,-26,-27,-28,-28,-28,-28,-28,-27,-26,-25,-24,-22,-20,-18,-16,-14,-11,-9,-6,-3
	.byte 0,2,5,8,11,14,16,19,21,23,24,26,27,28,29,29,30,29,29,28,27,26,24,23,21,19,16,14,11,8,5,2,0,-3,-6,-9,-12,-15,-17,-20,-22,-24,-25,-27,-28,-29,-30,-30,-30,-30,-30,-29,-28,-27,-25,-24,-22,-20,-17,-15,-12,-9,-6,-3
	.byte 0,3,6,9,12,15,17,20,22,24,26,28,29,30,31,31,32,31,31,30,29,28,26,24,22,20,17,15,12,9,6,3,0,-4,-7,-10,-13,-16,-18,-21,-23,-25,-27,-29,-30,-31,-32,-32,-32,-32,-32,-31,-30,-29,-27,-25,-23,-21,-18,-16,-13,-10,-7,-4
*/
