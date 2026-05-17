module control_unit (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       run,
    input  wire [8:0] ir,

    output reg        ir_load,
    output reg        a_load,
    output reg        g_load,
    output reg [7:0]  r_we,
    output reg [3:0]  bus_sel,
    output reg        alu_sub,
    output reg        done
);
    
   // OP_MV  = 3'b000;
    // OP_MVI = 3'b001;
    // OP_ADD = 3'b010;
    // OP_SUB = 3'b011;

    wire [2:0] op = ir[8:6];
    wire [2:0] rx = ir[5:3];
    wire [2:0] ry = ir[2:0];

    reg [1:0] T;               // 0..3
    reg       done_pulse;       

    // T counter + done register
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            T    <= 2'd0;
            done <= 1'b0;
        end else begin
            // done is a 1-cycle pulse
            done <= done_pulse;
			if (!run || done_pulse) begin
				T <= 2'd0;
			end else begin
				T <= T + 2'd1;
			end

        end
    end

    
    always @(*) begin
        // defaults
        ir_load    = 1'b0;
        a_load     = 1'b0;
        g_load     = 1'b0;
        r_we       = 8'b0;
        bus_sel    = 4'd0;
        alu_sub    = 1'b0;
        done_pulse = 1'b0;

        if (run) begin
            case (T)
                2'd0: begin
                    ir_load = 1'b1;
                end

                2'd1: begin
                    case (op)
                        3'b000: begin
                            // Rx <- [Ry]
                            bus_sel = {1'b0, ry}; 
                            r_we[rx] = 1'b1;
                            done_pulse = 1'b1;
                        end
                        3'b001: begin
                            // Rx <- D  
                            bus_sel = 4'd8; // DIN
                            r_we[rx] = 1'b1;
                            done_pulse = 1'b1;
                        end
                        3'b010, 3'b011: begin
                            // A <- [Rx]
                            bus_sel = {1'b0, rx};
                            a_load  = 1'b1;
                        end
                        default: begin
                            done_pulse = 1'b1; // treat unknown as NOP
                        end
                    endcase
                end

                2'd2: begin
                    if (op == 3'b010 || op == 3'b011) begin
                        // G <- A (+/-) [Ry]
                        bus_sel = {1'b0, ry};
                        alu_sub = (op == 3'b011);
                        g_load  = 1'b1;
                    end else begin
                        done_pulse = 1'b1;
                    end
                end

                2'd3: begin
                    if (op == 3'b010 || op == 3'b011) begin
                        // Rx <- G
                        bus_sel = 4'd9; // G
                        r_we[rx] = 1'b1;
                        done_pulse = 1'b1;
                    end else begin
                        done_pulse = 1'b1;
                    end
                end
            endcase
        end
    end
endmodule
