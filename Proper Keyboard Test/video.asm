;*******************************************************************************
; video.asm
; Printing things to the screen
;*******************************************************************************

;*******************************************************************************
; FUNCTION: byte get_attribute()
; Gets the current attribute byte used for printing
;
; Parameters: N/A
; Returns:
; - A.lo: (byte) Attribute
;*******************************************************************************
get_attribute:
    LD.B A, [IY+gp.attribute]
    RET

;*******************************************************************************
; FUNCTION: byte get_attribute()
; Sets the current attribute byte used for printing
;
; Parameters:
; - A.lo: (byte) Attribute
; Returns: N/A
;*******************************************************************************
set_attribute:
    LD.B [IY+gp.attribute], A
    RET

;*******************************************************************************
; FUNCTION: (byte, byte) get_cursor()
; Gets the current cursor position
;
; Parameters: N/A
; Returns:
; - A.lo: (byte) Cursor Row
; - L.lo: (byte) Cursor Column
;*******************************************************************************
get_cursor:
    XOR A, A
    IN.B A, [ports.vdp_cur_row]
    XOR L, L
    IN.B L, [ports.vdp_cur_col]
    RET

;*******************************************************************************
; FUNCTION: void set_cursor(byte, byte)
; Sets the current cursor position
;
; Parameters:
; - A: (byte) Cursor Row
; - L: (byte) Cursor Column
; Returns: N/A
;*******************************************************************************
set_cursor:
    OUT.B [ports.vdp_cur_row], A
    OUT.B [ports.vdp_cur_col], L
    RET

;*******************************************************************************
; FUNCTION: void set_cursor_enabled(bool)
; Sets whether the cursor is enabled
;
; Parameters:
; - A: (bool) Enabled 
; Returns: N/A
;*******************************************************************************
set_cursor_enabled:
    TST A, A                            ; Is A zero?
    JR.B Z, .no_set                     ; Yes, skip setting the flag
    LD.B A, flags.vdp_state_cursor      ; No, load the bit to set
.no_set:
    IN.B L, [ports.vdp_state]           ; Load current state
    AND.B L, ~flags.vdp_state_cursor    ; Clear cursor enable bit
    OR.B L, A                           ; Set new cursor enable bit
    OUT.B [ports.vdp_state], L          ; Store new state
    RET

;*******************************************************************************
; FUNCTION: void putc(char c)
; Puts a character to the screen at the cursor, respecting control characters
;
; Parameters:
; - A: (byte) Character to print
; Returns: N/A
;*******************************************************************************
putc:
    CP.B A, '\0'                        ; Null?
    RET Z                               ; Yes, return
    CP.B A, '\n'                        ; Newline?
    JR.B NZ, .1                         ; No, next check
    CR newline                          ; Yes, run newline routine
    RET
.1:
    CP.B A, '\r'                        ; CR?
    JR.B NZ, .2                         ; No, next check
    CR get_cursor                       ; Get cursor position
    XOR.B L, L                          ; Clear column
    CR set_cursor                       ; Update cursor position
    RET
.2:
    CP.B A, '\b'                        ; Backspace?
    JR.B NZ, .3                         ; No, next check
    CR unadvance_cursor                 ; Yes, back up cursor
    CR get_cursor                       ; Get cursor position
    CR cursor_to_ptr                    ; Get a pointer to vram
    XOR A, A                            ; Clear char and attribute
    LD [HL], A                          ; Store to vram
    RET                                 ; Don't advance cursor
.3:
    CP.B A, '\t'                        ; Tab?
    JR.B NZ, .normal                    ; No, next check
    CR insert_tab                       ; Yes, insert tab
    RET
.normal:
    PUSH AF                             ; Save character
    CR get_cursor                       ; Get cursor position
    CR cursor_to_ptr                    ; Get a pointer to vram
    POP AF                              ; Restore cursor
    EXH A                               ; Move char to A.hi
    LD.B A, [IY+gp.attribute]           ; Load attribute into A.lo
    EXH A                               ; Swap to correct char, attribute pair
    LD [HL], A                          ; Store pair to vram
    CR advance_cursor                   ; Advance the cursor
    RET

;*******************************************************************************
; FUNCTION: void puts(const char* c, int length)
; Puts a counted string to the screen at the cursor, respecting control
; characters
;
; Parameters:
; - HL: (dword) String to print
; - A: (word) Length of the string
; Returns: N/A
;*******************************************************************************
puts:
    JAZ .end                            ; If count is 0, return
    PUSH BC                             ; Save BC
    PUSH DE                             ; Save DE
    LD B, A                             ; Use B as counter
    LD DE, HL                           ; Use DE as pointer
