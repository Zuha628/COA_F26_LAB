module alu_32bit (
    input      [31:0] a, b,
    input      [3:0]  alu_op,
    output reg [31:0] result,
    output            zero
);
    wire [4:0] shamt;
    assign shamt = b[4:0];              

    always @(*) begin
        case (alu_op)
            4'b0000: result = a + b;                                   // ADD
            4'b0001: result = a - b;                                   // SUB
            4'b0010: result = a & b;                                   // AND
            4'b0011: result = a | b;                                   // OR
            4'b0100: result = a ^ b;                                   // XOR
            4'b0101: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // SLT
            4'b0110: result = (a < b) ? 32'd1 : 32'd0;                 // SLTU
            4'b0111: result = a << shamt;                              // SLL
            4'b1000: result = a >> shamt;                              // SRL
            4'b1001: result = $signed(a) >>> shamt;                    // SRA
            default: result = 32'd0;                                   // unused codes
        endcase
    end

    assign zero = (result == 32'd0);    
endmodule
`timescale 1ns/1ps
module tb_alu_32bit;
    reg  [31:0] a, b;
    reg  [3:0]  alu_op;
    wire [31:0] result;
    wire        zero;

    alu_32bit DUT (
        .a(a), .b(b), .alu_op(alu_op), .result(result), .zero(zero)
    );

    initial begin
        a = 32'h0000000F; b = 32'h00000005; alu_op = 4'b0000;

        $monitor("t=%0t | op=%b a=%h b=%h | result=%h zero=%b",
                 $time, alu_op, a, b, result, zero);

        // a = 15, b = 5 
        alu_op = 4'b0000; #10;   // ADD                00000014     
        alu_op = 4'b0001; #10;   // SUB                0000000A    
        alu_op = 4'b0010; #10;   // AND                00000005     
        alu_op = 4'b0011; #10;   // OR                 0000000F     
        alu_op = 4'b0100; #10;   // XOR                0000000A     
        alu_op = 4'b0111; #10;   // SLL (15 << 5)      000001E0     

        // a = 80000010 (negative), b = 4 
        a = 32'h80000010; b = 32'h00000004;
        alu_op = 4'b0101; #10;   // SLT  (true)        00000001     
        alu_op = 4'b0110; #10;   // SLTU (false)       00000000     
        alu_op = 4'b1000; #10;   // SRL                08000001     
        alu_op = 4'b1001; #10;   // SRA                F8000001     

        //  a = 5, b = 5 
        a = 32'h00000005; b = 32'h00000005;
        alu_op = 4'b0001; #10;   // SUB                00000000     

        $stop;
    end
endmodule
