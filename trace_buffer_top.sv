/*module trace_buffer_top #(
    parameter int DATA_WIDTH = 32,
    parameter int SRAM_DEPTH = 1024,
    parameter int ADDR_WIDTH = 10,
    parameter int FIFO_DEPTH = 16
)(
    input  logic                  clk,
    input  logic                  rst_n,

    //----------------------------------------------------------
    // Capture input
    //----------------------------------------------------------

    input  logic                  capture_enable_i,
    input  logic                  capture_valid_i,
    input  logic [DATA_WIDTH-1:0] capture_data_i,

    output logic                  capture_ready_o,

    //----------------------------------------------------------
    // GPIO output
    //----------------------------------------------------------

    output logic [15:0]           gpio_data_o,
    output logic                  gpio_valid_o
);


    //==========================================================
    // FIFO SIGNALS
    //==========================================================

    logic [DATA_WIDTH-1:0] fifo_data;

    logic fifo_wr_en;
    logic fifo_rd_en;

    logic fifo_empty;
    logic fifo_full;

    logic [$clog2(FIFO_DEPTH):0] fifo_count;


    //==========================================================
    // SRAM SIGNALS
    //==========================================================

    logic [ADDR_WIDTH-1:0] sram_addr;
    logic [DATA_WIDTH-1:0] sram_data;
    logic [DATA_WIDTH-1:0] sram_q;

    logic sram_write_en;
    logic sram_read_en;


    //==========================================================
    // SRAM POINTERS
    //==========================================================

    logic [ADDR_WIDTH-1:0] wr_ptr;
    logic [ADDR_WIDTH-1:0] rd_ptr;

    logic wr_ptr_en;
    logic rd_ptr_en;


    //==========================================================
    // SRAM OCCUPANCY
    //==========================================================

    logic [ADDR_WIDTH:0] sram_count;


    //==========================================================
    // SRAM READ CONTROL
    //==========================================================

    typedef enum logic [2:0] {

        SRAM_IDLE    = 3'd0,
        SRAM_READ    = 3'd1,
        SRAM_WAIT    = 3'd2,
        SRAM_CAPTURE = 3'd3

    } sram_state_t;

    sram_state_t sram_state;


    logic [ADDR_WIDTH-1:0] sram_rd_addr_reg;

    logic [DATA_WIDTH-1:0] sram_read_data_reg;

    logic sram_read_valid;


    //==========================================================
    // GPIO READ REQUEST
    //==========================================================

    logic gpio_busy;


    //==========================================================
    // FIFO WRITE
    //==========================================================

    assign fifo_wr_en =
        capture_valid_i &&
        capture_enable_i &&
        !fifo_full;


    //==========================================================
    // CAPTURE READY
    //
    // External capture logic should only send data when ready.
    //==========================================================

    assign capture_ready_o =
        capture_enable_i &&
        !fifo_full;


    //==========================================================
    // FIFO
    //==========================================================

    trace_write_fifo #(
        .DATA_WIDTH (DATA_WIDTH),
        .DEPTH      (FIFO_DEPTH),
        .ADDR_WIDTH ($clog2(FIFO_DEPTH))
    )
    u_trace_write_fifo (

        .clk        (clk),
        .rst_n      (rst_n),

        .wr_en_i    (fifo_wr_en),
        .wr_data_i  (capture_data_i),

        .rd_en_i    (fifo_rd_en),
        .rd_data_o  (fifo_data),

        .empty_o    (fifo_empty),
        .full_o     (fifo_full),

        .count_o    (fifo_count)

    );


    //==========================================================
    // WRITE POINTER
    //==========================================================

    write_pointer #(
        .ADDR_WIDTH (ADDR_WIDTH),
        .DEPTH      (SRAM_DEPTH)
    )
    u_write_pointer (

        .clk      (clk),
        .rst_n    (rst_n),

        .wr_en_i  (wr_ptr_en),

        .wr_ptr_o (wr_ptr)

    );


    //==========================================================
    // READ POINTER
    //==========================================================

    read_pointer #(
        .ADDR_WIDTH (ADDR_WIDTH),
        .DEPTH      (SRAM_DEPTH)
    )
    u_read_pointer (

        .clk      (clk),
        .rst_n    (rst_n),

        .rd_en_i  (rd_ptr_en),

        .rd_ptr_o (rd_ptr)

    );


    //==========================================================
    // SRAM ARBITER
    //==========================================================

    sram_arbiter #(
        .ADDR_WIDTH (ADDR_WIDTH),
        .DATA_WIDTH (DATA_WIDTH)
    )
    u_sram_arbiter (

        .clk            (clk),
        .rst_n          (rst_n),

        .fifo_empty_i   (fifo_empty),
        .fifo_data_i    (fifo_data),

        .read_request_i (
            (sram_state == SRAM_IDLE) &&
            (sram_count != 0) &&
            capture_enable_i
        ),

        .wr_ptr_i       (wr_ptr),
        .rd_ptr_i       (rd_ptr),

        .sram_count_i   (sram_count),

        .sram_write_en_o(sram_write_en),
        .sram_read_en_o (sram_read_en),

        .sram_addr_o    (sram_addr),
        .sram_data_o    (sram_data),

        .fifo_rd_en_o   (fifo_rd_en)

    );


    //==========================================================
    // WRITE POINTER ENABLE
    //==========================================================

    assign wr_ptr_en = sram_write_en;


    //==========================================================
    // SRAM
    //==========================================================

    trace_sram_wrapper #(
        .DATA_WIDTH (DATA_WIDTH),
        .ADDR_WIDTH (ADDR_WIDTH)
    )
    u_trace_sram (

        .clk       (clk),

        .addr_i    (sram_addr),
        .data_i    (sram_data),

        .write_en_i(sram_write_en),

        .data_o    (sram_q)

    );


    //==========================================================
    // SRAM OCCUPANCY COUNTER
    //==========================================================

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            sram_count <= '0;

        end

        else begin

            case ({sram_write_en, rd_ptr_en})

                //--------------------------------------------------
                // WRITE ONLY
                //--------------------------------------------------

                2'b10: begin

                    sram_count <= sram_count + 1'b1;

                end


                //--------------------------------------------------
                // READ ONLY
                //--------------------------------------------------

                2'b01: begin

                    sram_count <= sram_count - 1'b1;

                end


                //--------------------------------------------------
                // BOTH
                //--------------------------------------------------

                2'b11: begin

                    sram_count <= sram_count;

                end


                //--------------------------------------------------
                // NONE
                //--------------------------------------------------

                default: begin

                    sram_count <= sram_count;

                end

            endcase

        end

    end


    //==========================================================
    // SRAM READ STATE MACHINE
    //
    // IMPORTANT:
    //
    // rd_ptr is NOT directly connected to SRAM address during
    // the entire read operation.
    //
    // We latch the address first.
    //==========================================================

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            sram_state <= SRAM_IDLE;

            sram_rd_addr_reg <= '0;

            sram_read_data_reg <= '0;

            sram_read_valid <= 1'b0;

        end

        else begin

            //--------------------------------------------------
            // Default
            //--------------------------------------------------

            sram_read_valid <= 1'b0;


            case (sram_state)


                //================================================
                // IDLE
                //================================================

                SRAM_IDLE: begin

                    if ((sram_count != 0) &&
                        !fifo_empty &&
                        !sram_write_en) begin

                        //------------------------------------------------
                        // Do not start read while FIFO write is active.
                        //------------------------------------------------

                        sram_rd_addr_reg <= rd_ptr;

                        sram_state <= SRAM_READ;

                    end

                    else if ((sram_count != 0) &&
                             fifo_empty) begin

                        //------------------------------------------------
                        // No SRAM write pending.
                        //------------------------------------------------

                        sram_rd_addr_reg <= rd_ptr;

                        sram_state <= SRAM_READ;

                    end

                end


                //================================================
                // READ
                //================================================

                SRAM_READ: begin

                    //------------------------------------------------
                    // Address is held in sram_rd_addr_reg.
                    //
                    // SRAM sees this address.
                    //------------------------------------------------

                    sram_state <= SRAM_WAIT;

                end


                //================================================
                // WAIT
                //================================================

                SRAM_WAIT: begin

                    //------------------------------------------------
                    // Wait one cycle for synchronous SRAM Q.
                    //------------------------------------------------

                    sram_state <= SRAM_CAPTURE;

                end


                //================================================
                // CAPTURE
                //================================================

                SRAM_CAPTURE: begin

                    //------------------------------------------------
                    // Capture SRAM Q.
                    //------------------------------------------------

                    sram_read_data_reg <= sram_q;

                    sram_read_valid <= 1'b1;

                    //------------------------------------------------
                    // Advance pointer ONLY NOW.
                    //------------------------------------------------

                    sram_state <= SRAM_IDLE;

                end


                default: begin

                    sram_state <= SRAM_IDLE;

                end

            endcase

        end

    end


    //==========================================================
    // READ POINTER ENABLE
    //
    // Pointer advances only when SRAM Q is captured.
    //==========================================================

    assign rd_ptr_en =
        (sram_state == SRAM_CAPTURE);


    //==========================================================
    // GPIO
    //==========================================================

    gpio_output u_gpio_output (

        .clk                 (clk),
        .rst_n               (rst_n),

        .capture_enable_i    (capture_enable_i),

        .buffer_data_i       (sram_read_data_reg),
        .buffer_data_valid_i (sram_read_valid),

        .gpio_data_o         (gpio_data_o),
        .gpio_valid_o        (gpio_valid_o)

    );

endmodule */


