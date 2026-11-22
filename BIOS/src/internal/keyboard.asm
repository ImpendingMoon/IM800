;*******************************************************************************
; File: internal/keyboard.asm
; Keyboard ISR
;*******************************************************************************

;*******************************************************************************
; Function: kbd_setup
; Sets up the keyboard to be used
; Parameters: None
; Returns: None
;*******************************************************************************
kbd_setup:
    LD.B A, flag_kbd_interrupt
    OUT.B [port_kbd_status], A
    RET

;*******************************************************************************
; Function: kbd_isr
; Keyboard interrupt service routine
; Parameters: N/A
; Returns: N/A
;*******************************************************************************
kbd_isr:
    PUSH AF
    PUSH BC
    PUSH HL
    PUSH IY

    LD IY, gp                           ; Set global pointer
    XOR B, B                            ; Clear B for indexing (LEA uses word)
    LD.B B, [IY+gp.sc_buf_w]            ; B = write index
    LD.B C, [IY+gp.sc_buf_r]            ; C = read index - 1
    DEC.B C
.loop:
    CP.B B, C                           ; Buffer full?
    JR.B Z, .end                        ; Yes, return immediately

    IN.B A, [port_kbd_scancode]         ; Read next scancode
    TST.B A, A                          ; Zero?
    JR.B Z, .end                        ; Yes, no scancodes left

    LD HL, gp + gp.sc_buf               ; Point to scancode buffer
    LEA HL, B, BYTE                     ; Index (recalc for index wraparound)
    LD.B [HL], A                        ; Store scancode in buffer

    INC.B B                             ; Increment write index
    JR.B .loop                          ; Iterate

.end:
    LD.B [IY+gp.sc_buf_w], B            ; Store updated write index

    POP IY
    POP HL
    POP BC
    POP AF
    EI
    RETI

;*******************************************************************************
; Function: kbd_is_key_available
; Returns whether a key is available to read. Enables interrupts
; Parameters: N/A
; Returns: N/A
;*******************************************************************************
kbd_is_key_available:
    DI
    LD.B A, [IY+gp.sc_buf_r]            ; Load read index
    SUB.B A, [IY+gp.sc_buf_w]           ; Calculate read - write
    JR.B Z, .no_key                     ; If zero, no key, keep zero for false
    LD.B A, 1                           ; Else, key, load 1 for true
.no_key:
    EI
    RET

;*******************************************************************************
; Function: kbd_get_scancode
; Returns the next scancode
; Parameters: N/A
; Returns:
; - A: (byte) Scancode
; - L: (bool) Released
;*******************************************************************************
kbd_get_scancode:
    PUSH BC
    
    XOR C, C                            ; Clear C for indexing
.loop:
    DI
    LD.B B, [IY+gp.sc_buf_w]            ; B = write index
    LD.B C, [IY+gp.sc_buf_r]            ; C = read index
    CP.B B, C                           ; B == C (buffer empty)?
    JR.W NZ, .read                      ; No, read the next scancode
    EI
    HALT                                ; Yes, wait for interrupt
    JR.W .loop                          ; Try again

.read:
    LD HL, gp + gp.sc_buf               ; Load base pointer
    LEA HL, C, BYTE                     ; sc_buf[sc_buf_r]
    LD.B A, [HL]                        ; Load scancode into A.lo

    INC.B [IY+gp.sc_buf_r]              ; Increment read index

    POP BC
    RET

;*******************************************************************************
; Function: kbd_get_keycode
; Parses and returns the next keycode from scancodes
; Parameters: N/A
; Returns: N/A
;*******************************************************************************
kbd_get_keycode:
    PUSH IX
    LD IX, SP
    SUB SP, .frame_size

    PUSH BC

    LD.B [IX-.extended_step], 0
    LD.B [IX-.pause_step], 0
    LD.B [IX-.keycode], 0
    LD.B [IX-.released], 0

.loop:
    CR kbd_get_scancode                 ; A = scancode
    XOR B, B                            ; Clear for later LEA
    LD.B B, [IX-.extended_step]         ; Load current extended step
    TST.B B, B                          ; Processing an extended scancode?
    JR.W Z, .check_in_pause             ; No, check for pause scancode
.handle_extended:                       ; Yes, handle extended scancode
    TST.B A, break_bit                  ; Is break bit set?
    JR.W Z, .ex_not_break               ; No, skip
    AND.B A, ~break_bit & 0xFF          ; Yes, clear the scancode bit
    LD.B [IX-.released], 1              ; Set released flag
.ex_not_break:
    XOR B, B                            ; Index counter
.ex_search_loop:
    CP B, ext_sc_to_kc.size / 2         ; In bounds?
    JR.W NC, .ex_search_not_found       ; No, scancode not found
    LD HL, ext_sc_to_kc                 ; Base pointer to linear search table
    LEA HL, B, WORD                     ; (scancode, keycode) ext_sc_to_kc[B]
    INC B                               ; B++
    CP.B A, [HL]                        ; Scancodes equal?
    JR.W NZ, .ex_search_loop            ; No, check next
