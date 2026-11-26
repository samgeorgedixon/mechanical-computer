
---
## Overview

Proposed here is a proof-of-concept design for a mechanical computer made up of linkages in the basic building block form of 'locks' & 'balances'. The CPU will have a data flow of 2/4 bits but 8 bit words.

---

<div style="page-break-before: always;"></div>

## Contents
---



---

<div style="page-break-before: always;"></div>

## Instruction Set Architecture (ISA)
---

| Index | Instr (4b) | imm (8b) | Notes                                |
| :---: | :--------- | :------- | ------------------------------------ |
|   0   | nop        |          | No Operation (wait till unlocked...) |
|   1   | sav        |          | Save: ACC -> T1                      |
|   2   | res        |          | Restore: ACC <- T1                   |
|   -   |            |          |                                      |
|   3   | ld0        | address  | Load to ACC from MemoryL0 (RAM)      |
|   4   | st0        | address  | Store to MemoryL0 from ACC (RAM)     |
|   5   | ld1        | address  | Load to ACC from MemoryL1 (ROM)      |
|   6   | ld2        | address  | Load to ACC from MemoryL2 (I/O)      |
|   7   | st2        | address  | Store to MemoryL2 from ACC (I/O)     |
|   -   |            |          |                                      |
|   8   | add        | address  | ACC = ACC + Memory[address]          |
|   9   | sub        | address  | ACC = ACC - Memory[address]          |
|  10   | and        | address  | ACC = ACC and Memory[address]        |
|  11   | xor        | address  | ACC = ACC xor Memory[address]        |
|   -   |            |          |                                      |
|  12   | jmp        | address  | Jump to Address                      |
|  13   | bz         | address  | Branch if Zero Flag                  |
|  14   | bc         | address  | Branch if Carry Flag                 |
|  15   | bs         | address  | Branch if Sign Flag                  |
