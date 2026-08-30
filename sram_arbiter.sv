/*module sram_arbiter #(
    parameter int ADDR_WIDTH = 10,
    parameter int DATA_WIDTH = 32
)(
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  fifo_empty_i,
    input  logic [DATA_WIDTH-1:0] fifo_data_i,

    input  logic                  read_request_i,

    input  logic [ADDR_WIDTH-1:0] wr_ptr_i,
    input  logic [ADDR_WIDTH-1:0] rd_ptr_i,

    input  logic [ADDR_WIDTH:0]   sram_count_i,

    output logic                  sram_write_en_o,
    output logic                  sram_read_en_o,

    output logic [ADDR_WIDTH-1:0] sram_addr_o,
    output logic [DATA_WIDTH-1:0] sram_data_o,

    output logic                  fifo_rd_en_o
);

    localparam int SRAM_DEPTH = (1 << ADDR_WIDTH);

    always_comb begin

        sram_write_en_o = 1'b0;
        sram_read_en_o  = 1'b0;

        fifo_rd_en_o    = 1'b0;

        sram_addr_o     = '0;
        sram_data_o     = '0;

        //------------------------------------------------------
        // WRITE
        //------------------------------------------------------

        if (!fifo_empty_i &&
            (sram_count_i < SRAM_DEPTH)) begin

            sram_write_en_o = 1'b1;
            fifo_rd_en_o    = 1'b1;

            sram_addr_o     = wr_ptr_i;
            sram_data_o     = fifo_data_i;

        end

        //------------------------------------------------------
        // READ
        //------------------------------------------------------

        else if (read_request_i &&
                 (sram_count_i != 0)) begin

            sram_read_en_o = 1'b1;

            sram_addr_o    = rd_ptr_i;

        end

    end

endmodule */


module sram_arbiter #(
    parameter int ADDR_WIDTH = 10,
    parameter int DATA_WIDTH = 32
)(
    input  logic                  clk,
    input  logic                  rst_n,

    //----------------------------------------------------------
    // FIFO interface
    //----------------------------------------------------------

    input  logic                  fifo_empty_i,
    input  logic [DATA_WIDTH-1:0] fifo_data_i,

    //----------------------------------------------------------
    // GPIO/SRAM read request
    //----------------------------------------------------------

    input  logic                  read_request_i,

    input  logic                  sram_read_ready_i,

    //----------------------------------------------------------
    // SRAM pointers
    //----------------------------------------------------------

    input  logic [ADDR_WIDTH-1:0] wr_ptr_i,
    input  logic [ADDR_WIDTH-1:0] rd_ptr_i,

    //----------------------------------------------------------
    // Number of valid words in SRAM
    //----------------------------------------------------------

    input  logic [ADDR_WIDTH:0]   sram_count_i,

    //----------------------------------------------------------
    // SRAM controls
    //----------------------------------------------------------

    output logic                  sram_write_en_o,
    output logic                  sram_read_en_o,

    output logic [ADDR_WIDTH-1:0] sram_addr_o,
    output logic [DATA_WIDTH-1:0] sram_data_o,

    //----------------------------------------------------------
    // FIFO read
    //----------------------------------------------------------

    output logic                  fifo_rd_en_o
);


    localparam int SRAM_DEPTH = (1 << ADDR_WIDTH);


    always_comb begin

        //------------------------------------------------------
        // Defaults
        //------------------------------------------------------

        sram_write_en_o = 1'b0;
        sram_read_en_o  = 1'b0;

        fifo_rd_en_o    = 1'b0;

        sram_addr_o     = '0;
        sram_data_o     = '0;


        //======================================================
        // WRITE PRIORITY
        //
        // Single-port SRAM cannot perform read and write
        // simultaneously.
        //======================================================

        if (!fifo_empty_i &&
            (sram_count_i < SRAM_DEPTH)) begin

            sram_write_en_o = 1'b1;

            fifo_rd_en_o    = 1'b1;

            sram_addr_o     = wr_ptr_i;

            sram_data_o     = fifo_data_i;

        end


        //======================================================
        // READ
        //
        // Read only when:
        //
        // 1. GPIO wants a new word
        // 2. SRAM contains valid data
        // 3. SRAM is not already waiting for previous read
        //
        // WRITE always gets priority.
        //======================================================

        else if (read_request_i &&
                 sram_read_ready_i &&
                 (sram_count_i != 0)) begin

            sram_read_en_o = 1'b1;

            sram_addr_o    = rd_ptr_i;

        end

    end

endmodule
