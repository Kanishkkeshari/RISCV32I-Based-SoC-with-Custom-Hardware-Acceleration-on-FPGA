`include "../include/soc_params.vh"

module uart(
    input clk,
    input rst,

    input [7:0] addr,
    input we,
    input [31:0] wdata,
    output reg [31:0] rdata,

    output reg tx
);

// ----------------------------
// Parameters
// ----------------------------
localparam CLKS_PER_BIT = `CLK_FREQ / `BAUD_RATE;

// ----------------------------
// Registers
// ----------------------------
reg [15:0] clk_count;
reg [3:0] bit_index;
reg [9:0] tx_shift;
reg busy;

// ----------------------------
// UART TX FSM
// ----------------------------
always @(posedge clk) begin
    if (rst) begin
        tx <= 1'b1; // idle high
        clk_count <= 0;
        bit_index <= 0;
        busy <= 0;
    end else begin

        if (busy) begin
            if (clk_count < CLKS_PER_BIT - 1) begin
                clk_count <= clk_count + 1;
            end else begin
                clk_count <= 0;

                tx <= tx_shift[0];
                tx_shift <= {1'b1, tx_shift[9:1]};
                bit_index <= bit_index + 1;

                if (bit_index == 9) begin
                    busy <= 0;
                    bit_index <= 0;
                end
            end
        end
    end
end

// ----------------------------
// Write Logic (TXDATA)
// ----------------------------
always @(posedge clk) begin
    if (we && addr == 8'h00 && !busy) begin
        // Frame: stop(1) + data + start(0)
        tx_shift <= {1'b1, wdata[7:0], 1'b0};
        busy <= 1;
    end
end

// ----------------------------
// Read Logic (STATUS)
// ----------------------------
always @(*) begin
    case (addr)
        8'h04: rdata = {31'b0, busy};
        default: rdata = 32'b0;
    endcase
end

endmodule