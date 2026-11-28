`include "src/core.svh"

`define OPCODE  instr[7:4]
`define OPERAND instr[3:0]

`define MEMORY `INSTR_LD, `INSTR_ST
`define ALU `INSTR_ADD, `INSTR_SUB, `INSTR_AND, `INSTR_XOR
`define JMPS `INSTR_JMP, `INSTR_BZ, `INSTR_BC, `INSTR_BS

module ControlUnit(

    input logic clk, r,
    
    ControlSignals_if.control cs,

    input logic [7:0] instr,
    input logic [2:0] flags

);

    logic [3:0] microCodeIndex; // inc every other clock cycle, so 2 clocks per code : Max 16 (Maybe rotating CAM... in with clock mechanisms)
    logic       instrEnd;

    always_comb begin

        // Defaults
        cs.memory_we = 1'd0;
        cs.memory_oe = 1'd0;
        cs.memory_layer = 4'd0; // [0: none, 1: layer0, 2: layer1, 3: layer2]
 
        cs.acc_bwe = 1'd0;
        cs.acc_boe = 1'd0;
        cs.acc_awe = 1'd0;
        cs.t1_bwe = 1'd0;
        cs.t1_boe = 1'd0;
        cs.mar_bwe = 1'd0;
        cs.ip_bwe = 1'd0;
        cs.ip_boe = 1'd0;
        cs.ir_bwe = 1'd0;

        cs.flags_we = 1'd0;

        cs.alu_options = 5'd0;

        instrEnd = 1'd0;

        // Fetch
            // 0: mov ip -> ar
            // 1: ld cs (exp1) -> instr
            // 2: inc ip
        if (microCodeIndex == 4'd0) begin
            cs.memory_layer[`MEM_L1] = 1'd1; // ROM
            cs.memory_oe = 1'd1;

            cs.ir_bwe = 1'd1;
        end else if (microCodeIndex == 4'd1) begin // Increments Instruction Pointer (IP) + mar_bwe
            cs.flags_we = 1'd1;
            cs.alu_options[`ALU_INC_IP] = 1'd1;
            
            cs.ip_bwe = 1'd1;
            cs.mar_bwe = 1'd1;
        end else begin
        
        /* verilator lint_off CASEINCOMPLETE */
        unique case (`OPCODE)

            `INSTR_NOP: begin
                unique case (microCodeIndex)
                    4'd2: begin
                        // TODO: Keep in mind WAIT mechanism...

                        instrEnd = 1'd1;
                    end
                endcase
            end

        // Moving
            `INSTR_SAV: begin
                unique case (microCodeIndex)
                    4'd2: begin
                        cs.acc_boe = 1'd1;
                        cs.t1_bwe = 1'd1;

                        instrEnd = cs.byte_low_high_e;
                    end
                endcase
            end
            `INSTR_RES: begin
                unique case (microCodeIndex)
                    4'd2: begin
                        cs.acc_bwe = 1'd1;
                        cs.t1_boe = 1'd1;

                        instrEnd = cs.byte_low_high_e;
                    end
                endcase
            end

        // Memory
            `MEMORY: begin
                unique case (microCodeIndex)
                    4'd2: begin
                        cs.memory_layer[`MEM_L1] = 1'd1;  // ROM

                        cs.memory_oe = 1'd1;
                        cs.mar_bwe = 1'd1;
                    end
                    4'd3: begin
                        cs.memory_layer = `OPERAND;
                        
                        unique case (`OPCODE)
                            `INSTR_LD: begin cs.memory_oe = 1'd1; cs.acc_bwe = 1'd1; end // RAM
                            `INSTR_ST: begin cs.memory_we = 1'd1; cs.acc_boe = 1'd1; end // RAM
                        endcase
                    end
                    4'd4: begin // Increments Instruction Pointer (IP) + mar_bwe
                        cs.flags_we = 1'd1;
                        cs.alu_options[`ALU_INC_IP] = 1'd1;
                        
                        cs.ip_bwe = 1'd1;
                        cs.mar_bwe = 1'd1;

                        instrEnd = cs.byte_low_high_e;
                    end
                endcase
            end

        // ALU
            `ALU: begin
                unique case (microCodeIndex)
                    4'd2: begin
                        cs.memory_layer[`MEM_L1] = 1'd1; // ROM
                        cs.memory_oe = 1'd1;

                        cs.mar_bwe = 1'd1;
                    end
                    4'd3: begin
                        cs.memory_layer = `OPERAND;
                        cs.memory_oe = 1'd1;

                        cs.alu_options[`OPCODE - `INSTR_ADD] = 1'd1;
                        cs.acc_awe = 1'd1;
                    end
                    4'd4: begin // Increments Instruction Pointer (IP) + mar_bwe
                        cs.flags_we = 1'd1;
                        cs.alu_options[`ALU_INC_IP] = 1'd1;

                        cs.ip_bwe = 1'd1;
                        cs.mar_bwe = 1'd1;

                        instrEnd = cs.byte_low_high_e;
                    end
                endcase
            end

        // JMPS
            `JMPS: begin
                if (`OPCODE == `INSTR_JMP || flags[(`OPCODE == `INSTR_JMP ? 0 : `OPCODE - `INSTR_BZ)]) begin
                    unique case (microCodeIndex)
                        4'd2: begin
                            cs.memory_layer[`MEM_L1] = 1'd1; // ROM
                            cs.memory_oe = 1'd1;

                            cs.ip_bwe = 1'd1;
                            cs.mar_bwe = 1'd1;

                            instrEnd = cs.byte_low_high_e;
                        end
                    endcase
                end
            end

        endcase
        /* verilator lint_on CASEINCOMPLETE */

        end

    end

    always_ff @(posedge clk or posedge r) begin
        if (r) begin
            microCodeIndex <= 4'd0;
            cs.byte_low_high_e <= 1'd0;
        end
        else if (instrEnd) begin
            microCodeIndex <= 4'd0;
            cs.byte_low_high_e <= 1'd0;
        end
        else if (cs.byte_low_high_e) begin // if high already
            microCodeIndex <= microCodeIndex + 4'd1;
            cs.byte_low_high_e <= 1'd0;
        end
        else if (!cs.byte_low_high_e) begin
            cs.byte_low_high_e <= 1'd1;
        end
    end

endmodule
