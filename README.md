# NanoSilicon
**An 8 bit custom CPU designed for ASIC implementation**

NanoSilicon is a custom 8 bit CPU designed and implemented in Verilog HDL. Its processor, JH-8, uses a modular architecture with a dedicate instruction decoder, arithmetic logic unit (ALU), register file, program counter, instruction ROM, data RAM and processor status flags. 

The project explores processor architecture, RTL design, simulation, verification and the ASIC implementation flow using the **Tiny Tapeout GF180MCU platform**. 

Project Status: ASIC implementation and automated verification workflows are operational. FPGA has been tested using the tiny tapeout emulation board and it works.

## Table of contents 
* Overview
* Specifications
* Architecture
* Instruction Set
* RTL Modules
* Simulation and Verification
* ASIC Implementation
* Documentation
* Future Development and Improvement

## Overview 
JH-8 is an 8 bit processor built from individual Verilog modules. 

Its architecture follows a fetch -> decode -> execute cycle:
1. The program counter supplies an address to the instruction ROM.
2. The ROM provides the current instruction and any immediate data.
3. The instruction decoder identifies the operation and generates control signals.
4. The register file supplies the required operands.
5. The ALU performs arithmetic or logical operations when required to do so.
6. The writeback logic chooses the result to store.
7. The processor then updates its flags and program counter.
8. Memory operations access the separate data RAM

The processor also supports conditional branching and a halt instruction. 

## Specification
|Specification|Value|
|---|---|
|Processor|JH-8|
|Architecture|8 bit|
|Architecture type|Harvard|
|Instruction width|8 bits|
|Data width|8 bits|
|Opcode width|4 bits|
|General purpose registers| 4|
|Register width|8 bits|
|Program counter|8 bits|
|Instruction memory|8 x 8 bit ROM|
|Data memory|8 x 8 bit RAM|
|Status flags| zero, carry negative|
|Instruction encoding| variable length|
|ASIC platform| GF180MCU|
|Tiny Tapeout tile configuration| 1 x 1 tile|
|Congifured clock period|70ns|
|Equivalent target frequency| Approximately 14.286MHz|

## Architecture 
The processor consists of the following major components:

* **Control and decoder**: Interprets the instructions and generates processor control signals that are required for execution.
* **Arithmetic Logic Unit (ALU)**: Performs the arithmetic and logical operations, including addition, subtraction and the bitwise operations.
* **Register file**: Contains four general purpose 8 bit registers that are used to store processor operands and results.
* **Program Counter**: Tracks the current instruction addresses and handles sequential execution and jumps.
* **Instruction ROM**: Stores program instructions and immediate values
* **Data RAM**: Provides 8 bytes of data storage for processor operations. 
* **Status flags**: Stores zero, carry and negative results.

## Architecture Diagram

<img width="867" height="667" alt="image" src="https://github.com/user-attachments/assets/4db64396-f09a-43e1-b773-64b804bbe76f" />

This is a small diagram designed to understand the flow of the CPU that I made

## Instruction Encoding 
Each instruction begins with an 8 bit instruction byte:
|Bits|Field|Width|
|---|---|---|
|[7:4]|Opcode| 4 bits|
|[3:2]|Destination Register(D)| 2 bits|
|[1:0]|Source register(S)| 2 bits|

Instructions requiring an immediate value or memory address use an additional byte. 

## Instruction Set 
JH-8 supports 16 opcodes. 
|Opcode|Instruction|length|Description|
|---|---|---|---|
|0X0|NOP|1 byte| no operation|
|0x1|MOV|1 byte| register transfer|
|0x2|LDI|2 byte| load immediate value|
|0x3|ADD| 1 byte| addition|
|0x4|SUB|1 byte| subtraction|
|0x5|AND| 1 byte| bitwise AND|
|0x6|OR| 1 byte| Bitwise OR|
|0x7|XOR| 1 byte| Bitwise XOR|
|0x8|NOT| 1 byte| bitwise inversion|
|0x9|JMP|2 bytes| unconditional jump|
|0xA|JZ|2 bytes| jump if zero|
|0XB|JNZ|2 bytes| jump if not zero|
|0xC|LD|2 bytes| load from RAM|
|0xD|ST|2 bytes| store to RAM|
|0xE|CMP|1 byte| compare registers|
|0XF|HLT|1 byte| halt execution|

