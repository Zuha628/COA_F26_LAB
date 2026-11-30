module alu_1bit_gate (
    input  a, b, carry_in, b_inv,
    input  [1:0] sel,
    output result, carry_out
);
    wire b_not, b_m;
    wire nb_inv;
    wire t1, t2;                       // B-invert MUX
    wire and_o, or_o;                  // logic gates
    wire x1, sum, c1, c2;              // full adder
    wire ns0, ns1, d0, d1, d2;         // decoder for 4:1 MUX
    wire r0, r1, r2;

    //  2:1 MUX for B / B'
    not g1 (b_not, b);
    not g2 (nb_inv, b_inv);
    and g3 (t1, nb_inv, b);
    and g4 (t2, b_inv, b_not);
    or  g5 (b_m, t1, t2);

    //  AND and OR 
    and g6 (and_o, a, b_m);
    or  g7 (or_o,  a, b_m);

    // Full adder
    xor g8  (x1,  a, b_m);
    xor g9  (sum, x1, carry_in);
    and g10 (c1,  a, b_m);
    and g11 (c2,  x1, carry_in);
    or  g12 (carry_out, c1, c2);

    // 4:1 MUX (sel=11 gives 0) 
    not g13 (ns0, sel[0]);
    not g14 (ns1, sel[1]);
    and g15 (d0, ns1,and_o, ns0);            // sel = 00
    and g16 (d1, ns1,or_o, sel[0]);         // sel = 01
    and g17 (d2, sel[1],sum, ns0);         // sel = 10
    or  g18 (result, d0, d1, d2);
endmodule

