;*******************************************************************************
; tables.asm
; Tables and arrays of data
;*******************************************************************************

pause_sequence:
    .DEFB 0xE1, 0x1D, 0x45, 0xE1, 0x9D, 0xC5
    .size: .EQU $-pause_sequence

; Scancode to Keycode
; Direct index
sc_to_kc:
    .DEFB kc_null      ; 0x00
    .DEFB kc_esc       ; 0x01
    .DEFB kc_1       ; 0x02
    .DEFB kc_2       ; 0x03
    .DEFB kc_3       ; 0x04
    .DEFB kc_4       ; 0x05
    .DEFB kc_5       ; 0x06
    .DEFB kc_6       ; 0x07
    .DEFB kc_7       ; 0x08
    .DEFB kc_8       ; 0x09
    .DEFB kc_9       ; 0x0A
    .DEFB kc_0       ; 0x0B
    .DEFB kc_minus     ; 0x0C
    .DEFB kc_equal     ; 0x0D
    .DEFB kc_backspace ; 0x0E
    .DEFB kc_tab       ; 0x0F
    .DEFB kc_q       ; 0x10
    .DEFB kc_w       ; 0x11
    .DEFB kc_e       ; 0x12
    .DEFB kc_r       ; 0x13
    .DEFB kc_t       ; 0x14
    .DEFB kc_y       ; 0x15
    .DEFB kc_u       ; 0x16
    .DEFB kc_i       ; 0x17
    .DEFB kc_o       ; 0x18
    .DEFB kc_p       ; 0x19
    .DEFB kc_lbracket  ; 0x1A
    .DEFB kc_rbracket  ; 0x1B
    .DEFB kc_enter     ; 0x1C
    .DEFB kc_lctrl     ; 0x1D
    .DEFB kc_a       ; 0x1E
    .DEFB kc_s       ; 0x1F
    .DEFB kc_d       ; 0x20
    .DEFB kc_f       ; 0x21
    .DEFB kc_g       ; 0x22
    .DEFB kc_h       ; 0x23
    .DEFB kc_j       ; 0x24
    .DEFB kc_k       ; 0x25
    .DEFB kc_l       ; 0x26
    .DEFB kc_semicolon ; 0x27
    .DEFB kc_apostrophe ; 0x28
    .DEFB kc_grave     ; 0x29
    .DEFB kc_lshift    ; 0x2A
    .DEFB kc_bslash    ; 0x2B
    .DEFB kc_z       ; 0x2C
    .DEFB kc_x       ; 0x2D
    .DEFB kc_c       ; 0x2E
    .DEFB kc_v       ; 0x2F
    .DEFB kc_b       ; 0x30
    .DEFB kc_n       ; 0x31
    .DEFB kc_m       ; 0x32
    .DEFB kc_comma     ; 0x33
    .DEFB kc_period    ; 0x34
    .DEFB kc_slash     ; 0x35
    .DEFB kc_rshift    ; 0x36
    .DEFB kc_kp_star   ; 0x37
    .DEFB kc_lalt      ; 0x38
    .DEFB kc_space     ; 0x39
    .DEFB kc_caps_lock ; 0x3A
    .DEFB kc_f1        ; 0x3B
    .DEFB kc_f2        ; 0x3C
    .DEFB kc_f3        ; 0x3D
    .DEFB kc_f4        ; 0x3E
    .DEFB kc_f5        ; 0x3F
    .DEFB kc_f6        ; 0x40
    .DEFB kc_f7        ; 0x41
    .DEFB kc_f8        ; 0x42
    .DEFB kc_f9        ; 0x43
    .DEFB kc_f10       ; 0x44
    .DEFB kc_num_lock  ; 0x45
    .DEFB kc_scroll_lock ; 0x46
    .DEFB kc_kp_7      ; 0x47
    .DEFB kc_kp_8      ; 0x48
    .DEFB kc_kp_9      ; 0x49
    .DEFB kc_kp_minus  ; 0x4A
    .DEFB kc_kp_4      ; 0x4B
    .DEFB kc_kp_5      ; 0x4C
    .DEFB kc_kp_6      ; 0x4D
    .DEFB kc_kp_plus   ; 0x4E
    .DEFB kc_kp_1      ; 0x4F
    .DEFB kc_kp_2      ; 0x50
    .DEFB kc_kp_3      ; 0x51
    .DEFB kc_kp_0      ; 0x52
    .DEFB kc_kp_period ; 0x53
    .DEFB kc_null      ; 0x54
    .DEFB kc_null      ; 0x55
    .DEFB kc_null      ; 0x56
    .DEFB kc_f11       ; 0x57
    .DEFB kc_f12       ; 0x58
    .size: .EQU $-sc_to_kc

