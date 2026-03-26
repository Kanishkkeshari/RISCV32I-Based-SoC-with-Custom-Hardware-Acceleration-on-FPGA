`ifndef SOC_PARAMS_VH
`define SOC_PARAMS_VH

// Address Map
`define BRAM_BASE      32'h0000_0000
`define BRAM_SIZE      32'h0001_0000

`define UART_BASE      32'h1000_0000
`define ACCEL_BASE     32'h2000_0000
`define TIMER_BASE     32'h3000_0000

// Clock frequency
`define CLK_FREQ       100_000_000
`define BAUD_RATE      115200

`endif