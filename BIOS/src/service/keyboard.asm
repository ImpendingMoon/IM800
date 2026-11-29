;*******************************************************************************
; File: service/keyboard.asm
; Implementations of Keyboard Services
;*******************************************************************************

;*******************************************************************************
; Function: svck_dispatch
; Keyboard service dispatcher
; Parameters:
; - A: (word) service number
; Returns:
; - Returns called service values
;*******************************************************************************
svck_dispatch:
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
    .DEFW svck_get_keyboard_version - .relative_target
    .DEFW svck_set_keyboard_enabled - .relative_target
    .DEFW svck_is_key_available - .relative_target
    .DEFW svck_get_key - .relative_target
    .DEFW svck_get_char - .relative_target
    .DEFW svck_key_event_to_ascii - .relative_target
    .DEFW svck_get_current_key_flags - .relative_target
    .DEFW svck_clear_key_buffer - .relative_target
.table_count: .EQU ($-.dispatch_table) / 2

;*******************************************************************************
; Service: Get Keyboard Version
; Service Number: 0x00
; Gets the Keyboard Service version
; Parameters: None
; Returns:
; - A.lo: (byte) Major version number
; - A.hi: (byte) Minor version number
;*******************************************************************************
svck_get_keyboard_version:
    LD A, (bios_minor_version << 8) | bios_major_version
    TST A, A                            ; Clear carry, no failure
    RET

;*******************************************************************************
; Service: Set Keyboard Enabled
; Service Number: 0x01
; Enables or disables the keyboard, including keyboard interrupts
; Parameters:
; - L.lo: (bool) Enabled
; Returns: None
;*******************************************************************************
svck_set_keyboard_enabled:
    CP.B L, L                           ; Is L zero?
    JR.B Z, .no_enable                  ; Yes, don't enable
    LD.B L, flag_kbd_interrupt          ; Set interrupt bit
.no_enable:
    OUT.B [port_kbd_status], L          ; Save new interrupt bit
    TST A, A
    RET

;*******************************************************************************
; Service: Is Key Available
; Service Number: 0x02
; Returns whether a key is available to read.
; Parameters: None
; Returns:
; - A.lo: (bool) Key available
;*******************************************************************************
svck_is_key_available:
    PUSH AF                             ; Save EI bit
    DI                                  ; Disable interrupts
    LD.B L, [IY+gp.sc_buf_r]            ; Load read index
    SUB.B L, [IY+gp.sc_buf_w]           ; Calculate read - write
    JR.B Z, .no_key                     ; If zero, no key, keep zero for false
    LD.B L, 1                           ; Else, key, load 1 for true
.no_key:
    POP AF                              ; Restore EI
    LD.B A, L                           ; Move to return register
    TST A, A                            ; Clear carry
    RET

;*******************************************************************************
; Service: Get Key
; Service Number: 0x03
; Returns the next key event in the queue. Will block until one is available.
; Parameters: None
; Returns:
; - A.lo: (byte) Keycode
; - A.hi: (byte) Flags
;*******************************************************************************
svck_get_key:
    CALL kbd_get_keycode                ; Get the next keycode
    CP.B A, kc_null                     ; Is it null? (failed to parse)
    JR.B Z, svck_get_key                ; Yes, retry
    PUSH AF                             ; No, save keycode
    CALL kbd_update_keyflags            ; Update keyflags, returned in A.l
    EXH A                               ; Move flags to A.h
    POP HL                              ; Pop keycode to HL
    LD.B A, H                           ; Copy keycode to A.l
    TST A, A                            ; Clear carry
    RET

;*******************************************************************************
; Service: Get Char
; Service Number: 0x04
; Returns the next key pressed that is a printable ASCII character. Will block
; until one is available.
; Parameters: None
; Returns:
; - A.lo: (byte) ASCII character
;*******************************************************************************
svck_get_char:
    CALL svck_get_key                   ; Get next keycode
    CALL svck_key_event_to_ascii        ; Convert to ASCII
    CP.B A, '\0'                        ; Is it null?
    JR.B Z, svck_get_char               ; Yes, retry
    TST A, A                            ; Clear carry
    RET