module trace_buffer_top #(
    parameter int DATA_WIDTH = 32,
    parameter int SRAM_DEPTH = 1024,
    parameter int ADDR_WIDTH = 10,
    parameter int FIFO_DEPTH = 16
)(
    input  logic                  clk,
    input  logic                  rst_n,

    //----------------------------------------------------------
    // Capture input
    //----------------------------------------------------------

    input  logic                  capture_enable_i,
    input  logic                  capture_valid_i,
    input  logic [DATA_WIDTH-1:0] capture_data_i,

    output logic                  capture_ready_o,

    //----------------------------------------------------------
    // GPIO output
    //----------------------------------------------------------

    output logic [15:0]           gpio_data_o,
    output logic                  gpio_valid_o
);


    //==========================================================
    // FIFO SIGNALS
    //==========================================================

    logic [DATA_WIDTH-1:0] fifo_data;

    logic fifo_wr_en;
    logic fifo_rd_en;

    logic fifo_empty;
    logic fifo_full;

    logic [$clog2(FIFO_DEPTH):0] fifo_count;


    //==========================================================
    // SRAM SIGNALS
    //==========================================================

    logic [ADDR_WIDTH-1:0]    sram_addr;
    logic [DATA_WIDTH-1:0]    sram_data;

    logic [DATA_WIDTH-1:0]    sram_q;
    logic                     sram_data_valid;
    logic                     sram_read_ready;

    logic                     sram_write_en;
    logic                     sram_read_en;


    //==========================================================
    // SRAM POINTERS
    //==========================================================

    logic [ADDR_WIDTH-1:0] wr_ptr;
    logic [ADDR_WIDTH-1:0] rd_ptr;

    logic wr_ptr_en;
    logic rd_ptr_en;


    //==========================================================
    // SRAM OCCUPANCY
    //
    // Number of valid 32-bit words currently stored in SRAM.
    //==========================================================

    logic [ADDR_WIDTH:0] sram_count;


    //==========================================================
    // GPIO READY
    //==========================================================

    logic gpio_ready;


    //==========================================================
    // FIFO WRITE
    //==========================================================

    assign fifo_wr_en =
        capture_valid_i &&
        capture_enable_i &&
        !fifo_full;


    //==========================================================
    // CAPTURE READY
    //==========================================================

    assign capture_ready_o =
        capture_enable_i &&
        !fifo_full;


    //==========================================================
    // FIFO
    //==========================================================

    trace_write_fifo #(
        .DATA_WIDTH (DATA_WIDTH),
        .FIFO_DEPTH (FIFO_DEPTH),
        .PTR_WIDTH  ($clog2(FIFO_DEPTH))
    )
    u_trace_write_fifo (

        .clk        (clk),
        .rst_n      (rst_n),

        .wr_en_i    (fifo_wr_en),
        .wr_data_i  (capture_data_i),

        .rd_en_i    (fifo_rd_en),

        .rd_data_o  (fifo_data),

        .full_o     (fifo_full),
        .empty_o    (fifo_empty),

        .count_o    (fifo_count)

    );


    //==========================================================
    // WRITE POINTER
    //==========================================================

    write_pointer #(
        .ADDR_WIDTH (ADDR_WIDTH),
        .DEPTH      (SRAM_DEPTH)
    )
    u_write_pointer (

        .clk      (clk),
        .rst_n    (rst_n),

        .wr_en_i  (wr_ptr_en),

        .wr_ptr_o (wr_ptr)

    );


    //==========================================================
    // READ POINTER
    //==========================================================

    read_pointer #(
        .ADDR_WIDTH (ADDR_WIDTH),
        .DEPTH      (SRAM_DEPTH)
    )
    u_read_pointer (

        .clk      (clk),
        .rst_n    (rst_n),

        .rd_en_i  (rd_ptr_en),

        .rd_ptr_o (rd_ptr)

    );


    //==========================================================
    // SRAM ARBITER
    //
    // WRITE has priority over READ because SRAM is single-port.
    //
    // READ is allowed only when GPIO is ready to receive a
    // complete 32-bit SRAM word and SRAM is ready for a new read.
    //==========================================================

    sram_arbiter #(
        .ADDR_WIDTH (ADDR_WIDTH),
        .DATA_WIDTH (DATA_WIDTH)
    )
    u_sram_arbiter (

        .clk                (clk),
        .rst_n              (rst_n),

        .fifo_empty_i       (fifo_empty),
        .fifo_data_i        (fifo_data),

        .read_request_i     (gpio_ready),

        .sram_read_ready_i  (sram_read_ready),

        .wr_ptr_i           (wr_ptr),
        .rd_ptr_i           (rd_ptr),

        .sram_count_i       (sram_count),

        .sram_write_en_o    (sram_write_en),
        .sram_read_en_o     (sram_read_en),

        .sram_addr_o        (sram_addr),
        .sram_data_o        (sram_data),

        .fifo_rd_en_o       (fifo_rd_en)

    );


    //==========================================================
    // WRITE POINTER ENABLE
    //
    // Advance write pointer only when SRAM write actually
    // happens.
    //==========================================================

    assign wr_ptr_en = sram_write_en;


    //==========================================================
    // READ POINTER ENABLE
    //
    // Advance read pointer when a read is actually issued to
    // SRAM.
    //
    // The word is now reserved for the GPIO output path.
    //==========================================================

    assign rd_ptr_en = sram_read_en;


    //==========================================================
    // SINGLE-PORT SRAM
    //==========================================================

    trace_sram_wrapper #(
        .DATA_WIDTH (DATA_WIDTH),
        .ADDR_WIDTH (ADDR_WIDTH)
    )
    u_trace_sram (

        .clk           (clk),
        .rst_n         (rst_n),

        .addr_i        (sram_addr),
        .data_i        (sram_data),

        .write_en_i    (sram_write_en),
        .read_en_i     (sram_read_en),

        .data_o        (sram_q),
        .data_valid_o  (sram_data_valid),

        .read_ready_o  (sram_read_ready)

    );


    //==========================================================
    // SRAM OCCUPANCY COUNTER
    //
    // WRITE:
    //     SRAM gets one new valid word.
    //
    // READ:
    //     One valid word is consumed/reserved for GPIO.
    //
    // Since the arbiter never allows READ and WRITE together,
    // only one of these occurs per cycle.
    //==========================================================

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            sram_count <= '0;

        end

        else begin

            case ({sram_write_en, sram_read_en})

                //------------------------------------------------
                // WRITE ONLY
                //------------------------------------------------

                2'b10: begin

                    if (sram_count < SRAM_DEPTH)
                        sram_count <= sram_count + 1'b1;

                end


                //------------------------------------------------
                // READ ONLY
                //------------------------------------------------

                2'b01: begin

                    if (sram_count != 0)
                        sram_count <= sram_count - 1'b1;

                end


                //------------------------------------------------
                // BOTH
                //------------------------------------------------

                2'b11: begin

                    sram_count <= sram_count;

                end


                //------------------------------------------------
                // NONE
                //------------------------------------------------

                default: begin

                    sram_count <= sram_count;

                end

            endcase

        end

    end


    //==========================================================
    // GPIO OUTPUT
    //
    // buffer_data_i is ONLY accepted when
    // sram_data_valid is asserted.
    //==========================================================

    gpio_output u_gpio_output (

        .clk                 (clk),
        .rst_n               (rst_n),

        .capture_enable_i    (capture_enable_i),

        .buffer_data_i       (sram_q),
        .buffer_data_valid_i (sram_data_valid),

        .gpio_data_o         (gpio_data_o),
        .gpio_valid_o        (gpio_valid_o),

        .ready_o             (gpio_ready)

    );


endmodule
