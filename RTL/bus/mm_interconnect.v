`include "../include/soc_params.vh"

module mm_interconnect(
    input clk,
    input rst,

    input mem_valid,
    output reg mem_ready,
    input [31:0] mem_addr,
    input [31:0] mem_wdata,
    input [3:0]  mem_wstrb,
    output reg [31:0] mem_rdata,

    output uart_tx,
    output irq
);

wire bram_sel  = (mem_addr < `BRAM_SIZE);
wire uart_sel  = (mem_addr >= `UART_BASE)  && (mem_addr < `UART_BASE + 32'h100);
wire accel_sel = (mem_addr >= `ACCEL_BASE) && (mem_addr < `ACCEL_BASE + 32'h100);
wire timer_sel = (mem_addr >= `TIMER_BASE) && (mem_addr < `TIMER_BASE + 32'h100);

// --------------------
// BRAM
// --------------------
wire [31:0] bram_rdata;

bram u_bram (
    .clk(clk),
    .addr(mem_addr[15:2]),
    .we(mem_valid && bram_sel && |mem_wstrb),
    .wdata(mem_wdata),
    .rdata(bram_rdata)
);

// --------------------
// UART
// --------------------
wire [31:0] uart_rdata;

uart u_uart (
    .clk(clk),
    .rst(rst),
    .addr(mem_addr[7:0]),
    .we(mem_valid && uart_sel && |mem_wstrb),
    .wdata(mem_wdata),
    .rdata(uart_rdata),
    .tx(uart_tx)
);

// --------------------
// Accelerator
// --------------------
wire [31:0] accel_rdata;
wire accel_irq;

accelerator u_accel (
    .clk(clk),
    .rst(rst),
    .addr(mem_addr[7:0]),
    .we(mem_valid && accel_sel && |mem_wstrb),
    .wdata(mem_wdata),
    .rdata(accel_rdata),
    .irq(accel_irq)
);

// --------------------
// Timer
// --------------------
wire [31:0] timer_rdata;
wire timer_irq;

timer u_timer (
    .clk(clk),
    .rst(rst),
    .addr(mem_addr[7:0]),
    .we(mem_valid && timer_sel && |mem_wstrb),
    .wdata(mem_wdata),
    .rdata(timer_rdata),
    .irq(timer_irq)
);

assign irq = accel_irq | timer_irq;

always @(posedge clk) begin
    mem_ready <= 1'b0;

    if (mem_valid) begin
        mem_ready <= 1'b1;

        if (bram_sel)
            mem_rdata <= bram_rdata;
        else if (uart_sel)
            mem_rdata <= uart_rdata;
        else if (accel_sel)
            mem_rdata <= accel_rdata;
        else if (timer_sel)
            mem_rdata <= timer_rdata;
        else
            mem_rdata <= 32'h0;
    end
end

endmodule