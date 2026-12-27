module cpu_axi_bridge #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 32
)(
    input wire clk,
    input wire rst,

    // CPU side
    input  wire [ADDR_WIDTH-1:0] mem_addr,
    input  wire [DATA_WIDTH-1:0] mem_wdata,
    input  wire mem_read,
    input  wire mem_write,

    output wire [DATA_WIDTH-1:0] mem_rdata,
    output wire mem_ready,

    // AXI write address
    output reg [ADDR_WIDTH-1:0] M_AXI_AWADDR,
    output reg M_AXI_AWVALID,
    input  wire M_AXI_AWREADY,

    // AXI write data
    output reg [DATA_WIDTH-1:0] M_AXI_WDATA,
    output reg [DATA_WIDTH/8-1:0] M_AXI_WSTRB,
    output reg M_AXI_WVALID,
    input wire M_AXI_WREADY,

    // AXI write response
    input wire [1:0] M_AXI_BRESP,
    input wire M_AXI_BVALID,
    output reg M_AXI_BREADY,

    // AXI read address
    output reg [ADDR_WIDTH-1:0] M_AXI_ARADDR,
    output reg M_AXI_ARVALID,
    input wire M_AXI_ARREADY,

    // AXI read data
    input wire [DATA_WIDTH-1:0] M_AXI_RDATA,
    input wire [1:0] M_AXI_RRESP,
    input wire M_AXI_RVALID,
    output reg M_AXI_RREADY
);


reg [2:0] state;

reg [ADDR_WIDTH-1:0] addr_reg;
reg [DATA_WIDTH-1:0] data_reg;

// Latched AXI read data
reg [DATA_WIDTH-1:0] read_data_reg;

// CPU READ DATA
assign mem_rdata = read_data_reg;
// Complete the CPU-side request only when the corresponding AXI
// response handshake actually occurs. Merely waiting in WRITE_B is
// not sufficient: BVALID may still be low.
assign mem_ready = ((state == WRITE_B) && M_AXI_BVALID && M_AXI_BREADY) ||
                   (state == READ_DONE);

// FSM states

localparam IDLE     = 3'd0,
           WRITE_AW = 3'd1,
           WRITE_W  = 3'd2,
           WRITE_B  = 3'd3,
           READ_AR  = 3'd4,
           READ_R   = 3'd5,
           READ_DONE = 3'd6;

// Fsm
always @ (posedge clk) begin

    if (rst) begin
            state <= IDLE;

            addr_reg <= 0;
            data_reg <= 0;
            read_data_reg <= 0;

            M_AXI_AWADDR <= 0;
            M_AXI_AWVALID <= 0;

            M_AXI_WDATA <= 0;
            M_AXI_WSTRB <= 4'b1111;
            M_AXI_WVALID <= 0;

            M_AXI_BREADY <= 0;

            M_AXI_ARADDR <= 0;
            M_AXI_ARVALID <= 0;

            M_AXI_RREADY <= 0;
        end

    else begin
        

        case(state) 

        //IDLE
        IDLE: begin
            if(mem_write) begin

                addr_reg <= mem_addr; //put the address to reg
                data_reg <= mem_wdata; // put the data

                M_AXI_AWADDR  <= mem_addr;
                M_AXI_AWVALID <= 1;

                state <= WRITE_AW;
            end

            else if (mem_read) begin
                addr_reg <= mem_addr;

                M_AXI_ARADDR <= mem_addr;
                M_AXI_ARVALID <= 1;

                state <= READ_AR;
            end

        end
        
            // WRITE ADDRESS
            WRITE_AW: begin

                if (M_AXI_AWVALID && M_AXI_AWREADY) begin

                    M_AXI_AWVALID <= 0;

                    M_AXI_WDATA  <= data_reg;
                    M_AXI_WSTRB  <= 4'b1111;
                    M_AXI_WVALID <= 1;

                    state <= WRITE_W;
                end

            end

            // WRITE DATA
            WRITE_W: begin

                if (M_AXI_WVALID && M_AXI_WREADY) begin

                    M_AXI_WVALID <= 0;
                    M_AXI_BREADY <= 1;

                    state <= WRITE_B;
                end

            end

            // WRITE RESPONSE
            WRITE_B: begin

                if (M_AXI_BVALID && M_AXI_BREADY) begin
                    M_AXI_BREADY <= 0;
                 
                    state <= IDLE;
                end
            end

            // READ ADDRESS
            READ_AR: begin

                if (M_AXI_ARVALID && M_AXI_ARREADY) begin

                    M_AXI_ARVALID <= 0;
                    M_AXI_RREADY  <= 1;

                    state <= READ_R;
                end

            end

            // READ DATA
            READ_R: begin
                if (M_AXI_RVALID && M_AXI_RREADY) begin
                    read_data_reg <= M_AXI_RDATA;
                    M_AXI_RREADY  <= 1'b0;
                    state <= READ_DONE;
                end
            end
            // Hold the completed read result for one CPU cycle so that
            // the register file samples the newly latched read_data_reg.
            READ_DONE: begin
                state <= IDLE;
            end

            default: begin
                state <= IDLE;
            end

        endcase
    end
end

endmodule

