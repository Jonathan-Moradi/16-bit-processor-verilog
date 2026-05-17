module proc_top (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        run,
    input  wire [15:0] din,
    output wire        done,

    // debug (optional)
    output wire [15:0] bus,
    output wire [8:0]  ir
);

    //signals from CU
    wire        ir_load, a_load, g_load, alu_sub;
    wire [7:0]  r_we;
    wire [3:0]  bus_sel;

    // Mux signal
    wire [127:0] regs_flat;
    reg  [8:0]   ir_r;
    reg  [15:0]  A_r, G_r;
    wire [15:0]  alu_out;

    assign ir = ir_r;

    // register portMap
    reg_file8 rf (
        .clk(clk),
        .rst_n(rst_n),
        .we(r_we),
        .wd(bus),         
        .regs_flat(regs_flat)
    );

    // Mux PortMap
    bus_mux bmux (
        .regs_flat(regs_flat),
        .din(din),
        .g(G_r),
        .sel(bus_sel),
        .bus(bus)
    );

    // ALU PortMap
    alu_addsub alu (
        .a(A_r),
        .b(bus),
        .sub(alu_sub),
        .y(alu_out)
    );

    // Ir Logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) ir_r <= 9'b0;
        else if (ir_load) ir_r <= din[8:0];
    end

    //A rergister Lgic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) A_r <= 16'h0000;
        else if (a_load) A_r <= bus;
    end

    // G register Logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) G_r <= 16'h0000;
        else if (g_load) G_r <= alu_out;
    end

    // Cu PortMap
    control_unit cu (
        .clk(clk),
        .rst_n(rst_n),
        .run(run),
        .ir(ir),
        .ir_load(ir_load),
        .a_load(a_load),
        .g_load(g_load),
        .r_we(r_we),
        .bus_sel(bus_sel),
        .alu_sub(alu_sub),
        .done(done)
    );

endmodule