;*******************************************************************************
; Service: Key Event to ASCII
; Service Number: 0x05
; Converts a key event to a printable ASCII character, or 0 '\0' if not
; printable.
; Parameters:
; - L.lo: (byte) Keycode
; - L.hi: (byte) Flags
; Returns:
; - A.lo: (byte) ASCII character
;*******************************************************************************
svck_key_event_to_ascii:
    TST A, (kf_release | kf_ctrl) << 8  ; Is control or release event?
    JR.B NZ, .non_printable             ; Yes, return 0

    TST A, kf_shift << 8                ; Shift pressed?
    JR.B NZ, .shift_pressed             ; Yes, use shifted keyset
    TST A, kf_caps << 8                 ; No, is caps lock enabled?
    JR.B Z, .no_caps                    ; No, other key
    CALL kbd_is_caps_kc                 ; Yes, is this kc modified by caps?
    JR.B C, .load_shifted               ; Yes, load shifted char
.no_caps:
    TST A, kf_num << 8                  ; Is num lock enabled?
    JR.B Z, .load_regular               ; No, regular key
    CALL kbd_is_num_kc                  ; Yes, is this kc modified by num?
    JR.B C, .load_shifted               ; Yes, load shifted char
.load_regular:
    AND A, 0x00FF                       ; Clear high byte of A for lookup
    CP.B A, kc_to_ascii.size            ; In bounds?
    JR.B NC, .non_printable             ; No, return 0
    LD HL, kc_to_ascii                  ; Yes, load table base pointer
    LEA HL, A, BYTE                     ; kc_to_ascii[keycode]
    LD.B A, [HL]                        ; Load char from table
    RET

.shift_pressed:
    TST A, kf_caps << 8                 ; No, is caps lock enabled?
    JR.B Z, .shift_no_caps              ; No, other key
    CALL kbd_is_caps_kc                 ; Yes, is this kc modified by caps?
    JR.B C, .load_regular               ; Yes, load regular char
.shift_no_caps:
    TST A, kf_num << 8                  ; Is num lock enabled?
    JR.B Z, .load_shifted               ; No, shifted key
    CALL kbd_is_num_kc                  ; Yes, is this kc modified by num?
    JR.B C, .load_regular               ; Yes, load regular char
.load_shifted:
    AND A, 0x00FF                       ; Clear high byte of A for lookup
    CP.B A, kc_to_shift_ascii.size      ; In bounds?
    JR.B NC, .non_printable             ; No, return 0
    LD HL, kc_to_shift_ascii            ; Yes, load table base pointer
    LEA HL, A, BYTE                     ; kc_to_ascii[keycode]
    LD.B A, [HL]                        ; Load char from table
    TST A, A                            ; Clear carry
    RET

.non_printable:
    XOR A, A
    RET

;*******************************************************************************
; Service: Get Current Key Flags
; Service Number: 0x06
; Gets the current keyboard flags. These flags are only updated when Get Key is
; called.
; Parameters: None
; Returns:
; - A: (word) Flags
;*******************************************************************************
svck_get_current_key_flags:
    LD A, [IY+gp.keyflags]
    TST A, A
    RET

;*******************************************************************************
; Service: Clear Key Buffer
; Service Number: 0x07
; Clears the key buffer and keyboard flags.
; Parameters: None
; Returns: None
;*******************************************************************************
svck_clear_key_buffer:
    PUSH AF                             ; Save EI bit
    DI                                  ; Disable interrupts
    XOR A, A
    LD.B [IY+gp.sc_buf_r], A
    LD.B [IY+gp.sc_buf_w], A
    LD.W [IY+gp.keyflags], A
    POP AF                              ; Restore EI bit
    TST A, A                            ; Clear carry
    RET
