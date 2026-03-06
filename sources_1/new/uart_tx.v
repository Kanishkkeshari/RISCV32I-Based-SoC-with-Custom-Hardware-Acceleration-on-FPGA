module uart_tx #(
    parameter integer CLK_HZ = 100_000_000,
    parameter integer BAUD   = 115200
)(
    input  wire clk,
    input  wire rst,          // active-high reset

    input  wire start,        // pulse 1 clk to start transmission
    input  wire [7:0] data,   // byte to transmit

    output reg  tx,           // UART TX line
    output reg  busy          // 1 while transmitting
);

    localparam integer CLKS_PER_BIT = CLK_HZ / BAUD;

    reg [31:0] clk_cnt;
    reg [3:0]  bit_idx;
    reg [9:0]  shreg;        // start + 8 data + stop

    initial begin
        tx      = 1'b1;      // idle is HIGH
        busy    = 1'b0;
        clk_cnt = 0;
        bit_idx = 0;
        shreg   = 10'h3FF;
    end

    always @(posedge clk) begin
        if (rst) begin
            tx      <= 1'b1;
            busy    <= 1'b0;
            clk_cnt <= 0;
            bit_idx <= 0;
            shreg   <= 10'h3FF;
        end
        else begin
            if (!busy) begin
                tx <= 1'b1; // idle

                if (start) begin
                    // Frame format: start(0), data[7:0] LSB-first, stop(1)
                    shreg   <= {1'b1, data, 1'b0};
                    busy    <= 1'b1;
                    clk_cnt <= 0;
                    bit_idx <= 0;
                end
            end
            else begin
                // Transmitting
                if (clk_cnt == CLKS_PER_BIT-1) begin
                    clk_cnt <= 0;

                    tx    <= shreg[0];               // output current bit
                    shreg <= {1'b1, shreg[9:1]};     // shift right

                    if (bit_idx == 9) begin
                        busy    <= 1'b0;  // finished 10 bits
                        bit_idx <= 0;
                    end
                    else begin
                        bit_idx <= bit_idx + 1;
                    end
                end
                else begin
                    clk_cnt <= clk_cnt + 1;
                end
            end
        end
    end
endmodule
