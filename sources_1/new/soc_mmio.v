module soc_mmio(
    input  wire        clk,
    input  wire        rst,

    // CPU memory interface
    input  wire        mem_valid,
    input  wire        mem_instr,
    output reg         mem_ready,

    input  wire [31:0] mem_addr,
    input  wire [31:0] mem_wdata,
    input  wire [3:0]  mem_wstrb,
    output reg  [31:0] mem_rdata,

    // UART interface
    output reg         uart_start,
    output reg  [7:0]  uart_data,
    input  wire        uart_busy
);

    // Memory map
    localparam UART_TX_ADDR     = 32'h1000_0000;
    localparam UART_STATUS_ADDR = 32'h1000_0004;

    always @(posedge clk) begin
        if (rst) begin
            mem_ready  <= 1'b0;
            mem_rdata  <= 32'b0;
            uart_start <= 1'b0;
            uart_data  <= 8'b0;
        end else begin
            mem_ready  <= 1'b0;
            uart_start <= 1'b0;

            if (mem_valid && !mem_instr) begin
                // Handle MMIO accesses
                if (mem_addr == UART_TX_ADDR) begin
                    // Write to UART TX register
                    if (|mem_wstrb) begin
                        if (!uart_busy) begin
                            uart_data  <= mem_wdata[7:0];
                            uart_start <= 1'b1;
                        end
                    end
                    mem_ready <= 1'b1;
                    mem_rdata <= 32'b0;
                end
                else if (mem_addr == UART_STATUS_ADDR) begin
                    // Read status: bit0 = !busy
                    mem_ready <= 1'b1;
                    mem_rdata <= {31'b0, ~uart_busy};
                end
            end
        end
    end
endmodule
