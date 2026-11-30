module program_counter (
    input clk,
    input reset,
    output reg [3:0] pc_out
);

    always @(posedge clk or posedge reset) begin
        if (reset)
            pc_out <= 4'b0000;
        else
            pc_out <= pc_out + 1;   // wraps from 15 back to 0 (4-bit overflow)
    end

endmodule
module instruc_mem #(parameter DEPTH = 8) (
    input [3:0] addr,
    output reg [7:0] instruc
);

    reg [7:0] memory [0:DEPTH-1];
    integer i;

    initial begin
        // Zero-fill first so unprogrammed locations read 0, not x
        for (i = 0; i < DEPTH; i = i + 1)
            memory[i] = 8'b00000000;

        memory[0] = 8'b00000001;   // Instruction 1
        memory[1] = 8'b00000010;   // Instruction 2
        memory[2] = 8'b00000011;   // Instruction 3
        memory[3] = 8'b00000100;   // Instruction 4
    end

    always @(*) begin
      
        if ((^addr === 1'bx) || (addr >= DEPTH))
            instruc = 8'b00000000;          // invalid address: default instruction
        else
            instruc = memory[addr];
    end

endmodule
module tba_prog_count;

    reg clk;
    reg reset;
    wire [3:0] pc_out;
    wire [7:0] instruc;

    program_counter uut (
        .clk(clk),
        .reset(reset),
        .pc_out(pc_out)
    );

    instruc_mem uut1 (
        .addr(pc_out),
        .instruc(instruc)
    );

    always #5 clk = ~clk;       

    
    initial
        $monitor("t=%0t | pc_out=%0d | instruc=%b", $time, pc_out, instruc);

    initial begin
        clk   = 0;
        reset = 1;
        #12 reset = 0;         

        #200 $finish;           
    end

endmodule
