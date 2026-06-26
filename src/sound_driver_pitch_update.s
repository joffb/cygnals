
# Cygnals - Joe Kennedy 2025

#include <wonderful.h>
#include <ws.h>
#include "cygnals.h"

.code16
.arch i186
.intel_syntax noprefix

.global sound_update_channel_pitch

#ifdef __IA16_CMODEL_IS_FAR_TEXT
.section .fartext.sound_driver, "ax"
#else
.section .text.sound_driver, "ax"
#endif


# ds - ram segment
# es - song segment
# di - song header pointer
# si - channel pointer
# cx - channel flags
sound_update_channel_pitch:

    # update slide if needed
    test cl, CHAN_FLAG_SLIDE_PORTA
    jz suc_no_slide

        call sound_update_slide

        jmp suc_skip_arp_vibrato

    suc_no_slide:

        # current frequency
        mov bx, [si + CHANNEL_FREQ]

        # update vibrato if needed
        test cl, CHAN_FLAG_VIBRATO
        jz suc_no_vibrato

            call sound_update_vibrato

        suc_no_vibrato:

        # update arpeggio if needed
        test cl, CHAN_FLAG_ARPEGGIO
        jz suc_no_arpeggio

            call sound_update_arpeggio

    suc_no_arpeggio:
    suc_skip_arp_vibrato:

    # is there a pitch ex macro going?
    test ch, CHAN_FLAG2_PITCH_MACRO
    jz suc_no_pitch_ex_macro

        # get macro val
        call sound_update_ex_macro

        # sign extend al into ah
        cbw

        # add pitch amount twice as
        # +/- 128 is a semitone in furnace
        # +/- 256 is a semitone in cygnals
        # so we need to double the value
        add bx, ax
        add bx, ax

    suc_no_pitch_ex_macro:

    # is there an arp macro going?
    test ch, CHAN_FLAG2_ARP_MACRO
    jz suc_no_arp_macro

        # get macro val
        call sound_update_arp_macro

        # msb set means it's absolute
        test al, 0x80
        jz suc_arp_macro_relative

            # isolate lower bits
            and al, 0x7f

            # put the value into bx as the upper byte
            mov bh, al
            xor bl, bl

            jmp suc_arp_macro_done

        suc_arp_macro_relative:

            # this is a 7 bit signed number, extend it into an 8 bit one
            shl al, 1
            sar al, 1

            # add to running total
            add bh, al

    suc_arp_macro_done:
    suc_no_arp_macro:

    # get address of note value for the whole note from the note table
    # by multiplying the note number by 3 and adding the table's address
    mov al, bh
    mov ah, 3
    mul ah
    add ax, offset sound_note_table_whole

    # address into bx
    # whole note in ah
    # note fraction in al
    xchg ax, bx

    # multiply note fraction by
    # precomputed difference between this note (n)
    # and the next higher note (n+1)
    # ax = ((note[n+1] - note[n]) * fraction)
    mul byte ptr cs:[bx+2]

    # ax = ((note[n+1] - note[n]) * fraction) >> 8
    mov al, ah
    xor ah, ah

    # add fraction to note[n] value
    # ax = note[n] + (((note[n+1] - note[n]) * fraction) >> 8) 
    add ax, cs:[bx]

    # get port number for pitch for this channel into dx
    mov dl, [si + CHANNEL_NUMBER]
    add dl, dl
    add dl, WS_SOUND_FREQ_CH1_PORT
    xor dh, dh

    # update pitch
    out dx, ax

    ret
