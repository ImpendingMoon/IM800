;*******************************************************************************
; File: constants.asm
; Internal definitions and memory layout
; If something should be visible to external programs, it should instead be in
; "external.inc" in the project root
;*******************************************************************************

; ***** Constants *****
bios_major_version: .EQU 0
bios_minor_version: .EQU 1

ex_scancode: .EQU 0xE0
pause_scancode: .EQU 0xE1
break_bit: .EQU 0x80

vdp_mode0_rows: .EQU 25
vdp_mode0_cols: .EQU 80
vdp_mode0_vram_size: .EQU vdp_mode0_rows * vdp_mode0_cols * 2

; ***** Ports and Hardware Constants *****
port_kbd_scancode: .EQU 0x04
port_kbd_status: .EQU 0x05

flag_kbd_interrupt: .EQU 0b00000001

port_vdp_mode: .EQU 0x00
port_vdp_state: .EQU 0x01
port_vdp_cur_row: .EQU 0x02
port_vdp_cur_col: .EQU 0x03

flag_vdp_enable: .EQU 0b00000001
flag_vdp_cursor: .EQU 0b00000010

port_sys_cpu_type: .EQU 0xF0
port_sys_mem_size: .EQU 0xF4
port_sys_cpu_speed: .EQU 0xF8

; ***** Memory *****
ivt: .EQU 0x010000

gp: .EQU ivt + 1024
.sc_buf: .EQU 0
.sc_buf_r: .EQU .sc_buf + 256
.sc_buf_w: .EQU .sc_buf_r + 1
.keyflags: .EQU .sc_buf_w + 1
.vdp_attribute: .EQU .keyflags + 2
.vdp_col: .EQU .vdp_attribute + 1
.vdp_row: .EQU .vdp_col + 1
.size: .EQU .vdp_row + 1 + 1

init_stack_top: .EQU gp+gp.size+512

vram: .EQU 0x00400000
    .size: .EQU 4096
