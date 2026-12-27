module control_unit(
    input [6:0] opcode,
    input [2:0] funct3,
    input [6:0] funct7,
    output reg reg_write,
    output reg alu_src,
    output reg mem_read,
    output reg mem_write,
    output reg mem_to_reg,
    output reg branch,
    output reg jump,
    output reg [3:0] alu_control
);

localparam ADD = 4'b0000,SUB = 4'b0001,AND = 4'b0010,OR  = 4'b0011,XOR = 4'b0100,
            SLL = 4'b0101,SRL = 4'b0110,SRA = 4'b0111,SLT = 4'b1000,SLTU= 4'b1001;

always @(*) begin
    reg_write   = 0;
    alu_src     = 0;
    mem_read    = 0;
    mem_write   = 0;
    mem_to_reg  = 0;
    branch      = 0;
    jump        = 0;
    alu_control = ADD;
    
    case(opcode)
    //R - type
    7'b0110011: begin
        reg_write   = 1;
        alu_src     = 0;
        mem_read    = 0;
        mem_write   = 0;
        mem_to_reg  = 0;
        branch      = 0;
        jump        = 0;

        case(funct3)

        3'b000:begin
            if(funct7 == 7'b0000000) alu_control = ADD;
            else if(funct7 == 7'b0100000) alu_control = SUB;
        end
        3'b001: alu_control = SLL;
        3'b010: alu_control = SLT;
        3'b011: alu_control = SLTU;
        3'b100: alu_control = XOR;
        3'b101: begin
            if(funct7 == 7'b0000000) alu_control = SRL;
            else if(funct7 == 7'b0100000) alu_control = SRA;
        end
        3'b110: alu_control = OR;
        3'b111: alu_control = AND;

        endcase
    end

    //I - type Arithmetic
    7'b0010011: begin
        reg_write   = 1;
        alu_src     = 1; // operand B comes from the immediate
        mem_read    = 0;
        mem_write   = 0;
        mem_to_reg  = 0;
        branch      = 0;
        jump        = 0;
        
        case(funct3)

        3'b000: alu_control = ADD; //addi
        3'b001: begin
            if(funct7 == 7'b0000000) alu_control = SLL; //slli
        end
        3'b010: alu_control = SLT; //slti
        3'b011: alu_control = SLTU; //sltiu
        3'b100: alu_control = XOR; //xori
        3'b101: begin
            if(funct7 == 7'b0000000) alu_control = SRL; //srli
            else if(funct7 == 7'b0100000) alu_control = SRA; //srai
        end
        3'b110: alu_control = OR; //ori
        3'b111: alu_control = AND; //andi

        endcase
    end

    // I - type Load
    7'b0000011: begin
        reg_write   = 1;
        alu_src     = 1;
        mem_read    = 1;
        mem_write   = 0;
        mem_to_reg  = 1;
        branch      = 0;
        jump        = 0;

        alu_control = ADD;

    end

    // I - type Jump
    //JALR
    7'b1100111: begin
        reg_write   = 1;
        alu_src     = 1;
        mem_read    = 0;
        mem_write   = 0;
        mem_to_reg  = 0;
        branch      = 0;
        jump        = 1; 
        
        alu_control = ADD;
    end

    // S - type Store
    7'b0100011: begin
        reg_write   = 0;
        alu_src     = 1;
        mem_read    = 0;
        mem_write   = 1;
        mem_to_reg  = 0;
        branch      = 0;
        jump        = 0;

        alu_control = ADD; // address = base + imm

    end

    // B - type Branch
    7'b1100011: begin
        reg_write   = 0;
        alu_src     = 0;
        mem_read    = 0;
        mem_write   = 0;
        mem_to_reg  = 0;
        branch      = 1;
        jump        = 0;

        alu_control = SUB; //beq

    end

    // U - type 
    // LUI
    7'b0110111: begin
        reg_write   = 1;
        alu_src     = 1;
        mem_read    = 0;
        mem_write   = 0;
        mem_to_reg  = 0;
        branch      = 0;
        jump        = 0;

        alu_control = ADD; 

    end
    // AUIPC
    7'b0010111: begin

        reg_write   = 1;
        alu_src     = 1;
        mem_read    = 0;
        mem_write   = 0;
        mem_to_reg  = 0;
        branch      = 0;
        jump        = 0;

        alu_control = ADD;

    end
    // J - type
    7'b1101111: begin
        reg_write   = 1;
        alu_src     = 1;
        mem_read    = 0;
        mem_write   = 0;
        mem_to_reg  = 0;
        branch      = 0;
        jump        = 1;

        alu_control = ADD;

    end
    default: begin
        reg_write   = 0;
        alu_src     = 0;
        mem_read    = 0;
        mem_write   = 0;
        mem_to_reg  = 0;
        branch      = 0;
        jump        = 0;
        alu_control = ADD;
    end

    endcase
end
endmodule

