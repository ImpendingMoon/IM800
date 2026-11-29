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
    CR A                                ; Call relative service
.relative_target:
    POP IY                              ; Restore user IY
    RET                                 ; Return with service values
.bad:
    SCF                                 ; Set carry, error
    LD A, err_no_service                ; No service
    RET

.dispatch_table:
    .DEFW svcc_get_bios_version - .relative_target
    .DEFW svcc_get_system_information - .relative_target
    .DEFW svcc_get_error_string - .relative_target
    .DEFW svcc_set_service_handler - .relative_target
    .DEFW svcc_get_service_handler - .relative_target
    .DEFW svcc_restore_service_handler - .relative_target
.table_count: .EQU ($-.dispatch_table) / 2

;*******************************************************************************
; Service: Get BIOS Version
; Service Number: 0x00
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
; Service: Get System Information
; Service Number: 0x01
; Gets basic system information
; Parameters: None
; Returns:
; - A.lo: (byte) CPU version
; - L: (word) Installed system memory in KiB
; - H: (word) CPU speed in KHz
; - DE: (dword) Reserved. 0.
; - BC: (dword) Reserved. 0.
;*******************************************************************************
svcc_get_system_information:
    IN.W A, [port_sys_cpu_type]
    IN.W L, [port_sys_mem_size]
    IN.W H, [port_sys_cpu_speed]
    XOR DE, DE
    XOR BC, BC
    TST A, A
    RET

;*******************************************************************************
; Service: Get Error String
; Service Number: 0x02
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

;*******************************************************************************
; Service: Set Service Handler
; Service Number: 0x03
; Sets a service handler address for a given interrupt number
; Parameters:
; - L.lo: byte Interrupt number to register
; - DE: dword Address to service handler
; Returns: None
;*******************************************************************************
svcc_set_service_handler:
    PUSH AF                             ; Save EI flag
    LD.B A, L                           ; Move interrupt number to A
    AND A, 0x00FF                       ; Clear upper byte
    LD HL, ivt                          ; Point to IVT
    LEA HL, A, DWORD                    ; Index
    DI                                  ; Disable interrupts for writing
    LD.D [HL], DE                       ; Write service handler
    POP AF                              ; Restore EI flag
    TST A, A
    RET

;*******************************************************************************
; Service: Get Service Handler
; Service Number: 0x04
; Gets a service handler address for a given interrupt number
; Parameters:
; - L.lo: (byte) Interrupt number to register
; Returns:
; - HL: (dword) Address to service handler, or 0 if not installed
;*******************************************************************************
svcc_get_service_handler:
    LD.B A, L                           ; Move interrupt number to A
    AND A, 0x00FF                       ; Clear upper byte
    LD HL, ivt                          ; Point to IVT
    LEA HL, A, DWORD                    ; Index
    LD.D HL, [HL]                       ; Load service handler
    CP HL, default_isr                  ; Default ISR?
    JR.B NZ, .1                         ; No, next check
    XOR HL, HL                          ; Clear HL
    JR.B .end                           ; Return
.1:
    CP HL, default_service              ; Default service?
    JR.B NZ, .end                       ; No, end
    XOR HL, HL                          ; Clear HL
.end:
    TST A, A
    RET

;*******************************************************************************
; Service: Restore Service Handler
; Service Number: 0x05
; Restores a service handler to its default address
; Parameters:
; - L.lo: (byte) Interrupt number to restore
; Returns: None
;*******************************************************************************
svcc_restore_service_handler:
    PUSH AF                             ; Save EI flag
    PUSH DE
    XOR A, A                            ; Clear A
    LD.B A, L                           ; Move interrupt number to A
    LD HL, rom_ivt                      ; Point to default IVT
    LEA HL, A, DWORD                    ; Index
    LD.D DE, [HL]                       ; Load service handler
    LD HL, ivt                          ; Point to live IVT
    LEA HL, A, DWORD                    ; Index
    DI                                  ; Disable interrupts for writing
    LD [HL], DE                         ; Write default handler
    POP AF                              ; Restore EI flag
    POP DE
    TST A, A
    RET