.ex_search_found:
    INC HL                              ; Yes, point to keycode
    LD.B A, [HL]                        ; Load keycode from table
    LD.B [IX-.keycode], A               ; Store keycode
    JR.W .end                           ; End

.ex_search_not_found:
    LD.B [IX-.keycode], kc_null         ; Invalid keycode
    JR.W .end                           ; Skip to end

.check_in_pause:
    LD.B B, [IX-.pause_step]            ; Load current pause step
    TST.B B, B                          ; Processing a pause scancode?
    JR.W Z, .handle_normal              ; No, handle normally
.handle_pause:                          ; Yes, handle pause sequence
    LD HL, pause_sequence               ; Base pointer to search table
    LEA HL, B, BYTE                     ; pause_sequence[pause_step]
    LD.B C, [HL]                        ; Load expected byte
    CP.B A, C                           ; Match?
    JR.W NZ, .bad_pause                 ; No, bad sequence
    CP.B B, pause_sequence.size - 1     ; At the end of the sequence?
    JR.W NC, .pause_found               ; Yes, set keycode
    INC.B [IX-.pause_step]              ; No, increment step
    JR.W .loop                          ; Go again
.pause_found:
    LD.B [IX-.keycode], kc_pause        ; Yes, set keycode
    JR.W .end                           ; End
.bad_pause:
    LD.B [IX-.pause_step], 0            ; Clear pause step
    JR.W .handle_normal                 ; Retry processing

.handle_normal:
    CP.B A, ex_scancode                 ; Extended scancode?
    JR.W NZ, .not_extended              ; No, skip
    LD.B [IX-.extended_step], 1         ; Set extended step flag
    JR.W .loop                          ; Go again

.not_extended:
    CP.B A, pause_scancode              ; Start of pause scancode sequence?
    JR.W NZ, .not_pause                 ; No, skip
    LD.B [IX-.pause_step], 1            ; Set pause step counter
    JR.W .loop                          ; Go again

.not_pause:
    TST.B A, break_bit                  ; Is break bit set?
    JR.W Z, .not_break                  ; No, skip
    AND.B A, ~(break_bit) & 0xFF        ; Yes, clear the scancode bit
    LD.B [IX-.released], 1              ; Set released flag
.not_break:
    CP.B A, sc_to_kc.size               ; In bounds?
    JR.W C, .lookup                     ; Yes, index into table
    LD.B [IX-.keycode], kc_null         ; No, invalid keycode
    JR.W .end                           ; Skip to end
.lookup:
    LD BC, sc_to_kc                     ; Base pointer
    AND A, 0x00FF                       ; Clear high byte of A
    LEA BC, A, BYTE                     ; Index to sc_to_kc[scancode]
    LD.B A, [BC]                        ; Load keycode
    LD.B [IX-.keycode], A               ; Store scancode

.end:
    POP BC

    LD.B A, [IX-.keycode]               ; Move scancode to return register
    LD.B L, [IX-.released]              ; Move released to return register

    LD SP, IX
    POP IX
    RET

.extended_step: .EQU 1
.pause_step: .EQU .extended_step + 1
.keycode: .EQU .pause_step + 1
.released: .EQU .keycode + 1
.frame_size: .EQU .released + 1

;*******************************************************************************
; FUNCTION: byte kbd_update_keyflags(byte, bool)
; Updates keyflags based on the given keycode This should called for every
; keycode in order of arrival.
;
; Parameters:
; - A: (byte) Scancode
; - L: (bool) Released
; Returns:
; - A: (byte) Truncated KeyEvent flags
;*******************************************************************************
kbd_update_keyflags:
    LD.W H, [IY+gp.keyflags]            ; Load current keyflags
    TST.B L, L                          ; Released?
    JR.W Z, .no_release                 ; No, skip

    OR.B H, kf_release                  ; Set release flag

    CP.B A, kc_lshift                   ; Is modifier key?
    JR.W NZ, .1                         ; No, go to next check
    AND.W H, ~kf_lshift                 ; Yes, clear flag
    JR.W .calculate_combined            ; Break
.1:
    CP.B A, kc_rshift                   ; Is a modifier key?
    JR.W NZ, .2                         ; No, go to next check
    AND.W H, ~kf_rshift                 ; Yes, clear flag
    JR.W .calculate_combined            ; Break
.2:
    CP.B A, kc_lctrl                    ; Is a modifier key?
    JR.W NZ, .3                         ; No, go to next check
    AND.W H, ~kf_lctrl                  ; Yes, clear flag
    JR.W .calculate_combined            ; Break
.3:
    CP.B A, kc_rctrl                    ; Is a modifier key?
    JR.W NZ, .4                         ; No, go to next check
    AND.W H, ~kf_rctrl                  ; Yes, clear flag
    JR.W .calculate_combined            ; Break
.4:
    CP.B A, kc_lalt                     ; Is a modifier key?
    JR.W NZ, .5                         ; No, go to next check
    AND.W H, ~kf_lalt                   ; Yes, clear flag
    JR.W .calculate_combined            ; Break
.5:
    CP.B A, kc_ralt                     ; Is a modifier key?
    JR.W NZ, .calculate_combined        ; No, go to next check
    AND.W H, ~kf_ralt                   ; Yes, clear flag
    JR.W .calculate_combined            ; Break