; Extended Scancode to Keycode
; Linear search (scancode, keycode)
ext_sc_to_kc:
    .DEFB 0x1C, kc_kp_enter
    .DEFB 0x1D, kc_rctrl
    .DEFB 0x35, kc_kp_slash
    .DEFB 0x37, kc_print
    .DEFB 0x38, kc_ralt
    .DEFB 0x47, kc_home
    .DEFB 0x48, kc_arrow_up
    .DEFB 0x49, kc_page_up
    .DEFB 0x4B, kc_arrow_left
    .DEFB 0x4D, kc_arrow_right
    .DEFB 0x4F, kc_end
    .DEFB 0x50, kc_arrow_down
    .DEFB 0x51, kc_page_down
    .DEFB 0x52, kc_insert
    .DEFB 0x53, kc_delete
    .size: .EQU $-ext_sc_to_kc

; Keycode to ASCII
; Direct index
kc_to_ascii:
    .DEFB '\0' ; 0x00 kc_null

    ; Function Row
    .DEFB '\0' ; 0x01 kc_esc
    .DEFB '\0' ; 0x02 kc_f1
    .DEFB '\0' ; 0x03 kc_f2
    .DEFB '\0' ; 0x04 kc_f3
    .DEFB '\0' ; 0x05 kc_f4
    .DEFB '\0' ; 0x06 kc_f5
    .DEFB '\0' ; 0x07 kc_f6
    .DEFB '\0' ; 0x08 kc_f7
    .DEFB '\0' ; 0x09 kc_f8
    .DEFB '\0' ; 0x0A kc_f9
    .DEFB '\0' ; 0x0B kc_f10
    .DEFB '\0' ; 0x0C kc_f11
    .DEFB '\0' ; 0x0D kc_f12

    ; First Row
    .DEFB '`'  ; 0x0E kc_grave
    .DEFB '1'  ; 0x0F kc_1
    .DEFB '2'  ; 0x10 kc_2
    .DEFB '3'  ; 0x11 kc_3
    .DEFB '4'  ; 0x12 kc_4
    .DEFB '5'  ; 0x13 kc_5
    .DEFB '6'  ; 0x14 kc_6
    .DEFB '7'  ; 0x15 kc_7
    .DEFB '8'  ; 0x16 kc_8
    .DEFB '9'  ; 0x17 kc_9
    .DEFB '0'  ; 0x18 kc_0
    .DEFB '-'  ; 0x19 kc_minus
    .DEFB '='  ; 0x1A kc_equal
    .DEFB '\b' ; 0x1B kc_backspace

    ; Second Row
    .DEFB '\t' ; 0x1C kc_tab
    .DEFB 'q'  ; 0x1D kc_q
    .DEFB 'w'  ; 0x1E kc_w
    .DEFB 'e'  ; 0x1F kc_e
    .DEFB 'r'  ; 0x20 kc_r
    .DEFB 't'  ; 0x21 kc_t
    .DEFB 'y'  ; 0x22 kc_y
    .DEFB 'u'  ; 0x23 kc_u
    .DEFB 'i'  ; 0x24 kc_i
    .DEFB 'o'  ; 0x25 kc_o
    .DEFB 'p'  ; 0x26 kc_p
    .DEFB '['  ; 0x27 kc_lbracket
    .DEFB ']'  ; 0x28 kc_rbracket
    .DEFB '\\' ; 0x29 kc_bslash

    ; Third Row
    .DEFB '\0' ; 0x2A kc_caps_lock
    .DEFB 'a'  ; 0x2B kc_a
    .DEFB 's'  ; 0x2C kc_s
    .DEFB 'd'  ; 0x2D kc_d
    .DEFB 'f'  ; 0x2E kc_f
    .DEFB 'g'  ; 0x2F kc_g
    .DEFB 'h'  ; 0x30 kc_h
    .DEFB 'j'  ; 0x31 kc_j
    .DEFB 'k'  ; 0x32 kc_k
    .DEFB 'l'  ; 0x33 kc_l
    .DEFB ';'  ; 0x34 kc_semicolon
    .DEFB '\'' ; 0x35 kc_apostrophe
    .DEFB '\n' ; 0x36 kc_enter

    ; Fourth Row
    .DEFB '\0' ; 0x37 kc_lshift
    .DEFB 'z'  ; 0x38 kc_z
    .DEFB 'x'  ; 0x39 kc_x
    .DEFB 'c'  ; 0x3A kc_c
    .DEFB 'v'  ; 0x3B kc_v
    .DEFB 'b'  ; 0x3C kc_b
    .DEFB 'n'  ; 0x3D kc_n
    .DEFB 'm'  ; 0x3E kc_m
    .DEFB ','  ; 0x3F kc_comma
    .DEFB '.'  ; 0x40 kc_period
    .DEFB '/'  ; 0x41 kc_slash
    .DEFB '\0' ; 0x42 kc_rshift

    ; Fifth Row
    .DEFB '\0' ; 0x43 kc_lctrl
    .DEFB '\0' ; 0x44 kc_lsuper
    .DEFB '\0' ; 0x45 kc_lalt
    .DEFB ' '  ; 0x46 kc_space
    .DEFB '\0' ; 0x47 kc_ralt
    .DEFB '\0' ; 0x48 kc_rsuper
    .DEFB '\0' ; 0x49 kc_meta
    .DEFB '\0' ; 0x4A kc_rctrl

    ; Keypad
    .DEFB '\0' ; 0x4B kc_kp_0
    .DEFB '\0' ; 0x4C kc_kp_1
    .DEFB '\0' ; 0x4D kc_kp_2
    .DEFB '\0' ; 0x4E kc_kp_3
    .DEFB '\0' ; 0x4F kc_kp_4
    .DEFB '\0' ; 0x50 kc_kp_5
    .DEFB '\0' ; 0x51 kc_kp_6
    .DEFB '\0' ; 0x52 kc_kp_7
    .DEFB '\0' ; 0x53 kc_kp_8
    .DEFB '\0' ; 0x54 kc_kp_9
    .DEFB '\0' ; 0x55 kc_num_lock
    .DEFB '/'  ; 0x56 kc_kp_slash
    .DEFB '*'  ; 0x57 kc_kp_star
    .DEFB '-'  ; 0x58 kc_kp_minus
    .DEFB '+'  ; 0x59 kc_kp_plus
    .DEFB '\n' ; 0x5A kc_kp_enter
    .DEFB '\0' ; 0x5B kc_kp_period

    ; Navigation Cluster
    .DEFB '\0' ; 0x5C kc_print
    .DEFB '\0' ; 0x5D kc_scroll_lock
    .DEFB '\0' ; 0x5E kc_pause
    .DEFB '\0' ; 0x5F kc_insert
    .DEFB '\0' ; 0x60 kc_delete
    .DEFB '\0' ; 0x61 kc_home
    .DEFB '\0' ; 0x62 kc_end
    .DEFB '\0' ; 0x63 kc_page_up
    .DEFB '\0' ; 0x64 kc_page_down
    .DEFB '\0' ; 0x65 kc_arrow_up
    .DEFB '\0' ; 0x66 kc_arrow_left
    .DEFB '\0' ; 0x67 kc_arrow_down
    .DEFB '\0' ; 0x68 kc_arrow_right
    .size: .EQU $-kc_to_ascii

