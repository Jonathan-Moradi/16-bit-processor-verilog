module bus_mux (
    input  wire [127:0] regs_flat, // {R7..R0}
    input  wire [15:0]  din,
    input  wire [15:0]  g,
    input  wire [3:0]   sel,
    output reg  [15:0]  bus
);
    wire [15:0] R0 = regs_flat[ 15:  0];
    wire [15:0] R1 = regs_flat[ 31: 16];
    wire [15:0] R2 = regs_flat[ 47: 32];
    wire [15:0] R3 = regs_flat[ 63: 48];
    wire [15:0] R4 = regs_flat[ 79: 64];
    wire [15:0] R5 = regs_flat[ 95: 80];
    wire [15:0] R6 = regs_flat[111: 96];
    wire [15:0] R7 = regs_flat[127:112];

    always @(*) begin
        case (sel)
            4'd0: bus = R0;
            4'd1: bus = R1;
            4'd2: bus = R2;
            4'd3: bus = R3;
            4'd4: bus = R4;
            4'd5: bus = R5;
            4'd6: bus = R6;
            4'd7: bus = R7;
            4'd8: bus = din;
            4'd9: bus = g;
            default: bus = 16'h0000;
        endcase
    end
endmodule
