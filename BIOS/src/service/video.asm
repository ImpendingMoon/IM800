;*******************************************************************************
; File: service/keyboard.asm
; Implementations of Video Services
;*******************************************************************************

;*******************************************************************************
; Function: svcv_dispatch
; Video service dispatcher
; Parameters:
; - A: (word) service number
; Returns:
; - Returns called service values
;*******************************************************************************
svcv_dispatch:
    CP.B A, .table_count                ; A > table count?
    JR.B NC, .bad                       ; Yes, bad call
    PUSH HL                             ; No, save HL to load table
    LD HL, .dispatch_table              ; Load table address
    AND A, 0x00FF                       ; Clear upper byte
    LEA HL, A, WORD                     ; Index into table
    LD A, [HL]                          ; Load relative jump address
    POP HL                              ; Restore HL
    PUSH IY                             ; Save user IY
    LD IY, gp                           ; Load BIOS global pointer
    LD [IY+gp.svc_saved_sp], SP         ; Save user SP
    LD SP, svc_stack_top                ; Load service SP top
    CR A                                ; Call relative service
.relative_target:
    LD SP, [IY+gp.svc_saved_sp]         ; Restore user SP
    POP IY                              ; Restore user IY
    RET                                 ; Return with service values
.bad:
    SCF                                 ; Set carry, error
    LD A, err_no_service                ; No service
    RET

.dispatch_table:
    .DEFW svcv_get_video_version - .relative_target
    .DEFW svcv_set_video_enabled - .relative_target
    .DEFW svcv_set_video_mode - .relative_target
    .DEFW svcv_set_character_attribute - .relative_target
    .DEFW svcv_get_character_attribute - .relative_target
    .DEFW svcv_set_cursor_position - .relative_target
    .DEFW svcv_get_cursor_position - .relative_target
    .DEFW svcv_draw_char - .relative_target
    .DEFW svcv_draw_string - .relative_target
    .DEFW svcv_draw_cell - .relative_target
    .DEFW svcv_draw_cell_string - .relative_target
    .DEFW svcv_draw_char_advanced - .relative_target
    .DEFW svcv_draw_string_advanced - .relative_target
    .DEFW svcv_scroll_up - .relative_target
    .DEFW svcv_scroll_down - .relative_target
    .DEFW svcv_set_cell - .relative_target
    .DEFW svcv_get_cell - .relative_target
.table_count: .EQU ($-.dispatch_table) / 2

;*******************************************************************************
; Service: Get Video Version
; Service Number: 0x00
; Gets the Video Service version
; Parameters: None
; Returns:
; - A.lo: (byte) Major version number
; - A.hi: (byte) Minor version number
;*******************************************************************************
svcv_get_video_version:
    LD A, (bios_minor_version << 8) | bios_major_version
    TST A, A                            ; Clear carry, no failure
    RET

;*******************************************************************************
; Service: Set Video Enabled
; Service Number: 0x01
; Enables or disables video output and cursor
; Parameters:
; - L.lo: Bitfield
;  - b0: Video Enabled
;  - b1: Cursor Enabled
;  - b2-b7: 0
; Returns: None
;*******************************************************************************
svcv_set_video_enabled:
    AND.B L, 0x03                       ; Clear unused bits
    OUT.B [port_vdp_state], L           ; Write new state
    TST A, A
    RET

;*******************************************************************************
; Service: Set Video Mode
; Service Number: 0x02
; Sets the current video mode
; Parameters:
; - L.lo: (byte) Mode
; Returns: None
;*******************************************************************************
svcv_set_video_mode:
    OUT.B [port_vdp_mode], L            ; Write new mode
    TST A, A
    RET

;*******************************************************************************
; Service: Set Character Attribute
; Service Number: 0x03
; Sets the attribute byte used by text mode printing
; Parameters:
; - L.lo: (byte) Attribute
; Returns: None
;*******************************************************************************
svcv_set_character_attribute:
    LD.B [IY+gp.vdp_attribute], L
    TST A, A
    RET

;*******************************************************************************
; Service: Get Character Attribute
; Service Number: 0x04
; Gets the attribute byte used by text mode printing
; Parameters: None
; Returns:
; - A.lo: (byte) Attribute
;*******************************************************************************
svcv_get_character_attribute:
    LD.B A, [IY+gp.vdp_attribute]
    TST A, A
    RET

