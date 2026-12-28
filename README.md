# RISC-V Processor in Verilog

A 64-bit datapath processor that runs a subset of the RISC-V instruction set, built in Verilog for our Computer Architecture (CA) final project at Habib University. It is developed in three stages, from a single-cycle design to a five-stage pipeline with forwarding and load-use hazard detection. The test program is a bubble sort of seven 32-bit integers.

## Authors

- M. Hassan Shahid
- Saad Malik

**Instructor:** Shehzad Hasan

## Stages

| Folder | Design | Loaded program |
| --- | --- | --- |
| [`task_1`](task_1) | Single-cycle processor | Bubble sort |
| [`task_2`](task_2) | Five-stage pipeline (IF, ID, EX, MEM, WB) with no hazard handling | A single `sw`, with other single-instruction tests commented out |
| [`task_3`](task_3) | Five-stage pipeline with a forwarding unit and a hazard detection unit | Bubble sort with NOPs after each branch |

In task 3, the forwarding unit passes results from the EX/MEM and MEM/WB registers back to the ALU inputs. The hazard detection unit holds the PC and the IF/ID register for one cycle when an instruction needs the result of the load just before it.

Branches resolve in the MEM stage and the pipeline is not flushed, so the task 3 program places three NOPs after every branch. Its assembly source is [`sort_nops.asm`](sort_nops.asm).

## Supported instructions

| Type | Instructions |
| --- | --- |
| R | `add`, `sub`, `and`, `or` |
| I | `addi`, `slli`, `lw` |
| S | `sw` |
| SB | `beq`, `blt`, `bge` |

Registers and the ALU are 64 bits wide. Loads and stores move 32 bits.

## Repository layout

```
sort_nops.asm                    Bubble sort source used in task 3
task_1/
  sources/                       Verilog modules
  simulation/                    Testbench
  single_cycle_bubblesort/       Vivado project
task_2/
  sources/
  simulation/
  pipelined_with_hazards/        Vivado project
task_3/
  sources/
  sim/                           Testbenches
  task 3.xpr                     Vivado project
```

The top-level module is `RISC_V_Processor` in task 1 and `RISC_V_Processor_Pipelined` in tasks 2 and 3.

## Running a simulation

The projects were created with Vivado 2020.1 and target the `xc7a35tcpg236-1` (Artix-7).

1. Open one of the project files in Vivado:
   - `task_1/single_cycle_bubblesort/project_1/project_1.xpr`
   - `task_2/pipelined_with_hazards/pipelined.xpr`
   - `task_3/task 3.xpr`
2. Select **Run Simulation > Run Behavioral Simulation**.
3. Inspect the signals in the waveform window.

| Task | Simulation top | Configured run time |
| --- | --- | --- |
| 1 | `RISC_V_tb` | 7000 ns (the testbench finishes at 5020 ns) |
| 2 | `RISC_V_PIPELINED_tb` | 1000 ns (Vivado default) |
| 3 | `forwarding_tb` | 10000 ns |

### Checking the sort

The array starts at byte address 256 with one element every 4 bytes. `Data_Memory` exposes the seven elements as `w0` to `w6`, which should be in ascending order when the program ends.

| Task | Initial array | Expected result |
| --- | --- | --- |
| 1 | 44, 77, 69, 3, 69, 2, 7 | 2, 3, 7, 44, 69, 69, 77 |
| 3 | 8, 7, 6, 5, 4, 2, 1 | 1, 2, 4, 5, 6, 7, 8 |

The "Final memory state" that the task 1 testbench prints covers addresses 0 to 72, not the array, so it shows zeros. Use `w0` to `w6` instead.

### Changing the program or data

Programs are hard-coded as machine code in the `initial` block of each `Instruction_Memory.v`, and the array is set in `Data_Memory.v`. Task 3's `Instruction_Memory.v` also contains commented-out forwarding and load-use tests.

## Known limitations

- **Unsigned comparisons:** `blt` and `bge` compare operands as unsigned, and `lw` zero-extends, so negative numbers do not sort correctly.
- **Task 2 branches:** the branch decision combines the `Branch` signal from ID with the comparison from EX, which belong to different instructions. Branches are therefore unreliable in this stage.
- **Task 3 control hazards:** there is no flushing, so branches need three NOPs after them.
- **Task 3 load-use stall:** the control signals are not cleared during the stall, because the opcode checks in `control_unit.v` come before the stall check. The dependent instruction passes through once with a stale operand and then again with the correct one.
- **Task 3 register file:** there is no write-back to decode bypass, so an instruction that reads a register written three instructions earlier gets the old value.
