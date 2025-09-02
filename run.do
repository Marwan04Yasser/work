vlib work
vlog  ALSU_class.sv  ALSU.v  ALSU_GOLD.v  ALSU_TB.sv +cover -covercells
vsim -voptargs=+acc work.ALSU_tb -cover
add wave *
coverage save ALSU_tb.ucdb -du ALSU -onexit
run -all

