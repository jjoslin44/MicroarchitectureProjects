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

import cpu_param_pkg::*;

// Free List Interface
// Free list is a submodule of the rename unit

interface FreeListInterface;

    logic           allocValid;    // Indicates if allocation can be granted provides back pressure on the core
    prn_t           allocatedReg; // Allocated physical register
    
    prn_t           freeTarget;     // Physical register to be freed
    logic           freeReq;       // Request to free a physical register
    logic           freeAccepted;   // Indicates if free request was accepted provides back pressure on the core  
    logic           allocReq;     // Request to allocate a physical register

    modport freeList (
        input   allocReq,
        input   freeReq,
        input   freeTarget,

        output  freeAccepted,
        output  allocatedReg,
        output  allocValid
    );

    modport renameUnit ( 
        input   allocValid,
        input   allocatedReg,
        input   freeAccepted,

        output  allocReq,
        output  freeReq,
        output  freeTarget
    );

endinterface : FreeListInterface
