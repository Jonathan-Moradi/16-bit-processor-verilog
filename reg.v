module reg_file8 (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [7:0]  we,        // write enable for registers
    input  wire [15:0] wd,        // write data 
    output wire [127:0] regs_flat 
);
    reg [15:0] R[0:7];
    integer i;

    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i=0; i<8; i=i+1) R[i] <= 16'h0000;
        end else begin
            for (i=0; i<8; i=i+1)
                if (we[i]) R[i] <= wd;
        end
    end

    assign regs_flat = {R[7],R[6],R[5],R[4],R[3],R[2],R[1],R[0]};
endmodule