;*******************************************************************************
; Service: Set Cursor Position
; Service Number: 0x05
; Sets the cursor position (0-based)
; Parameters:
; - L.lo: (byte) Cursor Column
; - L.hi: (byte) Cursor Row
; Returns: None
;*******************************************************************************
svcv_set_cursor_position:
    LD.B A, L                           ; Move column to A.lo
    CP.B A, vdp_mode0_cols              ; > columns?
    JR.B NC, .out_of_bounds             ; Yes, error
    EXH L                               ; Move row to L.lo
    CP.B L, vdp_mode0_rows              ; < rows?
    JR.B NC, .out_of_bounds             ; Yes, error

    LD.B [IY+gp.vdp_col], A             ; Set new column
    LD.B [IY+gp.vdp_row], L             ; Set new row

    CR vdp_write_cursor                 ; Write cursor position to VDP

    TST A, A
    RET
.out_of_bounds:
    SCF
    LD A, err_range
    RET

;*******************************************************************************
; Service: Get Cursor Position
; Service Number: 0x06
; Gets the cursor position (0-based)
; Parameters: None
; Returns:
; - A.lo: (byte) Cursor Column
; - A.hi: (byte) Cursor Row
;*******************************************************************************
svcv_get_cursor_position:
    LD.B A, [IY+gp.vdp_row]
    EXH A
    LD.B A, [IY+gp.vdp_col]
    TST.B A, A
    RET

;*******************************************************************************
; Service: Draw Char
; Service Number: 0x07
; Draws a character to the screen with the cursor and attribute state, then
; advances the cursor. Does not handle special characters like tab, newline, or
; backspace. Does not scroll the screen.
; Parameters:
; - L.lo: (byte) Character
; Returns: None
;*******************************************************************************
svcv_draw_char:
    PUSH BC
    LD C, L                             ; Move character to saved register
    LD.B A, [IY+gp.vdp_row]             ; Get cursor position
    EXH A
    LD.B A, [IY+gp.vdp_col]
    LD B, A                             ; Move to saved register
    CR vdp_cursor_to_ptr                ; Convert to VRAM pointer

    EXH C                               ; Move character to C.hi
    LD.B C, [IY+gp.vdp_attribute]       ; Load attribute to C.lo
    EXH C                               ; Move to VRAM order
    LD.W [HL], C                        ; Store cell in VRAM

    INC.B B                             ; Increment column
    CP.B B, vdp_mode0_cols              ; > columns?
    JR.B C, .end                        ; No, end
    EXH B                               ; Yes, move row to B.lo
    INC B                               ; Increment row
    CP.B B, vdp_mode0_rows              ; > rows?
    JR.B NC, .out_of_bounds             ; Yes, report error
    LD.B [IY+gp.vdp_row], B             ; Set new row
    XOR B, B                            ; Column = 0
.end:
    LD.B [IY+gp.vdp_col], B             ; Set new column
    POP BC
    TST.B A, A
    RET

.out_of_bounds:
    ; Move cursor to end of the screen
    LD.B [IY+gp.vdp_col], vdp_mode0_cols-1 
    LD.B [IY+gp.vdp_row], vdp_mode0_rows-1

    CR vdp_write_cursor                 ; Write cursor position to VDP
    POP DE
    POP BC
    SCF
    LD A, err_range
    RET

;*******************************************************************************
; Service: Draw String
; Service Number: 0x08
; Draws a null-terminated string of characters to screen starting at the cursor
; and with the attribute state, then advances the cursor. Does not handle
; special characters like tab, newline, or backspace. Does not scroll the screen
; Parameters:
; - HL: (dword) Pointer to string
; Returns: None
;*******************************************************************************
svcv_draw_string:
    PUSH BC
    PUSH DE

    LD BC, vram+vdp_mode0_vram_size     ; VRAM pointer limit
    LD DE, HL                           ; Move string to saved register
    LD.B A, [IY+gp.vdp_row]             ; Get cursor position
    EXH A
    LD.B A, [IY+gp.vdp_col]
    CR vdp_cursor_to_ptr                ; Convert to VRAM pointer

    LD.B A, [IY+gp.vdp_attribute]       ; Load attribute to A.lo
    EXH A                               ; Move to A.hi
.loop:
    CP HL, BC                           ; Past screen size?
    JR NC, .out_of_bounds               ; Yes, report out of bounds
    LD.B A, [DE]                        ; Load character from string
    TST.B A, A                          ; End of string?
    JR.B Z, .end                        ; Yes, end
    LD.W [HL], A                        ; Write cell to VRAM
    INC HL                              ; Point to next cell
    INC HL
    INC DE                              ; Point to next character
    JR.B .loop                          ; Iterate
