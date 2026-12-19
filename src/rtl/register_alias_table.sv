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

// Project:  OoO CPU
// Module:   RAT (Register Alias Table)
// Author:   Jonathan Joslin
// Created:  2026
// Rename stage for experimental OoO RISC-V CPU.
// License: MIT License

// Register Alias Table (RAT) Module
//
// The RAT is responsible for maintaining the mapping between architectural registers and physical registers.
// It also tracks the validity of the mappings to support out-of-order execution and register renaming.
//
// Inputs:
// - clk: Clock signal for synchronizing updates to the RAT.
// - reset_n: Active-low reset signal to initialize the RAT.
//
// Outputs:
// - (To be defined based on how the RAT interfaces with other components, such as the instruction decoder and reservation station)
//
// Functionality:
// - On reset, all entries in the RAT are invalidated.
// - During normal operation, the RAT updates its mappings based on dispatched instructions and commits.
// The RAT provides the physical register mapping for source operands and updates mappings for destination operands.

`include "CPU_params.sv"
module register_alias_table (
    input logic clk,
    input logic reset_n

    RAT_INTERFACE rat_if

);

    // Register Alias Table: maps architectural registers to physical registers and tracks validity
    // Default mapping is 1:1 (arch reg 0,1 ... maps to phys reg 0, 1, ...) and all entries are valid at reset
    ratEntry_t registerAliasTable [NUM_ARCH_REGS]; // Array of RAT entries, indexed by architectural register number
    
    always_ff @(posedge clk or negedge reset_n) begin: rat_update
        if(!reset_n) begin
            for (int i = 0; i < NUM_ARCH_REGS; i++) begin
                registerAliasTable[i].valid <= 1'b1; // All entries valid at reset
                registerAliasTable[i].physRegTag <= i;   // Default mapping (arch reg i maps to phys reg i) 
            end
        end else begin
            // Take in decode architectural source addresses and provide physical register tag if valid
            // If only one source, src2 - srcN is ignored and can be set to 0
            for(int i = 0; i < NUM_DEST_REGS; i++) begin
                if(rat_if.decodeDestReg[i].valid) begin
                    rat_if.
                end
            end            
        end
    end



endmodule: register_alias_table