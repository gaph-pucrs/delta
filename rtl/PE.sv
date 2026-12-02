//------------------------------------------------------------------------------
// IVAN PALADIN JUNIOR - 21/SEP/2026
//------------------------------------------------------------------------------
// -> PE (PROCESSING ELEMENT): groups the RS5 core, the instruction and data
// cache controllers (DMCtrl),CNI and the peripherals PLIC and RTC.
// -> Outside the PE (testbench): the cache SRAMs (icache_* / dcache_* ports),
// the NoC link (CNI <-> MNI).
// -> Integrated 2 routers (Hermes), inside the PE: one for cache request's (CNI -> Router
//  -> NoC -> Router -> MNI) and one for message exchange between the PE's (DMNI -> Router)
// * GAPH - Hardware Design Support Group
// * PUCRS - Pontifical Catholic University of Rio Grande do Sul
//------------------------------------------------------------------------------

`include "RS5_pkg.sv"
`include "DMPkg.sv"
`include "DMNIPkg.sv"
`include "../Hermes/rtl/HermesPkg.sv"

module PE
    import RS5_pkg::*;
    import DMPkg::*;
    import HermesPkg::*;
#(
    parameter int           BUS_WIDTH        = 32,
    parameter int           SPM_ADDR_BITS    = 11,  // SCRATCHPAD SIZE = 2kB 
    //--------------------------------------------------------------------------
    // CACHES
    //--------------------------------------------------------------------------
    parameter int           MEM_ADDR_BITS    = 28,
    parameter int           ICACHE_WIDTH     = 12,
    parameter int           ICACHE_OFF_W     = 6,
    parameter write_mode_t  IWRITE_MODE      = WRITE_THROUGH,
    parameter int           DCACHE_WIDTH     = 12,
    parameter int           DCACHE_OFF_W     = 6,
    parameter write_mode_t  DWRITE_MODE      = WRITE_BACK,

    //--------------------------------------------------------------------------
    // CNI
    //--------------------------------------------------------------------------
    parameter int           FLIT_SIZE        = 32,
    parameter int           BLOCK_SIZE       = 16,

    //--------------------------------------------------------------------------
    // NoC
    //--------------------------------------------------------------------------
    parameter logic [15:0]  ADDRESS          = 16'h0000,    // COORDENADAS DESTE PE
    parameter logic [15:0]  ME_ADDRESS       = 16'h0000,    // COORDENADAS DO ME
    parameter int unsigned  N_X              = 3,
    parameter int unsigned  N_Y              = 3,
    parameter int           BUFFER_SIZE      = 8            // BUFFER OF THE ROUTERS INSIDE THE PE
)
(
    
    input  logic                    clk,
    input  logic                    reset_n,

    //--------------------------------------------------------------------------
    // CACHE NoC
    //--------------------------------------------------------------------------
    /* verilator lint_off UNUSEDSIGNAL */
    input  logic                     rx_i     [(HERMES_NPORT - 1):0],
    input  logic                     eop_i    [(HERMES_NPORT - 1):0],
    output logic                     credit_o [(HERMES_NPORT - 1):0],
    input  logic [(FLIT_SIZE - 1):0] data_i   [(HERMES_NPORT - 1):0],

    output logic                     tx_o     [(HERMES_NPORT - 1):0],
    output logic                     eop_o    [(HERMES_NPORT - 1):0],
    input  logic                     credit_i [(HERMES_NPORT - 1):0],
    output logic [(FLIT_SIZE - 1):0] data_o   [(HERMES_NPORT - 1):0],
    /* verilator lint_on UNUSEDSIGNAL */

    //--------------------------------------------------------------------------
    // MESSAGE NoC
    //--------------------------------------------------------------------------
    /* verilator lint_off UNUSEDSIGNAL */     //
    input  logic                     rx_msg_i     [(HERMES_NPORT - 1):0],
    input  logic                     eop_msg_i    [(HERMES_NPORT - 1):0],
    output logic                     credit_msg_o [(HERMES_NPORT - 1):0],
    input  logic [(FLIT_SIZE - 1):0] data_msg_i   [(HERMES_NPORT - 1):0],

    output logic                     tx_msg_o     [(HERMES_NPORT - 1):0],
    output logic                     eop_msg_o    [(HERMES_NPORT - 1):0],
    input  logic                     credit_msg_i [(HERMES_NPORT - 1):0],
    output logic [(FLIT_SIZE - 1):0] data_msg_o   [(HERMES_NPORT - 1):0]
    /* verilator lint_on UNUSEDSIGNAL */
);

