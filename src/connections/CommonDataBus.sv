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

interface CommonDataBus;


    modport Dispatch(
        // TODO: Define signals for dispatch to listen to the CDB for instruction completion and wakeup
    );

    modport reservationStation(
        // TODO: Define signals for reservation station to listen to the CDB for instruction completion and wakeup
    );

    modport ROB (
        // TODO: Define signals for ROB to listen to the CDB for instruction completion and commit
    );

    modport physicalRegisterFile (
        // TODO: Define signals for physical register file to listen to the CDB for register writeback
    );

    modport functionalUnits (
        // TODO: Define signals for functional units to listen to the CDB for instruction completion and wakeup
    );

    endinterface : CommonDataBus