;*******************************************************************************
; File: service/core.asm
; Implementations of Core Services
;*******************************************************************************

;*******************************************************************************
; Function: svcc_dispatch
; Service dispatcher
; Parameters:
; - A: (word) service number
; Returns:
; - Returns called service values
;*******************************************************************************
svcc_dispatch:
    CP A, .table_count                  ; A > table count?
    JR.B NC, .bad                       ; Yes, bad call
    PUSH HL                             ; No, save HL to load table
    LD HL, .dispatch_table              ; Load table address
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
    .DEFW svcc_get_bios_version - .relative_target
    .DEFW svcc_get_error_string - .relative_target
.table_count: .EQU ($-.dispatch_table) / 2

;*******************************************************************************
; Service: Get BIOS Version
; Service Number: `0x0000`
; Gets the BIOS version
; Parameters: None
; Returns:
; - A.lo: (byte) Major version number
; - A.hi: (byte) Minor version number
;*******************************************************************************
svcc_get_bios_version:
    LD A, (bios_minor_version << 8) | bios_major_version
    TST A, A                            ; Clear carry, no failure
    RET

;*******************************************************************************
; Service: Get Error String
; Service Number: `0x0001`
; Returns a printable string for a given service error number
; Parameters:
; - L: (word) Error number
; Returns:
; - HL: (dword) Pointer to null-terminated string
;*******************************************************************************
svcc_get_error_string:
    CP A, .table_count                  ; > table count?
    JR.B NC, .bad                       ; Yes, bad
    LD HL, .table                       ; No, load table base pointer
    LEA HL, A, DWORD                    ; Index into table
    LD.D HL, [HL]                       ; Load string pointer
    TST A, A                            ; Clear carry flag
    RET
.bad:
    SCF
    LD A, err_range
    RET

.table:
    .DEFD str_err_unknown
    .DEFD str_err_no_service
    .DEFD str_err_argument
    .DEFD str_err_range
.table_count: .EQU ($-.table) / 4
