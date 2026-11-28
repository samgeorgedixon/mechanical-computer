`ifndef INDEXES_SVH
`define INDEXES_SVH

// Instruction Opcodes
`define INSTR_NOP   0

`define INSTR_SAV   1
`define INSTR_RES   2

`define INSTR_LD    3
`define INSTR_ST    4

`define INSTR_ADD   5
`define INSTR_SUB   6
`define INSTR_AND   7
`define INSTR_XOR   8

`define INSTR_JMP   9
`define INSTR_BZ    10
`define INSTR_BC    11
`define INSTR_BS    12

// ALU Operations
`define ALU_ADD     0
`define ALU_SUB     1
`define ALU_AND     2
`define ALU_XOR     3
`define ALU_INC_IP  4

// Memory Layers
`define MEM_L0      0
`define MEM_L1      1
`define MEM_L2      2

// Flags (flags[index])
`define F_ZERO          0 // Z
`define F_CARRY         1 // C
`define F_SIGN          2 // S

`endif
