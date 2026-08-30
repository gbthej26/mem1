/*module trace_write_fifo #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 32,
    parameter int PTR_WIDTH  = $clog2(FIFO_DEPTH)
)(
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  wr_en_i,
    input  logic [DATA_WIDTH-1:0] wr_data_i,

    input  logic                  rd_en_i,

    output logic [DATA_WIDTH-1:0] rd_data_o,

    output logic                  full_o,
    output logic                  empty_o,

    output logic [PTR_WIDTH:0]    count_o
);

    logic [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];

    logic [PTR_WIDTH-1:0] wr_ptr;
    logic [PTR_WIDTH-1:0] rd_ptr;

    logic do_write;
    logic do_read;

    assign full_o  = (count_o == FIFO_DEPTH);
    assign empty_o = (count_o == 0);

      assign do_write = wr_en_i && (!full_o || rd_en_i);
    assign do_read  = rd_en_i && !empty_o;

        assign rd_data_o = mem[rd_ptr];

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            wr_ptr  <= '0;
            rd_ptr  <= '0;
            count_o <= '0;

        end
        else begin

            //--------------------------------------------------
            // WRITE FIFO
            //--------------------------------------------------

            if (do_write) begin

                mem[wr_ptr] <= wr_data_i;

                if (wr_ptr == FIFO_DEPTH-1)
                    wr_ptr <= '0;
                else
                    wr_ptr <= wr_ptr + 1'b1;

            end


            //--------------------------------------------------
            // READ FIFO
            //--------------------------------------------------

            if (do_read) begin

                if (rd_ptr == FIFO_DEPTH-1)
                    rd_ptr <= '0;
                else
                    rd_ptr <= rd_ptr + 1'b1;

            end


            //--------------------------------------------------
            // COUNT
            //--------------------------------------------------

            case ({do_write, do_read})

                2'b10:
                    count_o <= count_o + 1'b1;

                2'b01:
                    count_o <= count_o - 1'b1;

                default:
                    count_o <= count_o;

            endcase

        end

    end

endmodule */


/*module trace_write_fifo #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16,
    parameter int PTR_WIDTH  = $clog2(FIFO_DEPTH)
)(
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  wr_en_i,
    input  logic [DATA_WIDTH-1:0] wr_data_i,

    input  logic                  rd_en_i,

    output logic [DATA_WIDTH-1:0] rd_data_o,

    output logic                  full_o,
    output logic                  empty_o,

    output logic [PTR_WIDTH:0]    count_o
);

    logic [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];

    logic [PTR_WIDTH-1:0] wr_ptr;
    logic [PTR_WIDTH-1:0] rd_ptr;

    logic do_write;
    logic do_read;

    assign full_o  = (count_o == FIFO_DEPTH);
    assign empty_o = (count_o == 0);

    //----------------------------------------------------------
    // Allow simultaneous read/write
    //----------------------------------------------------------

    assign do_read  = rd_en_i && !empty_o;

    assign do_write = wr_en_i &&
                      (!full_o || do_read);

    //----------------------------------------------------------
    // FIFO head
    //----------------------------------------------------------

    assign rd_data_o = mem[rd_ptr];

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            wr_ptr  <= '0;
            rd_ptr  <= '0;
            count_o <= '0;

        end

        else begin

            //--------------------------------------------------
            // WRITE
            //--------------------------------------------------

            if (do_write) begin

                mem[wr_ptr] <= wr_data_i;

                if (wr_ptr == FIFO_DEPTH-1)
                    wr_ptr <= '0;
                else
                    wr_ptr <= wr_ptr + 1'b1;

            end

            //--------------------------------------------------
            // READ
            //--------------------------------------------------

            if (do_read) begin

                if (rd_ptr == FIFO_DEPTH-1)
                    rd_ptr <= '0;
                else
                    rd_ptr <= rd_ptr + 1'b1;

            end

            //--------------------------------------------------
            // COUNT
            //--------------------------------------------------

            case ({do_write, do_read})

                2'b10:
                    count_o <= count_o + 1'b1;

                2'b01:
                    count_o <= count_o - 1'b1;

                default:
                    count_o <= count_o;

            endcase

        end

    end

endmodule */


module trace_write_fifo #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16,
    parameter int PTR_WIDTH  = $clog2(FIFO_DEPTH)
)(
    input  logic                  clk,
    input  logic                  rst_n,

    //----------------------------------------------------------
    // Write interface
    //----------------------------------------------------------

    input  logic                  wr_en_i,
    input  logic [DATA_WIDTH-1:0] wr_data_i,

    //----------------------------------------------------------
    // Read interface
    //----------------------------------------------------------

    input  logic                  rd_en_i,

    output logic [DATA_WIDTH-1:0] rd_data_o,

    //----------------------------------------------------------
    // Status
    //----------------------------------------------------------

    output logic                  full_o,
    output logic                  empty_o,

    output logic [PTR_WIDTH:0]    count_o
);


    //----------------------------------------------------------
    // FIFO memory
    //----------------------------------------------------------

    logic [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];


    //----------------------------------------------------------
    // Pointers
    //----------------------------------------------------------

    logic [PTR_WIDTH-1:0] wr_ptr;
    logic [PTR_WIDTH-1:0] rd_ptr;


    //----------------------------------------------------------
    // Actual operations
    //----------------------------------------------------------

    logic do_write;
    logic do_read;


    //----------------------------------------------------------
    // Status
    //----------------------------------------------------------

    assign full_o  = (count_o == FIFO_DEPTH);

    assign empty_o = (count_o == 0);


    //----------------------------------------------------------
    // Write
    //
    // Permit write when:
    //
    // 1. FIFO is not full
    // OR
    // 2. FIFO is full but a read is occurring simultaneously
    //----------------------------------------------------------

    assign do_write =
        wr_en_i &&
        (!full_o || rd_en_i);


    //----------------------------------------------------------
    // Read
    //----------------------------------------------------------

    assign do_read =
        rd_en_i &&
        !empty_o;


    //----------------------------------------------------------
    // FIFO head
    //
    // Continuously available to SRAM arbiter.
    //----------------------------------------------------------

    assign rd_data_o = mem[rd_ptr];


    //==========================================================
    // FIFO SEQUENTIAL LOGIC
    //==========================================================

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            wr_ptr  <= '0;

            rd_ptr  <= '0;

            count_o <= '0;

        end

        else begin

            //--------------------------------------------------
            // WRITE
            //--------------------------------------------------

            if (do_write) begin

                mem[wr_ptr] <= wr_data_i;


                if (wr_ptr == FIFO_DEPTH-1)

                    wr_ptr <= '0;

                else

                    wr_ptr <= wr_ptr + 1'b1;

            end


            //--------------------------------------------------
            // READ
            //--------------------------------------------------

            if (do_read) begin

                if (rd_ptr == FIFO_DEPTH-1)

                    rd_ptr <= '0;

                else

                    rd_ptr <= rd_ptr + 1'b1;

            end


            //--------------------------------------------------
            // COUNT
            //--------------------------------------------------

            case ({do_write, do_read})

                //------------------------------------------------
                // WRITE ONLY
                //------------------------------------------------

                2'b10: begin

                    count_o <= count_o + 1'b1;

                end


                //------------------------------------------------
                // READ ONLY
                //------------------------------------------------

                2'b01: begin

                    count_o <= count_o - 1'b1;

                end


                //------------------------------------------------
                // BOTH / NONE
                //------------------------------------------------

                default: begin

                    count_o <= count_o;

                end

            endcase

        end

    end

endmodule
