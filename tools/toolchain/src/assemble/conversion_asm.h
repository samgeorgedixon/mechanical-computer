#pragma once
#include <string>
#include <vector>

#include "assemble.h"

// Instructions
enum OpCode {
    NOP = 0,
    SAV, RES,
	LD, ST,
	ADD, SUB, AND, XOR,
	JMP, BZ, BC, BS
};
enum ParameterIndex {
	OP = 0,    // Operand: low byte of instruction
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

    { "ld",    { LD,    2, { OP, IMM } } },
    { "st",    { ST,    2, { OP, IMM } } },

    { "add",   { ADD,   2, { OP, IMM } } },
    { "sub",   { SUB,   2, { OP, IMM } } },
    { "and",   { AND,   2, { OP, IMM } } },
    { "xor",   { XOR,   2, { OP, IMM } } },

    { "jmp",   { JMP,   2, { IMM } } },
    { "bz",    { BZ,    2, { IMM } } },
    { "bc",    { BC,    2, { IMM } } },
    { "bs",    { BS,    2, { IMM } } },
};

// Operands
enum MemoryLayer {
	L0 = 0b0001, L1 = 0b0010, L2 = 0b0100
};

inline std::unordered_map<std::string, int> instrParamConv {
    {"l0", L0},
    {"l1", L1},
    {"l2", L2}
};

uint16_t ConvertInstrParam(AssembleState& assembleState, std::string instrParamStr);

int ConvertLineInstruction(AssembleState& assembleState, const std::vector<std::string>& line);
