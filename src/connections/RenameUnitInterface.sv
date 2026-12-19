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

`include "CPU_params.sv"

// Rename Unit Interface
/*
    The RenameUnitInterface defines the communication between the rename unit and the dispatch stage. 
    It includes signals for source and destination physical register addresses, their validity, 
    and backpressure from dispatch. 

    The rename unit will produce renamed register addresses based on the architectural register inputs 
    from the decoder and the free list's allocation of physical registers.

    Free list is internal to the rename unit and has a dedicated interface defined in "FreeListInterface.sv". 
    The rename unit will interact with the free list to allocate new physical registers for destination 
    operands and to free physical registers when instructions commit.
*/

interface RenameUnitInterface;

    logic           renameReq;      // Signal to indicate a rename request
    logic           renameValid;    // Signal to indicate if the rename request is valid

    prn_t           src1PhyAddr;    // Physical register address for source 1
    logic           src1Ready;      // Indicates if source 1 is ready
    prn_t           src2PhyAddr;    // Physical register address for source 2
    logic           src2Ready;      // Indicates if source 2 is ready
    prn_t           dstPhyAddr;     // Physical register address for destination
    logic           dstValid;       // Indicates if destination register is valid


    modport dispatch (
        input   renameValid,            // indicates rename results are valid for dispatch
        input   dstValid,              // Indicates if destination register is valid
        input   src1PhyAddr,            // Physical register address for source 1
        input   src1Ready,             // Indicates if source 1 is ready
        input   src2PhyAddr,            // Physical register address for source 2
        input   src2Ready,             // Indicates if source 2 is ready
        input   dstPhyAddr,             // Physical register address for destination

        output  dispatchReady,          // backpressure signal from dispatch
    );

    modport rename_unit (
        input  dispatchReady,          // backpressure signal from dispatch

        output src1PhyAddr,            // Physical register address for source 1
        output src1Ready,             // Indicates if source 1 is ready
        output src2PhyAddr,            // Physical register address for source 2
        output src2Ready,             // Indicates if source 2 is ready
        output dstPhyAddr,             // Physical register address for destination
        output dstValid,              // Indicates if destination register is valid
        output renameValid            // indicates rename results are valid for dispatch
    );
endinterface : RenameUnitInterface