.loop:
    LD.B A, [DE]                        ; Load character
    CR putc                             ; Put char
    INC DE                              ; Increment string pointer
    DJNZ .loop                          ; Iterate

    POP DE                              ; Restore DE
    POP BC                              ; Restore BC
.end:
    RET

;*******************************************************************************
; FUNCTION: void advance_cursor()
; Advances the cursor by one column, moving rows and scrolling up as needed.
;
; Parameters: N/A
; Returns: N/A
;*******************************************************************************
advance_cursor:
    CR get_cursor                       ; Get cursor position
    INC.B L                             ; Increment column
    CP.B L, vid_columns                 ; >columns?
    JR.B C, .no_newline                 ; No, return
    CR newline                          ; Yes, go to a new line
.no_newline:
    CR set_cursor
    RET

;*******************************************************************************
; FUNCTION: void newline()
; Advances the cursor by 1 row, scrolling up as needed
;
; Parameters: N/A
; Returns: N/A
;*******************************************************************************
newline:
    CR get_cursor                       ; Get cursor
    XOR.B L, L                          ; Column = 0
    INC.B A                             ; Increment row
    CP.B A, vid_rows                    ; >rows?
    JR.B C, .no_scroll                  ; No, don't scroll
    DEC.B A                             ; Yes, undo increment
    PUSH AF                             ; Save row
    PUSH HL                             ; Save column
    CR scroll_up                        ; Scroll up
    POP HL                              ; This code needs some optimization
    POP AF
.no_scroll:
    CR set_cursor                       ; Set new cursor
    RET

;*******************************************************************************
; FUNCTION: void unadvance_cursor()
; Backs up the cursor by one column, moving rows as needed. Does not scroll.
;
; Parameters: N/A
; Returns: N/A
;*******************************************************************************
unadvance_cursor:
    CR get_cursor                       ; Get cursor
    TST.B L, L                          ; Column == 0?
    JR.B Z, .dec_row                    ; Yes, decrement row
    DEC.B L                             ; No, decrement column
    JR.B .end                           ; End
.dec_row:
    TST.B A, A                          ; Row == 0?
    JR.B Z, .end                        ; Yes, end
    DEC.B A                             ; No, decrement row
    LD.B L, vid_columns-1               ; Move column to end of row
.end:
    CR set_cursor
    RET

;*******************************************************************************
; FUNCTION: void scroll_up()
; Scrolls the screen up by 1 row. Does not move the cursor.
;
; Parameters: N/A
; Returns: N/A
;*******************************************************************************
scroll_up:
.copied_vram_size: .EQU (80 * 25) * 2
    PUSH BC
    PUSH DE

    LD HL, vram + (vid_columns * 2)
    LD DE, vram
    LD BC, (.copied_vram_size - (vid_columns * 2)) / 2
    BLD I, R, WORD

    LD HL, vram + .copied_vram_size - (vid_columns * 2)
    LD DE, vram + .copied_vram_size - (vid_columns * 2) + 2
    LD BC, vid_columns - 1
    LD [HL], 0
    BLD I, R, WORD

    POP DE
    POP BC
    RET

;*******************************************************************************
; FUNCTION: byte* cursor_to_ptr(byte, byte)
; Converts a cursor position to a VRAM pointer. Does not do bounds checks.
;
; Parameters:
; - A: (byte) Cursor Row
; - L: (byte) Cursor Column
; Returns: N/A
;*******************************************************************************
cursor_to_ptr:
    ; index = (y * columns + x)
    ; return &vram[index]
    EXH A                               ; Move row into L.hi
    LD.B A, vid_columns                 ; Load columns into L.lo
    MLT A                               ; y * columns
    AND L, 0x00FF                       ; Clear high byte of column
    ADD A, L                            ; (y * columns) + x
    LD HL, vram                         ; Base pointer
    LEA HL, A, WORD                     ; Index into vram (char, attr) members
    RET

;*******************************************************************************
; FUNCTION: void insert_tab()
; Increments the cursor, then repeats until column is a multiple of 8
;
; Parameters: N/A
; Returns: N/A
;*******************************************************************************
insert_tab:
    CR advance_cursor
    CR get_cursor
    AND.B L, 8-1
    JR.B NZ, insert_tab
    RET
