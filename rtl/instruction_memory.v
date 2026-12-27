module instruction_memory(
    input [31:0] addr,
    output[31:0] instruction
);
localparam MEM_SIZE = 256;

reg [31:0] mem [0:MEM_SIZE-1];

initial begin
    $readmemh("programs/program.hex", mem);
end

assign instruction = mem[addr[31:2]]; // divide by 4 

endmodule
