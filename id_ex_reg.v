// ========== id_ex_reg.v ==========
module id_ex_reg(
    input clk,
    input [31:0] rs_data_in,
    input [31:0] rt_data_in,
    input [3:0] rd_in,
    input [1:0] alu_op_in,
    input reg_write_in,
    output reg [31:0] rs_data_out,
    output reg [31:0] rt_data_out,
    output reg [3:0] rd_out,
    output reg [1:0] alu_op_out,
    output reg reg_write_out
);
    always @(posedge clk) begin
        rs_data_out <= rs_data_in;
        rt_data_out <= rt_data_in;
        rd_out <= rd_in;
        alu_op_out <= alu_op_in;
        reg_write_out <= reg_write_in;
    end
endmodule
