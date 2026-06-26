
# Cygnals - Joe Kennedy 2025

#include <wonderful.h>
#include <ws.h>
#include "cygnals.h"

.code16
.arch i186
.intel_syntax noprefix

.global sunl_loop
.global sound_update_new_line

#ifdef __IA16_CMODEL_IS_FAR_TEXT
.section .fartext.sound_driver, "ax"
#else
.section .text.sound_driver, "ax"
#endif


# ds - ram segment
# es - song segment
# di - song header pointer
# si - channel pointer
sound_update_new_line:

    # check if we're waiting x number of lines
    mov al, [si + CHANNEL_WAIT]
    or al, al
    jz sunl_no_line_wait

        # decrement and update line wait count
        dec al
        mov [si + CHANNEL_WAIT], al

        ret

    sunl_no_line_wait:

        # get command pointer into bx
        mov bx, [si + CHANNEL_PATTERN_PTR]

        sunl_loop:

        # get command
        # load a word as many commands use two bytes
        mov ax, es:[bx]

        # test top two bits
        test al, 0xc0 

        # sign (bit 7) is set means a note-on
        js sunl_note_on

        # at this point, non-zero means bit 6 was set so it's a wait
        jnz sunl_wait_command

            # preserve command pointer
            push bx

            # get address of command to jump to
            mov bl, al
            xor bh, bh
            add bx, bx
            add bx, offset sunl_commands
            mov dx, cs:[bx]

            # restore command pointer
            pop bx

            # jump to command
            jmp dx

        sunl_wait_command:

            # it is a wait

            # move on command pointer
            inc bx

            # lower 6 bits is the number of lines to wait
            and al, 0x3f
            mov [si + CHANNEL_WAIT], al

        sunl_done:

            # update pattern pointer
            mov [si + CHANNEL_PATTERN_PTR], bx

            ret
