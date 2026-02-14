// soc_memory.v - 256-word synchronous memory
// Synthesizable single-port RAM

module soc_memory (
    input  wire        clk,
    input  wire        rst_n,
    
    // Memory interface
    input  wire [31:0] addr,
    input  wire [31:0] wdata,
    input  wire        wen,
    input  wire        ren,
    output reg  [31:0] rdata,
    output reg         ready
);

    // 256 words x 32 bits = 1KB memory
    reg [31:0] mem [0:255];
    
    // Address decode (word-aligned, lower 8 bits)
    wire [7:0] word_addr = addr[9:2];
    
    // Memory read/write operations
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rdata <= 32'h0;
            ready <= 1'b0;
        end else begin
            ready <= 1'b0;
            
            if (wen) begin
                mem[word_addr] <= wdata;
                ready <= 1'b1;
            end else if (ren) begin
                rdata <= mem[word_addr];
                ready <= 1'b1;
            end
        end
    end
    
    // Initialize memory with simple program (NOP instructions)
    // Using generate block for synthesizable initialization
    genvar i;
    generate
        for (i = 0; i < 256; i = i + 1) begin : mem_init
            initial begin
                mem[i] = 32'h0000_0013; // NOP (ADDI x0, x0, 0)
            end
        end
    endgenerate

endmodule
