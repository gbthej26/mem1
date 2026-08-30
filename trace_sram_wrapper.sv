/*module trace_sram_wrapper #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 10
)(
    input  logic                     clk,

    // SRAM interface from arbiter
    input  logic [ADDR_WIDTH-1:0]    addr_i,
    input  logic [DATA_WIDTH-1:0]    data_i,

    // Active-high write request from our logic
    input  logic                     write_en_i,

    // SRAM read data
    output logic [DATA_WIDTH-1:0]    data_o
);

    logic [DATA_WIDTH-1:0] data_mem;

    //----------------------------------------------------------
    // Write enable
    //
    // TSMC WEB is ACTIVE LOW:
    //   WEB = 0 -> WRITE
    //   WEB = 1 -> READ
    //----------------------------------------------------------
    logic web_i;

    assign web_i = ~write_en_i;

    //----------------------------------------------------------
    // Byte write enable
    //
    // BWEB is active low.
    // 0000 = all 4 bytes writable.
    //----------------------------------------------------------
    logic [3:0] bweb;

    assign bweb = 4'b0000;

    //----------------------------------------------------------
    // TSMC SRAM
    //----------------------------------------------------------

    TS1N65LPHSA1024X32M4F u_sram (

        // Normal SRAM port
        .A       (addr_i),
        .D       (data_i),
        .BWEB    (bweb),
        .WEB     (web_i),
        .CEB     (1'b0),
        .CLK     (clk),

        // Test / repair configuration
        .RTSEL   (2'b00),
        .WTSEL   (3'b000),

        // BIST
        .BIST    (1'b0),

        // Address / data mode
        .AM      (1'b0),
        .DM      (1'b0),

        // Mask/test controls
        .BWEBM   (4'b0000),
        .WEBM    (1'b1),
        .CEBM    (1'b1),
        .AWT     (1'b0),

        // Read data
        .Q       (data_mem)
    );

    assign data_o = data_mem;

endmodule*/


module trace_sram_wrapper #(
    parameter int DATA_WIDTH = 32,
    parameter int ADDR_WIDTH = 10
)(
    input  logic                     clk,
    input  logic                     rst_n,

    //----------------------------------------------------------
    // SRAM interface
    //----------------------------------------------------------

    input  logic [ADDR_WIDTH-1:0]    addr_i,
    input  logic [DATA_WIDTH-1:0]    data_i,

    //----------------------------------------------------------
    // Active-high write request
    //----------------------------------------------------------

    input  logic                     write_en_i,

    //----------------------------------------------------------
    // Active-high read request
    //----------------------------------------------------------

    input  logic                     read_en_i,

    //----------------------------------------------------------
    // Read data
    //----------------------------------------------------------

    output logic [DATA_WIDTH-1:0]    data_o,

    //----------------------------------------------------------
    // Read data valid
    //----------------------------------------------------------

    output logic                     data_valid_o,

    //----------------------------------------------------------
    // SRAM ready for next read
    //----------------------------------------------------------

    output logic                     read_ready_o
);


    //----------------------------------------------------------
    // SRAM Q
    //----------------------------------------------------------

    logic [DATA_WIDTH-1:0] sram_q;


    //----------------------------------------------------------
    // Read pending
    //
    // One outstanding read at a time.
    //----------------------------------------------------------

    logic read_pending_q;


    //----------------------------------------------------------
    // TSMC SRAM WEB
    //
    // WEB = 0 -> WRITE
    // WEB = 1 -> READ
    //----------------------------------------------------------

    logic web_i;

    assign web_i = ~write_en_i;


    //----------------------------------------------------------
    // Byte write enable
    //
    // Active LOW
    //
    // 0000 = all 4 bytes enabled
    //----------------------------------------------------------

    logic [3:0] bweb;

    assign bweb = 4'b0000;


    //==========================================================
    // TSMC SINGLE-PORT SRAM
    //==========================================================

    TS1N65LPHSA1024X32M4F u_sram (

        //------------------------------------------------------
        // Normal SRAM port
        //------------------------------------------------------

        .A       (addr_i),
        .D       (data_i),
        .BWEB    (bweb),
        .WEB     (web_i),
        .CEB     (1'b0),
        .CLK     (clk),

        //------------------------------------------------------
        // Test / repair
        //------------------------------------------------------

        .RTSEL   (2'b00),
        .WTSEL   (3'b000),

        //------------------------------------------------------
        // BIST
        //------------------------------------------------------

        .BIST    (1'b0),

        //------------------------------------------------------
        // Address / data mode
        //------------------------------------------------------

        .AM      (1'b0),
        .DM      (1'b0),

        //------------------------------------------------------
        // Mask / test
        //------------------------------------------------------

        .BWEBM   (4'b0000),
        .WEBM    (1'b1),
        .CEBM    (1'b1),
        .AWT     (1'b0),

        //------------------------------------------------------
        // SRAM read data
        //------------------------------------------------------

        .Q       (sram_q)

    );


    //==========================================================
    // READ PIPELINE
    //
    // read_en_i is issued in one cycle.
    //
    // SRAM Q is captured on the following clock.
    //
    // data_valid_o is asserted for exactly one cycle.
    //==========================================================

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            read_pending_q <= 1'b0;

            data_o         <= '0;

            data_valid_o   <= 1'b0;

        end

        else begin

            //--------------------------------------------------
            // Default
            //--------------------------------------------------

            data_valid_o <= 1'b0;


            //--------------------------------------------------
            // Previous SRAM read is now valid
            //--------------------------------------------------

            if (read_pending_q) begin

                data_o       <= sram_q;

                data_valid_o <= 1'b1;

            end


            //--------------------------------------------------
            // Register new read request
            //--------------------------------------------------

            read_pending_q <= read_en_i;

        end

    end


    //==========================================================
    // Ready for another read
    //==========================================================

    assign read_ready_o = !read_pending_q;


endmodule
