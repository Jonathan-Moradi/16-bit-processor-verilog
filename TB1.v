`timescale 1ns/1ps

module proc_top_tb;

    reg        clk;
    reg        rst_n;
    reg        run;
    reg [15:0] din;

    wire       done;
    wire [15:0] bus;
    wire [8:0]  ir;

    // UUT
    proc_top uut (
        .clk(clk),
        .rst_n(rst_n),
        .run(run),
        .din(din),
        .done(done),
        .bus(bus),
        .ir(ir)
    );

    // clock 10ns
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // {op, rx, ry}
    function [8:0] INST;
        input [2:0] op;
        input [2:0] rx;
        input [2:0] ry;
        begin
            INST = {op, rx, ry};
        end
    endfunction

    initial begin
        // init
        rst_n = 0;
        run   = 0;
        din   = 0;

        repeat(3) @(posedge clk);
        rst_n = 1;

        //  MVI R0, 4 
        @(negedge clk);
        din = {7'd0, INST(3'b001, 3'b000, 3'b000)};
        run = 1;

        @(negedge clk);
        din = 16'd4;

        wait(done);
        @(negedge clk);
        run = 0;
        din = 0;
        wait(!done);

        //  MVI R1, 3 
        @(negedge clk);
        din = {7'd0, INST(3'b001, 3'b001, 3'b000)};
        run = 1;

        @(negedge clk);
        din = 16'd3;

        wait(done);
        @(negedge clk);
        run = 0;
        din = 0;
        wait(!done);

        //  SUB R0, R1 
        @(negedge clk);
        din = {7'd0, INST(3'b011, 3'b000, 3'b001)};
        run = 1;

        @(negedge clk);
        din = 0;

        wait(done);
        @(negedge clk);
        run = 0;
        din = 0;
        wait(!done);

        // check R0
        if (uut.rf.R[0] == 16'd7)
            $display("PASS  R0=%0d", uut.rf.R[0]);
        else
            $display("FAIL  R0=%0d (expected 7)", uut.rf.R[0]);

        $stop;
    end

endmodule
