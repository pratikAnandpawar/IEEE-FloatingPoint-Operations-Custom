`timescale 1ns / 1ps

module tb_pipeline;
    reg clk;

    // Instantiate the top pipeline module
    top_pipeline uut(.clk(clk));

    initial begin
        // Initialize clock
        clk = 0;

        // Dump VCD for GTKWave
        $dumpfile("pipeline.vcd");
        $dumpvars(0, tb_pipeline);

        // Run simulation for 20 clock cycles
        #200 $finish;
    end

    // Clock generation (10ns period)
    always #5 clk = ~clk;

endmodule
