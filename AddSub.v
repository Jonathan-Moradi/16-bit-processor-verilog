module alu_addsub (
    input  wire [15:0] a,
    input  wire [15:0] b,
    input  wire   sub,   
    output wire [15:0] y
);
    assign y = sub ? (a - b) : (a + b);
endmodule
