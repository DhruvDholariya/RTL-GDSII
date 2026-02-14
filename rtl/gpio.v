// gpio.v - Dummy GPIO module
// Synthesizable placeholder for GPIO peripheral

module gpio (
    input  wire        clk,
    input  wire        rst_n,
    
    // Register interface
    input  wire [3:0]  addr,
    input  wire [31:0] wdata,
    input  wire        wen,
    input  wire        ren,
    output reg  [31:0] rdata,
    
    // GPIO pins
    output reg  [7:0]  gpio_out,
    output reg  [7:0]  gpio_oe,   // Output enable
    input  wire [7:0]  gpio_in
);

    // GPIO registers
    reg [31:0] data_out;
    reg [31:0] data_in;
    reg [31:0] direction;  // 1=output, 0=input
    
    // Register addresses
    localparam ADDR_DATA_OUT  = 4'h0;
    localparam ADDR_DATA_IN   = 4'h4;
    localparam ADDR_DIRECTION = 4'h8;
    
    // Register write
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            data_out <= 32'h0;
            direction <= 32'h0;
        end else if (wen) begin
            case (addr)
                ADDR_DATA_OUT:  data_out <= wdata;
                ADDR_DIRECTION: direction <= wdata;
                default: ;
            endcase
        end
    end
    
    // Register read
    always @(*) begin
        rdata = 32'h0;
        if (ren) begin
            case (addr)
                ADDR_DATA_OUT:  rdata = data_out;
                ADDR_DATA_IN:   rdata = data_in;
                ADDR_DIRECTION: rdata = direction;
                default:        rdata = 32'h0;
            endcase
        end
    end
    
    // GPIO input capture
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            data_in <= 32'h0;
        end else begin
            data_in <= {24'h0, gpio_in};
        end
    end
    
    // GPIO output assignment (registered for clean synthesis)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            gpio_out <= 8'h0;
            gpio_oe <= 8'h0;
        end else begin
            gpio_out <= data_out[7:0];
            gpio_oe <= direction[7:0];
        end
    end

endmodule
