// ========== id_stage.v ==========
module id_stage(
    input clk,
    input [15:0] instruction,
    output reg [31:0] rs_data,
    output reg [31:0] rt_data,
    output reg [3:0] rd,
    output reg [1:0] alu_op,
    output reg reg_write
);
    reg [31:0] regfile [0:15];
    wire [3:0] opcode = instruction[15:12];
    wire [3:0] rs = instruction[11:8];
    wire [3:0] rt = instruction[7:4];
    wire [3:0] rd_in = instruction[3:0];

    wire [1:0] alu_op_ctrl;
    wire reg_write_ctrl;

    controller ctrl(.opcode(opcode), .reg_write(reg_write_ctrl), .alu_op(alu_op_ctrl));

    initial begin
        regfile[1] = 32'b11000000111100000000000000000000; //-7.5
        regfile[2] = 32'b11000000101100000000000000000000; //-5.5
        regfile[3] = 32'b01000001010001000000000000000000; //12.25
        regfile[4] = 32'b01000000000101110000101000111101; //2.36
        regfile[5] = 32'b11000001001001000000000000000000; //-10.25
        regfile[6] = 32'b01000000100100000000000000000000; //4.5
    end

    always @(posedge clk) begin
        rs_data <= regfile[rs];
        rt_data <= regfile[rt];
        rd <= rd_in;
        alu_op <= alu_op_ctrl;
        reg_write <= reg_write_ctrl;
    end
endmodule
