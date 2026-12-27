`timescale 1ns/1ps

module soc_tb;
    reg clk = 1'b0;
    reg rst = 1'b1;

    integer aw_count = 0;
    integer w_count  = 0;
    integer b_count  = 0;
    integer ar_count = 0;
    integer r_count  = 0;
    integer errors   = 0;
    integer cycles   = 0;

    soc_top dut (.clk(clk), .rst(rst));

    always #5 clk = ~clk;

    // Count actual AXI channel handshakes, not VALID assertions alone.
    always @(posedge clk) begin
        if (!rst) begin
            if (dut.awvalid && dut.awready) aw_count = aw_count + 1;
            if (dut.wvalid  && dut.wready)  w_count  = w_count  + 1;
            if (dut.bvalid  && dut.bready)  b_count  = b_count  + 1;
            if (dut.arvalid && dut.arready) ar_count = ar_count + 1;
            if (dut.rvalid  && dut.rready)  r_count  = r_count  + 1;
            cycles = cycles + 1;
        end
    end

    initial begin
        $dumpfile("waves/soc.vcd");
        $dumpvars(0, soc_tb);

        repeat (4) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        // Wait for the program's load result, with a hard timeout.
        cycles = 0;
        while ((dut.cpu.rf_inst.register[3] !== 32'd1) && (cycles < 250))
            @(posedge clk);
        @(negedge clk); // allow nonblocking assignments to settle

        $display("\n========== SOC TEST RESULTS ==========");
        $display("x1=%0d x2=%0d x3=%0d",
                 dut.cpu.rf_inst.register[1],
                 dut.cpu.rf_inst.register[2],
                 dut.cpu.rf_inst.register[3]);
        $display("pattern=%0d data=%0d match=%0b",
                 dut.pattern_checker.pattern_reg,
                 dut.pattern_checker.data_reg,
                 dut.pattern_checker.match);
        $display("AXI handshakes: AW=%0d W=%0d B=%0d AR=%0d R=%0d",
                 aw_count, w_count, b_count, ar_count, r_count);

        if (dut.cpu.rf_inst.register[1] !== 32'd5) begin
            $display("FAIL: x1 expected 5"); errors = errors + 1;
        end
        if (dut.cpu.rf_inst.register[2] !== 32'd5) begin
            $display("FAIL: x2 expected 5"); errors = errors + 1;
        end
        if (dut.pattern_checker.pattern_reg !== 3'd5) begin
            $display("FAIL: pattern register expected 5"); errors = errors + 1;
        end
        if (dut.pattern_checker.data_reg !== 3'd5) begin
            $display("FAIL: data register expected 5"); errors = errors + 1;
        end
        if (dut.pattern_checker.match !== 1'b1) begin
            $display("FAIL: comparator expected match=1"); errors = errors + 1;
        end
        if (dut.cpu.rf_inst.register[3] !== 32'd1) begin
            $display("FAIL: x3 expected loaded match value 1"); errors = errors + 1;
        end
        if (aw_count != 2 || w_count != 2 || b_count != 2) begin
            $display("FAIL: expected two completed AXI write transactions"); errors = errors + 1;
        end
        if (ar_count != 1 || r_count != 1) begin
            $display("FAIL: expected one completed AXI read transaction"); errors = errors + 1;
        end

        if (errors == 0)
            $display("PASS: RISC-V CPU -> AXI4-Lite -> pattern checker transaction test");
        else
            $display("FAIL: %0d check(s) failed", errors);
        $display("======================================\n");

        if (errors != 0) $fatal(1, "SoC test failed");
        $finish;
    end

    initial begin
        #10000;
        $fatal(1, "Global simulation timeout");
    end
endmodule
