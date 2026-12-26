`timescale 1ns/1ps

module gates(input a, b, output [6:0] y);
    assign y = {a & b, a | b, ~a, ~(a & b), ~(a | b), a ^ b, a ~^ b};
endmodule

module router(input [3:0] data, input [1:0] sel, input bit_in,
              output selected, output [3:0] routed, one_hot);
    assign selected = data[sel];
    assign one_hot = 4'b0001 << sel;
    assign routed = one_hot & {4{bit_in}};
endmodule

module priority4(input [3:0] req, output valid, output [1:0] index);
    assign valid = |req;
    assign index = req[3] ? 3 : req[2] ? 2 : req[1] ? 1 : 0;
endmodule

module logic_bank(input [3:0] a, b, input [1:0] sel, input bit_in,
                  output [6:0] gate_y, output selected, valid, parity,
                  output [3:0] routed, one_hot, output [1:0] index,
                  output lt, eq, gt);
    gates g(a[0], b[0], gate_y);
    router r(a, sel, bit_in, selected, routed, one_hot);
    priority4 p(a, valid, index);
    assign parity = ^a;
    assign lt = a < b;
    assign eq = a == b;
    assign gt = a > b;
endmodule
