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

    LD HL, rom_ivt                      ; Copy IVT to RAM
    LD DE, ivt
    LD BC, rom_ivt.size / 2
    BLD I, R, WORD

    LD SP, init_stack_top               ; Setup initial stack

    CALL kbd_setup                      ; Initialize keyboard
    CALL vdp_setup                      ; Initialize video

    LD I, ivt >> 10                     ; Load IVT
    IM 2                                ; Set interrupt mode
    EI                                  ; Enable interrupts

    BKPT 0

    LD.B A, 0x01                        ; Service: Get System Information
    RST 0x80                            ; Core Service

    ; TEMP routine
    LD.B A, 0x01                        ; Service: Set Video Enabled
    LD L, flag_vdp_enable | flag_vdp_cursor ; Enable video and cursor
    RST 0x82                            ; Call service

    LD.B A, 0x03                        ; Service: Set Character Attribute
    LD.B L, 0x07                        ; Grey on black
    RST 0x82                            ; Call service

 .loop:
     LD.B A, 0x0C                       ; Service: Draw String Advanced
     LD HL, cat
     RST 0x82                           ; Call service
     LD B, -1                           ; Wait a bit
     DJNZ $
     JR.B .loop

    BKPT 0

.end:
    HALT
    JR.B .end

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
