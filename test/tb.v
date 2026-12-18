`timescale 1ns/1ps

module tb_adder_subtractor_8bit;
    reg        clk;
    reg        rst_n;
    reg  [7:0] a, b;
    reg        mode;
    wire [7:0] result;
    wire       cout;
    wire       overflow;

    adder_subtractor_8bit dut (
        .clk      (clk),
        .rst_n    (rst_n),
        .a        (a),
        .b        (b),
        .mode     (mode),
        .result   (result),
        .cout     (cout),
        .overflow (overflow)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task run_test(
        input [7:0] in_a,
        input [7:0] in_b,
        input       in_mode,
        input [7:0] exp_res,
        input       exp_cout,
        input       exp_ovf
    );
    begin
        @(negedge clk);
        a    = in_a;
        b    = in_b;
        mode = in_mode;
        @(posedge clk);
        #1;
        if (result === exp_res && cout === exp_cout && overflow === exp_ovf)
            $display("PASS | mode=%b a=%3d b=%3d -> res=%3d cout=%b ovf=%b",
                     mode, a, b, result, cout, overflow);
        else
            $display("FAIL | mode=%b a=%3d b=%3d -> got res=%3d cout=%b ovf=%b (exp %3d %b %b)",
                     mode, a, b, result, cout, overflow, exp_res, exp_cout, exp_ovf);
    end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_adder_subtractor_8bit);

        rst_n = 1'b0; a = 8'd0; b = 8'd0; mode = 1'b0;
        @(posedge clk); #1;
        $display("RESET | res=%3d cout=%b ovf=%b", result, cout, overflow);

        @(negedge clk);
        rst_n = 1'b1;

        run_test(8'd25,  8'd10,  1'b0, 8'd35,  1'b0, 1'b0); // ADD normal
        run_test(8'd200, 8'd100, 1'b0, 8'd44,  1'b1, 1'b0); // ADD carry
        run_test(8'd100, 8'd50,  1'b0, 8'd150, 1'b0, 1'b1); // ADD signed overflow
        run_test(8'd50,  8'd20,  1'b1, 8'd30,  1'b0, 1'b0); // SUB normal
        run_test(8'd10,  8'd25,  1'b1, 8'd241, 1'b1, 1'b0); // SUB borrow
        run_test(8'd100, 8'd206, 1'b1, 8'd150, 1'b1, 1'b1); // SUB signed overflow

        $finish;
    end
endmodule
