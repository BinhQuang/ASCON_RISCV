transcript on
if {[file exists gate_work]} {
	vdel -lib gate_work -all
}
vlib gate_work
vmap work gate_work

vlog -vlog01compat -work work +incdir+. {ASCON_KIT.vo}

vlog -vlog01compat -work work +incdir+D:/altera/ASCON_KIT {D:/altera/ASCON_KIT/tb_ascon_universal.v}

vsim -t 1ps +transport_int_delays +transport_path_delays -L cycloneii_ver -L gate_work -L work -voptargs="+acc"  tb_ascon_universal

add wave *
view structure
view signals
run -all
