module pc (
    input clk,
    input rst,
    input stall,

    input branch,
    input jump,
    input [6:0] opcode,
    input [2:0] funct3,
    input [31:0] imm,
    input [31:0] rs1_data,
    input [31:0] rs2_data,

    output reg [31:0] pc
);

reg [31:0] next_pc;


// Sequential
always @(posedge clk or posedge rst) begin

    if (rst)
        pc <= 32'b0;

    else if (stall)
        pc <= pc;              // HOLD PC

    else
        pc <= next_pc;

end


// Combinational
always @(*) begin

    next_pc = pc + 32'd4;

    if (jump) begin

        case(opcode)

            7'b1101111:
                next_pc = pc + imm;                         // JAL

            7'b1100111:
                next_pc = (rs1_data + imm) & 32'hFFFFFFFE;  // JALR

            default:
                next_pc = pc + 32'd4;

        endcase

    end

    else if (branch) begin

        case(funct3)

            3'b000:
                if (rs1_data == rs2_data)
                    next_pc = pc + imm;

            3'b001:
                if (rs1_data != rs2_data)
                    next_pc = pc + imm;

            3'b100:
                if ($signed(rs1_data) < $signed(rs2_data))
                    next_pc = pc + imm;

            3'b101:
                if ($signed(rs1_data) >= $signed(rs2_data))
                    next_pc = pc + imm;

            3'b110:
                if (rs1_data < rs2_data)
                    next_pc = pc + imm;

            3'b111:
                if (rs1_data >= rs2_data)
                    next_pc = pc + imm;

            default:
                next_pc = pc + 32'd4;

        endcase

    end

end

endmodule