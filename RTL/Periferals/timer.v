module timer(
    input clk,
    input rst,
    input [7:0] addr,
    input we,
    input [31:0] wdata,
    output reg [31:0] rdata,
    output reg irq
);

reg [31:0] counter;
reg [31:0] period;
reg enable;

always @(posedge clk) begin
    if (rst) begin
        counter <= 0;
        enable <= 0;
        irq <= 0;
    end else begin
        irq <= 0;

        if (enable) begin
            counter <= counter + 1;
            if (counter >= period) begin
                counter <= 0;
                irq <= 1;
            end
        end

        if (we) begin
            case (addr)
                8'h00: period <= wdata;
                8'h04: enable <= wdata[0];
            endcase
        end
    end
end

always @(*) begin
    case (addr)
        8'h00: rdata = period;
        8'h04: rdata = {31'b0, enable};
        default: rdata = 32'b0;
    endcase
end

endmodule