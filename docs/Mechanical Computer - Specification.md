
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

| Index | instr (4b) | operand (4b) | imm (8b) | Notes                                   |
| :---: | :--------- | :----------- | :------- | --------------------------------------- |
|   0   | nop        | 0            | -        | No Operation (wait till unlocked...)    |
|   1   | sav        | 0            | -        | Save: ACC -> T1                         |
|   2   | res        | 0            | -        | Restore: ACC <- T1                      |
|   -   |            |              |          |                                         |
|   3   | ld         | layer index  | address  | Load to ACC from Memory[layer]          |
|   4   | st         | layer index  | address  | Store to Memory[layer] from ACC         |
|   -   |            |              |          |                                         |
|   5   | add        | layer index  | address  | ACC = ACC +     Memory[layer][address]  |
|   6   | sub        | layer index  | address  | ACC = ACC -      Memory[layer][address] |
|   7   | and        | layer index  | address  | ACC = ACC and Memory[layer][address]    |
|   8   | xor        | layer index  | address  | ACC = ACC xor  Memory[layer][address]   |
|   -   |            |              |          |                                         |
|   9   | jmp        | 0            | address  | Jump to Address                         |
|  10   | bz         | 0            | address  | Branch if Zero Flag                     |
|  11   | bc         | 0            | address  | Branch if Carry Flag                    |
|  12   | bs         | 0            | address  | Branch if Sign Flag                     |

---

<div style="page-break-before: always;"></div>

## Memory Layers
---

| Index             | Access | Address Size      | Role                            |
| ----------------- | ------ | ----------------- | ------------------------------- |
| 2 : 0100          | r w    | 4/8b : 16/256slot | I/O : in/out registers, display |
| 1 : 0010          | r      | 8b : 256slot?     | ROM : loaded program            |
| 0 : 0001 (bottom) | r w    | 8b : 256slot?     | RAM : general purpose           |