module alu_1bit_dataflow (
    input  a, b, carry_in, b_inv,
    input  [1:0] sel,
    output result, carry_out
);
    wire b_m,and_o,or_o,sum, cout_raw;

    assign b_m       = b_inv ? ~b : b;
    assign and_o     = a & b_m;
    assign or_o      = a | b_m;
    assign sum       = a ^ b_m ^ carry_in;
    assign cout_raw  = (a & b_m) | ((a ^ b_m) & carry_in);

    assign result    = (sel == 2'b00) ? and_o :
                       (sel == 2'b01) ? or_o  :
                       (sel == 2'b10) ? sum   : 1'b0;

    assign carry_out = (sel == 2'b10) ? cout_raw : 1'b0;
endmodule

module alu_1bit_behavioral (
    input  a, b, carry_in, b_inv,
    input  [1:0] sel,
    output reg result,
    output reg carry_out
);
    reg b_m;
    reg sum;
    reg cout_raw;

    always @(*) begin
        // B-invert MUX
        if (b_inv == 1'b1)
            b_m = ~b;
        else
            b_m = b;

        // Full adder
        sum      = a ^ b_m ^ carry_in;
        cout_raw = (a & b_m) | (a & carry_in) | (b_m & carry_in);

        // 4:1 MUX for result, and carry only for ADD/SUB
        case (sel)
            2'b00: begin
                result    = a & b_m;     // AND
                carry_out = 1'b0;
            end
            2'b01: begin
                result    = a | b_m;     // OR
                carry_out = 1'b0;
            end
            2'b10: begin
                result    = sum;         // ADD / SUB
                carry_out = cout_raw;
            end
            default: begin
                result    = 1'b0;        // 2'b11 unused
                carry_out = 1'b0;
            end
        endcase
    end
endmodule
`timescale 1ns/1ps
module tb_alu_1bit_gate;
    reg a, b, carry_in, b_inv;
    reg [1:0] sel;
    wire result, carry_out;

    alu_1bit_gate DUT (
        .a(a), 
        .b(b),
	.carry_in(carry_in), 
	.b_inv(b_inv),
	.sel(sel),
	.result(result), 
	.carry_out(carry_out)
    );

    initial begin
        $monitor("t=%0t | sel=%b binv=%b cin=%b a=%b b=%b | result=%b cout=%b",
                 $time, sel, b_inv, carry_in, a, b, result, carry_out);

        // AND                                  expected result
        sel = 2'b00; b_inv = 0; carry_in = 0;
        a = 0; b = 0; #10;                      // 0
        a = 0; b = 1; #10;                      // 0
        a = 1; b = 0; #10;                      // 0
        a = 1; b = 1; #10;                      // 1

        // OR
        sel = 2'b01; b_inv = 0; carry_in = 0;
        a = 0; b = 0; #10;                      // 0
        a = 0; b = 1; #10;                      // 1
        a = 1; b = 0; #10;                      // 1
        a = 1; b = 1; #10;                      // 1

        // ADD                                  result, cout
        sel = 2'b10; b_inv = 0; carry_in = 0;
        a = 0; b = 0; #10;                      // 0, 0
        a = 0; b = 1; #10;                      // 1, 0
        a = 1; b = 0; #10;                      // 1, 0
        a = 1; b = 1; #10;                      // 0, 1

        // SUB (a - b)
        sel = 2'b10; b_inv = 1; carry_in = 1;
        a = 0; b = 0; #10;                      // 0, 1
        a = 0; b = 1; #10;                      // 1, 0  (borrow)
        a = 1; b = 0; #10;                      // 1, 1
        a = 1; b = 1; #10;                      // 0, 1

        $stop;
    end
endmodule

module tb_alu_1bit_dataflow;
    reg a, b, carry_in, b_inv;
    reg [1:0] sel;
    wire result, carry_out;

    alu_1bit_dataflow DUT (
        .a(a), .b(b), .carry_in(carry_in), .b_inv(b_inv),
        .sel(sel), .result(result), .carry_out(carry_out)
    );

    initial begin
        $monitor("t=%0t | sel=%b binv=%b cin=%b a=%b b=%b | result=%b cout=%b",
                 $time, sel, b_inv, carry_in, a, b, result, carry_out);

        // AND
        sel = 2'b00; b_inv = 0; carry_in = 0;
        a = 0; b = 0; #10;
        a = 0; b = 1; #10;
        a = 1; b = 0; #10;
        a = 1; b = 1; #10;

        // OR
        sel = 2'b01; b_inv = 0; carry_in = 0;
        a = 0; b = 0; #10;
        a = 0; b = 1; #10;
        a = 1; b = 0; #10;
        a = 1; b = 1; #10;

        // ADD
        sel = 2'b10; b_inv = 0; carry_in = 0;
        a = 0; b = 0; #10;
        a = 0; b = 1; #10;
        a = 1; b = 0; #10;
        a = 1; b = 1; #10;

        // SUB (a - b)
        sel = 2'b10; b_inv = 1; carry_in = 1;
        a = 0; b = 0; #10;
        a = 0; b = 1; #10;
        a = 1; b = 0; #10;
        a = 1; b = 1; #10;

        $stop;
    end
endmodule
`timescale 1ns/1ps
module tb_alu_1bit_behavioral;
    reg a, b, carry_in, b_inv;
    reg [1:0] sel;
    wire result, carry_out;

    alu_1bit_behavioral DUT (
        .a(a), .b(b), .carry_in(carry_in), .b_inv(b_inv),
        .sel(sel), .result(result), .carry_out(carry_out)
    );

    initial begin
        $monitor("t=%0t | sel=%b binv=%b cin=%b a=%b b=%b | result=%b cout=%b",
                 $time, sel, b_inv, carry_in, a, b, result, carry_out);

        // AND
        sel = 2'b00; b_inv = 0; carry_in = 0;
        a = 0; b = 0; #10;
        a = 0; b = 1; #10;
        a = 1; b = 0; #10;
        a = 1; b = 1; #10;

        // OR
        sel = 2'b01; b_inv = 0; carry_in = 0;
        a = 0; b = 0; #10;
        a = 0; b = 1; #10;
        a = 1; b = 0; #10;
        a = 1; b = 1; #10;

        // ADD
        sel = 2'b10; b_inv = 0; carry_in = 0;
        a = 0; b = 0; #10;
        a = 0; b = 1; #10;
        a = 1; b = 0; #10;
        a = 1; b = 1; #10;

        // SUB (a - b)
        sel = 2'b10; b_inv = 1; carry_in = 1;
        a = 0; b = 0; #10;
        a = 0; b = 1; #10;
        a = 1; b = 0; #10;
        a = 1; b = 1; #10;

        $stop;
    end
endmodule
