`timescale 1ns/1ps
module bench;

    reg [3:0] a, b;
    reg [1:0] sel;
    reg bit_in;
    wire [6:0] gate_y;
    wire selected, valid, parity, lt, eq, gt;
    wire [3:0] routed, one_hot;
    wire [1:0] index;
    logic_bank dut(.*);

    integer n, k, ones;
    reg [6:0] truth;
    reg [1:0] winner;
    reg [3:0] decode, fanout;
    initial begin
        `ifndef VERILATOR
        $dumpfile("build/trace.vcd");
        $dumpvars(0,bench);
`endif
        for (n=0; n<2048; n=n+1) begin
            {a,b,bit_in,sel} = n[10:0];
            #1;
            case ({a[0],b[0]})
                0: truth = 7'b0011101;
                1: truth = 7'b0111010;
                2: truth = 7'b0101010;
                3: truth = 7'b1100001;
            endcase
            winner=0; ones=0; decode=0; fanout=0;
            for (k=0; k<4; k=k+1) begin
                if (a[k]) begin
                    winner=k[1:0];
                    ones=ones+1;
                end
                if (k[1:0]==sel) begin
                    decode[k]=1;
                    fanout[k]=bit_in;
                end
            end
            assert (gate_y===truth && winner===index && valid===(ones!=0)
                    && parity===ones[0] && decode===one_hot && routed===fanout
                    && selected===(|(a & decode))
                    && {lt,eq,gt}===((a==b) ? 3'b010 : (a>b) ? 3'b001 : 3'b100))
                else $fatal(1,"logic mismatch a=%h b=%h sel=%d in=%b",a,b,sel,bit_in);
        end
        $display("PASS 2048 vectors | all 11 input bits | 4 select codes | 16 request masks");
        $finish;
    end

endmodule
