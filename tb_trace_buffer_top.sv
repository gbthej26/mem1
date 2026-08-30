
module tb_trace_buffer_top;

    //==========================================================
    // Signals
    //==========================================================

    logic        clk;
    logic        rst_n;

    logic        capture_enable_i;
    logic        capture_valid_i;
    logic [31:0] capture_data_i;

    logic        capture_ready_o;

    logic [15:0] gpio_data_o;
    logic        gpio_valid_o;


    //==========================================================
    // DUT
    //==========================================================

    trace_buffer_top dut (

        .clk               (clk),
        .rst_n             (rst_n),

        .capture_enable_i  (capture_enable_i),
        .capture_valid_i   (capture_valid_i),
        .capture_data_i    (capture_data_i),

        .capture_ready_o   (capture_ready_o),

        .gpio_data_o       (gpio_data_o),
        .gpio_valid_o      (gpio_valid_o)
    );

initial begin
    $shm_open("waves.shm");
    $shm_probe("AS");
end
    //==========================================================
    // CLOCK
    // 100 MHz
    //==========================================================

    initial begin
        clk = 1'b0;

        forever #5 clk = ~clk;
    end


    //==========================================================
    // TEST
    //==========================================================

    initial begin

        // Initial values
        rst_n             = 1'b0;
        capture_enable_i  = 1'b0;
        capture_valid_i   = 1'b0;
        capture_data_i    = 32'd0;


        //======================================================
        // RESET
        //======================================================

        $display("======================================");
        $display("RESET");
        $display("======================================");

        repeat (5)
            @(posedge clk);

        rst_n = 1'b1;


        //======================================================
        // ENABLE CAPTURE
        //======================================================

        @(posedge clk);

        capture_enable_i = 1'b1;


        //======================================================
        // SEND DATA 1
        //======================================================

        @(posedge clk);

        capture_data_i  = 32'h1111_0001;
        capture_valid_i = 1'b1;

        @(posedge clk);

        capture_valid_i = 1'b0;


        //======================================================
        // SEND DATA 2
        //======================================================

        @(posedge clk);

        capture_data_i  = 32'h2222_0002;
        capture_valid_i = 1'b1;

        @(posedge clk);

        capture_valid_i = 1'b0;


        //======================================================
        // SEND DATA 3
        //======================================================

        @(posedge clk);

        capture_data_i  = 32'h3333_0003;
        capture_valid_i = 1'b1;

        @(posedge clk);

        capture_valid_i = 1'b0;


        //======================================================
        // SEND DATA 4
        //======================================================

        @(posedge clk);

        capture_data_i  = 32'h4444_0004;
        capture_valid_i = 1'b1;

        @(posedge clk);

        capture_valid_i = 1'b0;


        //======================================================
        // SEND DATA 5
        //======================================================

        @(posedge clk);

        capture_data_i  = 32'h5555_0005;
        capture_valid_i = 1'b1;

        @(posedge clk);

        capture_valid_i = 1'b0;


        //======================================================
        // WAIT FOR GPIO OUTPUT
        //======================================================

        repeat (100)
            @(posedge clk);


        //======================================================
        // END
        //======================================================

        $display("======================================");
        $display("SIMULATION COMPLETE");
        $display("======================================");

        $finish;

    end


    //==========================================================
    // GPIO MONITOR
    //==========================================================

    always @(posedge clk) begin

        if (gpio_valid_o) begin

            $display(
                "[GPIO] time=%0t data=%h",
                $time,
                gpio_data_o
            );

        end

    end

endmodule
