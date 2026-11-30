
module register_file_rv32(
    input         clk,       
    input         rst,       
    input         we,        // write enable (reg_write)
    input  [4:0]  rs1,      
    input  [4:0]  rs2,       
    input  [4:0]  rd,        // write address
    input  [31:0] wdata,     // write data
    output [31:0] rdata1,    
    output [31:0] rdata2     
);

    reg [31:0] regs [0:31];
    integer i;
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                regs[i] <= 32'b0;
        end
        else if (we && (rd != 5'd0)) begin   // never write x0
            regs[rd] <= wdata;
        end
    end
    assign rdata1 = (rs1 == 5'd0) ? 32'b0 : regs[rs1];
    assign rdata2 = (rs2 == 5'd0) ? 32'b0 : regs[rs2];

endmodule