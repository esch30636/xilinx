// *************************************************************************************
// Project Name    : bram_sdp
// Description     : Simple dual-port BRAM (Xilinx Vivado inference template)
//                   Port A write-only, Port B read-only, independent clocks
//                   Depth: 16384, Width: 8 bits
//
//   Board deployment: replace this module with blk_mem_gen_0 IP:
//     Memory Type   = Simple Dual Port RAM
//     Port A        = Write First, 8-bit width, 16384 depth
//     Port B        = Read Only,  8-bit width, 16384 depth
//     Clocks        = Independent (no common clock)
//     Primitives    = Block RAM
//     Output Reg    = Port B: enable primitive output register
//
// Create Time     : 2024/06/12
// *************************************************************************************
`timescale 1ns/1ps

module bram_sdp
#(
    parameter DEPTH = 16384,
    parameter WIDTH = 8,
    parameter ADDR_WIDTH = 14
)
(
    // Port A — write port
    input   wire                    clka,
    input   wire                    wea,
    input   wire [ADDR_WIDTH-1:0]   addra,
    input   wire [WIDTH-1:0]        dina,

    // Port B — read port
    input   wire                    clkb,
    input   wire [ADDR_WIDTH-1:0]   addrb,
    output  reg  [WIDTH-1:0]        doutb
);

    // ============================================
    // Memory array — (* ram_style = "block" *) forces BRAM inference
    // No reset on the memory array (BRAM requirement)
    // ============================================
    (* ram_style = "block" *) reg [WIDTH-1:0] mem [0:DEPTH-1];

    // ============================================
    // Port A: write (clka domain)
    // Pure synchronous write — no reset, no enable
    // This is the Xilinx-recommended BRAM write pattern
    // ============================================
    always @(posedge clka) begin
        if (wea)
            mem[addra] <= dina;
    end

    // ============================================
    // Port B: read (clkb domain)
    // Pure synchronous read with 1-cycle latency
    // Output register infers BRAM primitive output FF
    // ============================================
    always @(posedge clkb) begin
        doutb <= mem[addrb];
    end

endmodule
