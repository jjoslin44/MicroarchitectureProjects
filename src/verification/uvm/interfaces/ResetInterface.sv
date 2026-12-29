import tb_pkg::*;
interface ResetInterface (
    input logic clk
);
    logic reset_n = 0;

    initial begin
        reset(RESET_CYCLES);
    end
    
    task automatic reset(int cycles);
        reset_n = 0;
        repeat (cycles) @(posedge clk);
        @(negedge clk);
        reset_n = 1;
    endtask
    
endinterface

