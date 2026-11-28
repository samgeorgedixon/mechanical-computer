BIN = ..\bin
BIN_DRIVES = ${BIN}\drives
BIN_SOFTWARE = ${BIN}\software
BIN_TOOLS = ${BIN}\tools

ASM = ${BIN_TOOLS}\toolchain\release-windows\toolchain.exe assemble

## ASM
tester: tests\tester.asm
	${ASM} tests\tester.asm -o ${BIN_SOFTWARE}\tester.bin
