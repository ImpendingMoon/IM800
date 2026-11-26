;*******************************************************************************
; File: main.asm
; Contains the reset vector and includes all other files.
; Target this file when assembling
;*******************************************************************************

    .ORG 0x00000000
reset_vector:
    .DEFD start

start:
    LD HL, gp                           ; Clear global data with LDIR trick
    LD DE, gp+2
    LD.W [HL], 0                        ; Seed 0
    LD BC, gp.size / 2 - 1              ; /2 for word size, -1 for seed 0
    BLD I, R, WORD

    LD SP, user_stack_top               ; Setup user stack

    CALL kbd_setup                      ; Initialize keyboard
    CALL vdp_setup                      ; Initialize video

    LD I, ivt >> 10                     ; Load IVT
    IM 2                                ; Set interrupt mode
    EI                                  ; Enable interrupts

    BKPT 0

    ; TEMP routine
    LD A, 0x0000                        ; Service: Set Video Enabled
    LD L, flag_vdp_enable | flag_vdp_cursor ; Enable video and cursor
    RST 0x82                            ; Call service

    LD A, 0x0002                        ; Service: Set Character Attribute
    LD.B L, 0x07                        ; Grey on black
    RST 0x82                            ; Call service

    LD A, 0x000E                        ; Service: Set Cell
    LD L, 0x0000                        ; Position (0, 0)
    LD H, 0x1F00 | '>'                  ; White on blue gt char
    RST 0x82                            ; Call service

 .loop:
     LD A, 0x000B                        ; Service: Draw String Advanced
     LD HL, lorem
     RST 0x82                            ; Call service
     LD B, -1                            ; Wait a bit
     DJNZ $
     JR.B .loop

;.loop:
;    LD A, 0x03                          ; Service: Get Char
;    RST 0x81                            ; Call keyboard service
;    LD.B L, A                           ; Move char to L
;    LD A, 0x0A                          ; Service: Draw Char Advanced
;    RST 0x82                            ; Call video service
;    JR.B .loop

    BKPT 0

.end:
    HALT
    JR.B .end

lorem:
.DEFB "\tLorem ipsum dolor sit amet, consectetur adipiscing elit. Sed ut laoreet\n"
.DEFB "risus. Quisque sit amet nibh sagittis, suscipit massa non, interdum nulla.\n"
.DEFB "Quisque dignissim eget magna vel eleifend. Nulla id tortor eu ligula hendrerit\n"
.DEFB "ornare eu sodales tellus. Vivamus varius purus ut neque ultrices, vel maximus\n"
.DEFB "nisi tincidunt. Cras pulvinar, est et dictum molestie, leo tellus iaculis\n"
.DEFB "turpis, eget sagittis dolor leo non est. Cras hendrerit diam at risus dictum,\n"
.DEFB "non sollicitudin leo fringilla. Integer egestas dui arcu. Ut id efficitur nisl.\n"
.DEFB "Mauris pulvinar pharetra interdum.\n"
.DEFB "\n"
.DEFB "\tAliquam rutrum metus vel mi vulputate pulvinar. Aliquam posuere quam\n"
.DEFB "nunc, vitae ornare odio elementum et. Pellentesque habitant morbi tristique\n"
.DEFB "senectus et netus et malesuada fames ac turpis egestas. Quisque quis dolor\n"
.DEFB "rutrum, sagittis arcu at, aliquet risus. Duis in vulputate ligula. Pellentesque\n"
.DEFB "faucibus viverra massa, quis rutrum ipsum rutrum id. Nullam sagittis ante\n"
.DEFB "sapien. Nullam at nisi auctor, vestibulum orci nec, pulvinar nibh. In vulputate\n"
.DEFB "nisi eget lacus bibendum auctor.\n"
.DEFB "\n"
.DEFB "\tVestibulum eleifend, ex sodales vestibulum venenatis, erat lacus\n"
.DEFB "malesuada leo, rhoncus mollis lacus justo ut elit. Morbi in ex eget nulla\n"
.DEFB "efficitur pellentesque. Suspendisse semper ac metus id faucibus. Maecenas vitae\n"
.DEFB "nulla tortor. Ut rutrum purus ipsum, et dapibus mi porta a. Nam a lacus\n"
.DEFB "fringilla, tempor dolor sit amet, porttitor urna. Vivamus aliquam facilisis est\n"
.DEFB "vel sodales. Maecenas gravida rutrum pretium. Vestibulum convallis sem ac lacus\n"
.DEFB "ultrices, in venenatis magna laoreet.\n"
.DEFB "\n"
.DEFB "\tVivamus rutrum cursus est eu feugiat. Proin condimentum felis ut sem\n"
.DEFB "pretium laoreet. Nulla vitae purus feugiat, feugiat lacus at, hendrerit mi. In\n"
.DEFB "purus enim, convallis vel ligula vel, pellentesque sodales nibh. Vivamus eget\n"
.DEFB "nibh ipsum. Praesent varius, ex sed aliquet vestibulum, erat libero fermentum\n"
.DEFB "odio, a sollicitudin elit odio sed mauris. Aenean imperdiet leo nec tellus\n"
.DEFB "placerat imperdiet. Morbi congue est eget mauris tincidunt dapibus. Duis\n"
.DEFB "aliquam vestibulum lacus non finibus. In eleifend efficitur nulla, sit amet\n"
.DEFB "convallis lacus convallis at. Fusce sodales urna ligula. Vestibulum ut sodales\n"
.DEFB "risus. Maecenas sed lectus turpis. Nulla ut ornare diam.\n"
.DEFB "\n"
.DEFB 0

cat:
.DEFB "       _                        \n"
.DEFB "       \\`*-.                    \n"
.DEFB "        )  _`-.                 \n"
.DEFB "       .  : `. .                \n"
.DEFB "       : _   '  \\               \n"
.DEFB "       ; *` _.   `*-._          \n"
.DEFB "       `-.-'          `-.       \n"
.DEFB "         ;       `       `.     \n"
.DEFB "         :.       .        \\    \n"
.DEFB "         . \\  .   :   .-'   .   \n"
.DEFB "         '  `+.;  ;  '      :   \n"
.DEFB "         :  '  |    ;       ;-. \n"
.DEFB "         ; '   : :`-:     _.`* ;\n"
.DEFB "[bug] .*' /  .*' ; .*`- +'  `*' \n"
.DEFB "      `*-*   `*-*  `*-*'        \n"
.DEFB 0

%include "../external.inc"
%include "constants.asm"

%include "internal/keyboard.asm"
%include "internal/video.asm"
%include "service/core.asm"
%include "service/keyboard.asm"
%include "service/video.asm"
%include "strings.asm"
%include "tables.asm"
%include "ivt.asm"
