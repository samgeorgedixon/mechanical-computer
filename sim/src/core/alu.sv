`include "src/core.svh"

module ALU_4b(

    input clk,
    input r,

    ControlSignals_if.alu cs,

    // Only 4b so 2 passes to complete 8b...
    input logic [3:0] acc_get,
    output logic [3:0] acc_set,

    inout wire [3:0] bus,
    input logic [3:0] ip_get,

    output logic [2:0] flags_out

    );

    /* verilator lint_off UNOPTFLAT */
    logic [3:0] res;
    /* verilator lint_on UNOPTFLAT */
    logic [4:0] res_ext;

    logic int_carry; // Intermediate
    logic int_zero; // Intermediate

    assign acc_set = res;
    assign bus = cs.alu_options[`ALU_INC_IP] ? res : 0;
    
    always_comb begin

        res = 4'd0;
        if (!cs.byte_low_high_e) res_ext = 5'd0;

        /* verilator lint_off CASEINCOMPLETE */
        unique case (cs.alu_options)
            5'd0: res = 4'd0;
            5'd1 << `ALU_ADD: begin
                res_ext = {1'd0, acc_get} + {1'd0, bus} + {4'd0, cs.byte_low_high_e ? int_carry : 1'd0};
                res = res_ext[3:0];
            end
            5'd1 << `ALU_SUB: begin
                res_ext = {1'b0, acc_get} + {1'b0, ~bus} + {4'd0, cs.byte_low_high_e ? int_carry : 1'd1};
                res = res_ext[3:0];
            end
            5'd1 << `ALU_AND: res = acc_get & bus;
            5'd1 << `ALU_XOR: res = acc_get ^ bus;
            5'd1 << `ALU_INC_IP: begin
                res_ext = ip_get + {4'd0, cs.byte_low_high_e ? int_carry : 1'd1}; // 1 first pass then 0: due to !cs.byte_low_high_e
                res = res_ext[3:0];
            end
        endcase

        if (cs.byte_low_high_e == 1'd0) begin
            flags_out[`F_ZERO] = (res == 4'd0);
        end else begin
            flags_out[`F_CARRY] = res_ext[4]; // if sub, represents: 1 -> no borrow, 0 -> borrow

            flags_out[`F_ZERO] = (res == 4'd0) & int_zero;
            flags_out[`F_SIGN] = res[3];
        end

    end

    always_ff @(posedge clk or posedge r) begin
        if (r) begin
            int_carry <= 1'd0;
            int_zero <= 1'd0;
        end
        else if (!cs.byte_low_high_e) begin
            int_carry <= res_ext[4];
            int_zero <= (res == 4'd0);
        end
    end

endmodule
