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
module free_list (
    input logic     clk,
    input logic     reset_n,

    FreeListInterface.freeList freeList_if // free list view of the interface
);


prn_t free_list [MAX_NUM_FREE_REGS];                        // Free list An array of physical register addresses
logic [1+$clog2(MAX_NUM_FREE_REGS)-1:0] freeListHead;       // Head pointer for free list MSB is wrap bit
logic [1+$clog2(MAX_NUM_FREE_REGS)-1:0] freeListTail;       // Tail pointer for free list
logic                                   allocValid;
logic                                   freeAccepted;
logic                                   empty, full;
logic                                   bypassAlloc;   


always_ff @(posedge clk or negedge reset_n) begin : free_list_ff
    if(!reset_n) begin
        for (int i = NUM_ARCH_REGS; i < NUM_P_REGS; i++) begin
            free_list[i - NUM_ARCH_REGS] <= i;
        end
        freeListHead  <= '0;
        freeListTail  <= '0; // first index a freed reg would write back to is 0
    end
    else begin
        // Forwarding logic to handle simultaneous alloc and free 
        if(bypassAlloc) begin
            freeList_if.allocatedReg <= freeList_if.freeTarget; 
        end
        else begin
            // pop head for requests when alloc is valid
            if(freeList_if.allocReq && !empty) begin
                freeList_if.allocatedReg  <= free_list[freeListHead[3:0]];
                freeListHead              <= freeListHead + 1'b1;
            end
            if(freeAccepted && !full) begin
                free_list[freeListTail[3:0]]   <= freeList_if.freeTarget;
                freeListTail              <= freeListTail + 1'b1;
            end
        end
  end
end : free_list_ff

always_comb begin : internal_signals
    
    empty               = (freeListHead[3:0] == freeListTail[3:0]) & (freeListHead[4] != freeListTail[4]); // if head == tail and wrap bit is different, then empty
    full                = (freeListHead[3:0] == freeListTail[3:0]) & (freeListHead[4] == freeListTail[4]); // if head == tail and wrap bit is the same, then full

    bypassAlloc         = freeList_if.allocReq && freeList_if.freeReq; 

    allocValid          = (!empty | bypassAlloc) & (freeList_if.allocReq);
    freeAccepted        = freeList_if.freeReq; // only accept free if we have space in the free list

end

always_comb begin : interface_connections;
    freeList_if.allocValid = allocValid;
    freeList_if.freeAccepted = freeAccepted; 
end: interface_connections

endmodule : free_list
