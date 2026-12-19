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

/*
  CPU core design with 
*/

`include "CPU_params.sv"

module CPU_core(
  
    input logic   clk,
    input logic   reset_n,

    // Interface connections
    InstructionMemoryInterface  instructionMemory_if,   // connects to instruction memory interface
    InstructionFetchInterface   instructionFetch_if,    // connects to instruction fetch interface
    DecoderInterface            decoder_if,             // connects to decoder interface
    RenameUnitInterface         renameUnit_if,          // connects to rename unit interface
    FreeListInterface           freeList_if,            // connects to free list interface
    
    FlowControlInterface        flowControl_if,         // connects to flow control interface
    CommonDataBus               cdb_if,                 // connects to common data bus for dispatch
);
    // ----------------------------------------------------------------//
    // Instance declarations
    // ----------------------------------------------------------------//
    // Instruction Fetch Unit
    InstructionFetchUnit instruction_fetch_unit (
        .clk(clk),
        .reset_n(reset_n),
        .instructionMemory_if(instructionMemory_if),
        .instructionFetch_if(instructionFetch_if),
        .flowControl_if(flowControl_if)
    );  

    // Decoder Unit
    Decoder decoder_unit (
        .clk(clk),
        .reset_n(reset_n),
        .instructionFetch_if(instructionFetch_if),
        .decoder_if(decoder_if),
        .renameUnit_if(renameUnit_if),
    );

    // Rename Unit
    rename_unit rename_unit_inst (
        .clk(clk),
        .reset_n(reset_n),
        .rename_dispatch_if(renameUnit_if),
        .decoder_rename_if(decoder_if),
    );

    // Free List
    free_list free_list_inst (
        .clk(clk),
        .reset_n(reset_n),
        .freeList_if(freeList_if)
    );







endmodule : CPU_core