.end:
    CR vdp_ptr_to_cursor                ; Convert pointer to cursor
    LD.B [IY+gp.vdp_col], A             ; Save new column
    EXH A                               ; Move row to A.lo
    LD.B [IY+gp.vdp_row], A             ; Save new row

    CR vdp_write_cursor                 ; Write cursor position to VDP
    POP DE
    POP BC
    TST A, A                            ; Clear carry
    RET

.out_of_bounds:
    ; Move cursor to end of the screen
    LD.B [IY+gp.vdp_col], vdp_mode0_cols-1 
    LD.B [IY+gp.vdp_row], vdp_mode0_rows-1

    CR vdp_write_cursor                 ; Write cursor position to VDP
    POP DE
    POP BC
    SCF
    LD A, err_range
    RET

;*******************************************************************************
; Service: Draw Cell
; Service Number: 0x09
; Draws a character and attribute to the screen at the cursor, then advances the
; cursor. Does not handle special characters like tab, newline, or backspace.
; Does not scroll the screen.
; Parameters:
; - L.lo: (byte) Character
; - L.hi: (byte) Attribute
; Returns: None
;*******************************************************************************
svcv_draw_cell:
    PUSH BC
    LD C, L                             ; Move cell to saved register
    LD.B A, [IY+gp.vdp_row]             ; Get cursor position
    EXH A
    LD.B A, [IY+gp.vdp_col]
    LD B, A                             ; Move to saved register
    CR vdp_cursor_to_ptr                ; Convert to VRAM pointer

    LD.W [HL], C                        ; Store cell in VRAM

    INC.B B                             ; Increment column
    CP.B B, vdp_mode0_cols              ; > columns?
    JR.B C, .end                        ; No, end
    EXH B                               ; Yes, move row to B.lo
    INC B                               ; Increment row
    CP.B B, vdp_mode0_rows              ; > rows?
    JR.B NC, .out_of_bounds             ; Yes, out of bounds
    LD.B [IY+gp.vdp_row], B             ; Set new row
    XOR B, B                            ; Column = 0
.end:
    LD.B [IY+gp.vdp_col], B             ; Set new column
    CR vdp_write_cursor                 ; Write cursor position to VDP
    POP BC
    TST.B A, A
    RET

.out_of_bounds:
    ; Move cursor to end of the screen
    LD.B [IY+gp.vdp_col], vdp_mode0_cols-1 
    LD.B [IY+gp.vdp_row], vdp_mode0_rows-1

    CR vdp_write_cursor                 ; Write cursor position to VDP
    POP DE
    POP BC
    SCF
    LD A, err_range
    RET

;*******************************************************************************
; Service: Draw Cell String
; Service Number: 0x0A
; Draws a null-terminated string of characters and attributes to the screen
; starting at the cursor, then advances the cursor. Does not handle characters
; like tab, newline, or backspace. Does not scroll the screen.
; - A null terminator is a 0 in the character and attribute.
; - Cells are read as the character first, followed by the attribute.
; Parameters:
; - HL: (dword) Pointer to string
; Returns: None
;*******************************************************************************
svcv_draw_cell_string:
    PUSH BC
    PUSH DE

    LD BC, vram+vdp_mode0_vram_size     ; VRAM pointer limit
    LD DE, HL                           ; Move string to saved register
    LD.B A, [IY+gp.vdp_row]             ; Get cursor position
    EXH A
    LD.B A, [IY+gp.vdp_col]
    CR vdp_cursor_to_ptr                ; Convert to VRAM pointer

.loop:
    CP HL, BC                           ; Past screen size?
    JR NC, .out_of_bounds               ; Yes, report out of bounds
    LD A, [DE]                          ; Load cell from string
    TST A, A                            ; End of string?
    JR.B Z, .end                        ; Yes, end
    LD.W [HL], A                        ; Write cell to VRAM
    INC HL                              ; Point to next vram cell
    INC HL
    INC DE                              ; Point to next string cell
    INC DE
    JR.B .loop                          ; Iterate
.end:
    CR vdp_ptr_to_cursor                ; Convert pointer to cursor
    LD.B [IY+gp.vdp_col], A             ; Save new column
    EXH A                               ; Move row to A.lo
    LD.B [IY+gp.vdp_row], A             ; Save new row
    CR vdp_write_cursor                 ; Write cursor position to VDP

    POP DE
    POP BC
    TST A, A                            ; Clear carry
    RET

.out_of_bounds:
    ; Move cursor to end of the screen
    LD.B [IY+gp.vdp_col], vdp_mode0_cols-1 
    LD.B [IY+gp.vdp_row], vdp_mode0_rows-1
    CR vdp_write_cursor                 ; Write cursor position to VDP

    POP DE
    POP BC
    SCF
    LD A, err_range
    RET

