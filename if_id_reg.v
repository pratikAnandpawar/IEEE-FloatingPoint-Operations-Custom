// ========== if_id_reg.v ==========
module if_id_reg(
    input clk,
    input [15:0] instr_in,
    input [3:0] pc_in,
    output reg [15:0] instr_out,
    output reg [3:0] pc_out
);
    always @(posedge clk) begin
        instr_out <= instr_in;
        pc_out <= pc_in;
    end
endmodule