`timescale 1ns/1ps

module adder_subtractor_8bit (
    input  wire       clk,
    input  wire       rst_n,      // reset sinkron, aktif rendah
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       mode,       // 0 = ADD, 1 = SUB
    output reg  [7:0] result,
    output reg        cout,
    output reg        overflow
);

    wire [7:0] b_xor = b ^ {8{mode}};
    wire [8:0] sum   = {1'b0, a} + {1'b0, b_xor} + {8'b0, mode};

    wire cout_next     = sum[8] ^ mode;
    wire overflow_next = (a[7] == b_xor[7]) & (sum[7] != a[7]);

    always @(posedge clk) begin
        if (!rst_n) begin
            result   <= 8'd0;
            cout     <= 1'b0;
            overflow <= 1'b0;
        end else begin
            result   <= sum[7:0];
            cout     <= cout_next;
            overflow <= overflow_next;
        end
    end

endmodule
