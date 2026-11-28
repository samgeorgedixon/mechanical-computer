`ifndef CORE_SVH
`define CORE_SVH

`include "src/indexes.svh"

interface ControlSignals_if;

// Memory
    logic memory_we, memory_oe;
    logic[3:0] memory_layer;    // [0: none, 1: layer0, 2: layer1, 3: layer2]
    logic byte_low_high_e;      // [0: low, 1: high]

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
        output memory_we, memory_oe,
        output memory_layer,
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
        input memory_we, memory_oe,
        input memory_layer,

        input byte_low_high_e
    );

endinterface

`endif