;*******************************************************************************
; Service: Draw Char Advanced
; Service Number: 0x0B
; Draws a character to the screen with the cursor and attribute state, then
; advances the cursor. Handles special characters like tab, newline, and
; backspace. Scrolls the screen if at the end of the last row.
; Parameters:
; - L.lo: (byte) Character
; Returns: None
;*******************************************************************************
svcv_draw_char_advanced:
    PUSH BC

    CP.B L, '\n'                        ; Newline?
    JR.B NZ, .1                         ; No, next check
    CR vdp_newline                      ; Yes, newline routine
    JR.B .end
.1:
    CP.B L, '\r'                        ; Carriage return?
    JR.B NZ, .2                         ; No, next check
    LD.B [IY+gp.vdp_col], 0             ; Yes, set column to 0
    JR.B .end
.2:
    CP.B L, '\t'                        ; Tab?
    JR.B NZ, .3                         ; No, next check
    CR vdp_advance_tab                  ; Yes, tab routine
    JR.B .end
.3:
    CP.B L, '\b'                        ; Backspace?
    JR.B NZ, .4                         ; No, next check
    CP.B [IY+gp.vdp_col], 0             ; Yes, is column 0?
    JR.B Z, .end                        ; Yes, nothing to do
    DEC.B [IY+gp.vdp_col]               ; No, decrement column
    LD.B A, [IY+gp.vdp_row]             ; Get cursor position

    EXH A
    LD.B A, [IY+gp.vdp_col]
    LD B, A                             ; Move to saved register
    CR vdp_cursor_to_ptr                ; Convert to VRAM pointer

    LD.B [HL], ' '                      ; Write space to cell
    JR.B .end                           ; Do not increment
.4:
    CP.B L, ' '                         ; >= space?
    JR.B C, .end                        ; No, non-printable
    CP.B L, '~' + 1                     ; <= ~?
    JR.B NC, .end                       ; No, non-printable
    LD C, L                             ; Move character to saved register
    LD.B A, [IY+gp.vdp_row]             ; Get cursor position
    EXH A
    LD.B A, [IY+gp.vdp_col]
    LD B, A                             ; Move to saved register
    CR vdp_cursor_to_ptr                ; Convert to VRAM pointer

    EXH C                               ; Move character to C.hi
    LD.B C, [IY+gp.vdp_attribute]       ; Load attribute to C.lo
    EXH C                               ; Move to VRAM order
    LD.W [HL], C                        ; Store cell in VRAM

    CR vdp_advance_cursor               ; Advance the cursor
.end:
    POP BC
    CR vdp_write_cursor                 ; Write cursor position to VDP
    TST A, A
    RET

;*******************************************************************************
; Service: Draw String Advanced
; Service Number: 0x0C
; Draws a null-terminated string of characters to the screen starting at the
; cursor and with the attribute state, then advances the cursor. Handles special
; characters like tab, newline, or backspace. Scrolls the screen if at the end
; of the last row.
; Parameters:
; - HL: (dword) Pointer to string
; Returns: None
;*******************************************************************************
svcv_draw_string_advanced:
    PUSH BC
    PUSH DE
    PUSH IX

    XOR B, B                            ; Clear B
    LD.B B, [IY+gp.vdp_attribute]       ; Load attribute to B.lo
    LD DE, HL                           ; Move string to saved register
.recalculate_hl:
    LD.B A, [IY+gp.vdp_row]             ; Get cursor position
    EXH A
    LD.B A, [IY+gp.vdp_col]
    CR vdp_cursor_to_ptr                ; Convert to VRAM pointer
.loop:
    LD.B A, [DE]                        ; Load char from string
    TST.B A, A                          ; End of string?
    JR Z, .end                          ; Yes, end
    INC DE                              ; Point to next character

    CP.B A, '\n'                        ; Newline?
    JR.B NZ, .1                         ; No, next check
    CR vdp_newline                      ; Yes, newline routine
    JR.B .recalculate_hl                ; Iterate
.1:
    CP.B A, '\r'                        ; Carriage return?
    JR.B NZ, .2                         ; No, next check
    LD.B [IY+gp.vdp_col], 0             ; Yes, set column to 0
    JR.B .recalculate_hl                ; Iterate
.2:
    CP.B A, '\t'                        ; Tab?
    JR.B NZ, .3                         ; No, next check
    CR vdp_advance_tab                  ; Yes, tab routine
    JR.B .recalculate_hl                ; Iterate
