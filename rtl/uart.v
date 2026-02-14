// uart.v - Dummy UART module
// Synthesizable placeholder for UART peripheral

module uart (
    input  wire        clk,
    input  wire        rst_n,
    
    // Register interface
    input  wire [3:0]  addr,
    input  wire [31:0] wdata,
    input  wire        wen,
    input  wire        ren,
    output reg  [31:0] rdata,
    
    // UART pins
    output reg         tx,
    input  wire        rx
);

    // UART registers
    reg [31:0] tx_data;
    reg [31:0] rx_data;
    reg [31:0] status;
    reg [31:0] control;
    
    // Register addresses
    localparam ADDR_TX_DATA  = 4'h0;
    localparam ADDR_RX_DATA  = 4'h4;
    localparam ADDR_STATUS   = 4'h8;
    localparam ADDR_CONTROL  = 4'hC;
    
    // Status bits
    localparam STATUS_TX_READY = 0;
    localparam STATUS_RX_VALID = 1;
    
    // Register write
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tx_data <= 32'h0;
            control <= 32'h0;
            tx <= 1'b1; // Idle high
        end else if (wen) begin
            case (addr)
                ADDR_TX_DATA: tx_data <= wdata;
                ADDR_CONTROL: control <= wdata;
                default: ;
            endcase
        end
    end
    
    // Register read
    always @(*) begin
        rdata = 32'h0;
        if (ren) begin
            case (addr)
                ADDR_TX_DATA: rdata = tx_data;
                ADDR_RX_DATA: rdata = rx_data;
                ADDR_STATUS:  rdata = status;
                ADDR_CONTROL: rdata = control;
                default:      rdata = 32'h0;
            endcase
        end
    end
    
    // Dummy status (always ready)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            status <= 32'h0;
            rx_data <= 32'h0;
        end else begin
            status[STATUS_TX_READY] <= 1'b1;
            status[STATUS_RX_VALID] <= 1'b0;
            rx_data <= {31'h0, rx}; // Simple RX capture
        end
    end

endmodule
