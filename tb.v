`timescale 1ns/1ps

module tb_adder_subtractor_8bit;
    reg        clk   = 0;
    reg        rst_n = 0;
    reg  [7:0] a     = 0;
    reg  [7:0] b     = 0;
    reg        mode  = 0;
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

    always #5 clk = ~clk; // Clock 100 MHz (periode 10 ns)

    task apply_test(input [7:0] ta, input [7:0] tb, input tmode);
        begin
            @(negedge clk);
            a    = ta;
            b    = tb;
            mode = tmode;
            @(posedge clk);
            #1;
            $display("mode=%b | a=%3d (%h) | b=%3d (%h) => result=%3d (%h) | cout=%b | ovf=%b",
                     mode, a, b, a, b, result, result, cout, overflow);
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_adder_subtractor_8bit);

        // 1. Uji reset aktif rendah
        rst_n = 0;
        @(posedge clk); #1;
        $display("RESET  | result=%3d | cout=%b | ovf=%b", result, cout, overflow);

        // 2. Lepas reset dan jalankan kasus uji
        rst_n = 1;
        apply_test(8'd25,  8'd17,  1'b0); // ADD normal: 42, cout=0, ovf=0
        apply_test(8'd100, 8'd50,  1'b0); // ADD signed overflow: 150, cout=0, ovf=1
        apply_test(8'd200, 8'd100, 1'b0); // ADD unsigned carry: 44, cout=1, ovf=0
        apply_test(8'd50,  8'd20,  1'b1); // SUB normal: 30, borrow=0, ovf=0
        apply_test(8'd10,  8'd25,  1'b1); // SUB borrow: 241 (-15), borrow=1, ovf=0
        apply_test(8'd156, 8'd50,  1'b1); // SUB signed overflow (-100 - 50): ovf=1

        $finish;
    end
endmodule
