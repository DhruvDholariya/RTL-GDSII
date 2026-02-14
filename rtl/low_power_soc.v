// low_power_soc.v - Top-level Low-Power SoC integration
// Integrates CPU, memory, UART, and GPIO

module low_power_soc (
    input  wire        clk,
    input  wire        rst_n,
    
    // UART interface
    output wire        uart_tx,
    input  wire        uart_rx,
    
    // GPIO interface
    output wire [7:0]  gpio_out,
    output wire [7:0]  gpio_oe,
    input  wire [7:0]  gpio_in,
    
    // Status
    output wire        cpu_halted
);

    // CPU <-> Memory interface
    wire [31:0] cpu_mem_addr;
    wire [31:0] cpu_mem_wdata;
    wire        cpu_mem_wen;
    wire        cpu_mem_ren;
    wire [31:0] cpu_mem_rdata;
    wire        cpu_mem_ready;
    
    // Peripheral select signals
    wire        sel_mem;
    wire        sel_uart;
    wire        sel_gpio;
    
    // Address decoding
    // 0x0000_0000 - 0x0000_03FF: Memory (1KB)
    // 0x1000_0000 - 0x1000_000F: UART
    // 0x2000_0000 - 0x2000_000F: GPIO
    assign sel_mem  = (cpu_mem_addr[31:10] == 22'h0);
    assign sel_uart = (cpu_mem_addr[31:4] == 28'h1000_000);
    assign sel_gpio = (cpu_mem_addr[31:4] == 28'h2000_000);
    
    // Peripheral read data
    wire [31:0] uart_rdata;
    wire [31:0] gpio_rdata;
    wire [31:0] mem_rdata;
    wire        mem_ready;
    
    // Read data mux
    assign cpu_mem_rdata = sel_mem  ? mem_rdata  :
                          sel_uart ? uart_rdata :
                          sel_gpio ? gpio_rdata :
                          32'h0;
    
    assign cpu_mem_ready = sel_mem ? mem_ready : 1'b1;
    
    // CPU instance
    rv32i_cpu cpu (
        .clk        (clk),
        .rst_n      (rst_n),
        .mem_addr   (cpu_mem_addr),
        .mem_wdata  (cpu_mem_wdata),
        .mem_wen    (cpu_mem_wen),
        .mem_ren    (cpu_mem_ren),
        .mem_rdata  (cpu_mem_rdata),
        .mem_ready  (cpu_mem_ready),
        .irq        (1'b0),
        .cpu_halted (cpu_halted)
    );
    
    // Memory instance
    soc_memory memory (
        .clk   (clk),
        .rst_n (rst_n),
        .addr  (cpu_mem_addr),
        .wdata (cpu_mem_wdata),
        .wen   (cpu_mem_wen & sel_mem),
        .ren   (cpu_mem_ren & sel_mem),
        .rdata (mem_rdata),
        .ready (mem_ready)
    );
    
    // UART instance
    uart uart_inst (
        .clk   (clk),
        .rst_n (rst_n),
        .addr  (cpu_mem_addr[3:0]),
        .wdata (cpu_mem_wdata),
        .wen   (cpu_mem_wen & sel_uart),
        .ren   (cpu_mem_ren & sel_uart),
        .rdata (uart_rdata),
        .tx    (uart_tx),
        .rx    (uart_rx)
    );
    
    // GPIO instance
    gpio gpio_inst (
        .clk      (clk),
        .rst_n    (rst_n),
        .addr     (cpu_mem_addr[3:0]),
        .wdata    (cpu_mem_wdata),
        .wen      (cpu_mem_wen & sel_gpio),
        .ren      (cpu_mem_ren & sel_gpio),
        .rdata    (gpio_rdata),
        .gpio_out (gpio_out),
        .gpio_oe  (gpio_oe),
        .gpio_in  (gpio_in)
    );

endmodule
