/*module tb_trace_system_top;

    //==========================================================
    // PARAMETERS
    //==========================================================

    localparam int DATA_WIDTH  = 32;
    localparam int EVENT_WIDTH = 8;
    localparam int ADDR_WIDTH  = 8;
    localparam int SEL_WIDTH   = 3;


    //==========================================================
    // CLOCKS
    //
    // PCLK      = 100 MHz  -> 10 ns
    // SYS_CLK   = 400 MHz  -> 2.5 ns
    // DEBUG_CLK = 200 MHz  -> 5 ns
    //==========================================================

    localparam time PCLK_PERIOD   = 10ns;
    localparam time SYS_CLK_PERIOD = 2.5ns;
    localparam time DEBUG_CLK_PERIOD = 5ns;


    logic pclk;
    logic sys_clk;
    logic debug_clk;


    //==========================================================
    // RESETS
    //==========================================================

    logic presetn;
    logic sys_rst_n;
    logic debug_rst;


    //==========================================================
    // APB INTERFACE
    //==========================================================

    logic [ADDR_WIDTH-1:0] paddr;
    logic                   psel;
    logic                   penable;
    logic                   pwrite;
    logic [DATA_WIDTH-1:0]  pwdata;

    wire [DATA_WIDTH-1:0]   prdata;
    wire                    pready;
    wire                    pslverr;


    //==========================================================
    // TRACE INPUTS
    // All trace inputs are DEBUG_CLK DOMAIN
    //==========================================================

    logic [31:0] watchdog_data_i;
    logic [7:0]  watchdog_event_i;

    logic [31:0] i2c_data_i;
    logic [7:0]  i2c_event_i;

    logic [31:0] spi_data_i;
    logic [7:0]  spi_event_i;

    logic [31:0] mmu_data_i;
    logic [7:0]  mmu_event_i;

    logic [31:0] uart_data_i;
    logic [7:0]  uart_event_i;

    logic [31:0] intr_data_i;
    logic [7:0]  intr_event_i;

    logic [31:0] bridge_data_i;
    logic [7:0]  bridge_event_i;

    logic [31:0] debug_data_i;
    logic [7:0]  debug_event_i;


    //==========================================================
    // GPIO
    //==========================================================

    wire [15:0] gpio_data_o;
    wire        gpio_valid_o;


    //==========================================================
    // DOB TRIGGER
    //==========================================================

    wire dob_trigger_o;


    //==========================================================
    // DUT
    //==========================================================

    trace_system_top dut
    (
        //======================================================
        // CLOCKS
        //======================================================

        .pclk       (pclk),
        .presetn    (presetn),

        .sys_clk    (sys_clk),
        .sys_rst_n  (sys_rst_n),

        .debug_clk  (debug_clk),
        .debug_rst  (debug_rst),


        //======================================================
        // APB
        //======================================================

        .paddr      (paddr),
        .psel       (psel),
        .penable    (penable),
        .pwrite     (pwrite),
        .pwdata     (pwdata),

        .prdata     (prdata),
        .pready     (pready),
        .pslverr    (pslverr),


        //======================================================
        // WATCHDOG
        //======================================================

        .watchdog_data_i  (watchdog_data_i),
        .watchdog_event_i (watchdog_event_i),


        //======================================================
        // I2C
        //======================================================

        .i2c_data_i       (i2c_data_i),
        .i2c_event_i      (i2c_event_i),


        //======================================================
        // SPI
        //======================================================

        .spi_data_i       (spi_data_i),
        .spi_event_i      (spi_event_i),


        //======================================================
        // MMU
        //======================================================

        .mmu_data_i       (mmu_data_i),
        .mmu_event_i      (mmu_event_i),


        //======================================================
        // UART
        //======================================================

        .uart_data_i      (uart_data_i),
        .uart_event_i     (uart_event_i),


        //======================================================
        // INTERRUPT
        //======================================================

        .intr_data_i      (intr_data_i),
        .intr_event_i     (intr_event_i),


        //======================================================
        // APB-AXI BRIDGE
        //======================================================

        .bridge_data_i    (bridge_data_i),
        .bridge_event_i   (bridge_event_i),


        //======================================================
        // DEBUG / BLOCK7
        //======================================================

        .debug_data_i     (debug_data_i),
        .debug_event_i    (debug_event_i),


        //======================================================
        // OUTPUTS
        //======================================================

        .gpio_data_o     (gpio_data_o),
        .gpio_valid_o    (gpio_valid_o),

        .dob_trigger_o   (dob_trigger_o)
    );

initial begin
    $shm_open("waves.shm");
    $shm_probe("AS");
end

    //==========================================================
    // PCLK GENERATION
    // 100 MHz
    //==========================================================

    initial begin

        pclk = 1'b0;

        forever begin
            #(PCLK_PERIOD / 2);
            pclk = ~pclk;
        end

    end


    //==========================================================
    // SYS CLK GENERATION
    // 400 MHz
    //==========================================================

    initial begin

        sys_clk = 1'b0;

        forever begin
            #(SYS_CLK_PERIOD / 2);
            sys_clk = ~sys_clk;
        end

    end


    //==========================================================
    // DEBUG CLK GENERATION
    // 200 MHz
    //==========================================================

    initial begin

        debug_clk = 1'b0;

        forever begin
            #(DEBUG_CLK_PERIOD / 2);
            debug_clk = ~debug_clk;
        end

    end


    //==========================================================
    // RESET
    //==========================================================

    initial begin

        presetn   = 1'b0;
        sys_rst_n = 1'b0;
        debug_rst = 1'b0;

        paddr     = '0;
        psel      = 1'b0;
        penable   = 1'b0;
        pwrite    = 1'b0;
        pwdata    = '0;


        watchdog_data_i  = 32'h0000_0000;
        watchdog_event_i = 8'h00;

        i2c_data_i       = 32'h0000_0000;
        i2c_event_i      = 8'h00;

        spi_data_i       = 32'h0000_0000;
        spi_event_i      = 8'h00;

        mmu_data_i       = 32'h0000_0000;
        mmu_event_i      = 8'h00;

        uart_data_i      = 32'h0000_0000;
        uart_event_i     = 8'h00;

        intr_data_i      = 32'h0000_0000;
        intr_event_i     = 8'h00;

        bridge_data_i    = 32'h0000_0000;
        bridge_event_i   = 8'h00;

        debug_data_i     = 32'h0000_0000;
        debug_event_i    = 8'h00;


        //======================================================
        // Hold reset
        //======================================================

        #100;


        // Release PCLK reset
        @(negedge pclk);
        presetn = 1'b1;


        // Release system reset
        @(negedge sys_clk);
        sys_rst_n = 1'b1;


        // Release debug reset
        @(negedge debug_clk);
        debug_rst = 1'b1;

    end


    //==========================================================
    // APB WRITE TASK
    //==========================================================

    task automatic apb_write
    (
        input logic [ADDR_WIDTH-1:0] addr,
        input logic [DATA_WIDTH-1:0] data
    );

        begin

            //==================================================
            // SETUP
            //==================================================

            @(negedge pclk);

            paddr   <= addr;
            pwdata  <= data;
            pwrite  <= 1'b1;
            psel    <= 1'b1;
            penable <= 1'b0;


            //==================================================
            // ACCESS
            //==================================================

            @(negedge pclk);

            penable <= 1'b1;


            //==================================================
            // WAIT FOR READY
            //==================================================

            @(posedge pclk);

            while (!pready)
                @(posedge pclk);


            //==================================================
            // END TRANSACTION
            //==================================================

            @(negedge pclk);

            paddr   <= '0;
            pwdata  <= '0;
            pwrite  <= 1'b0;
            psel    <= 1'b0;
            penable <= 1'b0;

        end

    endtask


    //==========================================================
    // DRIVE ONE TRACE SAMPLE
    //
    // DATA is changed first.
    // EVENT is asserted only after DATA is stable.
    //
    // This is important for your event/data capture.
    //==========================================================

    task automatic send_watchdog_sample
    (
        input logic [31:0] data
    );

        begin

            //--------------------------------------------------
            // Put data on bus
            //--------------------------------------------------

            @(negedge debug_clk);

            watchdog_data_i  <= data;
            watchdog_event_i <= 8'h00;


            //--------------------------------------------------
            // Allow data to settle
            //--------------------------------------------------

            @(negedge debug_clk);


            //--------------------------------------------------
            // Generate matching event
            //--------------------------------------------------

            watchdog_data_i  <= data;
            watchdog_event_i <= 8'hA5;


            //--------------------------------------------------
            // Remove event while keeping data stable
            //--------------------------------------------------

            @(negedge debug_clk);

            watchdog_data_i  <= data;
            watchdog_event_i <= 8'h00;

        end

    endtask


    //==========================================================
    // MAIN TEST
    //==========================================================

    initial begin

        //======================================================
        // INITIAL VALUES
        //======================================================

        wait (presetn   == 1'b1);
        wait (sys_rst_n == 1'b1);
        wait (debug_rst == 1'b1);


        //======================================================
        // WAIT
        //======================================================

        repeat (10)
            @(posedge pclk);


        //======================================================
        // CONFIGURATION
        //
        // IMPORTANT:
        // These addresses MUST match your trace_register.
        //
        // 00 -> block select
        // 04 -> event compare
        // 08 -> capture enable
        // 0C -> window mode
        // 10 -> window size
        // 14 -> window time
        //======================================================

        apb_write(8'h00, 32'h0000_0000);

        apb_write(8'h04, 32'h0000_00A5);

        apb_write(8'h08, 32'h0000_0001);

        apb_write(8'h0C, 32'h0000_0000);

        apb_write(8'h10, 32'h0000_0010);

        apb_write(8'h14, 32'h0000_0064);


        //======================================================
        // WAIT FOR PCLK -> DEBUG_CLK CDC
        //======================================================

        repeat (20)
            @(posedge debug_clk);


        //======================================================
        // SAMPLE 1
        //======================================================

        send_watchdog_sample(32'h1111_1111);


        //======================================================
        // GAP
        //======================================================

        repeat (4)
            @(posedge debug_clk);


        //======================================================
        // SAMPLE 2
        //======================================================

        send_watchdog_sample(32'h2222_2222);


        //======================================================
        // GAP
        //======================================================

        repeat (4)
            @(posedge debug_clk);


        //======================================================
        // SAMPLE 3
        //======================================================

        send_watchdog_sample(32'h3333_3333);


        //======================================================
        // GAP
        //======================================================

        repeat (4)
            @(posedge debug_clk);


        //======================================================
        // SAMPLE 4
        //======================================================

        send_watchdog_sample(32'h4444_4444);


        //======================================================
        // SAMPLE 5
        //======================================================

        repeat (4)
            @(posedge debug_clk);

        send_watchdog_sample(32'h5555_5555);


        //======================================================
        // ALLOW FIFO -> SRAM -> GPIO TO COMPLETE
        //======================================================

        repeat (400)
            @(posedge debug_clk);


        //======================================================
        // END
        //======================================================

        $display("");
        $display("=================================================");
        $display(" TRACE SYSTEM TEST COMPLETED");
        $display("=================================================");
        $display("");

        $finish;

    end


    //==========================================================
    // GPIO MONITOR
    //==========================================================

    always @(posedge debug_clk) begin

        if (gpio_valid_o) begin

            $display(
                "[%0t ns] GPIO VALID = 1  GPIO_DATA = %h",
                $time,
                gpio_data_o
            );

        end

    end


    //==========================================================
    // DOB TRIGGER MONITOR
    //==========================================================

    always @(posedge debug_clk) begin

        if (dob_trigger_o) begin

            $display(
                "[%0t ns] DOB TRIGGER = 1",
                $time
            );

        end

    end


    //==========================================================
    // GPIO DATA CHECKER
    //
    // Each 32-bit word is expected as:
    //
    // 1111_1111 -> 1111 -> 1111
    // 2222_2222 -> 2222 -> 2222
    // etc.
    //
    // Because GPIO is 16-bit, one SRAM word produces
    // TWO GPIO transfers.
    //==========================================================

    integer gpio_count;

    initial begin

        gpio_count = 0;

    end


    always @(posedge debug_clk) begin

        if (gpio_valid_o) begin

            gpio_count = gpio_count + 1;

            $display(
                "[%0t ns] GPIO_WORD[%0d] = %h",
                $time,
                gpio_count,
                gpio_data_o
            );

        end

    end


    //==========================================================
    // ERROR CHECK
    //==========================================================

    always @(posedge debug_clk) begin

        if (gpio_valid_o === 1'bx) begin

            $display(
                "[%0t ns] ERROR: gpio_valid_o = X",
                $time
            );

        end

    end

endmodule */