; Keycode to Shifted ASCII
; Direct index
kc_to_shift_ascii:
    ; Function Row
    .DEFB '\0' ; 0x00 kc_null
    .DEFB '\0' ; 0x01 kc_esc
    .DEFB '\0' ; 0x02 kc_f1
    .DEFB '\0' ; 0x03 kc_f2
    .DEFB '\0' ; 0x04 kc_f3
    .DEFB '\0' ; 0x05 kc_f4
    .DEFB '\0' ; 0x06 kc_f5
    .DEFB '\0' ; 0x07 kc_f6
    .DEFB '\0' ; 0x08 kc_f7
    .DEFB '\0' ; 0x09 kc_f8
    .DEFB '\0' ; 0x0A kc_f9
    .DEFB '\0' ; 0x0B kc_f10
    .DEFB '\0' ; 0x0C kc_f11
    .DEFB '\0' ; 0x0D kc_f12

    ; First Row
    .DEFB '~'  ; 0x0E kc_grave
    .DEFB '!'  ; 0x0F kc_1
    .DEFB '@'  ; 0x10 kc_2
    .DEFB '#'  ; 0x11 kc_3
    .DEFB '$'  ; 0x12 kc_4
    .DEFB '%'  ; 0x13 kc_5
    .DEFB '^'  ; 0x14 kc_6
    .DEFB '&'  ; 0x15 kc_7
    .DEFB '*'  ; 0x16 kc_8
    .DEFB '('  ; 0x17 kc_9
    .DEFB ')'  ; 0x18 kc_0
    .DEFB '_'  ; 0x19 kc_minus
    .DEFB '+'  ; 0x1A kc_equal
    .DEFB '\b' ; 0x1B kc_backspace

    ; Second Row
    .DEFB '\t' ; 0x1C kc_tab
    .DEFB 'Q'  ; 0x1D kc_q
    .DEFB 'W'  ; 0x1E kc_w
    .DEFB 'E'  ; 0x1F kc_e
    .DEFB 'R'  ; 0x20 kc_r
    .DEFB 'T'  ; 0x21 kc_t
    .DEFB 'Y'  ; 0x22 kc_y
    .DEFB 'U'  ; 0x23 kc_u
    .DEFB 'I'  ; 0x24 kc_i
    .DEFB 'O'  ; 0x25 kc_o
    .DEFB 'P'  ; 0x26 kc_p
    .DEFB '{'  ; 0x27 kc_lbracket
    .DEFB '}'  ; 0x28 kc_rbracket
    .DEFB '|'  ; 0x29 kc_bslash

    ; Third Row
    .DEFB '\0' ; 0x2A kc_caps_lock
    .DEFB 'A'  ; 0x2B kc_a
    .DEFB 'S'  ; 0x2C kc_s
    .DEFB 'D'  ; 0x2D kc_d
    .DEFB 'F'  ; 0x2E kc_f
    .DEFB 'G'  ; 0x2F kc_g
    .DEFB 'H'  ; 0x30 kc_h
    .DEFB 'J'  ; 0x31 kc_j
    .DEFB 'K'  ; 0x32 kc_k
    .DEFB 'L'  ; 0x33 kc_l
    .DEFB ':'  ; 0x34 kc_semicolon
    .DEFB '"'  ; 0x35 kc_apostrophe
    .DEFB '\n' ; 0x36 kc_enter

    ; Fourth Row
    .DEFB '\0' ; 0x37 kc_lshift
    .DEFB 'Z'  ; 0x38 kc_z
    .DEFB 'X'  ; 0x39 kc_x
    .DEFB 'C'  ; 0x3A kc_c
    .DEFB 'V'  ; 0x3B kc_v
    .DEFB 'B'  ; 0x3C kc_b
    .DEFB 'N'  ; 0x3D kc_n
    .DEFB 'M'  ; 0x3E kc_m
    .DEFB '<'  ; 0x3F kc_comma
    .DEFB '>'  ; 0x40 kc_period
    .DEFB '?'  ; 0x41 kc_slash
    .DEFB '\0' ; 0x42 kc_rshift

    ; Fifth Row
    .DEFB '\0' ; 0x43 kc_lctrl
    .DEFB '\0' ; 0x44 kc_lsuper
    .DEFB '\0' ; 0x45 kc_lalt
    .DEFB ' '  ; 0x46 kc_space
    .DEFB '\0' ; 0x47 kc_ralt
    .DEFB '\0' ; 0x48 kc_rsuper
    .DEFB '\0' ; 0x49 kc_meta
    .DEFB '\0' ; 0x4A kc_rctrl

    ; Keypad
    .DEFB '0'  ; 0x4B kc_kp_0
    .DEFB '1'  ; 0x4C kc_kp_1
    .DEFB '2'  ; 0x4D kc_kp_2
    .DEFB '3'  ; 0x4E kc_kp_3
    .DEFB '4'  ; 0x4F kc_kp_4
    .DEFB '5'  ; 0x50 kc_kp_5
    .DEFB '6'  ; 0x51 kc_kp_6
    .DEFB '7'  ; 0x52 kc_kp_7
    .DEFB '8'  ; 0x53 kc_kp_8
    .DEFB '9'  ; 0x54 kc_kp_9
    .DEFB '\0' ; 0x55 kc_num_lock
    .DEFB '/'  ; 0x56 kc_kp_slash
    .DEFB '*'  ; 0x57 kc_kp_star
    .DEFB '-'  ; 0x58 kc_kp_minus
    .DEFB '+'  ; 0x59 kc_kp_plus
    .DEFB '\n' ; 0x5A kc_kp_enter
    .DEFB '.'  ; 0x5B kc_kp_period

    ; Navigation Cluster
    .DEFB '\0' ; 0x5C kc_print
    .DEFB '\0' ; 0x5D kc_scroll_lock
    .DEFB '\0' ; 0x5E kc_pause
    .DEFB '\0' ; 0x5F kc_insert
    .DEFB '\0' ; 0x60 kc_delete
    .DEFB '\0' ; 0x61 kc_home
    .DEFB '\0' ; 0x62 kc_end
    .DEFB '\0' ; 0x63 kc_page_up
    .DEFB '\0' ; 0x64 kc_page_down
    .DEFB '\0' ; 0x65 kc_arrow_up
    .DEFB '\0' ; 0x66 kc_arrow_left
    .DEFB '\0' ; 0x67 kc_arrow_down
    .DEFB '\0' ; 0x68 kc_arrow_right
    .size: .EQU $-kc_to_shift_ascii
