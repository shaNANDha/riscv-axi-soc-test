
# RISC-V AXI SoC Test

A small SoC integration project developed to practise and test my understanding of the AXI4-Lite protocol using Verilog HDL.

The project integrates a RISC-V processor with an AXI4-Lite peripheral through a custom CPU-AXI bridge. A memory-mapped pattern checker is used to test read and write transactions.

## Architecture

```mermaid
flowchart TD
    A["RISC-V CPU"] <--> B["CPU-AXI Bridge"]
    B <--> C["AXI4-Lite Interface"]
    C <--> D["Pattern Checker AXI Slave"]
    D --> E["Pattern Register"]
    D --> F["Data Register"]
    D --> G["Match Register"]
```

## Main Components

- **RISC-V CPU:** Executes instructions and generates memory read/write requests.
- **CPU-AXI Bridge:** Converts CPU memory requests into AXI4-Lite transactions.
- **AXI4-Lite Interface:** Handles read and write communication using the AXI channels.
- **Pattern Checker:** AXI slave peripheral with memory-mapped registers for pattern matching.

## Test Program

The RISC-V program performs the following operations:

1. Loads the value `5` into register x1.
2. Writes x1 to the pattern register.
3. Loads the value `5` into register x2.
4. Writes x2 to the data register.
5. Reads the match register.
6. Stores the result in register x3.

## Technologies Used

- Verilog HDL
- RISC-V (RV32I)
- AMBA AXI4-Lite
- Icarus Verilog
- GTKWave
