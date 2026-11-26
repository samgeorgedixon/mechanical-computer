`ifndef CORE_SVH
`define CORE_SVH

`include "src/indexes.svh"

interface ControlSignals_if;

// Memory
    logic memoryL2_we, memoryL2_oe; // Layer 2 (I/O...Display)
    logic memoryL1_oe;              // Layer 1 (ROM)
    logic memoryL0_we, memoryL0_oe; // Layer 0 (RAM)
    logic byte_low_high_e;          // [0: low, 1: high]

// Bus Write Enables / Output Enables, ALU Write Enable (bwe, boe, awe)
    logic acc_bwe, acc_boe, acc_awe;
    logic t1_bwe, t1_boe;
    logic mar_bwe;
    logic ip_bwe, ip_boe;
    logic ir_bwe;

    logic flags_we;

// ALU
    logic[4:0] alu_options; // [0: nop, 1: add, 2: 2s compliment for sub, 3: and, 4: xor, 5: inc ip]

// Ports
    modport control (
        output memoryL2_we, memoryL2_oe,
        output memoryL1_oe,
        output memoryL0_we, memoryL0_oe,
        output byte_low_high_e,

        output acc_bwe, acc_boe, acc_awe,
        output t1_bwe, t1_boe,

        output mar_bwe,
        output ip_bwe, ip_boe,
        output ir_bwe,

        output flags_we,

        output alu_options
    );

    modport registers (
        input acc_bwe, acc_boe, acc_awe,
        input t1_bwe, t1_boe,
        input mar_bwe,

        input ip_bwe, ip_boe,
        input ir_bwe,

        input flags_we,

        input byte_low_high_e
    );

    modport alu (
        input alu_options,

        input byte_low_high_e
    );

    modport memory (
        input memoryL2_we, memoryL2_oe,
        input memoryL1_oe,
        input memoryL0_we, memoryL0_oe,

        input byte_low_high_e
    );

endinterface

`endif
