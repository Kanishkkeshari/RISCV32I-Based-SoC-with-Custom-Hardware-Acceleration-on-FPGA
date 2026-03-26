`include "../include/soc_params.vh"

module soc_top(
    input clk,
    input rst,
    output uart_tx
);

wire mem_valid;
wire mem_ready;
wire [31:0] mem_addr;
wire [31:0] mem_wdata;
wire [3:0]  mem_wstrb;
wire [31:0] mem_rdata;

wire irq;

// --------------------
// CPU
// --------------------
picorv32 #(
    .ENABLE_IRQ(1),
    .ENABLE_COUNTERS(1),
    .ENABLE_MUL(1),
    .ENABLE_DIV(1)
) cpu (
    .clk(clk),
    .resetn(~rst),
    .mem_valid(mem_valid),
    .mem_ready(mem_ready),
    .mem_addr(mem_addr),
    .mem_wdata(mem_wdata),
    .mem_wstrb(mem_wstrb),
    .mem_rdata(mem_rdata),
    .irq(irq)
);

// --------------------
// Interconnect
// --------------------
mm_interconnect bus (
    .clk(clk),
    .rst(rst),

    .mem_valid(mem_valid),
    .mem_ready(mem_ready),
    .mem_addr(mem_addr),
    .mem_wdata(mem_wdata),
    .mem_wstrb(mem_wstrb),
    .mem_rdata(mem_rdata),

    .uart_tx(uart_tx),
    .irq(irq)
);

endmodule