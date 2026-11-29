`include "src/core.svh"

`include "src/core/register.sv"

module RegisterUnit #(
    
    parameter INITIAL_STATE = 0

    )(

    input logic clk, r,

    ControlSignals_if.registers cs,

    inout wire [3:0] bus,

    output logic [3:0] acc_out,
    input logic [3:0]  acc_in,
    output logic [3:0] t1_out,

    output logic [7:0] mar_out,

    output logic [3:0] ip_out,
    output logic [7:0] ir_out,

    inout logic [2:0] flags_bus,
    output logic [2:0] flags_out

    );

    logic L = 0;

/* verilator lint_off UNOPTFLAT */
    wire [3:0] acc_bus;
/* verilator lint_on UNOPTFLAT */

    assign bus = cs.acc_boe ? acc_bus : 'z;
    assign acc_bus = cs.acc_bwe ? bus : (cs.acc_awe ? acc_in :'z);

    Register_IOSplit #(8, INITIAL_STATE)                acc     (clk, r, cs.byte_low_high_e, cs.acc_bwe | cs.acc_awe, cs.acc_boe, acc_bus, acc_out); // Accumulator
    Register_IOSplit #(8, INITIAL_STATE)                t1      (clk, r, cs.byte_low_high_e, cs.t1_bwe, cs.t1_boe, bus, t1_out);        // Temporary 1
    Register_ISplit_OFULL_LIBUFF #(8, INITIAL_STATE)    mar     (clk, r, cs.byte_low_high_e, cs.mar_bwe, L, bus, mar_out);              // Memory Address Register
    Register_IOSplit #(8, INITIAL_STATE)                ip      (clk, r, cs.byte_low_high_e, cs.ip_bwe, cs.ip_boe, bus, ip_out);        // Instruction Pointer
    Register_ISplit_OFULL_LIBUFF #(8, INITIAL_STATE)    ir      (clk, r, cs.byte_low_high_e, cs.ir_bwe, L, bus, ir_out);                // Instruction Register
    Register #(3, INITIAL_STATE)                        flags   (clk, r, cs.flags_we, L, flags_bus, flags_out);                          // Flags (0: ZERO, 1: CARRY, 2: SIGN?, 3: OVERFLOW?)

endmodule
