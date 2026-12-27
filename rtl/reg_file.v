module reg_file(
    input clk,rst,reg_write,
    input [4:0] rs1,rs2,rd,
    input [31:0] wrData,
    output [31:0] rdData1,rdData2
);

reg [31:0] register [0:31];
integer i;
//Read Port
assign rdData1 = (rs1 == 5'd0) ? 32'd0 : register [rs1]; //x0 must map to 0
assign rdData2 = (rs2 == 5'd0) ? 32'd0 : register [rs2];

//Write Port
always @(posedge clk) begin
    if(rst) begin
        for(i=0 ; i<32 ; i=i+1) begin
            register[i] <= 0;
        end
    end
    else begin
        if(reg_write && rd!=5'b0) // no data for x0
        register[rd] <= wrData;
    end
end

endmodule
