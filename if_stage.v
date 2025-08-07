// ========== if_stage.v ==========
module if_stage(
    input clk,
    output reg [15:0] instruction,
    output reg [3:0] pc_out
);
    reg [15:0] instr_mem [0:15];
    reg [3:0] pc;

    initial begin
        instr_mem[0] = 16'b0001000100100011; // ADD R1, R2 -> R3 (Opcode 0001)
        instr_mem[1] = 16'b0001001101000011; 
        instr_mem[2] = 16'b0001010101100011; 
        instr_mem[3] = 16'b0010000100100011; // MUL R1, R2 -> R3 (Opcode 0010)
        instr_mem[4] = 16'b0010001101000011;
        instr_mem[5] = 16'b0010010101100011;
        instr_mem[6] = 16'b0011000100100011; // MUL R1, R2 -> R3 (Opcode 0010)
        instr_mem[7] = 16'b0011001101000011;
        instr_mem[8] = 16'b0011010101100011;
        pc = 0;
    end

    always @(posedge clk) begin
        instruction <= instr_mem[pc];
        pc_out <= pc;
        pc <= pc + 1;
    end
endmodule
