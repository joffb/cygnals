
# Cygnals - Joe Kennedy 2025

#include <wonderful.h>
#include <ws.h>
#include "cygnals.h"

.code16
.arch i186
.intel_syntax noprefix

.global sound_update_slide

#ifdef __IA16_CMODEL_IS_FAR_TEXT
.section .fartext.sound_driver, "ax"
#else
.section .text.sound_driver, "ax"
#endif

sound_update_slide:

    # get slide type
    mov al, cl
    and al, CHAN_FLAG_SLIDE_PORTA
    rol al
    rol al

    # get current pitch
    mov bx, [si + CHANNEL_FREQ]

    # is it slide up?
    dec al
    jnz sus_not_slide_up

        # add slide amount to frequency
        mov al, [si + CHANNEL_ARP_VIB_POS]
        xor ah, ah
        shl ax, 3
        add bx, ax

        # have we slid too far?
        cmp bx, SLIDE_UP_MAX
        jc sus_up_not_max

            # clamp it if we have
            mov bx, SLIDE_UP_MAX

        sus_up_not_max:

        # update pitch
        mov [si + CHANNEL_FREQ], bx

        ret

    sus_not_slide_up:

    # is it slide down
    dec al
    jnz sus_not_slide_down

        # subtract slide amount from frequency
        mov al, [si + CHANNEL_ARP_VIB_POS]
        xor ah, ah
        shl ax, 3
        sub bx, ax

        # have we slid too far?
        jnc sus_down_not_min

            # clamp it if we have
            mov bx, 0

        sus_down_not_min:

        # update pitch
        mov [si + CHANNEL_FREQ], bx

        ret

    sus_not_slide_down:
    dec al
    jnz sus_not_slide_porta

        # get target frequency
        mov ax, [si + CHANNEL_TARGET_FREQ]
        cmp ax, bx
        jc sus_slide_porta_target_below

            # target is above
            # add slide amount to frequency
            mov dl, [si + CHANNEL_ARP_VIB_POS]
            xor dh, dh
            shl dx, 3
            add bx, dx

            # have we slid too far?
            cmp ax, bx
            jc sus_slide_porta_target_reached

            # update pitch
            # return freq in bx
            mov [si + CHANNEL_FREQ], bx

            ret

        sus_slide_porta_target_below:

            # target is below
            # subtract slide amount from frequency
            mov dl, [si + CHANNEL_ARP_VIB_POS]
            xor dh, dh
            shl dx, 3
            sub bx, dx

            # have we slid too far?
            cmp ax, bx
            jnc sus_slide_porta_target_reached

            # update pitch
            # return freq in bx
            mov [si + CHANNEL_FREQ], bx

            ret

        sus_slide_porta_target_reached:

            # clear slide flag
            and byte ptr [si + CHANNEL_FLAGS], ~CHAN_FLAG_PITCH_EFFECT_MASK

            # set freq = target_freq
            # return freq in bx
            mov [si + CHANNEL_FREQ], ax
            mov bx, ax

            ret

    sus_not_slide_porta:

    ret
