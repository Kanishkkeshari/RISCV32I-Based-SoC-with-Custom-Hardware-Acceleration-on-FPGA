module bram(
    input clk,
    input [13:0] addr,
    input we,
    input [31:0] wdata,
    output reg [31:0] rdata
);

reg [31:0] memory [0:16383];

initial begin
    $readmemh("program.hex", memory);
end

always @(posedge clk) begin
    if (we)
        memory[addr] <= wdata;

    rdata <= memory[addr];
end

endmodule