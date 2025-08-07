// ========== top_pipeline.v ==========
module top_pipeline(input clk);
    // IF Stage
    wire [15:0] instr_if;
    wire [3:0] pc_if;

    // IF/ID Pipeline Register
    wire [15:0] instr_id;
    wire [3:0] pc_id;

    // ID Stage
    wire [31:0] rs_val_id, rt_val_id;
    wire [3:0] rd_id;
    wire [1:0] alu_op_id;
    wire reg_write_id;

    // ID/EX Pipeline Register
    wire [31:0] rs_val_ex, rt_val_ex;
    wire [3:0] rd_ex;
    wire [1:0] alu_op_ex;
    wire reg_write_ex;

    // EX Stage output
    wire [31:0] result;
    wire nan_flag, div_zero_flag;

    // Stage Instances
    if_stage IF(
        .clk(clk),
        .instruction(instr_if),
        .pc_out(pc_if)
    );

    if_id_reg IF_ID(
        .clk(clk),
        .instr_in(instr_if),
        .pc_in(pc_if),
        .instr_out(instr_id),
        .pc_out(pc_id)
    );

    id_stage ID(
        .clk(clk),
        .instruction(instr_id),
        .rs_data(rs_val_id),
        .rt_data(rt_val_id),
        .rd(rd_id),
        .alu_op(alu_op_id),
        .reg_write(reg_write_id)
    );

    id_ex_reg ID_EX(
        .clk(clk),
        .rs_data_in(rs_val_id),
        .rt_data_in(rt_val_id),
        .rd_in(rd_id),
        .alu_op_in(alu_op_id),
        .reg_write_in(reg_write_id),
        .rs_data_out(rs_val_ex),
        .rt_data_out(rt_val_ex),
        .rd_out(rd_ex),
        .alu_op_out(alu_op_ex),
        .reg_write_out(reg_write_ex)
    );

    ex_stage EX(
        .clk(clk),
        .rs_data(rs_val_ex),
        .rt_data(rt_val_ex),
        .rd(rd_ex),
        .alu_op(alu_op_ex),
        .reg_write(reg_write_ex),
        .result(result),
        .nan_flag(nan_flag),
        .div_zero_flag(div_zero_flag)
    );
endmodule