//////////////////////////////////////////////////////////////////////////////
// CORE SIGNALS
//////////////////////////////////////////////////////////////////////////////

    /* Number of used bits is defined by the memory size */
    /* verilator lint_off UNUSEDSIGNAL */
    logic [31:0]            instruction_address;
    logic [BUS_WIDTH-1:0]   instruction;
    /* verilator lint_on UNUSEDSIGNAL */

    logic                   busy;
    logic                   stall;

    logic                   enable_tb, enable_tb_r;
    logic                   enable_imem;
    logic                   enable_ram;

    logic                   enable_scpad,enable_scpad_r;
    logic [31:0]            data_spm;

    logic                   enable_dmni, enable_dmni_r;
    logic [31:0]            data_dmni;
    logic                   dmni_irq;

    logic                   enable_rtc, enable_plic;
    logic                   enable_rtc_r, enable_plic_r;

    logic                   mem_operation_enable;
    logic [31:0]            mem_address;
    logic [BUS_WIDTH  -1:0] mem_data_read, mem_data_write;
    logic [BUS_WIDTH/8-1:0] mem_write_enable;

    logic [BUS_WIDTH  -1:0] data_ram;
    logic [31:0]            dmem_dataR;
    logic [BUS_WIDTH  -1:0] data_tb;

    /* RTC is 64 bits but the bus is 32 bits */
    /* verilator lint_off UNUSEDSIGNAL */
    logic [63:0]            data_rtc;
    /* verilator lint_on UNUSEDSIGNAL */
    logic [31:0]            data_plic;
    logic [63:0]            mtime;
    logic                   mti, mei;
    logic                   interrupt_ack;

//////////////////////////////////////////////////////////////////////////////
// CONTROL
//////////////////////////////////////////////////////////////////////////////

    assign enable_ram    = mem_operation_enable &&  ((mem_address[31:28] == 4'b0000) || (mem_address[31:28] == 4'b0001));
    assign enable_rtc    = mem_operation_enable &&  (mem_address[31:28] == 4'b0010);
    assign enable_scpad  = mem_operation_enable &&  (mem_address[31:28] == 4'b0011);
    assign enable_dmni   = mem_operation_enable &&  (mem_address[31:28] == 4'b0101);
    assign enable_plic   = mem_operation_enable &&  (mem_address[31:28] == 4'b0100);
    assign enable_tb     = mem_operation_enable &&  (mem_address[31:28] == 4'b1000);

    always_ff @(posedge clk) begin
        enable_rtc_r   <= enable_rtc;
        enable_plic_r  <= enable_plic;
        enable_tb_r    <= enable_tb;
        enable_scpad_r <= enable_scpad;
        enable_dmni_r  <= enable_dmni;
    end


    always_comb begin
        unique case ({enable_dmni_r, enable_scpad_r, enable_tb_r, enable_plic_r, enable_rtc_r})
            5'b10000: mem_data_read = {{(BUS_WIDTH-32){1'b0}}, data_dmni};
            5'b01000: mem_data_read = {{(BUS_WIDTH-32){1'b0}}, data_spm};
            5'b00100: mem_data_read = data_tb;
            5'b00010: mem_data_read = {{(BUS_WIDTH-32){1'b0}}, data_plic};
            5'b00001: mem_data_read = {{(BUS_WIDTH-32){1'b0}}, data_rtc[31:0]};
            default: mem_data_read = dmem_dataR;
        endcase
    end

