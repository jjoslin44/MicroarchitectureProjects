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

/*--------------------------------------------------------------
    * Project: OoO CPU
    * Module: Rename Unit
    * Author: Jonathan Joslin
    * Created: 2026
    * Rename stage for experimental OoO RISC-V CPU.
    * License: MIT License

    Rename Unit
        -Submodule: 
            - Register Alias Table (RAT)
            - Free List
        -Functionality:
            - Maintains the mapping of architectural registers to physical registers (RAT)
            - Allocates new physical registers for destination registers and updates RAT on instruction dispatch
            - Provides the current physical register mappings for source registers to the decode stage
            - Handles freeing of physical registers when instructions commit
/ ------------------------------------------------------------*/

module rename_unit (
    input logic clk,
    input logic reset_n,

    // Interface connections
    RenameUnitInterface.renameUnit  rename_dispatch_if, // sends/recieves with dispatch
    DecoderInterface.renameUnit     decoder_rename_if   // rename to decoder interface
    FreeListInterface.renameUnit    free_list_rename_if // rename to free list interface
);



    rat_t rat [NUM_A_REGS]; // Register Alias Table

    prn_t rs1_phy_q; // Source register physical mapping 1
    prn_t rs2_phy_q; // Source register physical mapping 2
    prn_t rd_phy_new_q; // Physical Destination register

    // Step 0: take input from decoder and get current RAT mapping
    always_ff @(posedge clk or negedge reset_n) begin : rename
        if (!reset_n)begin
        rs1_phy_q    <= '0;
        rs2_phy_q    <= '0;
        rd_phy_new_q <= '0;
        end else if (rename_if.rename_valid) begin
        rs1_phy_q    <= rat[rename_if.arch_rs1].p_mapping;
        rs2_phy_q    <= rat[rename_if.arch_rs2].p_mapping;
        end
    end

  
    always_ff @(posedge clk or negedge reset_n) begin : rat_update
        if (!reset_n) begin
            // Initialize RAT to map architectural registers to themselves
            for (int i = 0; i < NUM_A_REGS; i++) begin
                rat[i].prn_t <= i; // Initial mapping
                rat[i].valid <= 1'b1; // All entries valid at reset
            end
        end else if (rename_if.rename_valid) begin
            // Update RAT based on rename requests
            for (int i = 0; i < rename_if.num_rename_requests; i++) begin
                rat[rename_if.rename_requests[i].arch_reg] <= rename_if.rename_requests[i].phy_reg;
            end
        end

    end : rat_update

endmodule : rename_unit