module accelerator(
    input clk,
    input rst,
    input [7:0] addr,
    input we,
    input [31:0] wdata,
    output reg [31:0] rdata,
    output reg irq
);

reg [63:0] acc;
reg [31:0] sample_count;
reg [31:0] N;
reg busy, done;

always @(posedge clk) begin
    if (rst) begin
        acc <= 0;
        sample_count <= 0;
        busy <= 0;
        done <= 0;
        irq <= 0;
    end else begin
        irq <= 0;

        if (we) begin
            case (addr)
                8'h00: begin
                    if (wdata[0]) begin
                        acc <= 0;
                        sample_count <= 0;
                        busy <= 1;
                        done <= 0;
                    end
                end
                8'h08: begin
                    if (busy) begin
                        acc <= acc + (wdata * wdata);
                        sample_count <= sample_count + 1;
                        if (sample_count + 1 == N) begin
                            busy <= 0;
                            done <= 1;
                            irq <= 1;
                        end
                    end
                end
                8'h10: N <= wdata;
            endcase
        end
    end
end

always @(*) begin
    case (addr)
        8'h04: rdata = {30'b0, busy, done};
        8'h0C: rdata = acc[31:0];
        default: rdata = 32'b0;
    endcase
end

endmodule