transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+W:/Work/Electronics/FPGA/vga_2\ -\ PONG\ 1/db {W:/Work/Electronics/FPGA/vga_2 - PONG 1/db/pll_altpll.v}
vcom -2008 -work work {W:/Work/Electronics/FPGA/vga_2 - PONG 1/vga_ramboat.vhd}
vcom -2008 -work work {W:/Work/Electronics/FPGA/vga_2 - PONG 1/main.vhd}
vcom -2008 -work work {W:/Work/Electronics/FPGA/vga_2 - PONG 1/vga_rom.vhd}
vcom -2008 -work work {W:/Work/Electronics/FPGA/vga_2 - PONG 1/graphic.vhd}
vcom -2008 -work work {W:/Work/Electronics/FPGA/vga_2 - PONG 1/pll.vhd}
vcom -2008 -work work {W:/Work/Electronics/FPGA/vga_2 - PONG 1/vga_multi.vhd}
vcom -2008 -work work {W:/Work/Electronics/FPGA/vga_2 - PONG 1/vga_engine.vhd}