//////////////////////////////////////////////////////////////////////////////
// CPU
//////////////////////////////////////////////////////////////////////////////

    RS5 #(
        .COMPRESSED      (1'b1),
        .ZKNEEnable      (1'b1),
        .ZBKBEnable      (1'b1),
        .ZKNHEnable      (1'b1),
        .ZICONDEnable    (1'b1),
        .ZCBEnable       (1'b1),
        .HPMCOUNTEREnable(1'b1)
    ) core (
        .clk                    (clk                 ),
        .reset_n                (reset_n             ),
        .sys_reset_i            (1'b0                ),
        .stall                  (stall               ),
        .busy_i                 (busy                ),
        .instruction_i          (instruction[31:0]   ),
        .mem_data_i             (mem_data_read       ),
        .mtime_i                (mtime               ),
        .tip_i                  (mti                 ),
        .eip_i                  (mei                 ),
        .imem_operation_enable_o(enable_imem         ),
        .instruction_address_o  (instruction_address ),
        .dmem_operation_enable_o(mem_operation_enable),
        .mem_write_enable_o     (mem_write_enable    ),
        .mem_address_o          (mem_address         ),
        .mem_data_o             (mem_data_write      ),
        .interrupt_ack_o        (interrupt_ack       )
    );

//////////////////////////////////////////////////////////////////////////////
// PLIC
//////////////////////////////////////////////////////////////////////////////

    plic #(
        .i_cnt(1)
    ) plic1 (
        .clk     (clk),
        .reset_n (reset_n),
        .en_i    (enable_plic),
        .we_i    (mem_write_enable[3:0]),
        .addr_i  (mem_address[23:0]),
        .data_i  (mem_data_write[31:0]),
        .data_o  (data_plic),
        .iack_i  (interrupt_ack),
        .irq_o   (mei),
        .irq_i   (dmni_irq),                     // DMNI INTERRUPT
        /* verilator lint_off PINCONNECTEMPTY */
        .iack_o  (/* Unconnected */  )
        /* verilator lint_on PINCONNECTEMPTY */
    );

//////////////////////////////////////////////////////////////////////////////
// RTC
//////////////////////////////////////////////////////////////////////////////

    rtc rtc(
        .clk        (clk),
        .reset_n    (reset_n),
        .en_i       (enable_rtc),
        .addr_i     (mem_address[3:0]),
        .we_i       ({4'h0, mem_write_enable[3:0]}),
        .data_i     ({32'h0, mem_data_write[31:0]}),
        .data_o     (data_rtc),
        .mti_o      (mti),
        .mtime_o    (mtime)
    );

//////////////////////////////////////////////////////////////////////////////
// CACHE
//////////////////////////////////////////////////////////////////////////////

    logic                     imem_busy;
    logic                     imem_ce;
    logic [MEM_ADDR_BITS-1:0] imem_addr;
    logic [31:0]              imem_data;

    logic                     dmem_busy;
    logic                     dmem_ce;
    logic [3:0]               dmem_we;
    logic [MEM_ADDR_BITS-1:0] dmem_addr;
    logic [31:0]              dmem_dataW;

    logic                     dcache_busy;

    //--------------------------------------------------------------------------
    // INSTRUCTION CACHE MEMORY 
    //--------------------------------------------------------------------------

    logic                    icache_ce_o;
    logic [3:0]              icache_we_o;
    logic [ICACHE_WIDTH-1:0] icache_addr_o;
    logic [31:0]             icache_data_i;
    logic [31:0]             icache_data_o;

    //--------------------------------------------------------------------------
    // DATA CACHE MEMORY 
    //--------------------------------------------------------------------------
    logic                    dcache_ce_o;
    logic [3:0]              dcache_we_o;
    logic [DCACHE_WIDTH-1:0] dcache_addr_o;
    logic [31:0]             dcache_data_i;
    logic [31:0]             dcache_data_o;                   

    assign stall = dcache_busy && enable_ram;

    DMCtrl #(
        .ADDR_WIDTH  (MEM_ADDR_BITS),
        .CACHE_WIDTH (ICACHE_WIDTH ),
        .OFFSET_WIDTH(ICACHE_OFF_W ),
        .WMODE       (IWRITE_MODE  )
    ) icache_ctrl (
        .clk         (clk                ),
        .rst_n       (reset_n            ),
        .ce_i        (enable_imem        ),
        .we_i        ('0                 ),
        .address_i   (instruction_address[MEM_ADDR_BITS-1:0]),
        .data_i      ('0                 ),
        .data_o      (instruction        ),
        .busy_o      (busy               ),
        .cache_ce_o  (icache_ce_o        ),
        .cache_we_o  (icache_we_o        ),
        .cache_addr_o(icache_addr_o      ),
        .cache_data_i(icache_data_i      ),
        .cache_data_o(icache_data_o      ),
        .mem_ce_o    (imem_ce            ),
        .mem_addr_o  (imem_addr          ),
        .mem_data_i  (imem_data          ),
        .mem_busy_i  (imem_busy          ),
        /* verilator lint_off PINCONNECTEMPTY */
        .mem_we_o    (/* Unconnected */  ),
        .mem_data_o  (/* Unconnected */  )
        /* verilator lint_on PINCONNECTEMPTY */
    );

    DMCtrl #(
        .ADDR_WIDTH  (MEM_ADDR_BITS),
        .CACHE_WIDTH (DCACHE_WIDTH ),
        .OFFSET_WIDTH(DCACHE_OFF_W ),
        .WMODE       (DWRITE_MODE  )
    ) dcache_ctrl (
        .clk         (clk                ),
        .rst_n       (reset_n            ),
        .ce_i        (enable_ram         ),
        .we_i        (mem_write_enable   ),
        .address_i   (mem_address[MEM_ADDR_BITS-1:0]),
        .data_i      (mem_data_write     ),
        .data_o      (dmem_dataR         ),
        .busy_o      (dcache_busy        ),
        .cache_ce_o  (dcache_ce_o        ),
        .cache_we_o  (dcache_we_o        ),
        .cache_addr_o(dcache_addr_o      ),
        .cache_data_i(dcache_data_i      ),
        .cache_data_o(dcache_data_o      ),
        .mem_ce_o    (dmem_ce            ),
        .mem_addr_o  (dmem_addr          ),
        .mem_data_i  (data_ram           ),
        .mem_busy_i  (dmem_busy          ),
        .mem_we_o    (dmem_we            ),
        .mem_data_o  (dmem_dataW         )
    );

//////////////////////////////////////////////////////////////////////////////
// Cache memories
//////////////////////////////////////////////////////////////////////////////

    RAM_mem #(
        .MEM_WIDTH(1 << ICACHE_WIDTH),
        .BIN_FILE("/dev/null")
    ) icache_sram (
        .clk    (clk),
        .enA_i  (icache_ce_o),
        .weA_i  (icache_we_o),
        .addrA_i(icache_addr_o),
        .dataA_i(icache_data_o),
        .dataA_o(icache_data_i),
        .enB_i  (1'b0),
        .weB_i  ('0),
        .addrB_i('0),
        .dataB_i('0),
        /* verilator lint_off PINCONNECTEMPTY */
        .dataB_o(/* Unconnected */)
        /* verilator lint_on PINCONNECTEMPTY */
    );

    RAM_mem #(
        .MEM_WIDTH(1 << DCACHE_WIDTH),
        .BIN_FILE("/dev/null")
    ) dcache_sram (
        .clk    (clk),
        .enA_i  (dcache_ce_o),
        .weA_i  (dcache_we_o),
        .addrA_i(dcache_addr_o),
        .dataA_i(dcache_data_o),
        .dataA_o(dcache_data_i),
        .enB_i  (1'b0),
        .weB_i  ('0),
        .addrB_i('0),
        .dataB_i('0),
        /* verilator lint_off PINCONNECTEMPTY */
        .dataB_o(/* Unconnected */)
        /* verilator lint_on PINCONNECTEMPTY */
    );


//////////////////////////////////////////////////////////////////////////////
// CACHE CONTROLLERS -> CNI
//////////////////////////////////////////////////////////////////////////////

    logic                     cni_ce;
    logic [3:0]               cni_we;
    logic [MEM_ADDR_BITS-1:0] cni_addr;
    logic [31:0]              cni_cache_data_i;
    logic [31:0]              cni_cache_data_o;
    logic                     cni_busy;

    //--------------------------------------------------------------------------
    // ARBITRO: SO UM CONTROLADOR DE CACHE POR VEZ USA A CNI
    //--------------------------------------------------------------------------
    // SEM ISSO OS DOIS ENXERGAM O MESMO cache_ce_i E O MESMO BUFFER DE RESPOSTA:

    logic cni_working;                                 
    logic cni_with_data;                               
    logic dcache_working;                               

    assign dcache_working = cni_working ? cni_with_data : dmem_ce;

    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            cni_working    <= 1'b0;
            cni_with_data <= 1'b0;
        end
        else if (!cni_working) begin
            if (dmem_ce) begin
                cni_working    <= 1'b1;
                cni_with_data <= 1'b1;
            end
            else if (imem_ce) begin
                cni_working    <= 1'b1;
                cni_with_data <= 1'b0;
            end
        end
        else if (cni_with_data ? (!dmem_ce && dmem_we == '0) : !imem_ce) begin
            cni_working <= 1'b0;
        end
    end

    // "MUX" ENTRE O CC E A CNI
    assign cni_ce           = dcache_working ? dmem_ce   : imem_ce;
    assign cni_we           = dcache_working ? dmem_we   : '0;
    assign cni_addr         = dcache_working ? dmem_addr : imem_addr;
    assign cni_cache_data_i = dmem_dataW;

    // CNI -> CACHE CONTROLLERS
    assign imem_data        = cni_cache_data_o;
    assign data_ram         = cni_cache_data_o;

    // O CONTROLADOR QUE NAO ESTA UTILIZANDO A CNI FICA BUSY: NAO CONSUMINDO OS DADOS DO OUTRO
    assign dmem_busy        =  dcache_working ? cni_busy : 1'b1;
    assign imem_busy        = !dcache_working ? cni_busy : 1'b1;

//////////////////////////////////////////////////////////////////////////////
// CNI
//////////////////////////////////////////////////////////////////////////////

    logic                     cni_tx;
    logic                     cni_eop_tx;
    logic                     cni_credit_tx;
    logic [(FLIT_SIZE - 1):0] cni_data_tx;

    logic                     cni_rx;  
    logic                     cni_eop_rx;
    logic                     cni_credit_rx;
    logic [(FLIT_SIZE - 1):0] cni_data_rx;

    CNI #(
        .ADDR_WIDTH  (MEM_ADDR_BITS      ),
        .FLIT_SIZE   (FLIT_SIZE          ),
        .FLIT_NUMBER (BLOCK_SIZE         ),
        .BLOCK_WORDS (BLOCK_SIZE         ),
        .ADDRESS     (ADDRESS            ),
        .TARGET_ADDRESS(ME_ADDRESS       ),
        .N_X         (N_X                )
    ) cni (
        .clk         (clk                ),
        .rst_n       (reset_n            ),

        .cache_we_i  (cni_we             ),
        .cache_ce_i  (cni_ce             ),
        .cache_addr_i(cni_addr           ),
        .cache_data_o(cni_cache_data_o   ),
        .cache_data_i(cni_cache_data_i   ),
        .mem_busy_o  (cni_busy           ),

        // NoC (LOCAL PORT OF router_cache)
        .cni_tx_o    (cni_tx             ),
        .cni_cr_i    (cni_credit_tx      ),
        .cni_eop_o   (cni_eop_tx         ),
        .cni_data_o  (cni_data_tx        ),

        .cni_rx_i    (cni_rx             ),
        .cni_cr_o    (cni_credit_rx      ),
        .cni_eop_i   (cni_eop_rx         ),
        .cni_data_i  (cni_data_rx        )
    );



//////////////////////////////////////////////////////////////////////////////
// SCRATCHPAD MEMORY - PORT A: CONTROLLER MUX | PORT B: DMNI
//////////////////////////////////////////////////////////////////////////////

    logic                   dmni_mem_en;
    logic [3:0]             dmni_mem_we;
    /* verilator lint_off UNUSEDSIGNAL */
    logic [31:0]            dmni_mem_addr;
    /* verilator lint_on UNUSEDSIGNAL */
    logic [31:0]            dmni_mem_data_r, dmni_mem_data_w;

    RAM_mem #(
        .MEM_WIDTH(1 << SPM_ADDR_BITS),
        .BIN_FILE("/dev/null")
    ) scratchpad (
        .clk    (clk),
        .enA_i  (enable_scpad),
        .weA_i  (mem_write_enable),
        .addrA_i(mem_address[SPM_ADDR_BITS-1:0]),
        .dataA_i(mem_data_write),
        .dataA_o(data_spm),
        // PORT B: DMNI
        .enB_i  (dmni_mem_en),
        .weB_i  (dmni_mem_we),
        .addrB_i(dmni_mem_addr[SPM_ADDR_BITS-1:0]),
        .dataB_i(dmni_mem_data_w),
        .dataB_o(dmni_mem_data_r)
    );

//////////////////////////////////////////////////////////////////////////////
// DMNI
//////////////////////////////////////////////////////////////////////////////

    logic                     dmni_tx;
    logic                     dmni_eop_tx;
    logic                     dmni_credit_tx;
    logic [(FLIT_SIZE - 1):0] dmni_data_tx;

    logic                     dmni_rx;
    logic                     dmni_eop_rx;
    logic                     dmni_credit_rx;
    logic [(FLIT_SIZE - 1):0] dmni_data_rx;

    DMNI #(
        .HERMES_FLIT_SIZE  (FLIT_SIZE),
        .HERMES_BUFFER_SIZE(16       ),
        .BR_BUFFER_SIZE    (4        ),
        .N_PE_X            (N_X      ),
        .N_PE_Y            (N_Y      ),
        .TASKS_PER_PE      (1        ),
        .ADDRESS           (ADDRESS  )
    ) dmni (
        .clk_i               (clk                 ),
        .rst_ni              (reset_n             ),
        .tick_counter_i      (mtime[31:0]         ),

        // CPU INTERFACE (CONTROLLER MUX)
        .irq_o               (dmni_irq            ),
        .cfg_en_i            (enable_dmni         ),
        .cfg_we_i            (mem_write_enable    ),
        .cfg_addr_i          (mem_address[7:0]    ),
        .cfg_data_i          (mem_data_write      ),
        .cfg_data_o          (data_dmni           ),
        /* verilator lint_off PINCONNECTEMPTY */
        .release_peripheral_o(/* Unconnected */   ),
        /* verilator lint_on PINCONNECTEMPTY */

        // MEMORY INTERFACE (SCRATCHPAD PORT B)
        .mem_en_o            (dmni_mem_en         ),
        .mem_we_o            (dmni_mem_we         ),
        .mem_addr_o          (dmni_mem_addr       ),
        .mem_data_i          (dmni_mem_data_r     ),
        .mem_data_o          (dmni_mem_data_w     ),

        .noc_rx_i            (dmni_rx             ),
        .noc_eop_i           (dmni_eop_rx         ),
        .noc_credit_o        (dmni_credit_rx      ),
        .noc_data_i          (dmni_data_rx        ),

        .noc_tx_o            (dmni_tx             ),
        .noc_eop_o           (dmni_eop_tx         ),
        .noc_credit_i        (dmni_credit_tx      ),
        .noc_data_o          (dmni_data_tx        ),

        // BRLITE: NOT USED
        .br_req_i            (1'b0                ),
        .br_data_i           ('0                  ),
        .br_local_busy_i     (1'b0                ),
        .br_ack_i            (1'b0                ),
        /* verilator lint_off PINCONNECTEMPTY */
        .br_ack_o            (/* Unconnected */   ),
        .br_req_o            (/* Unconnected */   ),
        .br_data_o           (/* Unconnected */   )
        /* verilator lint_on PINCONNECTEMPTY */
    );

//////////////////////////////////////////////////////////////////////////////
// ROUTER CNI
//////////////////////////////////////////////////////////////////////////////

    logic                     rc_rx_i     [(HERMES_NPORT - 1):0];
    logic                     rc_eop_i    [(HERMES_NPORT - 1):0];
    logic                     rc_credit_o [(HERMES_NPORT - 1):0];
    logic [(FLIT_SIZE - 1):0] rc_data_i   [(HERMES_NPORT - 1):0];

    logic                     rc_tx_o     [(HERMES_NPORT - 1):0];
    logic                     rc_eop_o    [(HERMES_NPORT - 1):0];
    logic                     rc_credit_i [(HERMES_NPORT - 1):0];
    logic [(FLIT_SIZE - 1):0] rc_data_o   [(HERMES_NPORT - 1):0];

    HermesRouter #(
        .ADDRESS    (ADDRESS    ),
        .BUFFER_SIZE(BUFFER_SIZE),
        .FLIT_SIZE  (FLIT_SIZE  )
    ) router_cache (
        .clk_i   (clk        ),
        .rst_ni  (reset_n    ),

        .rx_i    (rc_rx_i    ),
        .eop_i   (rc_eop_i   ),
        .credit_o(rc_credit_o),
        .data_i  (rc_data_i  ),
        
        .tx_o    (rc_tx_o    ),
        .eop_o   (rc_eop_o   ),
        .credit_i(rc_credit_i),
        .data_o  (rc_data_o  )
    );

    for (genvar p = 0; p < HERMES_LOCAL; p++) begin : gen_router_cache_ports
        assign rc_rx_i[p]                     = rx_i[p];
        assign rc_eop_i[p]                    = eop_i[p];
        assign rc_data_i[p]                   = data_i[p];
        assign credit_o[p]                    = rc_credit_o[p];

        assign tx_o[p]                        = rc_tx_o[p];
        assign eop_o[p]                       = rc_eop_o[p];
        assign data_o[p]                      = rc_data_o[p];
        assign rc_credit_i[p]                 = credit_i[p];
    end

    assign rc_rx_i[HERMES_LOCAL]          = cni_tx;
    assign rc_eop_i[HERMES_LOCAL]         = cni_eop_tx;
    assign rc_data_i[HERMES_LOCAL]        = cni_data_tx;
    assign cni_credit_tx                  = rc_credit_o[HERMES_LOCAL];

    assign cni_rx                         = rc_tx_o[HERMES_LOCAL];
    assign cni_eop_rx                     = rc_eop_o[HERMES_LOCAL];
    assign cni_data_rx                    = rc_data_o[HERMES_LOCAL];
    assign rc_credit_i[HERMES_LOCAL]      = cni_credit_rx;

    assign tx_o[HERMES_LOCAL] = 1'b0;
    assign eop_o[HERMES_LOCAL] = 1'b0;
    assign data_o[HERMES_LOCAL] = '0;
    assign credit_o[HERMES_LOCAL] = 1'b0;

//////////////////////////////////////////////////////////////////////////////
// ROUTER DMNI
//////////////////////////////////////////////////////////////////////////////

    logic                     rm_rx_i     [(HERMES_NPORT - 1):0];
    logic                     rm_eop_i    [(HERMES_NPORT - 1):0];
    logic                     rm_credit_o [(HERMES_NPORT - 1):0];
    logic [(FLIT_SIZE - 1):0] rm_data_i   [(HERMES_NPORT - 1):0];

    logic                     rm_tx_o     [(HERMES_NPORT - 1):0];
    logic                     rm_eop_o    [(HERMES_NPORT - 1):0];
    logic                     rm_credit_i [(HERMES_NPORT - 1):0];
    logic [(FLIT_SIZE - 1):0] rm_data_o   [(HERMES_NPORT - 1):0];

    HermesRouter #(
        .ADDRESS    (ADDRESS    ),
        .BUFFER_SIZE(BUFFER_SIZE),
        .FLIT_SIZE  (FLIT_SIZE  )
    ) router_msg (
        .clk_i   (clk        ),
        .rst_ni  (reset_n    ),

        .rx_i    (rm_rx_i    ),
        .eop_i   (rm_eop_i   ),
        .credit_o(rm_credit_o),
        .data_i  (rm_data_i  ),

        .tx_o    (rm_tx_o    ),
        .eop_o   (rm_eop_o   ),
        .credit_i(rm_credit_i),
        .data_o  (rm_data_o  )
    );

    for (genvar p = 0; p < HERMES_LOCAL; p++) begin : gen_router_msg_ports
        assign rm_rx_i[p]                     = rx_msg_i[p];
        assign rm_eop_i[p]                    = eop_msg_i[p];
        assign rm_data_i[p]                   = data_msg_i[p];
        assign credit_msg_o[p]                = rm_credit_o[p];

        assign tx_msg_o[p]                    = rm_tx_o[p];
        assign eop_msg_o[p]                   = rm_eop_o[p];
        assign data_msg_o[p]                  = rm_data_o[p];
        assign rm_credit_i[p]                 = credit_msg_i[p];
    end

    assign rm_rx_i[HERMES_LOCAL]          = dmni_tx;
    assign rm_eop_i[HERMES_LOCAL]         = dmni_eop_tx;
    assign rm_data_i[HERMES_LOCAL]        = dmni_data_tx;
    assign dmni_credit_tx                 = rm_credit_o[HERMES_LOCAL];

    assign dmni_rx                        = rm_tx_o[HERMES_LOCAL];
    assign dmni_eop_rx                    = rm_eop_o[HERMES_LOCAL];
    assign dmni_data_rx                   = rm_data_o[HERMES_LOCAL];
    assign rm_credit_i[HERMES_LOCAL]      = dmni_credit_rx;

    assign tx_msg_o[HERMES_LOCAL] = 1'b0;
    assign eop_msg_o[HERMES_LOCAL] = 1'b0;
    assign data_msg_o[HERMES_LOCAL] = '0;
    assign credit_msg_o[HERMES_LOCAL] = 1'b0;

endmodule
