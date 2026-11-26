`include "src/core.svh"

`define OPCODE instr[7:4]
`define MEMORY `INSTR_LD0, `INSTR_ST0, `INSTR_LD1, `INSTR_LD2, `INSTR_ST2
`define ALU `INSTR_ADD, `INSTR_SUB, `INSTR_AND, `INSTR_XOR
`define JMPS `INSTR_JMP, `INSTR_BZ, `INSTR_BC, `INSTR_BS

module ControlUnit(

    input logic clk, r,
    
    ControlSignals_if.control cs,

    input logic [7:0] instr,
    input logic [2:0] flags

);

    logic [3:0] microCodeIndex; // Max 16 (Maybe rotating CAM... in with clock mechanisms)
    logic       instrEnd;

    always_comb begin

        // Defaults
        cs.memoryL2_we = 1'd0;
        cs.memoryL2_oe = 1'd0;
        cs.memoryL1_oe = 1'd0;
        cs.memoryL0_we = 1'd0;
        cs.memoryL0_oe = 1'd0;
        cs.byte_low_high_e = 1'd0;

        cs.acc_bwe = 1'd0;
        cs.acc_boe = 1'd0;
        cs.acc_awe = 1'd0;
        cs.mar_bwe = 1'd0;
        cs.ip_bwe = 1'd0;
        cs.ip_boe = 1'd0;
        cs.ir_bwe = 1'd0;

        cs.flags_we = 1'd0;

        cs.alu_options = 5'd0;

        instrEnd = 1'd0;

        // Fetch
            // 0/1: mov ip -> ar
            // 2/3: ld cs (exp1) -> instr
            // 4/5: inc ip
        if (microCodeIndex == 4'd0 || microCodeIndex == 4'd1) begin
            cs.byte_low_high_e = microCodeIndex[0];

            cs.memoryL1_oe = 1'd1; // ROM
            cs.ir_bwe = 1'd1;
        end else if (microCodeIndex == 4'd2 || microCodeIndex == 4'd3) begin // Increments Instruction Pointer (IP) + mar_bwe
            cs.byte_low_high_e = microCodeIndex[0];

            cs.alu_options[`ALU_INC_IP] = 1'd1;
            cs.ip_bwe = 1'd1;
            cs.mar_bwe = 1'd1;
        end else begin
        
        /* verilator lint_off CASEINCOMPLETE */
        unique case (`OPCODE)

            `INSTR_NOP: begin
                unique case (microCodeIndex)
                    4'd4: begin
                        // TODO: WAIT mechanism...

                        instrEnd = 1'd1;
                    end
                endcase
            end

        // Moving
            `INSTR_SAV: begin
                unique case (microCodeIndex)
                    4'd4, 4'd5: begin
                        cs.byte_low_high_e = microCodeIndex[0];

                        cs.acc_boe = 1'd1;
                        cs.t1_bwe = 1'd1;

                        instrEnd = microCodeIndex[0];
                    end
                endcase
            end
            `INSTR_RES: begin
                unique case (microCodeIndex)
                    4'd4, 4'd5: begin
                        cs.byte_low_high_e = microCodeIndex[0];

                        cs.acc_bwe = 1'd1;
                        cs.t1_boe = 1'd1;

                        instrEnd = microCodeIndex[0];
                    end
                endcase
            end

        // Memory
            `MEMORY: begin
                unique case (microCodeIndex)
                    4'd4, 4'd5: begin
                        cs.byte_low_high_e = microCodeIndex[0];

                        cs.memoryL1_oe = 1'd1; // ROM
                        cs.mar_bwe = 1'd1;
                    end
                    4'd6, 4'd7: begin
                        cs.byte_low_high_e = microCodeIndex[0];

                        unique case (`OPCODE)
                            `INSTR_LD0: begin cs.memoryL0_oe = 1'd1; cs.acc_bwe = 1'd1; end // RAM
                            `INSTR_LD1: begin cs.memoryL1_oe = 1'd1; cs.acc_bwe = 1'd1; end // ROM
                            `INSTR_LD2: begin cs.memoryL2_oe = 1'd1; cs.acc_bwe = 1'd1; end // I/O...Display
                            `INSTR_ST0: begin cs.memoryL0_we = 1'd1; cs.acc_boe = 1'd1; end // RAM
                            `INSTR_ST2: begin cs.memoryL2_we = 1'd1; cs.acc_boe = 1'd1; end // I/O...Display
                        endcase
                    end
                    4'd8, 4'd9: begin // Increments Instruction Pointer (IP) + mar_bwe
                        cs.byte_low_high_e = microCodeIndex[0];

                        cs.alu_options[`ALU_INC_IP] = 1'd1;
                        cs.ip_bwe = 1'd1;
                        cs.mar_bwe = 1'd1;

                        instrEnd = microCodeIndex[0];
                    end
                endcase
            end

        // ALU
            `ALU: begin
                unique case (microCodeIndex)
                    4'd4, 4'd5: begin
                        cs.byte_low_high_e = microCodeIndex[0];

                        cs.memoryL1_oe = 1'd1; // ROM
                        cs.mar_bwe = 1'd1;
                    end
                    4'd6, 4'd7: begin // Increments Instruction Pointer (IP) + mar_bwe
                        cs.byte_low_high_e = microCodeIndex[0];

                        cs.alu_options[`ALU_INC_IP] = 1'd1;
                        cs.ip_bwe = 1'd1;
                        cs.mar_bwe = 1'd1;
                    end
                    4'd8, 4'd9: begin
                        cs.byte_low_high_e = microCodeIndex[0];

                        cs.acc_awe = 1'd1;
                        cs.alu_options[(`OPCODE - `INSTR_ADD) + 1] = 1'd1;

                        instrEnd = microCodeIndex[0];
                    end
                endcase
            end

        // JMPS
            `JMPS: begin
                if (`OPCODE == `INSTR_JMP || flags[(`OPCODE == `INSTR_JMP ? 0 : `OPCODE - `INSTR_BZ)]) begin
                    unique case (microCodeIndex)
                        4'd4, 4'd5: begin
                            cs.byte_low_high_e = microCodeIndex[0];

                            cs.memoryL1_oe = 1'd1; // ROM

                            cs.ip_bwe = 1'd1;
                            cs.mar_bwe = 1'd1;

                            instrEnd = microCodeIndex[0];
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
        end
        else if (instrEnd) begin
            microCodeIndex <= 4'd0;
        end
        else begin
            microCodeIndex <= microCodeIndex + 4'd1;
        end
    end

endmodule
