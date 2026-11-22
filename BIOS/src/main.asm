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

    BKPT 0

    LD SP, stack_top

    CALL kbd_setup

    LD I, ivt >> 10
    IM 2
    EI

    LD A, 0x0003
    RST 0x81

    BKPT 0

.end:
    HALT
    JR.B .end

%include "../external.inc"
%include "constants.asm"

%include "internal/keyboard.asm"
%include "service/core.asm"
%include "service/keyboard.asm"
%include "strings.asm"
%include "tables.asm"
%include "ivt.asm"
