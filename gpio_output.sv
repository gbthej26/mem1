/*module gpio_output (
    input  logic        clk,
    input  logic        rst_n,

    input  logic        capture_enable_i,

    input  logic [31:0] buffer_data_i,
    input  logic        buffer_data_valid_i,

    output logic [15:0] gpio_data_o,
    output logic        gpio_valid_o
);

    typedef enum logic [1:0] {

        IDLE  = 2'd0,
        LOWER = 2'd1,
        UPPER = 2'd2

    } state_t;

    state_t state;

    logic [31:0] data_reg;


    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            state        <= IDLE;

            data_reg     <= 32'd0;

            gpio_data_o  <= 16'd0;
            gpio_valid_o <= 1'b0;

        end

        else begin

            //--------------------------------------------------
            // Default
            //--------------------------------------------------

            gpio_valid_o <= 1'b0;


            if (!capture_enable_i) begin

                state <= IDLE;

            end

            else begin

                case (state)

                    //--------------------------------------------------
                    // IDLE
                    //--------------------------------------------------

                    IDLE: begin

                        if (buffer_data_valid_i) begin

                            data_reg <= buffer_data_i;

                            state <= LOWER;

                        end

                    end


                    //--------------------------------------------------
                    // LOWER 16 bits
                    //--------------------------------------------------

                    LOWER: begin

                        gpio_data_o  <= data_reg[15:0];

                        gpio_valid_o <= 1'b1;

                        state <= UPPER;

                    end


                    //--------------------------------------------------
                    // UPPER 16 bits
                    //--------------------------------------------------

                    UPPER: begin

                        gpio_data_o  <= data_reg[31:16];

                        gpio_valid_o <= 1'b1;

                        state <= IDLE;

                    end


                    default: begin

                        state <= IDLE;

                    end

                endcase

            end

        end

    end

endmodule */
module gpio_output (
    input  logic        clk,
    input  logic        rst_n,

    //----------------------------------------------------------
    // Enable
    //----------------------------------------------------------

    input  logic        capture_enable_i,

    //----------------------------------------------------------
    // SRAM read data
    //----------------------------------------------------------

    input  logic [31:0] buffer_data_i,
    input  logic        buffer_data_valid_i,

    //----------------------------------------------------------
    // GPIO output
    //----------------------------------------------------------

    output logic [15:0] gpio_data_o,
    output logic        gpio_valid_o,

    //----------------------------------------------------------
    // HIGH = GPIO can accept another 32-bit word
    //----------------------------------------------------------

    output logic        ready_o
);


    typedef enum logic [1:0] {

        IDLE  = 2'd0,
        LOWER = 2'd1,
        UPPER = 2'd2

    } state_t;


    state_t state;


    //----------------------------------------------------------
    // Holds one complete 32-bit SRAM word
    //----------------------------------------------------------

    logic [31:0] data_reg;


    //==========================================================
    // READY
    //==========================================================

    always_comb begin

        if (capture_enable_i &&
            (state == IDLE)) begin

            ready_o = 1'b1;

        end

        else begin

            ready_o = 1'b0;

        end

    end


    //==========================================================
    // GPIO FSM
    //==========================================================

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            state        <= IDLE;

            data_reg     <= 32'd0;

            gpio_data_o  <= 16'd0;

            gpio_valid_o <= 1'b0;

        end

        else begin

            //--------------------------------------------------
            // Default
            //--------------------------------------------------

            gpio_valid_o <= 1'b0;


            //--------------------------------------------------
            // Capture disabled
            //--------------------------------------------------

            if (!capture_enable_i) begin

                state <= IDLE;

            end

            else begin

               /* case (state)

                    //================================================
                    // IDLE
                    //================================================

                    IDLE: begin

                        //------------------------------------------------
                        // Accept SRAM word ONLY when valid.
                        //------------------------------------------------

                        if (buffer_data_valid_i) begin

                            data_reg <= buffer_data_i;

                            state <= LOWER;

                        end

                    end


                    //================================================
                    // LOWER 16 bits
                    //================================================

                    LOWER: begin

                        gpio_data_o  <= data_reg[15:0];

                        gpio_valid_o <= 1'b1;

                        state <= UPPER;

                    end


                    //================================================
                    // UPPER 16 bits
                    //================================================

                    UPPER: begin

                        gpio_data_o  <= data_reg[31:16];

                        gpio_valid_o <= 1'b1;

                        state <= IDLE;

                    end


                    //================================================
                    // DEFAULT
                    //================================================

                    default: begin

                        state <= IDLE;

                    end

                endcase */

                case (state)

    //----------------------------------------------------------
    // IDLE
    //----------------------------------------------------------

    IDLE: begin

        if (buffer_data_valid_i) begin

            data_reg <= buffer_data_i;

            state <= LOWER;

        end

    end


    //----------------------------------------------------------
    // LOWER 16 bits
    //----------------------------------------------------------

    LOWER: begin

        gpio_data_o  <= data_reg[15:0];
        gpio_valid_o <= 1'b1;

        state <= UPPER;

    end


    //----------------------------------------------------------
    // UPPER 16 bits
    //----------------------------------------------------------

    UPPER: begin

        gpio_data_o  <= data_reg[31:16];
        gpio_valid_o <= 1'b1;

        //------------------------------------------------------
        // IMPORTANT:
        //
        // If the next SRAM word is already valid, capture it
        // immediately instead of going to IDLE.
        //------------------------------------------------------

        if (buffer_data_valid_i) begin

            data_reg <= buffer_data_i;

            state <= LOWER;

        end

        else begin

            state <= IDLE;

        end

    end


    //----------------------------------------------------------
    // DEFAULT
    //----------------------------------------------------------

    default: begin

        state <= IDLE;

    end

endcase

            end

        end

    end

endmodule
