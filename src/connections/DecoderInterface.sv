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
interface DecoderInterface;
    // ----------------------------------------------
    // Signals To Rename Unit
    // ----------------------------------------------
    logic                   decodeValid;    // Signal to indicate decoder has a valid instruction for rename
    logic                   decoderReady;   // Signal to indicate decoder is ready for next instruction
    logic [ARN_WIDTH-1:0]   archRs1;        // Architectural source register 1
    logic [ARN_WIDTH-1:0]   archRs2;        // Architectural source register 2
    logic [ARN_WIDTH-1:0]   archRd;         // Architectural destination

    // ----------------------------------------------
    // signals from rename unit
    // ----------------------------------------------
    logic renameUnitReady; // Signal from rename unit indicating it can accept new decode results

    // ----------------------------------------------
    // MODPORTS
    // ----------------------------------------------
    modport decoder (               // me
        input   renameUnitReady,    // Backpressure signal from rename unit

        output  decodeValid,        // Decoder has valid instruction for rename
        output  archRs1,            // Architectural source register 1
        output  archRs2,            // Architectural source register 2
        output  archRd,             // Architectural destination register
    );

    modport renameUnit (          // who I talk to  
        input decodeValid,        // Decoder has valid instruction for rename
        input archRs1,            // Architectural source register 1
        input archRs2,            // Architectural source register 2
        input archRd,             // Architectural destination register 

        output renameUnitReady    // Backpressure signal to decoder
    );


endinterface : DecoderInterface