module trace_top #(
    parameter int DATA_WIDTH = 32,
    parameter int ADDR_WIDTH = 10,
    parameter int SRAM_DEPTH = 1024,
    parameter int FIFO_DEPTH = 16
)(
    input  logic                         clk,
    input  logic                         rst_n,

    //==========================================================
    // TRACE INPUTS
    //==========================================================

    input logic [DATA_WIDTH-1:0]         watchdog_data_i,
    input logic [7:0]                    watchdog_event_i,

    input logic [DATA_WIDTH-1:0]         i2c_data_i,
    input logic [7:0]                    i2c_event_i,

    input logic [DATA_WIDTH-1:0]         spi_data_i,
    input logic [7:0]                    spi_event_i,

    input logic [DATA_WIDTH-1:0]         mmu_data_i,
    input logic [7:0]                    mmu_event_i,

    input logic [DATA_WIDTH-1:0]         uart_data_i,
    input logic [7:0]                    uart_event_i,

    input logic [DATA_WIDTH-1:0]         intr_data_i,
    input logic [7:0]                    intr_event_i,

    input logic [DATA_WIDTH-1:0]         bridge_data_i,
    input logic [7:0]                    bridge_event_i,

    input logic [DATA_WIDTH-1:0]         debug_data_i,
    input logic [7:0]                    debug_event_i,

    //==========================================================
    // CONFIGURATION
    //==========================================================

    input logic [2:0]                    block_sel_i,
    input logic [7:0]                    event_compare_reg_i,

    input logic                          capture_enable_i,
    input logic                          window_mode_i,

    input logic [31:0]                   window_size_i,
    input logic [31:0]                   window_time_i,

    //==========================================================
    // OPTIONAL EXTERNAL CAPTURE INPUT
    //
    // Kept in the interface for compatibility with your
    // newer trace_buffer_top style.
    //
    // For event-based capture, selected_data is used below.
    //==========================================================

    input logic                          capture_valid_i,
    input logic [DATA_WIDTH-1:0]         capture_data_i,

    output logic                         capture_ready_o,

    //==========================================================
    // GPIO
    //==========================================================

    output logic [15:0]                  gpio_data_o,
    output logic                         gpio_valid_o
);


    //==========================================================
    // EVENT MUX
    //==========================================================

    logic [DATA_WIDTH-1:0] selected_data;
    logic [7:0]            selected_event;


    //==========================================================
    // EVENT COMPARE
    //==========================================================

    logic event_match;


    //==========================================================
    // CAPTURE CONTROLLER
    //==========================================================

    logic capture_valid;


    //==========================================================
    // DATA TO FIFO
    //==========================================================

    logic [DATA_WIDTH-1:0] capture_data;


    //==========================================================
    // FIFO SIGNALS
    //==========================================================

    logic [DATA_WIDTH-1:0] fifo_data;

    logic fifo_wr_en;
    logic fifo_rd_en;

    logic fifo_full;
    logic fifo_empty;

    logic [$clog2(FIFO_DEPTH):0] fifo_count;


    //==========================================================
    // SRAM SIGNALS
    //==========================================================

    logic [ADDR_WIDTH-1:0] sram_addr;
    logic [DATA_WIDTH-1:0] sram_data;

    logic [DATA_WIDTH-1:0] sram_q;

    logic sram_data_valid;
    logic sram_read_ready;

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
    // GPIO READY
    //==========================================================

    logic gpio_ready;


    //==========================================================
    // EVENT MUX
    //==========================================================

    event_mux #(
        .DATA_WIDTH  (DATA_WIDTH),
        .EVENT_WIDTH (8),
        .NUM_BLOCKS  (8),
        .SEL_WIDTH   (3)
    )
    u_event_mux
    (
        .watchdog_data_i  (watchdog_data_i),
        .watchdog_event_i (watchdog_event_i),

        .i2c_data_i       (i2c_data_i),
        .i2c_event_i      (i2c_event_i),

        .spi_data_i       (spi_data_i),
        .spi_event_i      (spi_event_i),

        .mmu_data_i       (mmu_data_i),
        .mmu_event_i      (mmu_event_i),

        .uart_data_i      (uart_data_i),
        .uart_event_i     (uart_event_i),

        .intr_data_i      (intr_data_i),
        .intr_event_i     (intr_event_i),

        .bridge_data_i    (bridge_data_i),
        .bridge_event_i   (bridge_event_i),

        .debug_data_i     (debug_data_i),
        .debug_event_i    (debug_event_i),

        .block_sel_i      (block_sel_i),

        .selected_data_o  (selected_data),
        .selected_event_o (selected_event)
    );


    //==========================================================
    // EVENT COMPARE
    //==========================================================

    event_compare #(
        .EVENT_WIDTH (8)
    )
    u_event_compare
    (
        .selected_event_i    (selected_event),
        .event_compare_reg_i (event_compare_reg_i),

        .event_match_o       (event_match)
    );


    //==========================================================
    // CAPTURE CONTROLLER
    //
    // SAMPLE MODE:
    //
    // event_match pulse
    //       |
    //       +--> sample_counter++
    //       |
    //       +--> capture_valid
    //
    // Only window_size_i matched events generate
    // capture_valid.
    //
    // TIME MODE:
    //
    // event_match pulses are accepted while the time
    // window is active.
    //==========================================================

    capture_controller
    u_capture_controller
    (
        .clk               (clk),
        .rst_n             (rst_n),

        .capture_enable_i  (capture_enable_i),

        .window_mode_i     (window_mode_i),
        .window_size_i     (window_size_i),
        .window_time_i     (window_time_i),

        .event_match_i     (event_match),

        .capture_valid_o   (capture_valid)
    );


    //==========================================================
    // CAPTURE DATA SELECTION
    //
    // For event-based trace capture:
    //
    //     capture_data = selected_data
    //
    // capture_valid from capture_controller determines when
    // the matched event is actually stored.
    //
    // The external capture_data_i/capture_valid_i are retained
    // for interface compatibility but are not used for the
    // event-match-controlled storage path.
    //==========================================================

    assign capture_data = selected_data;


    //==========================================================
    // FIFO WRITE
    //
    // IMPORTANT:
    //
    // The FIFO is written using capture_valid from the
    // capture_controller.
    //
    // Therefore sample_counter and stored samples correspond.
    //
    // FIFO full prevents accepting a sample that cannot be
    // buffered.
    //==========================================================

    assign fifo_wr_en =
        capture_valid &&
        capture_enable_i &&
        !fifo_full;


    //==========================================================
    // CAPTURE READY
    //
    // Indicates that the trace path can accept another
    // captured sample.
    //==========================================================

    assign capture_ready_o =
        capture_enable_i &&
        !fifo_full;


    //==========================================================
    // TRACE WRITE FIFO
    //
    // This is the local buffering FIFO before the SRAM.
    //
    // It is NOT the async CDC FIFO.
    //==========================================================

    trace_write_fifo #(
        .DATA_WIDTH (DATA_WIDTH),
        .FIFO_DEPTH (FIFO_DEPTH),
        .PTR_WIDTH  ($clog2(FIFO_DEPTH))
    )
    u_trace_write_fifo
    (
        .clk        (clk),
        .rst_n      (rst_n),

        .wr_en_i    (fifo_wr_en),
        .wr_data_i  (capture_data),

        .rd_en_i    (fifo_rd_en),

        .rd_data_o  (fifo_data),

        .full_o     (fifo_full),
        .empty_o    (fifo_empty),

        .count_o    (fifo_count)
    );


    //==========================================================
    // SRAM WRITE POINTER
    //==========================================================

    write_pointer #(
        .ADDR_WIDTH (ADDR_WIDTH),
        .DEPTH      (SRAM_DEPTH)
    )
    u_write_pointer
    (
        .clk      (clk),
        .rst_n    (rst_n),

        .wr_en_i  (wr_ptr_en),

        .wr_ptr_o (wr_ptr)
    );


    //==========================================================
    // SRAM READ POINTER
    //==========================================================

    read_pointer #(
        .ADDR_WIDTH (ADDR_WIDTH),
        .DEPTH      (SRAM_DEPTH)
    )
    u_read_pointer
    (
        .clk      (clk),
        .rst_n    (rst_n),

        .rd_en_i  (rd_ptr_en),

        .rd_ptr_o (rd_ptr)
    );


    //==========================================================
    // SRAM ARBITER
    //
    // WRITE has priority because the SRAM is single-port.
    //
    // FIFO -> SRAM:
    //
    //     fifo_empty = 0
    //     sram_count < SRAM_DEPTH
    //
    // SRAM -> GPIO:
    //
    //     gpio_ready = 1
    //     sram_read_ready = 1
    //     sram_count != 0
    //==========================================================

    sram_arbiter #(
        .ADDR_WIDTH (ADDR_WIDTH),
        .DATA_WIDTH (DATA_WIDTH)
    )
    u_sram_arbiter
    (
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
    //==========================================================

    assign wr_ptr_en = sram_write_en;


    //==========================================================
    // READ POINTER ENABLE
    //==========================================================

    assign rd_ptr_en = sram_read_en;


    //==========================================================
    // SINGLE-PORT SRAM
    //==========================================================

    trace_sram_wrapper #(
        .DATA_WIDTH (DATA_WIDTH),
        .ADDR_WIDTH (ADDR_WIDTH)
    )
    u_trace_sram
    (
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
    // This count is independent from sample_counter.
    //
    // sample_counter:
    //     Number of matched samples accepted by the capture
    //     controller.
    //
    // sram_count:
    //     Number of words currently stored in SRAM.
    //==========================================================

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            sram_count <= '0;

        end

        else begin

            case ({sram_write_en, sram_read_en})

                2'b10: begin

                    if (sram_count < SRAM_DEPTH)
                        sram_count <= sram_count + 1'b1;

                end

                2'b01: begin

                    if (sram_count != 0)
                        sram_count <= sram_count - 1'b1;

                end

                2'b11: begin

                    sram_count <= sram_count;

                end

                default: begin

                    sram_count <= sram_count;

                end

            endcase

        end

    end


    //==========================================================
    // GPIO OUTPUT
    //
    // SRAM read has one-cycle latency.
    //
    // sram_data_valid tells GPIO that sram_q is valid.
    //==========================================================

    gpio_output
    u_gpio_output
    (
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
