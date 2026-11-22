;*******************************************************************************
; File: strings.asm
; String literals
;*******************************************************************************

str_err_unknown:
    .DEFB "unknown error",0

str_err_no_service:
    .DEFB "invalid service",0

str_err_argument:
    .DEFB "invalid argument",0

str_err_range:
    .DEFB "out of bounds",0
