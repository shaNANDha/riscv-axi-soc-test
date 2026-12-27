module alu(
    input [31:0] A,
    input [31:0] B,
    input [3:0] alu_control,
    output reg [31:0] result,
    output zero // flag
);



localparam ADD = 4'b0000,SUB = 4'b0001,AND = 4'b0010,OR  = 4'b0011,XOR = 4'b0100,
            SLL = 4'b0101,SRL = 4'b0110,SRA = 4'b0111,SLT = 4'b1000,SLTU= 4'b1001;

always @(*) begin
    case(alu_control)
    ADD: begin
        result = A + B;
        end
    SUB: begin
        result = A - B;
    end
    AND: begin
        result = A & B;
        end
    OR: begin
        result = A | B;
        end
    XOR: begin
        result = A ^ B;
        end
    SLL: begin
        result = A << B[4:0];
        end
    SRL: begin
        result = A >> B[4:0];
        end
    SRA: begin
        result = $signed(A) >>> B[4:0];
        end
    SLT: begin
        result = ($signed(A) < $signed(B)) ? 32'd1 : 32'd0;
        end
    SLTU: begin
        result = (A < B) ? 32'd1 : 32'd0;
    end
    default : result = 32'hxxxxxxxx;
    endcase   
end

assign zero = (result == 32'd0);

endmodule