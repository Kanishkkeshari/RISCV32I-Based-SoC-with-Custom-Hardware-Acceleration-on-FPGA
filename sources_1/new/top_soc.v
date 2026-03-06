module top_soc(
    input  wire CLK100MHZ,
    output wire UART_TXD_IN
);

    // ------------------------------------------------------------------------
    // Clock/Reset
    // ------------------------------------------------------------------------
    wire clk = CLK100MHZ;

    // For now keep reset deasserted (later connect to pushbutton)
    wire rst = 1'b0;

    // ------------------------------------------------------------------------
    // PicoRV32 CPU memory interface
    // ------------------------------------------------------------------------
    wire        mem_valid;
    wire        mem_instr;
    wire        mem_ready;
    wire [31:0] mem_addr;
    wire [31:0] mem_wdata;
    wire [3:0]  mem_wstrb;
    wire [31:0] mem_rdata;

    // ------------------------------------------------------------------------
    // Simple BRAM (64 KB) - placeholder
    // ------------------------------------------------------------------------
    // Address range: 0x0000_0000 - 0x0000_FFFF
    reg [31:0] bram [0:16383];  // 16384 words = 64KB

    wire bram_sel = (mem_addr[31:16] == 16'h0000);

    reg bram_ready;
    reg [31:0] bram_rdata;

    integer i;
    initial begin
        // Initialize memory with NOPs (0x00000013 = ADDI x0,x0,0)
        for (i = 0; i < 16384; i = i + 1)
            bram[i] = 32'h00000013;
    end

    always @(posedge clk) begin
        bram_ready <= 1'b0;

        if (mem_valid && bram_sel) begin
            bram_ready <= 1'b1;

            // Write
            if (mem_wstrb[0]) bram[mem_addr[15:2]][7:0]   <= mem_wdata[7:0];
            if (mem_wstrb[1]) bram[mem_addr[15:2]][15:8]  <= mem_wdata[15:8];
            if (mem_wstrb[2]) bram[mem_addr[15:2]][23:16] <= mem_wdata[23:16];
            if (mem_wstrb[3]) bram[mem_addr[15:2]][31:24] <= mem_wdata[31:24];

            // Read
            bram_rdata <= bram[mem_addr[15:2]];
        end
    end

    // ------------------------------------------------------------------------
    // UART Peripheral (MMIO block) + UART TX Engine
    // ------------------------------------------------------------------------
    // Memory map:
    // 0x1000_0000 : UART TXDATA (write byte)
    // 0x1000_0004 : UART STATUS (bit0 = tx_ready)
    wire mmio_ready;
    wire [31:0] mmio_rdata;

    wire uart_start;
    wire [7:0] uart_data;
    wire uart_busy;

    soc_mmio U_MMIO (
        .clk(clk),
        .rst(rst),

        .mem_valid(mem_valid),
        .mem_instr(mem_instr),
        .mem_ready(mmio_ready),

        .mem_addr(mem_addr),
        .mem_wdata(mem_wdata),
        .mem_wstrb(mem_wstrb),
        .mem_rdata(mmio_rdata),

        .uart_start(uart_start),
        .uart_data(uart_data),
        .uart_busy(uart_busy)
    );

    uart_tx #(
        .CLK_HZ(100_000_000),
        .BAUD(115200)
    ) U_UARTTX (
        .clk(clk),
        .rst(rst),
        .start(uart_start),
        .data(uart_data),
        .tx(UART_TXD_IN),
        .busy(uart_busy)
    );

    // ------------------------------------------------------------------------
    // Merge memory responses (BRAM + MMIO)
    // ------------------------------------------------------------------------
    assign mem_ready = bram_sel ? bram_ready : mmio_ready;
    assign mem_rdata = bram_sel ? bram_rdata : mmio_rdata;

    // ------------------------------------------------------------------------
    // PicoRV32 instantiation
    // ------------------------------------------------------------------------
    // Use minimal configuration for bring-up
    picorv32 #(
        .ENABLE_COUNTERS(1),
        .ENABLE_COUNTERS64(0),
        .ENABLE_REGS_16_31(1),
        .ENABLE_REGS_DUALPORT(1),
        .LATCHED_MEM_RDATA(0),
        .TWO_STAGE_SHIFT(1),
        .BARREL_SHIFTER(0),
        .TWO_CYCLE_COMPARE(0),
        .TWO_CYCLE_ALU(0),
        .COMPRESSED_ISA(0),
        .ENABLE_MUL(0),
        .ENABLE_DIV(0),
        .PROGADDR_RESET(32'h0000_0000)
    ) U_CPU (
        .clk(clk),
        .resetn(~rst),

        .trap(),               // optional debug

        .mem_valid(mem_valid),
        .mem_instr(mem_instr),
        .mem_ready(mem_ready),

        .mem_addr(mem_addr),
        .mem_wdata(mem_wdata),
        .mem_wstrb(mem_wstrb),
        .mem_rdata(mem_rdata),

        // Not used
        .irq(32'b0),
        .eoi(),
        .trace_valid(),
        .trace_data()
    );

endmodule
