/*module write_pointer #(
    parameter int ADDR_WIDTH = 10,
    parameter int DEPTH      = 1024
)(
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  wr_en_i,

    output logic [ADDR_WIDTH-1:0] wr_ptr_o
);

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            wr_ptr_o <= '0;

        end
        else if (wr_en_i) begin

            if (wr_ptr_o == DEPTH-1)
                wr_ptr_o <= '0;
            else
                wr_ptr_o <= wr_ptr_o + 1'b1;

        end

    end

endmodule */


module write_pointer #(
    parameter int ADDR_WIDTH = 10,
    parameter int DEPTH      = 1024
)(
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  wr_en_i,

    output logic [ADDR_WIDTH-1:0] wr_ptr_o
);

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            wr_ptr_o <= '0;

        end

        else if (wr_en_i) begin

            if (wr_ptr_o == ADDR_WIDTH'(DEPTH-1))
                wr_ptr_o <= '0;
            else
                wr_ptr_o <= wr_ptr_o + 1'b1;

        end

    end

endmodule

