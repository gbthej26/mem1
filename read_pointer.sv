/*module read_pointer #(
    parameter int ADDR_WIDTH = 10,
    parameter int DEPTH      = 1024
)(
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  rd_en_i,

    output logic [ADDR_WIDTH-1:0] rd_ptr_o
);

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            rd_ptr_o <= '0;

        end
        else if (rd_en_i) begin

            if (rd_ptr_o == DEPTH-1)
                rd_ptr_o <= '0;
            else
                rd_ptr_o <= rd_ptr_o + 1'b1;

        end

    end

endmodule */



module read_pointer #(
    parameter int ADDR_WIDTH = 10,
    parameter int DEPTH      = 1024
)(
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  rd_en_i,

    output logic [ADDR_WIDTH-1:0] rd_ptr_o
);

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            rd_ptr_o <= '0;

        end

        else if (rd_en_i) begin

            if (rd_ptr_o == ADDR_WIDTH'(DEPTH-1))
                rd_ptr_o <= '0;
            else
                rd_ptr_o <= rd_ptr_o + 1'b1;

        end

    end

endmodule


