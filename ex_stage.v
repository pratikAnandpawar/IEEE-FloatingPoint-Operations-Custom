// ========== ex_stage.v ==========
module ex_stage(
    input clk,
    input [31:0] rs_data,
    input [31:0] rt_data,
    input [3:0] rd,
    input [1:0] alu_op,
    input reg_write,
    output reg [31:0] result,
    output reg nan_flag,
    output reg div_zero_flag
);

    reg [31:0] regfile [0:15];

    // Intermediate registers
    reg [7:0] exp_a, exp_b, exp_res;
    reg [23:0] mant_a, mant_b;
    reg [47:0] mant_res;
    reg sign_a, sign_b, sign_res;

    wire is_nan_a = (rs_data[30:23] == 8'hFF) && (rs_data[22:0] != 0);
    wire is_nan_b = (rt_data[30:23] == 8'hFF) && (rt_data[22:0] != 0);

    always @(posedge clk) begin
        // Reset flags every clock cycle
        nan_flag <= 0;
        div_zero_flag <= 0;

        case (alu_op)
            // Floating Point ADD
            2'b00: begin
                if (is_nan_a || is_nan_b) begin
                    nan_flag <= 1;
                end

                sign_a = rs_data[31];
                exp_a  = rs_data[30:23];
                mant_a = (exp_a == 0) ? {1'b0, rs_data[22:0]} : {1'b1, rs_data[22:0]};

                sign_b = rt_data[31];
                exp_b  = rt_data[30:23];
                mant_b = (exp_b == 0) ? {1'b0, rt_data[22:0]} : {1'b1, rt_data[22:0]};

                if (exp_a > exp_b) begin
                    mant_b = mant_b >> (exp_a - exp_b);
                    exp_res = exp_a;
                end else begin
                    mant_a = mant_a >> (exp_b - exp_a);
                    exp_res = exp_b;
                end

                if (sign_a == sign_b) begin
                    mant_res = mant_a + mant_b;
                    sign_res = sign_a;
                end else begin
                    if (mant_a >= mant_b) begin
                        mant_res = mant_a - mant_b;
                        sign_res = sign_a;
                    end else begin
                        mant_res = mant_b - mant_a;
                        sign_res = sign_b;
                    end
                end

                if (mant_res[24]) begin
                    mant_res = mant_res >> 1;
                    exp_res = exp_res + 1;
                end else begin
                    while ((mant_res[23] == 0) && (exp_res > 0) && (mant_res != 0)) begin
                        mant_res = mant_res << 1;
                        exp_res = exp_res - 1;
                    end
                end

                result <= {sign_res, exp_res, mant_res[22:0]};
            end

            // Floating Point MUL
            2'b01: begin
                if (is_nan_a || is_nan_b) begin
                    nan_flag <= 1;
                end

                sign_a = rs_data[31];
                exp_a = rs_data[30:23];
                mant_a = (exp_a == 0) ? {1'b0, rs_data[22:0]} : {1'b1, rs_data[22:0]};

                sign_b = rt_data[31];
                exp_b = rt_data[30:23];
                mant_b = (exp_b == 0) ? {1'b0, rt_data[22:0]} : {1'b1, rt_data[22:0]};

                mant_res = mant_a * mant_b;
                exp_res = exp_a + exp_b - 127;

                if (mant_res[47]) begin
                    mant_res = mant_res >> 24;
                    exp_res = exp_res + 1;
                end else begin
                    mant_res = mant_res >> 23;
                end

                sign_res = sign_a ^ sign_b;

                result <= {sign_res, exp_res[7:0], mant_res[22:0]};
            end

            // Floating Point DIV
            2'b11: begin
                if (is_nan_a || is_nan_b) begin
                    nan_flag <= 1;
                end

                // Check for divide-by-zero (denominator == 0.0)
                if (rt_data[30:23] == 8'b0 && rt_data[22:0] == 0) begin
                    div_zero_flag <= 1;
                end

                sign_a = rs_data[31];
                exp_a  = rs_data[30:23];
                mant_a = (exp_a == 0) ? {1'b0, rs_data[22:0]} : {1'b1, rs_data[22:0]};

                sign_b = rt_data[31];
                exp_b  = rt_data[30:23];
                mant_b = (exp_b == 0) ? {1'b0, rt_data[22:0]} : {1'b1, rt_data[22:0]};

                mant_res = (mant_a << 23) / mant_b;
                exp_res = exp_a - exp_b + 127;
                sign_res = sign_a ^ sign_b;

                while ((mant_res[23] == 0) && (exp_res > 0) && (mant_res != 0)) begin
                    mant_res = mant_res << 1;
                    exp_res  = exp_res - 1;
                end

                result <= {sign_res, exp_res[7:0], mant_res[22:0]};
            end

            default: result <= 32'd0;
        endcase

        if (reg_write)
            regfile[rd] <= result;
    end
endmodule