.no_release:
    AND.B H, ~kf_release & 0xFF         ; Clear release flag

    CP.B A, kc_lshift                   ; Is modifier key?
    JR.W NZ, .6                         ; No, go to next check
    OR.W H, kf_lshift                   ; Yes, set flag
    JR.W .calculate_combined            ; Break
.6:
    CP.B A, kc_rshift                   ; Is modifier key?
    JR.W NZ, .7                         ; No, go to next check
    OR.W H, kf_rshift                   ; Yes, set flag
    JR.W .calculate_combined            ; Break
.7:
    CP.B A, kc_lctrl                    ; Is modifier key?
    JR.W NZ, .8                         ; No, go to next check
    OR.W H, kf_lctrl                    ; Yes, set flag
    JR.W .calculate_combined            ; Break
.8:
    CP.B A, kc_rctrl                    ; Is modifier key?
    JR.W NZ, .9                         ; No, go to next check
    OR.W H, kf_rctrl                    ; Yes, set flag
    JR.W .calculate_combined            ; Break
.9:
    CP.B A, kc_lalt                     ; Is modifier key?
    JR.W NZ, .10                        ; No, go to next check
    OR.W H, kf_lalt                     ; Yes, set flag
    JR.W .calculate_combined            ; Break
.10:
    CP.B A, kc_ralt                     ; Is modifier key?
    JR.W NZ, .11                        ; No, go to next check
    OR.W H, kf_ralt                     ; Yes, set flag
    JR.W .calculate_combined            ; Break
.11:
    CP.B A, kc_caps_lock                ; Is lock key?
    JR.W NZ, .12                        ; No, go to next check
    XOR.W H, kf_caps                    ; Yes, toggle flag
    JR.W .calculate_combined            ; Break
.12:
    CP.B A, kc_num_lock                 ; Is lock key?
    JR.W NZ, .13                        ; No, go to next check
    XOR.W H, kf_num                     ; Yes, toggle flag
    JR.W .calculate_combined            ; Break
.13:
    CP.B A, kc_scroll_lock              ; Is lock key?
    JR.W NZ, .calculate_combined        ; No, break
    XOR.W H, kf_scroll                  ; Yes, toggle flag

.calculate_combined:
    ; Clear combined keyflags
    AND.B H, ~(kf_shift | kf_ctrl | kf_alt)

    ; Is left shift or right shift pressed?
    TST.W H, kf_lshift | kf_rshift
    JR.B Z, .14                         ; No, next check
    OR.B H, kf_shift                    ; Yes, set flag
.14:
    ; Is left ctrl or right ctrl pressed?
    TST.W H, kf_lctrl | kf_rctrl
    JR.B Z, .15                         ; No, next check
    OR.B H, kf_ctrl                     ; Yes, set flag
.15:
    ; Is left alt or right alt pressed?
    TST.W H, kf_lalt | kf_ralt
    JR.B Z, .16                         ; No, return
    OR.B H, kf_alt                      ; Yes, set flag
.16:
    LD.W [IY+gp.keyflags], H            ; Save updated keyflags
    LD.B A, H                           ; Move KeyEvent flag subset to A
    RET

;*******************************************************************************
; FUNCTION: bool kbd_is_caps_kc
; Returns whether a keycode is affected by Caps Lock
;
; Parameters:
; - A: (Byte) Keycode
; Returns:
; - F: (Carry) Set if affected, cleared if not
;*******************************************************************************
kbd_is_caps_kc:
    ; Q-P, A-L, Z-M are sequential
    CP.B A, kc_q - 1                    ; >= Q?
    JR.B C, .1                          ; No, next check
    CP.B A, kc_p + 1                    ; <= P?
    RET C                               ; Yes, return with carry set
.1:
    CP.B A, kc_a - 1                    ; >= A?
    JR.B C, .2                          ; No, next check
    CP.B A, kc_l + 1                    ; <= L?
    RET C                               ; Yes, return with carry set
.2:
    CP.B A, kc_z - 1                    ; >= Z?
    JR.B C, .3                          ; No, next check
    CP.B A, kc_m + 1                    ; <= M?
    RET C                               ; Yes, return with carry set
.3:
    TST.B A, A                          ; Clear carry
    RET

;*******************************************************************************
; FUNCTION: bool kbd_is_num_kc
; Returns whether a keycode is affected by Num Lock
;
; Parameters:
; - A: (Byte) Keycode
; Returns:
; - F: (Carry) Set if affected, cleared if not
;*******************************************************************************
kbd_is_num_kc:
    ; 0-9 are sequential
    CP.B A, kc_kp_0 - 1                 ; >= 0?
    JR.B C, .clear_carry                ; No, clear carry
    CP.B A, kc_kp_9 + 1                 ; <= 9?
    RET C                               ; Yes, return with carry set
    CP.B A, kc_kp_period                ; == .?
    JR.B Z, .set_carry                  ; Yes, affected
.clear_carry:
    TST.B A, A                          ; No, clear carry
    RET
.set_carry:
    SCF
    RET
