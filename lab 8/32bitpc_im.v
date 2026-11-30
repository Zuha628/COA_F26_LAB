module program_counter (
    input clk,
    input reset,
    output reg [31:0] pc_out
);

    always @(posedge clk or posedge reset) begin
        if (reset)
            pc_out <= 32'h00000000;     
        else
            pc_out <= pc_out + 32'd4;   
    end

endmodule
module instruc_mem #(parameter DEPTH = 8) (
    input  [31:0] addr,              
    output reg [31:0] instruc        
);

    reg [31:0] memory [0:DEPTH-1];   
    integer i;

    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            memory[i] = 32'h00000000;

        memory[0] = 32'h00500093;    // addi x1, x0, 5
        memory[1] = 32'h00300113;    // addi x2, x0, 3
        memory[2] = 32'h002081B3;    // add  x3, x1, x2
        memory[3] = 32'h40208233;    // sub  x4, x1, x2
        memory[4] = 32'h0020F2B3;    // and  x5, x1, x2
        memory[5] = 32'h0020E333;    // or   x6, x1, x2
        memory[6] = 32'h00000013;    // nop
        memory[7] = 32'h00000013;    // nop
    end

    always @(*) begin
       
        if ((^addr === 1'bx) || ((addr >> 2) >= DEPTH))
            instruc = 32'h00000000;
        else
            instruc = memory[addr >> 2];   
    end

endmodule
module tb_prog_count;

    reg clk;
    reg reset;
    wire [31:0] pc_out;
    wire [31:0] instruc;

    program_counter uut (
        .clk(clk),
        .reset(reset),
        .pc_out(pc_out)
    );

    instruc_mem uut1 (
        .addr(pc_out),
        .instruc(instruc)
    );

    always #5 clk = ~clk;           // period = 10

    initial
        $monitor("t=%0t | pc=0x%h | instruc=0x%h", $time, pc_out, instruc);

    // Word-alignment check
    always @(posedge clk)
        if (!reset && pc_out[1:0] !== 2'b00)
            $display("ERROR: PC not word aligned at t=%0t", $time);

    initial begin
        clk   = 0;
        reset = 1;
        #12 reset = 0;              // released mid-cycle, away from a clock edge

        #120 $finish;               // runs past the end of the program
    end

endmodule