For detailed instruction behavior and flag semantics, see the [instruction set documentation](docs/instruction_set.md)

## RTL Modules 
|Module|File|Function|
|---|---|---|
|CPU integration|jh8_cpu.v|Connects processor components and coordinates execution|
|ALU|jh8_alu.v|arithmetic and logical operations|
|Decoder|jh8_decoder.v|instruction decoding and control generation|
|Register file|jh8_registers.v|four general purpose registers|
|Program counter|jh8_pc.v|instruction address tracking|
|ROM|jh8_rom.v|instructino storage|
|RAM|jh8_ram.v|data storage|
|flags|jh8_flags.v|
|top level wrapper |project.v| tiny tapeout interface|

## Simulation and verification
Nano Silicon is tested using the RTL simulation and automated verification workflows. 

### RTL simulation
The integration testbench is located at: 
`sim/tb_jh8_cpu.v `

The simulation uses Icarus Verilog and generates a VCD waveform that can be inspected using GTKWave.

To run the integration simulation from the project root using PowerShell:
```text
$files = Get-ChildItem src -Filter '*.v' |
    Where-Object { $_.Name -notlike '*_backup.v'} |
    ForEach-Object { $_.FullName}

iverilog -g2012 -o sim/nanosilicon_test.vvp $files sim/tb_jh8_cpu.v
vvp sim/nanosilicon_test.vvp
```
Open the waveform:
```text
gtkwave sim/nanosilicon_cpu.vcd
```
The saved GTKWave layout is available at 
sim/nanosilicon.gtkw
### Integration test results 
The recorded CPU integration test demonstrates:
|Signal|Expected result|Recorded result|
|---|---|---|
|R0|42|42|
|R1|42|42|
|RAM[0]|42|42|
|Final PC|8|8|
|HALTED|1|1|

**Integration test result: PASS**
```text
Loading program through Tiny Tapeout inputs...
Program loading completed.
Starting JH-8 execution

Cycle|PC|Halt
1|02|0
2|04|0
3|06|0
4|07|0
5|08|1

R0 = 42
R1 = 42
RAM[0] = 42
Final PC = 8
Halted = 1
```

### Automated GitHub actions
The repository includes the automated workflows for:
|Workflow|Purpose|
|---|---|
|test.yaml|Cocotb-based testing|
|gds.yaml| GF180MCU ASIC implementation, precheck, gate-level test and viewer|
|docs.yaml| documentaion build|
|fpga.yaml| FPGA bitstream generation|

These workflows support the project's simulation, documentation, FPGA, and ASIC development processes.

### FPGA Hardware Validation
NanoSilicon was tested using the Tiny Tapeout FPGA emulation board (board 3). 

The test confirmed that the processor could execute its programmed instructions, advance the program coutner and reach the halt state. 

The 'dump_state()' command was used in the emulatino board's REPL to inspect the processor state during testing.

This provided an additional hardware level validation step alonisde the RTL simulation. 

### FPGA Execution demonstration
NanoSilicon was tested on the Tiny Tapeout FPGA emulation board. These are the following screenshots that were captured during the execution to demonstrate the processor's progression through its program. Each of the screenshot shows the processor at a different program counter value, providing the visual evidence of its operation on the FPGA board. 
1. Program Counter: 0x02
<img width="517" height="445" alt="image" src="https://github.com/user-attachments/assets/91c7f3c1-07cf-4d42-9156-d63bddf3a158" />

2. Program Counter: 0x04
<img width="878" height="745" alt="image" src="https://github.com/user-attachments/assets/82f68c26-0043-49e6-a9a9-1525a349a0d9" />

