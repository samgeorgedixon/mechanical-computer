#include "toolchain.h"

#include "core/inout.h"
#include "core/parse.h"

#include "assemble/assemble.h"

ToolchainResult Assemble(const Args& args) {
    std::vector<std::vector<std::string>> lines = ParseASMFile(args.src);

    if (lines.size() == 0) {
        printf("ASM Error: No lines in src.asm\n");
        return {};
    }

    std::vector<char> binProgram = AssembleLines(lines);
    if (args.binFileSet) { WriteBINFile(binProgram, args.binFile); }
    return { lines, binProgram };
}

ToolchainResult RunToolchain(const Args& args) {
	ToolchainResult result;

    if (args.toolchainType == ToolchainType::ASSEMBLE) {
        result = Assemble(args);
    }

    return result;
}