.3:
    CP.B A, '\b'                        ; Backspace?
    JR.B NZ, .4                         ; No, next check
    CP.B [IY+gp.vdp_col], 0             ; Yes, is column 0?
    JR.B Z, .loop                       ; Yes, nothing to do
    DEC.B [IY+gp.vdp_col]               ; No, decrement column
    DEC HL                              ; Decrement VRAM pointer
    DEC HL
    LD.B [HL], ' '                      ; Write space
    JR.B .loop                          ; Iterate
.4:
    CP.B A, ' '                         ; >= space?
    JR.B C, .loop                       ; No, non-printable
    CP.B A, '~' + 1                     ; <= ~?
    JR.B NC, .loop                      ; No, non-printable
    EXH A                               ; Move char to A.hi
    LD.B A, B                           ; Copy attribute to A.lo
    EXH A                               ; Move to VRAM order
    LD.W [HL], A                        ; Write normal char cell to VRAM
    LD IX, HL                           ; Save vram pointer
    CR vdp_advance_cursor               ; Advance the cursor
    LD HL, IX                           ; Restore vram pointer
    LD.B A, [IY+gp.vdp_col]             ; Read cursor col
    EXH A                               ; Move to A.hi
    LD.B A, [IY+gp.vdp_row]             ; Read cursor row
    CP A, vdp_mode0_rows - 1            ; At row 24, col 0 (pos after scroll)?
    JR.B NZ, .no_reset_hl               ; No, increment normally
    ; Yes, move HL to that exact position (hardcode instead of recalculating)
    LD HL, vram + vdp_mode0_cols * (vdp_mode0_rows - 1) * 2
    JR .loop
.no_reset_hl:
    INC HL                              ; Move HL to the next cell
    INC HL
    JR .loop                            ; Iterate
.end:
    CR vdp_write_cursor                 ; Write cursor position to VDP
    POP IX
    POP DE
    POP BC
    TST A, A                            ; Clear carry
    RET

;*******************************************************************************
; Service: Scroll Up
; Service Number: 0x0D
; Scrolls the screen up by N rows, then clears the bottom N lines. Does not
; move cursor.
; Parameters:
; - L: (word) Number of lines to scroll
; Returns: None
;*******************************************************************************
svcv_scroll_up:
    CP A, vdp_mode0_rows                ; > rows?
    JR.B C, .no_clamp                   ; No, skip
    LD A, vdp_mode0_rows                ; Yes, clamp
.no_clamp:
    LD A, L
    CR vdp_scroll_up
    TST A, A
    RET

;*******************************************************************************
; Service: Scroll Down
; Service Number: 0x0E
; Scrolls the screen down by N rows, then clears the top N lines. Does not move
; cursor.
; Parameters:
; - L: (word) Number of lines to scroll
; Returns: None
;*******************************************************************************
svcv_scroll_down:
    CP A, vdp_mode0_rows                ; > rows?
    JR.B C, .no_clamp                   ; No, skip
    LD A, vdp_mode0_rows                ; Yes, clamp
.no_clamp:
    LD A, L
    CR vdp_scroll_down
    TST A, A
    RET

;*******************************************************************************
; Service: Set Cell
; Service Number: 0x0F
; Gets the cell at the given cursor position
; Parameters:
; - L.lo: (byte) Cursor Column
; - L.hi: (byte) Cursor Row
; - H.lo: (byte) Character
; - H.hi: (byte) Attribute
; Returns: None
;*******************************************************************************
svcv_set_cell:
    PUSH BC
    LD B, H                             ; Save character
    LD A, L                             ; Move cursor to A
    CR vdp_cursor_to_ptr                ; Convert to VRAM pointer
    CP HL, vram+vdp_mode0_vram_size     ; Out of bounds?
    JR.B NC, .out_of_bounds             ; Yes, report
    LD [HL], B                          ; No, store cell
    POP BC
    TST A, A                            ; Clear carry
    RET

.out_of_bounds:
    POP BC
    SCF
    LD A, err_range
    RET

;*******************************************************************************
; Service: Get Cell
; Service Number: 0x10
; Gets the cell at the given cursor position
; Parameters:
; - L.lo: (byte) Cursor Column
; - L.hi: (byte) Cursor Row
; Returns:
; - A.lo: (byte) Character
; - A.hi: (byte) Attribute
;*******************************************************************************
svcv_get_cell:
    LD A, L
    CR vdp_cursor_to_ptr                ; Convert to VRAM pointer
    CP HL, vram+vdp_mode0_vram_size     ; Out of bounds?
    JR.B NC, .out_of_bounds             ; Yes, report
    LD A, [HL]                          ; No, load cell into A
    TST A, A                            ; Clear carry
    RET

.out_of_bounds:
    SCF
    LD A, err_range
    RET