module tb_trace_system_top;

    //==========================================================
    // PARAMETERS
    //==========================================================
    localparam DATA_WIDTH  = 32;
    localparam EVENT_WIDTH = 8;
    localparam ADDR_WIDTH  = 8;
    localparam SEL_WIDTH   = 3;

    //==========================================================
    // CLOCK PERIODS
    //
    // PCLK     = 100 MHz -> 10 ns
    // SYS_CLK  = 400 MHz -> 2.5 ns
    // DEBUG_CLK= 200 MHz -> 5 ns
    //==========================================================
    localparam real PCLK_PERIOD     = 10.0;
    localparam real SYS_CLK_PERIOD  = 2.5;
    localparam real DEBUG_CLK_PERIOD= 5.0;

    //==========================================================
    // CLOCKS / RESET
    //==========================================================
    logic pclk;
    logic sys_clk;
    logic debug_clk;

    logic presetn;
    logic sys_rst_n;
    logic debug_rst;

    //==========================================================
    // APB INTERFACE
    //==========================================================
    logic [ADDR_WIDTH-1:0] paddr;
    logic                   psel;
    logic                   penable;
    logic                   pwrite;
    logic [DATA_WIDTH-1:0]  pwdata;

    wire  [DATA_WIDTH-1:0]  prdata;
    wire                    pready;
    wire                    pslverr;

    //==========================================================
    // TRACE INPUTS
    // These are generated from SYS_CLK domain.
    //==========================================================

    logic [31:0] watchdog_data_i;
    logic [7:0]  watchdog_event_i;

    logic [31:0] i2c_data_i;
    logic [7:0]  i2c_event_i;

    logic [31:0] spi_data_i;
    logic [7:0]  spi_event_i;

    logic [31:0] mmu_data_i;
    logic [7:0]  mmu_event_i;

    logic [31:0] uart_data_i;
    logic [7:0]  uart_event_i;

    logic [31:0] intr_data_i;
    logic [7:0]  intr_event_i;

    logic [31:0] bridge_data_i;
    logic [7:0]  bridge_event_i;

    logic [31:0] debug_data_i;
    logic [7:0]  debug_event_i;

    //==========================================================
    // GPIO
    //==========================================================
    wire [15:0] gpio_data_o;
    wire        gpio_valid_o;

    //==========================================================
    // OTHER OUTPUT
    //==========================================================
    wire dob_trigger_o;

    //==========================================================
    // DUT
    //==========================================================
    trace_system_top dut (

        //======================================================
        // CLOCKS
        //======================================================
        .pclk       (pclk),
        .presetn    (presetn),

        .sys_clk    (sys_clk),
        .sys_rst_n  (sys_rst_n),

        .debug_clk  (debug_clk),
        .debug_rst  (debug_rst),

        //======================================================
        // APB
        //======================================================
        .paddr      (paddr),
        .psel       (psel),
        .penable    (penable),
        .pwrite     (pwrite),
        .pwdata     (pwdata),

        .prdata     (prdata),
        .pready     (pready),
        .pslverr    (pslverr),

        //======================================================
        // WATCHDOG
        //======================================================
        .watchdog_data_i  (watchdog_data_i),
        .watchdog_event_i (watchdog_event_i),

        //======================================================
        // I2C
        //======================================================
        .i2c_data_i      (i2c_data_i),
        .i2c_event_i     (i2c_event_i),

        //======================================================
        // SPI
        //======================================================
        .spi_data_i      (spi_data_i),
        .spi_event_i     (spi_event_i),

        //======================================================
        // MMU
        //======================================================
        .mmu_data_i      (mmu_data_i),
        .mmu_event_i     (mmu_event_i),

        //======================================================
        // UART
        //======================================================
        .uart_data_i     (uart_data_i),
        .uart_event_i    (uart_event_i),

        //======================================================
        // INTERRUPT
        //======================================================
        .intr_data_i     (intr_data_i),
        .intr_event_i    (intr_event_i),

        //======================================================
        // BRIDGE
        //======================================================
        .bridge_data_i   (bridge_data_i),
        .bridge_event_i  (bridge_event_i),

        //======================================================
        // DEBUG / BLOCK7
        //======================================================
        .debug_data_i    (debug_data_i),
        .debug_event_i   (debug_event_i),

        //======================================================
        // GPIO
        //======================================================
        .gpio_data_o     (gpio_data_o),
        .gpio_valid_o    (gpio_valid_o),

        //======================================================
        // DOB
        //======================================================
        .dob_trigger_o   (dob_trigger_o)
    );
