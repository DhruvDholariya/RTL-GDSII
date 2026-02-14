// rv32i_cpu.v - Simple FSM-based RISC-V RV32I CPU stub
// Synthesizable, minimal implementation for SoC integration

module rv32i_cpu (
    input  wire        clk,
    input  wire        rst_n,
    
    // Memory interface
    output reg  [31:0] mem_addr,
    output reg  [31:0] mem_wdata,
    output reg         mem_wen,
    output reg         mem_ren,
    input  wire [31:0] mem_rdata,
    input  wire        mem_ready,
    
    // Interrupt
    input  wire        irq,
    
    // Status
    output reg         cpu_halted
);

    // CPU states
    localparam FETCH    = 3'b000;
    localparam DECODE   = 3'b001;
    localparam EXECUTE  = 3'b010;
    localparam MEMORY   = 3'b011;
    localparam WRITEBACK = 3'b100;
    localparam HALT     = 3'b101;
    
    reg [2:0] state, next_state;
    reg [31:0] pc, pc_next;
    reg [31:0] instruction;
    reg [4:0] cycle_count;
    
    // State machine
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= FETCH;
            pc <= 32'h0000_0000;
            cycle_count <= 5'd0;
        end else begin
            state <= next_state;
            pc <= pc_next;
            if (state == FETCH)
                cycle_count <= cycle_count + 1'b1;
        end
    end
    
    // Next state logic
    always @(*) begin
        next_state = state;
        pc_next = pc;
        mem_addr = 32'h0;
        mem_wdata = 32'h0;
        mem_wen = 1'b0;
        mem_ren = 1'b0;
        cpu_halted = 1'b0;
        
        case (state)
            FETCH: begin
                mem_addr = pc;
                mem_ren = 1'b1;
                if (mem_ready) begin
                    next_state = DECODE;
                end
            end
            
            DECODE: begin
                next_state = EXECUTE;
            end
            
            EXECUTE: begin
                next_state = MEMORY;
            end
            
            MEMORY: begin
                next_state = WRITEBACK;
            end
            
            WRITEBACK: begin
                pc_next = pc + 4;
                // Simple halt condition after 16 cycles
                if (cycle_count >= 5'd16) begin
                    next_state = HALT;
                end else begin
                    next_state = FETCH;
                end
            end
            
            HALT: begin
                cpu_halted = 1'b1;
                next_state = HALT;
            end
            
            default: begin
                next_state = FETCH;
            end
        endcase
    end
    
    // Instruction register
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            instruction <= 32'h0000_0013; // NOP (ADDI x0, x0, 0)
        end else if (state == FETCH && mem_ready) begin
            instruction <= mem_rdata;
        end
    end

endmodule
