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

module decoder (
  DecoderInterface decoder_if,
  InstructionFetchInterface.decoder instructionFetch_if,
);

  //--------------------------------------------------------------
  // R-Type Instruction Decode
  //--------------------------------------------------------------
    logic [6:0] opcode;
    logic [4:0] rd;
    logic [2:0] funct3;
    logic [4:0] rs1;
    logic [4:0] rs2;
    logic [6:0] funct7;

    // I-Type Instruction Decode
    logic [11:0] imm;

  always_comb begin : deocder_logic
    opcode = decoder_if.instruction[6:0];
    rd     = decoder_if.instruction[11:7];
    funct3 = decoder_if.instruction[14:12];
    rs1    = decoder_if.instruction[19:15];
    rs2    = decoder_if.instruction[24:20];
    funct7 = decoder_if.instruction[31:25];
    imm    = decoder_if.instruction[31:20];

    // Assign decoded fields to the interface
    decoder_if.opcode = opcode;
    decoder_if.rd     = rd;
    decoder_if.funct3 = funct3;
    decoder_if.rs1    = rs1;
    decoder_if.rs2    = rs2;
    decoder_if.funct7 = funct7;
    decoder_if.imm    = imm;
  end : deocder_logic

  assign instructionFetch_if.decoderReady = decoder_if.renameUnitReady; // Backpressure to instruction fetch

endmodule : decoder