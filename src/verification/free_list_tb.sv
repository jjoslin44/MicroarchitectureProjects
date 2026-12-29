module free_list_tb;

    import cpu_param_pkg::*;

    logic clk;
    logic reset_n;
    always #5 clk = ~clk;

    FreeListInterface fl_if();
    free_list dut (
        .clk(clk),
        .reset_n(reset_n),
        .freeList_if(fl_if)
    );

    initial begin
        $dumpfile("free_list_tb.vcd");
        $dumpvars(0, free_list_tb);
        reset_n = '0;
        fl_if.allocReq = '0;
        fl_if.freeReq = '0;
        fl_if.freeTarget = '0;
        clk = '0;
        #20 reset_n = 1'b1;
        #10;
        fl_if.allocReq = 1'b1;
        #200;
        fl_if.allocReq = 1'b0;
        #20;
        fl_if.freeReq = 1'b1;
        fl_if.freeTarget = 4'b0000;
        #10;
        fl_if.freeReq = 1'b0;
        #10;
        fl_if.freeTarget = 4'h0B;
        fl_if.freeReq = 1'b1;
        fl_if.allocReq = 1'b1;
        #10;
        fl_if.freeReq = 1'b0;
        fl_if.allocReq = 1'b0;
        #100;

        $finish;
    end

   
  

endmodule : free_list_tb