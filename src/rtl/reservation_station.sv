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

// reservatiuon_station.sv
`include "CPU_params.sv"

module reservation_station (
    input logic clk,
    input logic reset_n,

    ReservationStationInterface rs_if
);

    // have two pools of rs_type represented by their ready bit
    logic [NUM_RS_ENTRIES-1:0] rs_available; // Bitmap of available entries (ready to accept new instructions)
    genvar i;
    generate
        for (i = 0; i < NUM_RS_ENTRIES; i++) begin : rs_entry
            // each entry rest to zeroon reset 
            always_ff @(posedge clk or negedge reset_n) begin : rs_entry_update
                if (!reset_n) begin
                    rs_if.rs_entries[i].valid           <= 1'b0; // Invalidate all entries on reset
                    rs_if.rs_entries[i].fu_type         <= 4'b0;
                    rs_if.rs_entries[i].op              <= 5'b0;
                    rs_if.rs_entries[i].src1_phy_addr   <= '0;
                    rs_if.rs_entries[i].src1_ready      <= 1'b0;
                    rs_if.rs_entries[i].src2_phy_addr   <= '0;
                    rs_if.rs_entries[i].src2_ready      <= 1'b0;
                    rs_if.rs_entries[i].dst_phy_addr    <= '0;
                    rs_if.rs_entries[i].rob_id          <= '0;
                    rs_if.rs_entries[i].issued          <= 1'b0;
                end else begin
                // The Reservation Station buffers dispatched instructions,
                // tracks when their operands become available, and schedules
                // ready instructions to the appropriate functional unit.                    

                end
            
        end: rs_entry
    endgenerate


endmodule : reservation_station