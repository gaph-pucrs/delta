//------------------------------------------------------------------------------
// IVAN PALADIN JUNIOR - 26/OUT/2026
//------------------------------------------------------------------------------
// -> ME (MEMORY ELEMENT): groups the main memory, the MNI and Hermes
// in an single file in order to simulate an specific usage PE.
// -> Router integrated to the ME in the Local port, which is connected to the MNI (memory requests
//    from the PEs). The ME has no message router: its position in the
//    message NoC is filled by a router in DeltaMC.
// * GAPH - Hardware Design Support Group
// * PUCRS - Pontifical Catholic University of Rio Grande do Sul
//------------------------------------------------------------------------------

`include "RS5_pkg.sv"
`include "DMPkg.sv"
`include "../Hermes/rtl/HermesPkg.sv"

module ME     
    import RS5_pkg::*;
    import DMPkg::*;
    import HermesPkg::*;
#(
    // MNI
    parameter int unsigned MEM_ADDR_BITS  = 28,
    parameter int unsigned FLIT_SIZE      = 32,
    parameter int unsigned BLOCK_SIZE     = 16,     // TAMANHO DO BLOCO DA CACHE
    parameter int unsigned PAGE_BITS      = 15,

    // RAM
    parameter int          MEM_WIDTH  = 65536,
    parameter string       BIN_FILE   = "../app/riscv-tests/test.bin",
    parameter int          BUS_WIDTH  = 32,

    // CARGA DAS PAGINAS (UMA POR PE)
    parameter bit          PAGED      = 0,          // VARIAVEL DE CONTROLE: SEGMENTAÇÃO ON OU OFF
    parameter int          N_PE_X     = 1,
    parameter int          N_PE_Y     = 1,
    parameter logic [15:0] ADDRESS    = 16'h0000,   // COORDENADAS DO ME     
    parameter int          N_APPS     = 1,
    parameter string       APP_FILES [N_APPS] = '{default: "../app/riscv-tests/test.bin"},

    parameter int          BUFFER_SIZE = 8
)
(

    input  logic                    clk,
    input  logic                    reset_n,

    //--------------------------------------------------------------------------
    // Router
    //--------------------------------------------------------------------------
    /* verilator lint_off UNUSEDSIGNAL */
    input  logic                     rx_i     [(HERMES_NPORT - 1):0],
    input  logic                     eop_i    [(HERMES_NPORT - 1):0],
    output logic                     credit_o [(HERMES_NPORT - 1):0],
    input  logic [(FLIT_SIZE - 1):0] data_i   [(HERMES_NPORT - 1):0],

    output logic                     tx_o     [(HERMES_NPORT - 1):0],
    output logic                     eop_o    [(HERMES_NPORT - 1):0],
    input  logic                     credit_i [(HERMES_NPORT - 1):0],
    output logic [(FLIT_SIZE - 1):0] data_o   [(HERMES_NPORT - 1):0]
    /* verilator lint_on UNUSEDSIGNAL */
);


//////////////////////////////////////////////////////////////////////////////
// MNI
//////////////////////////////////////////////////////////////////////////////


    logic                             mni_tx;
    logic                             mni_eop_tx;
    logic                             mni_credit_tx;
    logic [(FLIT_SIZE - 1):0]         mni_data_tx;

    logic                             mni_rx; 
    logic                             mni_credit_rx;
    /* verilator lint_off UNUSEDSIGNAL */
    logic                             mni_eop_rx;
    logic [(FLIT_SIZE - 1):0]         mni_data_rx;
    /* verilator lint_on UNUSEDSIGNAL */

    logic                             mni_mem_ce;
    logic [31:0]                      mni_mem_data_i;
    logic [3:0]                       mni_mem_we;
    logic [31:0]                      mni_mem_data_o;
/* verilator lint_off UNUSEDSIGNAL */
    logic [31:0]                      mni_mem_addr;
/* verilator lint_on UNUSEDSIGNAL */

       MNI #(
            .ADDR_WIDTH  (MEM_ADDR_BITS),
            .FLIT_SIZE   (FLIT_SIZE ),
            .BLOCK_WORDS (BLOCK_SIZE ),
            .PAGE_BITS   (PAGE_BITS  )
       ) mni (
            .clk             (clk                ),
            .rst_n           (reset_n            ),
            .mni_mem_ce_o    (mni_mem_ce         ),
            .mni_mem_addr_o  (mni_mem_addr       ),
            .mni_mem_data_i  (mni_mem_data_i     ),
            .mni_mem_we_o    (mni_mem_we         ),
            .mni_mem_data_o  (mni_mem_data_o     ),

            .mni_tx_o        (mni_tx             ),
            .mni_cr_i        (mni_credit_tx      ),
            .mni_eop_o       (mni_eop_tx         ),
            .mni_data_o      (mni_data_tx        ),

            .mni_rx_i        (mni_rx             ),
            .mni_cr_o        (mni_credit_rx      ),
            .mni_eop_i       (mni_eop_rx         ),
            .mni_data_i      (mni_data_rx        )

        );


//////////////////////////////////////////////////////////////////////////////
// RAM 
//////////////////////////////////////////////////////////////////////////////

    logic                             enA;
    logic [BUS_WIDTH/8-1:0]           weA;
    logic [($clog2(MEM_WIDTH) - 1):0] addrA;
    logic [BUS_WIDTH-1:0]             dataAi;
    logic [BUS_WIDTH-1:0]             dataAo;

    RAM_mem #(
        .BUS_WIDTH(BUS_WIDTH  ),
        .MEM_WIDTH(MEM_WIDTH  ),
        .BIN_FILE (PAGED ? "/dev/null" : BIN_FILE)
    ) RAM_MEM (
        .clk        (clk),

        .enA_i      (enA),
        .weA_i      (weA),
        .addrA_i    (addrA),
        .dataA_i    (dataAi),
        .dataA_o    (dataAo),

        .enB_i      (1'b0),
        .weB_i      ('0),
        .addrB_i    ('0),
        .dataB_i    ('0),
        /* verilator lint_off PINCONNECTEMPTY */
        .dataB_o    (/* Unconnected */)
        /* verilator lint_on PINCONNECTEMPTY */
    );

    assign enA            = mni_mem_ce;
    assign weA            = mni_mem_we;
    assign addrA          = mni_mem_addr[($clog2(MEM_WIDTH) - 1):0];
    assign dataAi         = mni_mem_data_o;
    assign mni_mem_data_i = dataAo;


//////////////////////////////////////////////////////////////////////////////
// ROUTER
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

    assign rc_rx_i[HERMES_LOCAL]          = mni_tx;
    assign rc_eop_i[HERMES_LOCAL]         = mni_eop_tx;
    assign rc_data_i[HERMES_LOCAL]        = mni_data_tx;
    assign mni_credit_tx                  = rc_credit_o[HERMES_LOCAL];

    assign mni_rx                         = rc_tx_o[HERMES_LOCAL];
    assign mni_eop_rx                     = rc_eop_o[HERMES_LOCAL];
    assign mni_data_rx                    = rc_data_o[HERMES_LOCAL];
    assign rc_credit_i[HERMES_LOCAL]      = mni_credit_rx;

    assign tx_o[HERMES_LOCAL] = 1'b0;
    assign eop_o[HERMES_LOCAL] = 1'b0;
    assign data_o[HERMES_LOCAL] = '0;
    assign credit_o[HERMES_LOCAL] = 1'b0;

    //--------------------------------------------------------------------------
    // MEMORY SEGMENTATION FOR EACH PE
    //--------------------------------------------------------------------------
    // PAGINA = SEQ DO PE (MESMA CONTA DO SEQ_ADDR DA CNI): x + y * N_PE_X

    if (PAGED) begin : gen_page_loader
        initial begin
            int fd;
            int nbytes;
            int page;

            // UMA APLICAÇÃO POR PE NA NoC
            if (N_APPS != N_PE_X * N_PE_Y) begin
                $display("[ME] ERROR: N_APPS = %0d, expected one app per position (%0d)",
                         N_APPS, N_PE_X * N_PE_Y);
                $finish();
            end

            // SE A APLICAÇÃO FOR MAIOR QUE A PAGINA, TERMINA A EXECUÇÃO
            if ((N_PE_X * N_PE_Y) << PAGE_BITS > MEM_WIDTH) begin
                $display("[ME] ERROR: %0d pages of %0d bytes do not fit in MEM_WIDTH = %0d",
                         N_PE_X * N_PE_Y, 1 << PAGE_BITS, MEM_WIDTH);
                $finish();
            end

            for (int y = 0; y < N_PE_Y; y++) begin
                for (int x = 0; x < N_PE_X; x++) begin
                    // IGNORA A COORDENADA DO ME
                    if (x == int'(ADDRESS[15:8]) && y == int'(ADDRESS[7:0]))
                        continue;

                    page = x + y * N_PE_X;              // INDICE NA ORDEM DA NoC
                    fd   = $fopen(APP_FILES[page], "rb");
                    if (fd == 0) begin
                        $display("[ME] ERROR: %s not found.", APP_FILES[page]);
                        $finish();
                    end

                    nbytes = $fread(RAM_MEM.RAM, fd, page << PAGE_BITS, 1 << PAGE_BITS);
                    $fclose(fd);
                    $display("[ME] page %0d @ 0x%h <- PE (%0d,%0d): %s (%0d bytes)",
                             page, page << PAGE_BITS, x, y, APP_FILES[page], nbytes);
                end
            end
        end
    end

endmodule
