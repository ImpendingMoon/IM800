;*******************************************************************************
; File: internal/video.asm
; Video internals
;*******************************************************************************

;*******************************************************************************
; Function: vdp_setup
; Sets up the video processor to be used
; Parameters: None
; Returns: None
;*******************************************************************************
vdp_setup:
    PUSH BC
    PUSH DE

    XOR A, A                            ; Start with video and cursor disabled
    OUT.B [port_vdp_mode], A
    OUT.B [port_vdp_state], A

    LD HL, vram                         ; Clear VRAM
    LD DE, vram + 2
    LD BC, vram.size / 2 - 1
    LD [HL], 0
    BLD I, R, WORD

    POP DE
    POP BC
    RET

;*******************************************************************************
; Function: vdp_cursor_to_ptr
; Converts a cursor position to a pointer into VRAM
; Parameters:
; - A.lo: (byte) Cursor Column
; - A.hi: (byte) Cursor Row
; Returns:
; - HL: (dword) Pointer into VRAM
;*******************************************************************************
vdp_cursor_to_ptr:
    ; Index = row * columns + col
    XOR L, L                            ; Clear L
    LD.B L, A                           ; Move column into L.lo
    LD.B A, vdp_mode0_cols              ; Move columns into A.lo
    MLT A                               ; Calculate row * columns
    ADD A, L                            ; Calculate row * columns + col
    LD HL, vram                         ; Point to VRAM
    LEA HL, A, WORD                     ; Point to cell
    RET

;*******************************************************************************
; Function: vdp_cursor_to_ptr
; Converts a pointer into VRAM into a cursor position. Does not do bounds check.
; Parameters:
; - HL: (dword) Pointer into VRAM
; Returns:
; - A.lo: (byte) Cursor Column
; - A.hi: (byte) Cursor Row
;*******************************************************************************
vdp_ptr_to_cursor:
    ; index = ptr - vram;
    ; col = index / 2 % columns
    ; row = index / 2 / columns
    SUB HL, vram                        ; Calculate ptr - vram
    SRL L, 1                            ; Calculate index / 2
    LD H, L                             ; Move index into H
    LD L, vdp_mode0_cols                ; Move columns into L
    DIV HL                              ; Calculate / (L) and % (H)
    LD.B A, L                           ; Move row to A.lo
    EXH A                               ; Move row to A.hi
    LD.B A, H                           ; Move col to A.lo
    RET

;*******************************************************************************
; Function: vdp_scroll_up
; Scrolls the screen up by N rows, then clears the bottom rows
; Parameters:
; - A: (word) Number of rows to scroll 
; Returns:
;*******************************************************************************
vdp_scroll_up:
    JAZ .early_return                   ; If no scrolling, skip
    PUSH BC
    PUSH DE
.loop:
    LD HL, vram + .row_size             ; Start at Row 1
    LD DE, vram                         ; Target Row 0
    LD BC, (.screen_size - .row_size) / 2 ; Copy 24 rows as words
    BLD I, R, WORD

    LD HL, vram + .screen_size - .row_size ; Start at Row 24
    LD DE, vram + .screen_size - .row_size + 2 ; Target +2
    LD BC, .row_size / 2 - 1            ; Copy 79 cells
    LD [HL], 0                          ; Seed 0
    BLD I, R, WORD                      ; Clear bottom row

    DEC A                               ; Decrement count
    JANZ .loop                          ; Iterate if more rows

    POP DE
    POP BC
.early_return:
    RET

.row_size: .EQU (vdp_mode0_cols * 2)
.screen_size: .EQU (vdp_mode0_rows * .row_size)

;*******************************************************************************
; Function: vdp_scroll_down
; Scrolls the screen down by N rows, then clears the top rows
; Parameters:
; - A: (word) Number of rows to scroll
; Returns:
;*******************************************************************************
vdp_scroll_down:
    JAZ .early_return                   ; If no scrolling, skip
    PUSH BC
    PUSH DE
.loop:
    LD HL, vram + .screen_size - .row_size - 2 ; Start at Row 23, last cell
    LD DE, vram + .screen_size - 2      ; Target Row 24, last cell
    LD BC, (.screen_size - .row_size) / 2 ; Copy 24 rows as words
    BLD D, R, WORD

    LD HL, vram                         ; Start at Row 0
    LD DE, vram + 2                     ; Target + 2
    LD BC, .row_size / 2 - 1            ; Copy 79 cells
    LD [HL], 0                          ; Seed 0
    BLD I, R, WORD                      ; Clear top row

    DEC A                               ; Decrement count
    JANZ .loop                          ; Iterate if more rows

    POP DE
    POP BC
.early_return:
    RET

.row_size: .EQU (vdp_mode0_cols * 2)
.screen_size: .EQU (vdp_mode0_rows * .row_size)

;*******************************************************************************
; FUNCTION: vdp_newline
; Advances the cursor by 1 row, scrolling up as needed if enabled
; Parameters:
; - A: (bool) Scroll
; Returns: None
;*******************************************************************************
vdp_newline:
    LD.B [IY+gp.vdp_col], 0             ; Set column to 0
    CP.B [IY+gp.vdp_row], vdp_mode0_rows-1 ; < final row?
    JR.B C, .no_scroll                  ; Yes, don't scroll
    LD A, 1                             ; No, scroll up by 1 row
    CR vdp_scroll_up
    RET                                 ; Return, leave row at end
.no_scroll:
    INC.B [IY+gp.vdp_row]               ; Increment row
    RET

;*******************************************************************************
; FUNCTION: vdp_advance_cursor
; Advances the cursor by 1 cell, scrolling up as needed
; Parameters: None
; Returns: None
;*******************************************************************************
vdp_advance_cursor:
    CP.B [IY+gp.vdp_col], vdp_mode0_cols-1 ; < final column?
    JR.B C, .no_newline                 ; Yes, skip
    CR vdp_newline                      ; No, print newline
    RET
.no_newline:
    INC.B [IY+gp.vdp_col]               ; Increment column
    RET

;*******************************************************************************
; FUNCTION: vdp_advance_tab
; Advances the cursor to the next multiple of 8
; Parameters: None
; Returns: None
;*******************************************************************************
vdp_advance_tab:
    CR vdp_advance_cursor               ; Advance cursor first
    LD.B A, [IY+gp.vdp_col]             ; Get column
    TST.B A, 8-1                        ; Multiple of 8?
    JR.B NZ, vdp_advance_tab            ; No, loop
    RET                                 ; Yes, return

;*******************************************************************************
; FUNCTION: vdp_write_cursor
; Saves the cursor stored in memory to the VDP
; Parameters: None
; Returns: None
;*******************************************************************************
vdp_write_cursor:
    LD.B A, [IY+gp.vdp_row]
    OUT.B [port_vdp_cur_row], A
    LD.B A, [IY+gp.vdp_col]
    OUT.B [port_vdp_cur_col], A
    RET
