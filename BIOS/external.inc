;*******************************************************************************
; File: external.inc
; Public definitions for the IM800 BIOS
; 
; This file is released under the MIT-0 license:
;
; Copyright 2026 ImpendingMoon
;
; Permission is hereby granted, free of charge, to any person obtaining a copy
; of this software and associated documentation files (the "Software"), to deal
; in the Software without restriction, including without limitation the rights
; to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
; copies of the Software, and to permit persons to whom the Software is
; furnished to do so.
;
; THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
; IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
; FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
; AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
; LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
; OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
; SOFTWARE.
;*******************************************************************************

; ***** Error Codes *****
err_unknown: .EQU 0x0000
err_no_service: .EQU 0x0001
err_argument: .EQU 0x0002
err_range: .EQU 0x0003

; ***** CPU Type Enum *****
cpu_type_im800: .EQU 0x0000

; ***** Keycode Enum *****
kc_null: .EQU 0x00
; Function Row
kc_esc: .EQU 0x01
kc_f1: .EQU 0x02
kc_f2: .EQU 0x03
kc_f3: .EQU 0x04
kc_f4: .EQU 0x05
kc_f5: .EQU 0x06
kc_f6: .EQU 0x07
kc_f7: .EQU 0x08
kc_f8: .EQU 0x09
kc_f9: .EQU 0x0A
kc_f10: .EQU 0x0B
kc_f11: .EQU 0x0C
kc_f12: .EQU 0x0D
; First Row
kc_grave: .EQU 0x0E
kc_1: .EQU 0x0F
kc_2: .EQU 0x10
kc_3: .EQU 0x11
kc_4: .EQU 0x12
kc_5: .EQU 0x13
kc_6: .EQU 0x14
kc_7: .EQU 0x15
kc_8: .EQU 0x16
kc_9: .EQU 0x17
kc_0: .EQU 0x18
kc_minus: .EQU 0x19
kc_equal: .EQU 0x1A
kc_backspace: .EQU 0x1B
; Second Row
kc_tab: .EQU 0x1C
kc_q: .EQU 0x1D
kc_w: .EQU 0x1E
kc_e: .EQU 0x1F
kc_r: .EQU 0x20
kc_t: .EQU 0x21
kc_y: .EQU 0x22
kc_u: .EQU 0x23
kc_i: .EQU 0x24
kc_o: .EQU 0x25
kc_p: .EQU 0x26
kc_lbracket: .EQU 0x27
kc_rbracket: .EQU 0x28
kc_bslash: .EQU 0x29
; Third Row
kc_caps_lock: .EQU 0x2A
kc_a: .EQU 0x2B
kc_s: .EQU 0x2C
kc_d: .EQU 0x2D
kc_f: .EQU 0x2E
kc_g: .EQU 0x2F
kc_h: .EQU 0x30
kc_j: .EQU 0x31
kc_k: .EQU 0x32
kc_l: .EQU 0x33
kc_semicolon: .EQU 0x34
kc_apostrophe: .EQU 0x35
kc_enter: .EQU 0x36
; Fourth Row
kc_lshift: .EQU 0x37
kc_z: .EQU 0x38
kc_x: .EQU 0x39
kc_c: .EQU 0x3A
kc_v: .EQU 0x3B
kc_b: .EQU 0x3C
kc_n: .EQU 0x3D
kc_m: .EQU 0x3E
kc_comma: .EQU 0x3F
kc_period: .EQU 0x40
kc_slash: .EQU 0x41
kc_rshift: .EQU 0x42
; Fifth Row
kc_lctrl: .EQU 0x43
kc_lsuper: .EQU 0x44
kc_lalt: .EQU 0x45
kc_space: .EQU 0x46
kc_ralt: .EQU 0x47
kc_rsuper: .EQU 0x48
kc_meta: .EQU 0x49
kc_rctrl: .EQU 0x4A
; Keypad
kc_kp_0: .EQU 0x4B
kc_kp_1: .EQU 0x4C
kc_kp_2: .EQU 0x4D
kc_kp_3: .EQU 0x4E
kc_kp_4: .EQU 0x4F
kc_kp_5: .EQU 0x50
kc_kp_6: .EQU 0x51
kc_kp_7: .EQU 0x52
kc_kp_8: .EQU 0x53
kc_kp_9: .EQU 0x54
kc_num_lock: .EQU 0x55
kc_kp_slash: .EQU 0x56
kc_kp_star: .EQU 0x57
kc_kp_minus: .EQU 0x58
kc_kp_plus: .EQU 0x59
kc_kp_enter: .EQU 0x5A
kc_kp_period: .EQU 0x5B
; Navigation Cluster
kc_print: .EQU 0x5C
kc_scroll_lock: .EQU 0x5D
kc_pause: .EQU 0x5E
kc_insert: .EQU 0x5F
kc_delete: .EQU 0x60
kc_home: .EQU 0x61
kc_end: .EQU 0x62
kc_page_up: .EQU 0x63
kc_page_down: .EQU 0x64
kc_arrow_up: .EQU 0x65
kc_arrow_left: .EQU 0x66
kc_arrow_down: .EQU 0x67
kc_arrow_right: .EQU 0x68

; ***** Keyflag Enum ****
kf_shift: .EQU 0x01                     ; LShift | RShift
kf_ctrl: .EQU 0x02                      ; LCtrl | RCtrl
kf_alt: .EQU 0x04                       ; LAlt | RAlt
kf_caps: .EQU 0x08                      ; Caps Lock state
kf_num: .EQU 0x10                       ; Num Lock state
kf_scroll: .EQU 0x20                    ; Scroll Lock state
kf_release: .EQU 0x80                   ; Key released?
; Global flags (not used in key event)
kf_lshift: .EQU 0x0100                  ; Left Shift
kf_rshift: .EQU 0x0200                  ; Right Shift
kf_lctrl: .EQU 0x0400                   ; Left Ctrl
kf_rctrl: .EQU 0x0800                   ; Right Ctrl
kf_lalt: .EQU 0x1000                    ; Left Alt
kf_ralt: .EQU 0x2000                    ; Right Alt
