
`timescale 1ns/1ps

module tb_register_file_rv32_posedge;

    reg         clk, rst, we;
    reg  [4:0]  rs1, rs2, rd;
    reg  [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    register_file_rv32 dut(clk, rst, we, rs1, rs2, rd, wdata, rdata1, rdata2);

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // Test 1: reset clears all registers 
        rst = 1; we = 0; rd = 0; wdata = 0; rs1 = 0; rs2 = 0;
        @(posedge clk);
        @(posedge clk);            
        #1 rst = 0;
        rs1 = 5'd7; rs2 = 5'd20; #1;
        if (rdata1 === 32'h0 && rdata2 === 32'h0) $display("PASS: reset");
        else                                       $display("FAIL: reset");

        // Test 2: write x1, x2, x31
        @(posedge clk); #1;
        rd = 5'd1;  wdata = 32'hAAAA5555; we = 1;     // x1 written at next posedge
        @(posedge clk); #1;
        rd = 5'd2;  wdata = 32'h12345678;             // x2 written at next posedge
        @(posedge clk); #1;
        rd = 5'd31; wdata = 32'hDEADBEEF;             // x31 written at next posedge
        @(posedge clk); #1;
        we = 0;                                       // stop writing

        // read x1 and x2
        rs1 = 5'd1; rs2 = 5'd2; #1;
        if (rdata1 === 32'hAAAA5555 && rdata2 === 32'h12345678)
            $display("PASS: read x1 and x2");
        else
            $display("FAIL: read x1 and x2");

        // read x31 and x1 (outputs change at once, no clock needed)
        rs1 = 5'd31; rs2 = 5'd1; #1;
        if (rdata1 === 32'hDEADBEEF && rdata2 === 32'hAAAA5555)
            $display("PASS: read x31 and x1");
        else
            $display("FAIL: read x31 and x1");

        //  Test 3: x0 must stay zero 
        @(posedge clk); #1;
        rd = 5'd0; wdata = 32'hFFFFFFFF; we = 1;      // try to write x0
        @(posedge clk); #1;
        we = 0;
        rs1 = 5'd0; #1;
        if (rdata1 === 32'h0) $display("PASS: x0 is zero");
        else                  $display("FAIL: x0 is zero");

        // Test 4: no write when write enable = 0 
        @(posedge clk); #1;
        rd = 5'd5; wdata = 32'h11111111; we = 0;      // we is 0
        @(posedge clk); #1;
        rs1 = 5'd5; #1;
        if (rdata1 === 32'h0) $display("PASS: no write when we=0");
        else                  $display("FAIL: no write when we=0");

        //  Test 5: reset clears written registers
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;                           // reset applied at this posedge
        rst = 0;
        rs1 = 5'd1; rs2 = 5'd31; #1;
        if (rdata1 === 32'h0 && rdata2 === 32'h0) $display("PASS: reset after writes");
        else                                       $display("FAIL: reset after writes");

        @(posedge clk);
        $finish;
    end

endmodule