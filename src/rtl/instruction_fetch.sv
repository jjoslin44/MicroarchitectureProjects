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
module instruction_fetch (
    input logic clk,
    input logic reset_n,
    // Interface to Instruction Memory
    InstructionFetchInterface.instructionFetch instructionFetch_if, // connects to instruction fetch interface
    InstructionMemoryInterface.instructionMemory instructionMemory_if, // connects to instruction memory interface
    FlowControlInterface.instructionFetch flowControl_if // connects to flow control interface
);
    // fetches instructions from instruction memory and sends them to the decode stage
    // For now, we will just fetch instructions sequentially from the instruction memory
    // and resppond to stalls and backpressure from the decode stage
    // TODO: future iterations will include branch prediction whihc is set up here but not implemented in flow control yet

    logic [PROGRAM_COUNTER_WIDTH-1:0]               qPc;                // Program Counter
    logic [PROGRAM_COUNTER_WIDTH-1:0]               pcNext;             // next value of the program counter

    fetchedInstruction_s [IFETCH_QUEUE_SIZE]        fetchedInstructionBuffer; // Struct to hold fetched instruction and PC

    logic [$clog2(FETCH_BUFFER_SIZE)-1:0]           fetchWrPntr;          // Pointer to head of the instruction buffer
    logic [$clog2(FETCH_BUFFER_SIZE)-1:0]           fetchRdPntr;          // Pointer to tail of the instruction buffer


    always_ff @(posedge clk or negedge reset_n) begin: instruction_fetch_update
        if(!reset_n)begin
            for (int i = 0; i < FETCH_BUFFER_SIZE; i++) begin
                fetchedInstructionBuffer[i] <= '0;
            end
            fetchWrPntr <= '0;
            fetchRdPntr <= '0;
            qPc <= '0;
        end
        else begin

            // Instruction Fetch Logic
            if(instructionMemory_if.instructionValid) begin

                fetchedInstructionBuffer[fetchWrPntr] <= {instructionMemory_if.instruction, qPc}; // Store fetched instruction and its PC in the buffer
                fetchWrPntr <= fetchWrPntr + 1; // Update write pointer
                
                // Update PC
                qPc <= pcNext;
            end

            // Update pointers
        end
    end: instruction_fetch_update

    always_comb begin : pc_control
        pcNext = flowControl_if.jmpEn ? flowControl_if.jmpTarget : qPc + 4; // Check for jmp or increment
    end

    always_comb begin : instruction_memry_req
        instructionMemory_if.instructionReq = (!bufferFull); // Request instruction if buffer is not full
        instructionMemory_if.pc = qPc; // Send current PC to instruction memory
    end

    assign instructionFetch_if.Instruction = fetchedInstructionBuffer[fetchRdPntr].instruction; // Send instruction at read pointer to decode stage
    assign instructionFetch_if.pc = fetchedInstructionBuffer[fetchRdPntr].pc;

endmodule: instruction_fetch