module soc_top(
    input clk,
    input rst
);
    // CPU <-> AXI BRIDGE

    wire [31:0] mem_addr;
    wire [31:0] mem_wdata;
    wire mem_read;
    wire mem_write;
    wire [2:0]  mem_funct3;

    wire [31:0] mem_rdata;
    wire mem_ready;

    // AXI SIGNALS

    wire [31:0] awaddr;
    wire awvalid;
    wire awready;

    wire [31:0] wdata;
    wire [3:0] wstrb;
    wire wvalid;
    wire wready;

    wire [1:0] bresp;
    wire bvalid;
    wire bready;

    wire [31:0] araddr;
    wire arvalid;
    wire arready;

    wire [31:0] rdata;
    wire [1:0] rresp;
    wire rvalid;
    wire rready;

    // RISC-V

    riscv_core_axi cpu (

        .clk(clk),
        .rst(rst),

        .mem_rdata(mem_rdata),
        .mem_ready(mem_ready),

        .mem_addr(mem_addr),
        .mem_wdata(mem_wdata),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_funct3(mem_funct3)
    );

    // CPU → AXI BRIDGE

    cpu_axi_bridge bridge (

        .clk(clk),
        .rst(rst),

        // CPU side
        .mem_addr(mem_addr),
        .mem_wdata(mem_wdata),
        .mem_read(mem_read),
        .mem_write(mem_write),

        .mem_rdata(mem_rdata),
        .mem_ready(mem_ready),

        // AXI write address
        .M_AXI_AWADDR(awaddr),
        .M_AXI_AWVALID(awvalid),
        .M_AXI_AWREADY(awready),

        // AXI write data
        .M_AXI_WDATA(wdata),
        .M_AXI_WSTRB(wstrb),
        .M_AXI_WVALID(wvalid),
        .M_AXI_WREADY(wready),

        // AXI write response
        .M_AXI_BRESP(bresp),
        .M_AXI_BVALID(bvalid),
        .M_AXI_BREADY(bready),

        // AXI read address
        .M_AXI_ARADDR(araddr),
        .M_AXI_ARVALID(arvalid),
        .M_AXI_ARREADY(arready),

        // AXI read data
        .M_AXI_RDATA(rdata),
        .M_AXI_RRESP(rresp),
        .M_AXI_RVALID(rvalid),
        .M_AXI_RREADY(rready)
    );

    // PATTERN CHECKER

    axi4lite_pattern_checker pattern_checker (

        .S_AXI_ACLK(clk),

        // slave is active-low reset
        .S_AXI_ARESETN(~rst),

        // Write address
        .S_AXI_AWADDR(awaddr),
        .S_AXI_AWVALID(awvalid),
        .S_AXI_AWREADY(awready),

        // Write data
        .S_AXI_WDATA(wdata),
        .S_AXI_WSTRB(wstrb),
        .S_AXI_WVALID(wvalid),
        .S_AXI_WREADY(wready),

        // Write response
        .S_AXI_BRESP(bresp),
        .S_AXI_BVALID(bvalid),
        .S_AXI_BREADY(bready),

        // Read address
        .S_AXI_ARADDR(araddr),
        .S_AXI_ARVALID(arvalid),
        .S_AXI_ARREADY(arready),

        // Read data
        .S_AXI_RDATA(rdata),
        .S_AXI_RRESP(rresp),
        .S_AXI_RVALID(rvalid),
        .S_AXI_RREADY(rready)
    );

endmodule