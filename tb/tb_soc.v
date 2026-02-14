// tb_soc.v - Testbench for Low-Power SoC
// Simple testbench to verify basic functionality

`timescale 1ns / 1ps

module tb_soc;

    // Clock and reset
    reg clk;
    reg rst_n;
    
    // UART interface
    wire uart_tx;
    reg  uart_rx;
    
    // GPIO interface
    wire [7:0] gpio_out;
    wire [7:0] gpio_oe;
    reg  [7:0] gpio_in;
    
    // Status
    wire cpu_halted;
    
    // Instantiate DUT (Device Under Test)
    low_power_soc dut (
        .clk        (clk),
        .rst_n      (rst_n),
        .uart_tx    (uart_tx),
        .uart_rx    (uart_rx),
        .gpio_out   (gpio_out),
        .gpio_oe    (gpio_oe),
        .gpio_in    (gpio_in),
        .cpu_halted (cpu_halted)
    );
    
    // Clock generation (10ns period = 100MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    // Test stimulus
    initial begin
        // Initialize signals
        rst_n = 0;
        uart_rx = 1'b1;  // UART idle
        gpio_in = 8'h00;
        
        // VCD dump for waveform viewing
        $dumpfile("tb_soc.vcd");
        $dumpvars(0, tb_soc);
        
        // Display header
        $display("========================================");
        $display("Low-Power SoC Testbench");
        $display("========================================");
        $display("Time\t\tReset\tCPU Halted\tGPIO Out");
        $display("----------------------------------------");
        
        // Apply reset
        #20 rst_n = 1;
        $display("%0t ns\tReset released", $time);
        
        // Monitor signals
        repeat (200) begin
            @(posedge clk);
            if ($time % 100 == 0) begin
                $display("%0t ns\t%b\t%b\t\t0x%h", 
                         $time, rst_n, cpu_halted, gpio_out);
            end
        end
        
        // Check if CPU halted
        if (cpu_halted) begin
            $display("\n✓ CPU halted successfully");
        end else begin
            $display("\n✗ CPU did not halt");
        end
        
        // Test GPIO input
        $display("\nTesting GPIO...");
        gpio_in = 8'hAA;
        #50;
        $display("GPIO input set to 0x%h", gpio_in);
        
        // End simulation
        #100;
        $display("\n========================================");
        $display("Simulation Complete");
        $display("========================================");
        $finish;
    end
    
    // Timeout watchdog
    initial begin
        #5000;
        $display("\nERROR: Simulation timeout!");
        $finish;
    end
    
    // Monitor UART TX
    always @(uart_tx) begin
        if ($time > 0) begin
            $display("%0t ns\tUART TX: %b", $time, uart_tx);
        end
    end

endmodule
