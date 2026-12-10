onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider RS5
add wave -noupdate -color Red -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/instruction_address}
add wave -noupdate -color Red -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/instruction}
add wave -noupdate -color Red {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/enable_imem}
add wave -noupdate -color Red {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/busy}
add wave -noupdate -color Red {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/mem_operation_enable}
add wave -noupdate -color Red -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/mem_data_read}
add wave -noupdate -color Red {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/stall}
add wave -noupdate -color Red {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/enable_rtc}
add wave -noupdate -color Red {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/enable_plic}
add wave -noupdate -color Red {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/enable_tb}
add wave -noupdate -divider {$I CONTROLLER}
add wave -noupdate -color Blue {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/icache_ctrl/current_state}
add wave -noupdate -color Blue {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/icache_ctrl/miss}
add wave -noupdate -color Blue {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/imem_ce}
add wave -noupdate -color Blue -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/imem_addr}
add wave -noupdate -color Blue -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/imem_data}
add wave -noupdate -divider {$D CONTROLLER}
add wave -noupdate -color {Orange Red} {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/dcache_ctrl/current_state}
add wave -noupdate -color {Orange Red} {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/dcache_ctrl/miss}
add wave -noupdate -color {Orange Red} {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/dcache_ctrl/is_dirty}
add wave -noupdate -color {Orange Red} {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/dcache_busy}
add wave -noupdate -color {Orange Red} {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/dmem_ce}
add wave -noupdate -color {Orange Red} -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/dmem_addr}
add wave -noupdate -color {Orange Red} -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/dmem_we}
add wave -noupdate -color {Orange Red} -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/dmem_dataW}
add wave -noupdate -color {Orange Red} -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/data_ram}
add wave -noupdate -divider CNI
add wave -noupdate -color Yellow {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/cni/state}
add wave -noupdate -color Yellow {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/cni_tx}
add wave -noupdate -color Yellow {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/cni_eop_tx}
add wave -noupdate -color Yellow {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/cni_credit_tx}
add wave -noupdate -color Yellow -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/cni_data_tx}
add wave -noupdate -color Yellow {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/cni_rx}
add wave -noupdate -color Yellow {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/cni_eop_rx}
add wave -noupdate -color Yellow {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/cni_credit_rx}
add wave -noupdate -color Yellow -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/cni_data_rx}
add wave -noupdate -color Yellow {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/cni_working}
add wave -noupdate -color Yellow {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/cni_with_data}
add wave -noupdate -color Yellow {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/cni_ce}
add wave -noupdate -color Yellow {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/cni_busy}
add wave -noupdate -color Yellow -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/cni_we}
add wave -noupdate -color Yellow -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/cni_addr}
add wave -noupdate -divider {0g. ME 1,1 (MNI + MEMORY)}
add wave -noupdate -color Magenta {/testbench/noc/gen_x_pe[1]/gen_y_pe[1]/gen_me/me/mni/state}
add wave -noupdate -color Magenta {/testbench/noc/gen_x_pe[1]/gen_y_pe[1]/gen_me/me/mni_rx}
add wave -noupdate -color Magenta {/testbench/noc/gen_x_pe[1]/gen_y_pe[1]/gen_me/me/mni_eop_rx}
add wave -noupdate -color Magenta -radix hexadecimal {/testbench/noc/gen_x_pe[1]/gen_y_pe[1]/gen_me/me/mni_data_rx}
add wave -noupdate -color Magenta {/testbench/noc/gen_x_pe[1]/gen_y_pe[1]/gen_me/me/mni_tx}
add wave -noupdate -color Magenta {/testbench/noc/gen_x_pe[1]/gen_y_pe[1]/gen_me/me/mni_eop_tx}
add wave -noupdate -color Magenta -radix hexadecimal {/testbench/noc/gen_x_pe[1]/gen_y_pe[1]/gen_me/me/mni_data_tx}
add wave -noupdate -color Magenta {/testbench/noc/gen_x_pe[1]/gen_y_pe[1]/gen_me/me/enA}
add wave -noupdate -color Magenta -radix hexadecimal {/testbench/noc/gen_x_pe[1]/gen_y_pe[1]/gen_me/me/weA}
add wave -noupdate -color Magenta -radix hexadecimal {/testbench/noc/gen_x_pe[1]/gen_y_pe[1]/gen_me/me/addrA}
add wave -noupdate -color Magenta -radix hexadecimal {/testbench/noc/gen_x_pe[1]/gen_y_pe[1]/gen_me/me/dataAi}
add wave -noupdate -color Magenta -radix hexadecimal {/testbench/noc/gen_x_pe[1]/gen_y_pe[1]/gen_me/me/dataAo}
add wave -noupdate -divider {0h. NoC (ARRAYS)}
add wave -noupdate /testbench/noc/rx
add wave -noupdate /testbench/noc/tx
add wave -noupdate /testbench/noc/credit_rx
add wave -noupdate /testbench/noc/credit_tx
add wave -noupdate /testbench/noc/eop_rx
add wave -noupdate /testbench/noc/eop_tx
add wave -noupdate /testbench/noc/data_rx
add wave -noupdate /testbench/noc/data_tx
add wave -noupdate /testbench/noc/rx_msg
add wave -noupdate /testbench/noc/tx_msg
add wave -noupdate /testbench/noc/eop_rx_msg
add wave -noupdate /testbench/noc/eop_tx_msg
add wave -noupdate /testbench/noc/credit_rx_msg
add wave -noupdate /testbench/noc/credit_tx_msg
add wave -noupdate /testbench/noc/data_rx_msg
add wave -noupdate /testbench/noc/data_tx_msg
add wave -noupdate -divider {1. MEM_COPY D$ -> SCPAD}
add wave -noupdate -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/mem_address}
add wave -noupdate -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/mem_write_enable}
add wave -noupdate -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/mem_data_write}
add wave -noupdate {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/enable_ram}
add wave -noupdate {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/enable_scpad}
add wave -noupdate -divider {2. DMNI CONFIG}
add wave -noupdate {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/enable_dmni}
add wave -noupdate -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/data_dmni}
add wave -noupdate {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/dmni_irq}
add wave -noupdate -divider {3. DMNI READS SCPAD (PORT B)}
add wave -noupdate {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/dmni_mem_en}
add wave -noupdate -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/dmni_mem_addr}
add wave -noupdate -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/dmni_mem_data_r}
add wave -noupdate -divider {4. DMNI -> router_msg (LOCAL 0,0)}
add wave -noupdate -label {DMNI TX} {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/dmni_tx}
add wave -noupdate -label {DMNI EOP} {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/dmni_eop_tx}
add wave -noupdate -label {Credito router_msg LOCAL} {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/dmni_credit_tx}
add wave -noupdate -label {Dado DMNI TX} -radix hexadecimal {/testbench/noc/gen_x_pe[0]/gen_y_pe[0]/gen_pe/pe/dmni_data_tx}
add wave -noupdate -divider {5. HOP 1: router_msg 0,0 LESTE -> 1,0}
add wave -noupdate -color Cyan -label {Saida Leste router_msg 0,0} {/testbench/noc/tx_msg[0][0][0]}
add wave -noupdate -color Cyan -label {Dado Saida Leste router_msg 0,0} -radix hexadecimal {/testbench/noc/data_tx_msg[0][0][0]}
add wave -noupdate -color Cyan -label {EOP Saida Leste router_msg 0,0} {/testbench/noc/eop_tx_msg[0][0][0]}
add wave -noupdate -color Cyan -label {Credito Saida Leste router_msg 0,0} {/testbench/noc/credit_tx_msg[0][0][0]}
add wave -noupdate -divider {6. HOP 2: router_msg 1,0 LESTE -> 2,0}
add wave -noupdate -color Cyan -label {Saida Leste router_msg 1,0} {/testbench/noc/tx_msg[1][0][0]}
add wave -noupdate -color Cyan -label {Dado Saida Leste router_msg 1,0} -radix hexadecimal {/testbench/noc/data_tx_msg[1][0][0]}
add wave -noupdate -color Cyan -label {EOP Saida Leste router_msg 1,0} {/testbench/noc/eop_tx_msg[1][0][0]}
add wave -noupdate -color Cyan -label {Credito Saida Leste router_msg 1,0} {/testbench/noc/credit_tx_msg[1][0][0]}
add wave -noupdate -divider {7. HOP 3: router_msg 2,0 NORTE -> 2,1}
add wave -noupdate -color Cyan -label {Saida Norte router_msg 2,0} {/testbench/noc/tx_msg[2][0][2]}
add wave -noupdate -color Cyan -label {Dado Saida Norte router_msg 2,0} -radix hexadecimal {/testbench/noc/data_tx_msg[2][0][2]}
add wave -noupdate -color Cyan -label {EOP Saida Norte router_msg 2,0} {/testbench/noc/eop_tx_msg[2][0][2]}
add wave -noupdate -color Cyan -label {Credito Saida Norte router_msg 2,0} {/testbench/noc/credit_tx_msg[2][0][2]}
add wave -noupdate -divider {8. HOP 4: router_msg 2,1 NORTE -> 2,2}
add wave -noupdate -color Cyan -label {Saida Norte router_msg 2,1} {/testbench/noc/tx_msg[2][1][2]}
add wave -noupdate -color Cyan -label {Dado Saida Norte router_msg 2,1} -radix hexadecimal {/testbench/noc/data_tx_msg[2][1][2]}
add wave -noupdate -color Cyan -label {EOP Saida Norte router_msg 2,1} {/testbench/noc/eop_tx_msg[2][1][2]}
add wave -noupdate -color Cyan -label {Credito Saida Norte router_msg 2,1} {/testbench/noc/credit_tx_msg[2][1][2]}
add wave -noupdate -divider {9. HOP 5: router_msg 2,2 LOCAL -> DMNI 2,2}
add wave -noupdate -color Green -label {router_msg -> DMNI 2,2} {/testbench/noc/gen_x_pe[2]/gen_y_pe[2]/gen_pe/pe/dmni_rx}
add wave -noupdate -color Green -label {EOP router_msg -> DMNI 2,2} {/testbench/noc/gen_x_pe[2]/gen_y_pe[2]/gen_pe/pe/dmni_eop_rx}
add wave -noupdate -color Green -label {Dado router_msg -> DMNI 2,2} -radix hexadecimal {/testbench/noc/gen_x_pe[2]/gen_y_pe[2]/gen_pe/pe/dmni_data_rx}
add wave -noupdate -color Green -label {Credito DMNI 2,2 (buffer)} {/testbench/noc/gen_x_pe[2]/gen_y_pe[2]/gen_pe/pe/dmni_credit_rx}
add wave -noupdate -divider {11. RX 2,2: DMNI -> SCPAD (PORTA B)}
add wave -noupdate -color Pink -label {RX porta B en} {/testbench/noc/gen_x_pe[2]/gen_y_pe[2]/gen_pe/pe/dmni_mem_en}
add wave -noupdate -color Pink -label {RX porta B we} -radix hexadecimal {/testbench/noc/gen_x_pe[2]/gen_y_pe[2]/gen_pe/pe/dmni_mem_we}
add wave -noupdate -color Pink -label {RX porta B addr} -radix hexadecimal {/testbench/noc/gen_x_pe[2]/gen_y_pe[2]/gen_pe/pe/dmni_mem_addr}
add wave -noupdate -color Pink -label {RX porta B dado escrito} -radix hexadecimal {/testbench/noc/gen_x_pe[2]/gen_y_pe[2]/gen_pe/pe/dmni_mem_data_w}
add wave -noupdate -divider {12. RX 2,2: MEM_COPY SCPAD -> D$}
add wave -noupdate -color Pink -label {RX enable_scpad} {/testbench/noc/gen_x_pe[2]/gen_y_pe[2]/gen_pe/pe/enable_scpad}
add wave -noupdate -color Pink -label {RX data_spm (leitura porta A)} -radix hexadecimal {/testbench/noc/gen_x_pe[2]/gen_y_pe[2]/gen_pe/pe/data_spm}
add wave -noupdate -color Pink -label {RX enable_ram} {/testbench/noc/gen_x_pe[2]/gen_y_pe[2]/gen_pe/pe/enable_ram}
add wave -noupdate -color Pink -label {RX mem_data_write} -radix hexadecimal {/testbench/noc/gen_x_pe[2]/gen_y_pe[2]/gen_pe/pe/mem_data_write}
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {265255 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 483
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {265180 ns} {265331 ns}
