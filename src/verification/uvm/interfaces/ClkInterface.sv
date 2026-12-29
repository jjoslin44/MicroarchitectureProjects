import tb_pkg::*;
interface ClkInterface;
    logic clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;
endinterface