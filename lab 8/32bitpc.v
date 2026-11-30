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
module instruc_mem #(parameter DEPTH = 16) (
    input [3:0] addr,
    output reg [7:0] instruc
);

    reg [7:0] memory [0:DEPTH-1];
    integer i;

    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            memory[i] = 8'b00000000;

        memory[0]  = 8'b00000001;   // Instruction 1 at 0x00
        memory[4]  = 8'b00000010;   // Instruction 2 at 0x04
        memory[8]  = 8'b00000011;   // Instruction 3 at 0x08
        memory[12] = 8'b00000100;   // Instruction 4 at 0x0C
    end

    always @(*) begin
        if ((^addr === 1'bx) || (addr >= DEPTH))
            instruc = 8'b00000000;
        else
            instruc = memory[addr];
    end

endmodule
module tb_prog_count;

    reg clk;
    reg reset;
    wire [31:0] pc_out;
    wire [3:0]  im_addr;
    wire [7:0]  instruc;

    // Bit-splitter: lower 4 bits of the 32-bit PC drive the memory
    assign im_addr = pc_out[3:0];

    program_counter uut (
        .clk(clk),
        .reset(reset),
        .pc_out(pc_out)
    );

    instruc_mem uut1 (
        .addr(im_addr),
        .instruc(instruc)
    );

    always #5 clk = ~clk;       
    initial
        $monitor("t=%0t | clk=%b | pc_out=0x%h | im_addr=%0d | instruc=%b",
                  $time, clk, pc_out, im_addr, instruc);

    //  the lower 2 bits must always be 00 after reset
    always @(posedge clk)
        if (!reset && pc_out[1:0] !== 2'b00)
            $display("ERROR: PC not word aligned at t=%0t", $time);

    initial begin
        clk   = 0;
        reset = 1;
        #12 reset = 0;          

        #200 $finish;
    end

endmodule
