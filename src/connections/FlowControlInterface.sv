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

`include "../rtl/CPU_params.sv"

interface FlowControlInterface;

    logic                               jumpEn;         // Signal to indicate a jump is taken
    logic [PROGRAM_COUNTER_WIDTH-1:0]   jumpTarget;     // Jump target address
    logic                               flush;          // Signal to indicate pipeline flush (e.g., on mispredicted branch)

    logic [PROGRAM_COUNTER_WIDTH-1:0]   pc;             // Program Counter output to instruction fetch unit
    logic                               bufferEmpty;    // Signal to indicate if the instruction buffer is empty (for backpressure)
    

    modport instructionFetch (

        input jumpEn,
        input jumpTarget,
        input flush,

        output pc,
        output bufferEmpty
    );
    
endinterface //FlowControlInterface