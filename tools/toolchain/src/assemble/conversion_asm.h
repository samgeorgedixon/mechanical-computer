#pragma once
#include <string>
#include <vector>

#include "assemble.h"

// Instructions
enum OpCode {
    NOP = 0,
    SAV, RES,
	LD0, ST0, LD1, LD2, ST2,
	ADD, SUB, AND, XOR,
	JMP, BZ, BC, BS
};
enum ParameterIndex {
	OP0 = 0,    // Operand 0: low byte of instruction
	IMM         // Immediate: next byte after (if needed)
};

struct Instruction {
    int index;
    int byteSize;
    std::vector<ParameterIndex> parameters;
};

inline std::unordered_map<std::string, Instruction> instructions {
    { "nop",   { NOP,   1, {} } },
    { "sav",   { SAV,   1, {} } },
    { "res",   { RES,   1, {} } },

    { "ld0",   { LD0,   2, { IMM } } },
    { "st0",   { ST0,   2, { IMM } } },
    { "ld1",   { LD1,   2, { IMM } } },
    { "ld2",   { LD2,   2, { IMM } } },
    { "st2",   { ST2,   2, { IMM } } },

    { "add",   { ADD,   2, { IMM } } },
    { "sub",   { SUB,   2, { IMM } } },
    { "and",   { AND,   2, { IMM } } },
    { "xor",   { XOR,   2, { IMM } } },

    { "jmp",   { JMP,   2, { IMM } } },
    { "bz",    { BZ,    2, { IMM } } },
    { "bc",    { BC,    2, { IMM } } },
    { "bs",    { BS,    2, { IMM } } },
};

// Operands (Nothing Yet...)
enum Register {
    ZERO = 0
};

inline std::unordered_map<std::string, int> instrParamConv {
    {"z", ZERO},
};

uint16_t ConvertInstrParam(AssembleState& assembleState, std::string instrParamStr);

int ConvertLineInstruction(AssembleState& assembleState, const std::vector<std::string>& line);
