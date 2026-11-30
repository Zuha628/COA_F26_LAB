module alu_1bit (
    input  a, b, less, carry_in, b_inv,
    input  [1:0] sel,
    output result, carry_out, set
);
    wire b_m;
    assign b_m       = b_inv ? ~b : b;                            // B / B' MUX
    assign set       = a ^ b_m ^ carry_in;                        // adder sum
    assign carry_out = (a & b_m) | (a & carry_in) | (b_m & carry_in);

    assign result = (sel == 2'b00) ? (a & b_m) :                  // AND
                    (sel == 2'b01) ? (a | b_m) :                  // OR
                    (sel == 2'b10) ? set       :                  // ADD / SUB
                                     less;                        // SLT
endmodule
module alu_4bit (
    input  [3:0] A, B,
    input  b_inv, carry_in,
    input  [1:0] sel,
    output [3:0] result,
    output CF, SF, ZF, OF
);
    wire c1, c2, c3, c4;       // carries between stages
    wire set3;                 // sum bit of the MSB stage
    wire ovf_raw, slt_bit, arith;

    assign ovf_raw = c3 ^ c4;          // overflow of A - B or A + B
    assign slt_bit = set3 ^ ovf_raw;   // correct signed "A < B"

   
    alu_1bit U0 (.a(A[0]), .b(B[0]), .less(slt_bit), .carry_in(carry_in),
                 .b_inv(b_inv), .sel(sel), .result(result[0]),
                 .carry_out(c1), .set());

    alu_1bit U1 (.a(A[1]), .b(B[1]), .less(1'b0), .carry_in(c1),
                 .b_inv(b_inv), .sel(sel), .result(result[1]),
                 .carry_out(c2), .set());

    alu_1bit U2 (.a(A[2]), .b(B[2]), .less(1'b0), .carry_in(c2),
                 .b_inv(b_inv), .sel(sel), .result(result[2]),
                 .carry_out(c3), .set());

    alu_1bit U3 (.a(A[3]), .b(B[3]), .less(1'b0), .carry_in(c3),
                 .b_inv(b_inv), .sel(sel), .result(result[3]),
                 .carry_out(c4), .set(set3));

   
    assign arith = (sel == 2'b10);     // ADD / SUB selected

    assign CF = arith & c4;            // carry out of the MSB
    assign OF = arith & ovf_raw;       // c3 XOR c4
    assign SF = result[3];             // sign of result
    assign ZF = ~(|result);            // 1 when result is 0000
endmodule
`timescale 1ns/1ps
module tb_alu_4bit;
    reg  [3:0] A, B;
    reg  b_inv, carry_in;
    reg  [1:0] sel;
    wire [3:0] result;
    wire CF, SF, ZF, OF;

    alu_4bit DUT (
        .A(A), .B(B), .b_inv(b_inv), .carry_in(carry_in),
        .sel(sel), .result(result),
        .CF(CF), .SF(SF), .ZF(ZF), .OF(OF)
    );

    initial begin
        $monitor("t=%0t | sel=%b binv=%b cin=%b A=%b B=%b | result=%b | CF=%b SF=%b ZF=%b OF=%b",
                 $time, sel, b_inv, carry_in, A, B, result, CF, SF, ZF, OF);

        // ---------- AND ----------                    
        sel = 2'b00; b_inv = 0; carry_in = 0;
        A = 4'b1100; B = 4'b1010; #10;                
        A = 4'b1111; B = 4'b0101; #10;                
        A = 4'b1010; B = 4'b0101; #10;                

        // ---------- OR ----------
        sel = 2'b01; b_inv = 0; carry_in = 0;
        A = 4'b0101; B = 4'b0011; #10;                
        A = 4'b1100; B = 4'b1010; #10;                
        A = 4'b0000; B = 4'b0000; #10;                

        // ---------- ADD ----------
        sel = 2'b10; b_inv = 0; carry_in = 0;
        A = 4'b0011; B = 4'b0010; #10;                
        A = 4'b0111; B = 4'b0001; #10;                
        A = 4'b1111; B = 4'b0001; #10;                
        A = 4'b1000; B = 4'b1000; #10;                
        A = 4'b1001; B = 4'b0101; #10;                

        // ---------- SUB (A - B) ----------
        sel = 2'b10; b_inv = 1; carry_in = 1;
        A = 4'b0101; B = 4'b0011; #10;                
        A = 4'b0011; B = 4'b0101; #10;                
        A = 4'b0100; B = 4'b0100; #10;                
        A = 4'b0111; B = 4'b1000; #10;              
        A = 4'b1000; B = 4'b0001; #10;                

        // ---------- SLT (A < B ? 1 : 0) ----------
        sel = 2'b11; b_inv = 1; carry_in = 1;
        A = 4'b0011; B = 4'b0101; #10;                
        A = 4'b0101; B = 4'b0011; #10;               
        A = 4'b0100; B = 4'b0100; #10;                // 0000    0  0  1  0  (equal)
        A = 4'b1110; B = 4'b0001; #10;                
        A = 4'b0111; B = 4'b1000; #10;                
        A = 4'b1000; B = 4'b0001; #10;                

        $stop;
    end
endmodule