(0x02 and 0x04 are NOT the same image, they just look similar!)
3. Program Counter: 0x05
<img width="882" height="746" alt="image" src="https://github.com/user-attachments/assets/722b15f7-6905-42b1-9831-3d98cae9a235" />

4. Program Counter: 0x07
<img width="882" height="745" alt="image" src="https://github.com/user-attachments/assets/58e442ce-d5bd-477d-b8be-4ec80375d6cd" />

5. Program Counter: 0x08
<img width="882" height="743" alt="image" src="https://github.com/user-attachments/assets/7065ec02-620b-41e3-b84f-d4ce24fecaa1" />


### FPGA Final State Verification
After executing the test program on the Tiny Tapeout FPGA emulation board, I used the REPL's "dump_state()" command to inspect the board's final state.
The output showed tt.uo_out = 8, which matches the expected final program counter output of the JH-8 processor. This indicates that the processor was successful in progressing through its program and reached its expected final output state. 

**REPL Output**:
<img width="325" height="178" alt="image" src="https://github.com/user-attachments/assets/7eb758ab-48e6-4218-af92-eb5ed64f5b45" />


## ASIC implementation 
NanoSilicon uses the Tiny Tapeout GlobalFoundries GF180MCU design flow. 

The GDS workflow uses:
* Tiny Tapeout GF180MCU template and implementation actions
* GF180MCU D process configuration
* RTL synthesis
* Floorplanning and placement
* Clock tree synthesis
* Global and detailed routing
* Physical verification
* GDS generation

### Physical verification
The recorded physical verification results are: 
|Check|Recorded result|
|---|---|
|Detailed routing | Completed| 
|Detailed routing violations | 0 | 
|Magic DRC | 0 violations|
|LVS| Circuits match uniquely|
|Antenna violations| 0|
|Setup timing violations | 0 | 
|Hold timing violations| 0|

### Timing results 
The latest implementation uses a configured clock period of 70ns, equivalent to approximately 14.286MHz. 

|Timing metric | Result|
|---|---|
|Worst setup slack | Approximately +16.815ns|
|Typical corner setup slack | Approximately +44.088ns |
|Slow corner setup slack | Approximately +17.809ns|
|Fast corner setup slack | approximately +50.815ns|
|Setup violations | 0 |
| Hold violations | 0 | 

The previous 50 ns implementation had negative setup slack. The clock period was relaxed to 70ns to achieve positive setup slack across all reported process corners. 

**Timing status: Setup and hold timing checks passed**
**Verification note**: Magic DRC and LVS passed. KLayout DRC and XOR comparison were disabled in the configuration and were not performed. 

## GDS Layout visualization 
An interactive visualization of the generated GDS layout will be added here. 

<img width="1242" height="636" alt="image" src="https://github.com/user-attachments/assets/2982c47a-724a-4c54-aafc-69098ebe0142" />

you can see the GDS visualizer [here](https://gds-viewer.tinytapeout.com/?pdk=gf180mcuD&model=https%3A%2F%2Fjh-2108.github.io%2FNanoSilicon%2F%2Ftinytapeout.oas)

## Documentation 
Further technical documentation is available in the docs/ directory: 
* CPU architecture
* Instruction set architecture
* project information

## Future development and improvements 
Planned areas of development and small improvements would be in:
* Expanding processor functionality
* Increasing instruction level verification and test coverage
* Improving automated verification
* Further FPGA-based testing
* Exploring additional memory and architecture optimizations.
* Continued ASIC development and physical verification

## LICENSE 
See [LICENSE](LICENSE.md) for more

## Small side notes and extras
JH-8 was named after JH (my name: Jie Hao) and 8: 8 bit. 

**Why I decided to make this**: Well, after Jensen Huang stepped down as CEO, which was a rly big news, I decided to learn more into his life and understand how he created NVIDIA, so I went through his history and learned that he made a chip for a GPU card. I decided that I wanted to create my own CPU, a small one to just try something new!!! 

