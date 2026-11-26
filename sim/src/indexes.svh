`ifndef INDEXES_SVH
`define INDEXES_SVH

// Instruction Opcodes
`define INSTR_NOP   0

`define INSTR_SAV   1
`define INSTR_RES   2

`define INSTR_LD0  3
`define INSTR_ST0  4
`define INSTR_LD1  5
`define INSTR_LD2  6
`define INSTR_ST2  7

`define INSTR_ADD   8
`define INSTR_SUB   9
`define INSTR_AND   10
`define INSTR_XOR   11

`define INSTR_JMP   12
`define INSTR_BZ    13
`define INSTR_BC    14
`define INSTR_BS    15

// ALU Operations
`define ALU_ADD     0
`define ALU_2C_SUB  1
`define ALU_AND     2
`define ALU_XOR     3
`define ALU_INC_IP  4

// Flags (flags[index])
`define F_ZERO          0 // Z
`define F_CARRY         1 // C
`define F_SIGN          2 // S

`endif
