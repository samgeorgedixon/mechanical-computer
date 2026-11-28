`include "src/core.svh"

module MemoryLayer #(
    
    parameter ADDRESS_WIDTH = 8,
    parameter INITIAL_STATE = 0,
    parameter LOAD_FILE = ""

    )(

    input logic clk, r,

    logic byte_low_high_e,
    logic we, oe,

    inout wire [3:0] bus,
    input logic [ADDRESS_WIDTH-1:0] addr

    );

    logic [7:0] memory [0:(2**ADDRESS_WIDTH) - 1];

    assign bus = oe ? (!byte_low_high_e ? { memory[addr][3:0] } : memory[addr][7:4]) : 4'd0;

    always @(posedge clk) begin

        if (r && LOAD_FILE == "") begin
            integer i;
            for (i = 0; i < 2**ADDRESS_WIDTH; i = i + 1) begin
                memory[i] = INITIAL_STATE;
            end
        end else if (we) begin
            if (!byte_low_high_e) begin
                memory[addr][3:0] <= bus;
            end else begin
                memory[addr][7:4] <= bus;
            end
        end

    end

    import "DPI-C" function int LoadMemoryFile(input string filePath);
    import "DPI-C" function byte GetMemoryFileByte(input int index);
    import "DPI-C" function void CloseMemoryFile();

    initial begin

        if (LOAD_FILE != "") begin
        
            int size = LoadMemoryFile(LOAD_FILE);

            if (size != 0) begin

                for (int i = 0; (i < size) && (i < 2**ADDRESS_WIDTH); i = i + 1) begin
                    memory[i] = GetMemoryFileByte(i);
                end

            end
            CloseMemoryFile();

            $display("Memory Array:");
            for (int i = 0; i < 2**ADDRESS_WIDTH; i = i + 1) begin
                $display("memory_array[%0d] = %b", i, memory[i]);
            end
        
        end

    end

endmodule

module Memory3L8W #(
    
    parameter INITIAL_STATE = 0,
    parameter ROM_FILE = ""

    )(

    input logic clk, r,

    ControlSignals_if.memory cs,

    inout wire [3:0] bus,
    input logic [7:0] addr

    );

    logic L = 0;

    MemoryLayer #(8, INITIAL_STATE, "") io  (clk, r, cs.byte_low_high_e, cs.memory_we & cs.memory_layer[`MEM_L2], cs.memory_oe & cs.memory_layer[`MEM_L2], bus, addr); // Layer 2 (I/O...Display)
    MemoryLayer #(8, INITIAL_STATE, ROM_FILE) rom (clk, r, cs.byte_low_high_e, L, cs.memory_oe & cs.memory_layer[`MEM_L1], bus, addr);                                 // Layer 1 (ROM)
    MemoryLayer #(8, INITIAL_STATE, "") ram (clk, r, cs.byte_low_high_e, cs.memory_we & cs.memory_layer[`MEM_L0], cs.memory_oe & cs.memory_layer[`MEM_L0], bus, addr); // Layer 0 (RAM)

endmodule
