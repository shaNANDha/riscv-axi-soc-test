module axi4lite_pattern_checker #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 32
)(
    input wire S_AXI_ACLK,
    input wire S_AXI_ARESETN,

    // Write address channel
    input wire [ADDR_WIDTH-1:0] S_AXI_AWADDR,
    input wire S_AXI_AWVALID,
    output wire S_AXI_AWREADY,

    // Write data channel
    input wire [DATA_WIDTH-1:0] S_AXI_WDATA,
    input wire [DATA_WIDTH/8-1:0] S_AXI_WSTRB,
    input wire S_AXI_WVALID,
    output wire S_AXI_WREADY,

    // Write response channel
    output reg [1:0] S_AXI_BRESP,
    output reg S_AXI_BVALID,
    input wire S_AXI_BREADY,

    // Read address channel
    input wire [ADDR_WIDTH-1:0] S_AXI_ARADDR,
    input wire S_AXI_ARVALID,
    output wire S_AXI_ARREADY,

    // Read data channel
    output reg  [DATA_WIDTH-1:0] S_AXI_RDATA,
    output reg  [1:0] S_AXI_RRESP,
    output reg S_AXI_RVALID,
    input wire S_AXI_RREADY  
);

// Registers
reg [2:0] pattern_reg;
reg [2:0] data_reg;

wire match;

assign match = (pattern_reg == data_reg);

// Internal AXI write storage 

reg aw_hold;
reg w_hold;

reg [ADDR_WIDTH-1:0] awaddr_reg;
reg [DATA_WIDTH-1:0] wdata_reg;
reg [DATA_WIDTH/8-1:0] wstrb_reg;

// AXI Ready Signals

assign S_AXI_AWREADY = !aw_hold && !S_AXI_BVALID;
assign S_AXI_WREADY  = !w_hold && !S_AXI_BVALID;
assign S_AXI_ARREADY = !S_AXI_RVALID;

// Main sequential logic 
always @(posedge S_AXI_ACLK) begin

        if (!S_AXI_ARESETN) begin

            pattern_reg <= 3'b000;
            data_reg    <= 3'b000;

            aw_hold     <= 1'b0;
            w_hold      <= 1'b0;

            awaddr_reg  <= 32'b0;
            wdata_reg   <= 32'b0;
            wstrb_reg   <= 4'b0;

            S_AXI_BVALID <= 1'b0;
            S_AXI_BRESP  <= 2'b00;

            S_AXI_RVALID <= 1'b0;
            S_AXI_RRESP  <= 2'b00;
            S_AXI_RDATA  <= 32'b0;

        end

        else begin
            // Capture write address 

        if (S_AXI_AWVALID && S_AXI_AWREADY) begin
            awaddr_reg <= S_AXI_AWADDR;
            aw_hold    <= 1'b1;
        end  

            // Capture write data

        if (S_AXI_WVALID && S_AXI_WREADY) begin
            wdata_reg <= S_AXI_WDATA;
            wstrb_reg <= S_AXI_WSTRB;
            w_hold    <= 1'b1;
        end

        // Perform write when both are available

        if (aw_hold && w_hold && !S_AXI_BVALID) begin

            case (awaddr_reg)

                32'h00000000: begin
                    if (wstrb_reg[0])
                        pattern_reg <= wdata_reg[2:0];
                end

                32'h00000004: begin
                    if (wstrb_reg[0])
                        data_reg <= wdata_reg[2:0];
                end

                default: begin
                    // Invalid write address
                end

            endcase

            aw_hold <= 1'b0;
            w_hold  <= 1'b0;

            S_AXI_BVALID <= 1'b1;
            S_AXI_BRESP  <= 2'b00;   // OKAY
        end

        // Complete write response

        if (S_AXI_BVALID && S_AXI_BREADY) begin
            S_AXI_BVALID <= 1'b0;
        end

        // Read transaction

        if (S_AXI_ARVALID && S_AXI_ARREADY) begin

            case (S_AXI_ARADDR)

                32'h00000000: begin
                    S_AXI_RDATA <= {29'b0, pattern_reg};
                    S_AXI_RRESP <= 2'b00;
                end

                32'h00000004: begin
                    S_AXI_RDATA <= {29'b0, data_reg};
                    S_AXI_RRESP <= 2'b00;
                end

                32'h00000008: begin
                    S_AXI_RDATA <= {31'b0, match};
                    S_AXI_RRESP <= 2'b00;
                end

                default: begin
                    S_AXI_RDATA <= 32'b0;
                    S_AXI_RRESP <= 2'b11;   // DECERR
                end

            endcase

            S_AXI_RVALID <= 1'b1;
        end

        // Complete read response

        if (S_AXI_RVALID && S_AXI_RREADY) begin
            S_AXI_RVALID <= 1'b0;
        end

        end
    end

endmodule