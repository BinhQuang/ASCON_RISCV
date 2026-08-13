transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+D:/altera/ASCON_KIT {D:/altera/ASCON_KIT/wb_uart.v}
vlog -vlog01compat -work work +incdir+D:/altera/ASCON_KIT {D:/altera/ASCON_KIT/wb_timmer.v}
vlog -vlog01compat -work work +incdir+D:/altera/ASCON_KIT {D:/altera/ASCON_KIT/wb_spi.v}
vlog -vlog01compat -work work +incdir+D:/altera/ASCON_KIT {D:/altera/ASCON_KIT/wb_ram.v}
vlog -vlog01compat -work work +incdir+D:/altera/ASCON_KIT {D:/altera/ASCON_KIT/wb_interconnect .v}
vlog -vlog01compat -work work +incdir+D:/altera/ASCON_KIT {D:/altera/ASCON_KIT/wb_gpio.v}
vlog -vlog01compat -work work +incdir+D:/altera/ASCON_KIT {D:/altera/ASCON_KIT/rvx_core_wb.v}
vlog -vlog01compat -work work +incdir+D:/altera/ASCON_KIT {D:/altera/ASCON_KIT/mcu_top.v}
vlog -vlog01compat -work work +incdir+D:/altera/ASCON_KIT {D:/altera/ASCON_KIT/mcu.v}
vlog -vlog01compat -work work +incdir+D:/altera/ASCON_KIT {D:/altera/ASCON_KIT/cpu2wb.v}
vlog -vlog01compat -work work +incdir+D:/altera/ASCON_KIT {D:/altera/ASCON_KIT/ascon_permutation.v}
vlog -vlog01compat -work work +incdir+D:/altera/ASCON_KIT {D:/altera/ASCON_KIT/ascon_all_wishbone_wrapper.v}
vlog -vlog01compat -work work +incdir+D:/altera/ASCON_KIT {D:/altera/ASCON_KIT/ascon_all.v}

vlog -vlog01compat -work work +incdir+D:/altera/ASCON_KIT {D:/altera/ASCON_KIT/tb_ascon_universal.v}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L cycloneii_ver -L rtl_work -L work -voptargs="+acc"  tb_ascon_universal

add wave *
view structure
view signals
run -all
