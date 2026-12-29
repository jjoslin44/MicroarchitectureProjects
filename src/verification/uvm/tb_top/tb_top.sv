import uvm_pkg::*;
import cpu_param_pkg::*;
import tb_pkg::*;

module tb_top;

    ClkInterface clk_if();
    ResetInterface rst_if(.clk(clk_if.clk));

    `ifdef CORE_BUILD_FREE_LIST_PRESENT__1
        FreeListInterface fl_if();
        free_list dut(
            .clk(clk_if.clk),
            .reset_n(rst_if.reset_n),
            .freeList_if(fl_if)
        );
    `endif // CORE_BUILD_FREE_LIST_PRESENT__1

    initial begin
        uvm_config_db#(virtual ClkInterface)::set(null, "uvm_test_top.*", "clk_vif", clk_if);
        uvm_config_db#(virtual ResetInterface)::set(null, "uvm_test_top.*", "rst_vif", rst_if);

        `ifdef CORE_BUILD_FREE_LIST_PRESENT__1
            uvm_config_db#(virtual FreeListInterface)::set(null, "uvm_test_top.*", "fl_vif", fl_if);
        `endif 
        $dumpfile("tb_top.vcd");
        $dumpvars(0, tb_top);
        run_test();
    end

endmodule