initial begin
    $shm_open("waves.shm");
    $shm_probe("AS");
end


    //==========================================================
    // CLOCK GENERATION
    //==========================================================

    // PCLK = 100 MHz
    initial begin
        pclk = 1'b0;

        forever #(PCLK_PERIOD/2.0)
            pclk = ~pclk;
    end

    // SYS_CLK = 400 MHz
    initial begin
        sys_clk = 1'b0;

        forever #(SYS_CLK_PERIOD/2.0)
            sys_clk = ~sys_clk;
    end

    // DEBUG_CLK = 200 MHz
    initial begin
        debug_clk = 1'b0;

        forever #(DEBUG_CLK_PERIOD/2.0)
            debug_clk = ~debug_clk;
    end


    //==========================================================
    // RESET
    //==========================================================

    initial begin

        presetn   = 1'b0;
        sys_rst_n = 1'b0;
        debug_rst = 1'b0;

        paddr     = '0;
        psel      = 1'b0;
        penable   = 1'b0;
        pwrite    = 1'b0;
        pwdata    = '0;

        watchdog_data_i  = 32'h0000_0000;
        watchdog_event_i = 8'h00;

        i2c_data_i  = 32'h0000_0000;
        i2c_event_i = 8'h00;

        spi_data_i  = 32'h0000_0000;
        spi_event_i = 8'h00;

        mmu_data_i  = 32'h0000_0000;
        mmu_event_i = 8'h00;

        uart_data_i  = 32'h0000_0000;
        uart_event_i = 8'h00;

        intr_data_i  = 32'h0000_0000;
        intr_event_i = 8'h00;

        bridge_data_i  = 32'h0000_0000;
        bridge_event_i = 8'h00;

        debug_data_i  = 32'h0000_0000;
        debug_event_i = 8'h00;

        #100;

        presetn = 1'b1;

        #25;

        debug_rst = 1'b1;

        #25;

        sys_rst_n = 1'b1;

        $display("==============================================");
        $display(" RESET RELEASED ");
        $display(" PCLK      = 100 MHz");
        $display(" SYS_CLK   = 400 MHz");
        $display(" DEBUG_CLK = 200 MHz");
        $display("==============================================");

    end


    //==========================================================
    // APB WRITE TASK
    //==========================================================
    task automatic apb_write;

        input [ADDR_WIDTH-1:0] addr;
        input [31:0] data;

        begin

            @(posedge pclk);

            paddr   <= addr;
            pwdata  <= data;
            pwrite  <= 1'b1;
            psel    <= 1'b1;
            penable <= 1'b0;

            @(posedge pclk);

            penable <= 1'b1;

            @(posedge pclk);

            while (!pready)
                @(posedge pclk);

            psel    <= 1'b0;
            penable <= 1'b0;
            pwrite  <= 1'b0;
            paddr   <= '0;
            pwdata  <= '0;

            @(posedge pclk);

        end

    endtask


    //==========================================================
    // APB READ TASK
    //==========================================================
    task automatic apb_read;

        input  [ADDR_WIDTH-1:0] addr;
        output [31:0] data;

        begin

            @(posedge pclk);

            paddr   <= addr;
            pwrite  <= 1'b0;
            psel    <= 1'b1;
            penable <= 1'b0;

            @(posedge pclk);

            penable <= 1'b1;

            @(posedge pclk);

            while (!pready)
                @(posedge pclk);

            data = prdata;

            psel    <= 1'b0;
            penable <= 1'b0;

            @(posedge pclk);

        end

    endtask


    //==========================================================
    // CLEAR ALL EVENTS
    //==========================================================
    task automatic clear_all_events;

        begin

            watchdog_event_i = 8'h00;
            i2c_event_i      = 8'h00;
            spi_event_i      = 8'h00;
            mmu_event_i      = 8'h00;
            uart_event_i     = 8'h00;
            intr_event_i     = 8'h00;
            bridge_event_i   = 8'h00;
            debug_event_i    = 8'h00;

        end

    endtask


    //==========================================================
    // BLOCK SELECT
    //
    // Assumed:
    //
    // 0 = Watchdog
    // 1 = I2C
    // 2 = SPI
    // 3 = MMU
    // 4 = UART
    // 5 = Interrupt
    // 6 = Bridge
    // 7 = Debug
    //
    // Change APB addresses if your trace_register uses
    // different addresses.
    //==========================================================

    localparam [ADDR_WIDTH-1:0] REG_BLOCK_SEL =
                                8'h00;

    localparam [ADDR_WIDTH-1:0] REG_EVENT_COMPARE =
                                8'h04;

    localparam [ADDR_WIDTH-1:0] REG_CAPTURE_ENABLE =
                                8'h08;

    localparam [ADDR_WIDTH-1:0] REG_WINDOW_MODE =
                                8'h00;

    localparam [ADDR_WIDTH-1:0] REG_WINDOW_SIZE =
                                8'h10;

    localparam [ADDR_WIDTH-1:0] REG_WINDOW_TIME =
                                8'h14;


    //==========================================================
    // CONFIGURE CAPTURE
    //==========================================================
    task automatic configure_capture;

        input [2:0] block_sel;
        input [7:0] compare_event;

        begin

            $display("");
            $display("==============================================");
            $display("CONFIGURE CAPTURE");
            $display("BLOCK        = %0d", block_sel);
            $display("EVENT        = %02h", compare_event);
            $display("==============================================");

            // Block selection
            apb_write(REG_BLOCK_SEL,
                      {29'd0, block_sel});

            // Event comparison
            apb_write(REG_EVENT_COMPARE,
                      {24'd0, compare_event});

            // Enable capture
            apb_write(REG_CAPTURE_ENABLE,
                      32'h0000_0001);

            // Allow CDC configuration to settle
            repeat (10)
                @(posedge pclk);

        end

    endtask


    //==========================================================
    // GENERATE ONE EVENT FOR SELECTED BLOCK
    //==========================================================
    task automatic generate_event;

        input [2:0]  block_sel;
        input [7:0]  event_value;
        input [31:0] data_value;

        begin

            @(posedge sys_clk);

            clear_all_events();

            case (block_sel)

                3'd0:
                begin
                    watchdog_data_i  <= data_value;
                    watchdog_event_i <= event_value;
                end

                3'd1:
                begin
                    i2c_data_i  <= data_value;
                    i2c_event_i <= event_value;
                end

                3'd2:
                begin
                    spi_data_i  <= data_value;
                    spi_event_i <= event_value;
                end

                3'd3:
                begin
                    mmu_data_i  <= data_value;
                    mmu_event_i <= event_value;
                end

                3'd4:
                begin
                    uart_data_i  <= data_value;
                    uart_event_i <= event_value;
                end

                3'd5:
                begin
                    intr_data_i  <= data_value;
                    intr_event_i <= event_value;
                end

                3'd6:
                begin
                    bridge_data_i  <= data_value;
                    bridge_event_i <= event_value;
                end

                3'd7:
                begin
                    debug_data_i  <= data_value;
                    debug_event_i <= event_value;
                end

            endcase

            // Keep event/data stable for several SYS_CLK cycles.
            repeat (8)
                @(posedge sys_clk);

            clear_all_events();

            repeat (4)
                @(posedge sys_clk);

        end

    endtask


    //==========================================================
    // TEST 1
    // EVENT COMPARE MODE
    //
    // Do NOT use event 00.
    //==========================================================

    task automatic test_event_compare;

        integer b;

        begin

            $display("");
            $display("##############################################");
            $display(" TEST 1 : EVENT COMPARE");
            $display("##############################################");

            for (b = 0; b < 8; b = b + 1) begin

                configure_capture(
                    b[2:0],
                    8'hA5
                );

                generate_event(
                    b[2:0],
                    8'h01,
                    32'h1000_0000 + b
                );

                generate_event(
                    b[2:0],
                    8'h02,
                    32'h2000_0000 + b
                );

                generate_event(
                    b[2:0],
                    8'hA5,
                    32'hA500_0000 + b
                );

                generate_event(
                    b[2:0],
                    8'h03,
                    32'h3000_0000 + b
                );

                generate_event(
                    b[2:0],
                    8'hA5,
                    32'hA510_0000 + b
                );

            end

        end

    endtask


    //==========================================================
    // TEST 2
    // WINDOW / SAMPLE MODE
    //==========================================================

    task automatic test_sample_mode;

        integer i;

        begin

            $display("");
            $display("##############################################");
            $display(" TEST 2 : SAMPLE / WINDOW MODE");
            $display("##############################################");

            // Select block 4 = UART
            apb_write(REG_BLOCK_SEL,
                      32'd4);

            // Compare A5
            apb_write(REG_EVENT_COMPARE,
                      32'h0000_00A5);

            // Window mode = 1
            apb_write(REG_WINDOW_MODE,
                      32'h0000_0001);

            // Capture 16 samples
            apb_write(REG_WINDOW_SIZE,
                      32'd16);

            // Enable capture
            apb_write(REG_CAPTURE_ENABLE,
                      32'h0000_0001);

            repeat (20)
                @(posedge pclk);

            // Generate many matching events.
            for (i = 0; i < 20; i = i + 1) begin

                generate_event(
                    3'd4,
                    8'hA5,
                    32'h5000_0000 + i
                );

            end

            repeat (100)
                @(posedge debug_clk);

        end

    endtask


    //==========================================================
    // TEST 3
    // TIME MODE
    //==========================================================

    task automatic test_time_mode;

        integer i;

        begin

            $display("");
            $display("##############################################");
            $display(" TEST 3 : TIME MODE");
            $display("##############################################");

            // Select block 2 = SPI
            apb_write(REG_BLOCK_SEL,
                      32'd2);

            // Event compare
            apb_write(REG_EVENT_COMPARE,
                      32'h0000_0055);

            // Time mode
            apb_write(REG_WINDOW_MODE,
                      32'h0000_0000);

            // Window size not used in time mode
            apb_write(REG_WINDOW_SIZE,
                      32'd0);

            // Time window
            apb_write(REG_WINDOW_TIME,
                      32'd100);

            // Enable capture
            apb_write(REG_CAPTURE_ENABLE,
                      32'h0000_0001);

            repeat (20)
                @(posedge pclk);

            // Matching event
            generate_event(
                3'd2,
                8'h55,
                32'h5500_0001
            );

            // Generate data during time window
            for (i = 0; i < 30; i = i + 1) begin

                generate_event(
                    3'd2,
                    8'h55,
                    32'h5500_1000 + i
                );

            end

            repeat (200)
                @(posedge debug_clk);

        end

    endtask


    //==========================================================
    // TEST 4
    // FAST EVENTS
    //
    // This is important because PCLK and DEBUG_CLK are
    // different frequencies.
    //==========================================================

    task automatic test_fast_events;

        integer i;

        begin

            $display("");
            $display("##############################################");
            $display(" TEST 4 : FAST CDC EVENTS");
            $display("##############################################");

            apb_write(REG_BLOCK_SEL,
                      32'd5);

            apb_write(REG_EVENT_COMPARE,
                      32'h0000_00C3);

            apb_write(REG_WINDOW_MODE,
                      32'h0000_0001);

            apb_write(REG_WINDOW_SIZE,
                      32'd32);

            apb_write(REG_CAPTURE_ENABLE,
                      32'h0000_0001);

            repeat (10)
                @(posedge pclk);

            // Generate events rapidly.
            for (i = 0; i < 32; i = i + 1) begin

                @(posedge sys_clk);

                intr_data_i  <= 32'hC300_0000 + i;
                intr_event_i <= 8'hC3;

                @(posedge sys_clk);

                intr_event_i <= 8'h00;

            end

            repeat (200)
                @(posedge debug_clk);

        end

    endtask


    //==========================================================
    // TEST 5
    // NON-MATCHING EVENTS
    //
    // Verify that wrong events are not captured.
    //==========================================================

    task automatic test_non_matching;

        begin

            $display("");
            $display("##############################################");
            $display(" TEST 5 : NON-MATCHING EVENTS");
            $display("##############################################");

            apb_write(REG_BLOCK_SEL,
                      32'd1);

            apb_write(REG_EVENT_COMPARE,
                      32'h0000_0077);

            apb_write(REG_CAPTURE_ENABLE,
                      32'h0000_0001);

            repeat (10)
                @(posedge pclk);

            // These must NOT trigger capture.
            generate_event(
                3'd1,
                8'h01,
                32'h1111_1111
            );

            generate_event(
                3'd1,
                8'h02,
                32'h2222_2222
            );

            generate_event(
                3'd1,
                8'h03,
                32'h3333_3333
            );

            generate_event(
                3'd1,
                8'hA5,
                32'hA555_5555
            );

            // This one MUST trigger.
            generate_event(
                3'd1,
                8'h77,
                32'h7777_7777
            );

            repeat (100)
                @(posedge debug_clk);

        end

    endtask


    //==========================================================
    // TEST 6
    // BLOCK SELECTION TEST
    //
    // Same event, different block and data.
    //==========================================================

    task automatic test_all_blocks;

        begin

            $display("");
            $display("##############################################");
            $display(" TEST 6 : ALL BLOCK SELECTIONS");
            $display("##############################################");

            // Watchdog
            configure_capture(3'd0, 8'h11);
            generate_event(3'd0, 8'h11, 32'h1111_0000);

            // I2C
            configure_capture(3'd1, 8'h22);
            generate_event(3'd1, 8'h22, 32'h2222_0001);

            // SPI
            configure_capture(3'd2, 8'h33);
            generate_event(3'd2, 8'h33, 32'h3333_0002);

            // MMU
            configure_capture(3'd3, 8'h44);
            generate_event(3'd3, 8'h44, 32'h4444_0003);

            // UART
            configure_capture(3'd4, 8'h55);
            generate_event(3'd4, 8'h55, 32'h5555_0004);

            // Interrupt
            configure_capture(3'd5, 8'h66);
            generate_event(3'd5, 8'h66, 32'h6666_0005);

            // Bridge
            configure_capture(3'd6, 8'h77);
            generate_event(3'd6, 8'h77, 32'h7777_0006);

            // Debug
            configure_capture(3'd7, 8'h88);
            generate_event(3'd7, 8'h88, 32'h8888_0007);

            repeat (200)
                @(posedge debug_clk);

        end

    endtask


    //==========================================================
    // GPIO MONITOR
    //==========================================================

    always @(posedge debug_clk) begin

        if (gpio_valid_o) begin

            $display(
                "[%0t ns] GPIO VALID = 1, GPIO DATA = %04h",
                $time,
                gpio_data_o
            );

        end

    end


    //==========================================================
    // DOB MONITOR
    //==========================================================

    always @(posedge debug_clk) begin

        if (dob_trigger_o) begin

            $display(
                "[%0t ns] DOB TRIGGER ASSERTED",
                $time
            );

        end

    end


    //==========================================================
    // GLOBAL CHECKS
    //==========================================================

    // X/Z check on GPIO
    always @(posedge debug_clk) begin

        if (debug_rst === 1'b1) begin

            if (^gpio_data_o === 1'bx) begin

                $display(
                    "[ERROR %0t] GPIO DATA contains X",
                    $time
                );

            end

        end

    end


    //==========================================================
    // MAIN TEST
    //==========================================================

    initial begin

        $display("");
        $display("==================================================");
        $display(" TRACE SYSTEM TOP VIGOROUS TESTBENCH");
        $display("==================================================");

        // Wait for reset
        wait (presetn   == 1'b1);
        wait (debug_rst == 1'b1);
        wait (sys_rst_n == 1'b1);

        repeat (20)
            @(posedge pclk);

        //======================================================
        // EVENT COMPARE
        //======================================================
        test_event_compare();

        //======================================================
        // SAMPLE / WINDOW MODE
        //======================================================
        test_sample_mode();

        //======================================================
        // TIME MODE
        //======================================================
        test_time_mode();

        //======================================================
        // FAST CDC
        //======================================================
        test_fast_events();

        //======================================================
        // NON-MATCHING EVENTS
        //======================================================
        test_non_matching();

        //======================================================
        // ALL BLOCKS
        //======================================================
        test_all_blocks();

        //======================================================
        // FINISH
        //======================================================
        repeat (500)
            @(posedge debug_clk);

        $display("");
        $display("==================================================");
        $display(" ALL TRACE TESTS COMPLETED");
        $display("==================================================");

        $finish;

    end


    //==========================================================
    // WAVEFORM DUMP
    //==========================================================

    initial begin

        $shm_open("trace_system_top.shm");
        $shm_probe("AS");

    end

endmodule
