/*
 * MIT License
 *
 * Copyright (c) 2026 Jonathan Joslin
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in all
 * copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 */

// CPU_param_pkg.sv

package cpu_param_pkg;

    // CPU Parameters and ISA Definitions

    parameter int NUM_ARCH_REGS     = 32; // Number of Architectural Registers
    parameter int ROB_SIZE          = 16; // Reorder Buffer Size
    parameter int INSTRUCTION_WIDTH = 32; // Instruction Width in bits
    parameter int ADDR_WIDTH        = 32; // Address Width in bits


    //----------------------------------------------
    // Derived Parameters
    //----------------------------------------------
    parameter int NUM_P_REGS = NUM_ARCH_REGS + ROB_SIZE;// Number of Physical Registers
    parameter int MAX_NUM_FREE_REGS = ROB_SIZE;         // Maximum number of free registers in the free list (initially all physical registers except architectural ones are free)
    parameter int PRN_WIDTH  = $clog2(NUM_P_REGS);      // Physical Register Number Width
    parameter int ARN_WIDTH  = $clog2(NUM_ARCH_REGS);   // Architectural Register Number
    parameter int ROB_IDX_WIDTH = $clog2(ROB_SIZE);     // Reorder Buffer Index Width

    parameter int PROGRAM_COUNTER_WIDTH = ADDR_WIDTH;   // Program Counter Width matches address width


    //----------------------------------------------
    // RISC-V ISA Parameters
    //----------------------------------------------
    parameter int RV32I_OPCODE_WIDTH = 7;
    parameter int RV32I_FUNCT3_WIDTH = 3;
    parameter int RV32I_FUNCT7_WIDTH = 7;
    parameter int RV32I_RD_WIDTH     = 5;
    parameter int RV32I_RS1_WIDTH    = 5;
    parameter int RV32I_RS2_WIDTH    = 5;
    parameter int RV32I_IMM_WIDTH    = 12;

    //--------------------------------------
    // opcode definitions
    //--------------------------------------
    `define OPCODE_R_TYPE 7'b0110011
    `define OPCODE_I_TYPE 7'b0010011
    `define OPCODE_S_TYPE 7'b0100011
    `define OPCODE_B_TYPE 7'b1100011
    `define OPCODE_U_TYPE 7'b0110111
    `define OPCODE_J_TYPE 7'b1101111

    //--------------------------------------
    // funct3 definitions
    //--------------------------------------
    `define FUNCT3_ADD_SUB 3'b000
    `define FUNCT3_SLL     3'b001
    `define FUNCT3_SLT     3'b010
    `define FUNCT3_SLTU    3'b011
    `define FUNCT3_XOR     3'b100
    `define FUNCT3_SRL_SRA 3'b101
    `define FUNCT3_OR      3'b110
    `define FUNCT3_AND     3'b111

    //--------------------------------------
    // funct7 definitions
    //--------------------------------------
    `define FUNCT7_ADD 7'b0000000
    `define FUNCT7_SUB 7'b0100000
    `define FUNCT7_SRL 7'b0000000
    `define FUNCT7_SRA 7'b0100000

    // ------------------------------------------------
    // Instruction Fetch Parameters
    // ------------------------------------------------
    parameter int FETCH_BUFFER_SIZE = 4; // Size of the instruction fetch queue

    typedef struct packed {
        logic [INSTRUCTION_WIDTH-1:0] instruction;
        logic [PROGRAM_COUNTER_WIDTH-1:0] pc;
    } fetchedInstruction_s;
    //----------------------------------------------
    // Rename_unit Parameters
    //----------------------------------------------
    typedef logic [PRN_WIDTH-1:0] prn_t; // Physical Register number type
    typedef logic [ARN_WIDTH-1:0] arn_t; // Architectural Register Number type
    typedef logic [ROB_IDX_WIDTH-1:0] rob_idx_t; // Reorder Buffer Index type

    // Register Alias Table Entry
    typedef struct packed {
    prn_t prn;    // Physical register mapping
    logic valid;  // Valid bit
    } ratEntry_t;        



    //-----------------------------------------------
    // Reservation Station Parameters
    //-----------------------------------------------

    typedef struct packed {
    logic       valid;
    logic [3:0] fu_type; // Functional Unit Type (e.g., ALU, Load/Store, Branch)
    logic [4:0] op;
    prn_t       src1_phy_addr;
    logic       src1_ready;
    prn_t       src2_phy_addr;
    logic       src2_ready;
    prn_t       dst_phy_addr;
    rob_idx_t   rob_id;
    logic       issued;
    } rs_entry_t; // Reservation Station Entry Type

    parameter int RS_SIZE = 16; // Reservation Station Size

endpackage : cpu_param_pkg