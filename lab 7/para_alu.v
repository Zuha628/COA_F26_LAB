
module alu_param #(parameter N = 8) (
    input      [N-1:0] A, B,
    input      [2:0]   alu_ctrl,
    output reg [N-1:0] result,
    output reg         carry_out
);
    reg [N:0] temp;                     // N+1 bits to keep the carry

    always @(*) begin
        temp      = {(N+1){1'b0}};    
        carry_out = 1'b0;

        case (alu_ctrl)
            3'b000:
	   begin                               // ADD
                temp      = {1'b0, A} + {1'b0, B};
                result    = temp[N-1:0];
                carry_out = temp[N];
            end
            3'b001:
	    begin                               // SUB: A + ~B + 1
                temp      = {1'b0, A} + {1'b0, ~B} + 1'b1;
                result    = temp[N-1:0];
                carry_out = temp[N];
            end
            3'b010:  result = A & B;                    // AND
            3'b011:  result = A | B;                    // OR
            3'b100:  result = ~A;                       // NOT (on A)
            3'b101:  result = A ^ B;                    // XOR
            default: result = {N{1'b0}};                // unused codes
        endcase
    end
endmodule
`timescale 1ns/1ps
module tb_alu_param;
    // ---------- 8-bit instance ----------
    reg  [7:0] A8, B8;
    reg  [2:0] ctrl8;
    wire [7:0] res8;
    wire       cout8;

    alu_param #(.N(8)) DUT8 (
        .A(A8), .B(B8), .alu_ctrl(ctrl8), .result(res8), .carry_out(cout8)
    );

    // ---------- 4-bit instance ----------
    reg  [3:0] A4, B4;
    reg  [2:0] ctrl4;
    wire [3:0] res4;
    wire       cout4;

    alu_param #(.N(4)) DUT4 (
        .A(A4), .B(B4), .alu_ctrl(ctrl4), .result(res4), .carry_out(cout4)
    );

    initial begin
        A8 = 8'b00001111; B8 = 8'b00000101; ctrl8 = 3'b000;
        A4 = 4'b1001;     B4 = 4'b0111;     ctrl4 = 3'b000;

        $monitor("t=%0t | N=8 ctrl=%b A=%b B=%b res=%b c=%b | N=4 ctrl=%b A=%b B=%b res=%b c=%b",
                 $time, ctrl8, A8, B8, res8, cout8, ctrl4, A4, B4, res4, cout4);

        // ----- N = 8, A=15, B=5 -----
        #10; ctrl8 = 3'b001;                    // SUB
        #10; ctrl8 = 3'b010;                    // AND
        #10; ctrl8 = 3'b011;                    // OR
        #10; ctrl8 = 3'b100;                    // NOT A
        #10; ctrl8 = 3'b101;                    // XOR

        // ----- N = 8, carry and borrow cases -----
        #10; A8 = 8'b11111010; B8 = 8'b00001010; ctrl8 = 3'b000;   // 250 + 10
        #10; ctrl8 = 3'b001;                                       // 250 - 10
        #10; A8 = 8'b00000101; B8 = 8'b00001111; ctrl8 = 3'b001;   // 5 - 15

        // ----- N = 4, A=9, B=7 -----
        #10; ctrl4 = 3'b000;                    // ADD
        #10; ctrl4 = 3'b001;                    // SUB
        #10; ctrl4 = 3'b010;                    // AND
        #10; ctrl4 = 3'b011;                    // OR
        #10; ctrl4 = 3'b100;                    // NOT A
        #10; ctrl4 = 3'b101;                    // XOR

        #10 $stop;
    end
endmodule