// control.v
// Decodes the main Opcode
module control (
    input  [5:0] opcode,      
    
    output reg reg_write,     
    output reg mem_write,     
    output reg mem_read,      
    output reg mem_to_reg,    
    output reg alu_src,       
    output reg branch,     // BEQ
    output reg branch_ne,  // BNE
    output reg jump,       // JUMP (NEW!)
    output reg [1:0] alu_op_main
);

    // --- MIPS Opcodes ---
    localparam OP_R_TYPE = 6'b000000;
    localparam OP_J      = 6'b000010; // Opcode 2 (Jump) -- NEW!
    localparam OP_BEQ    = 6'b000100; 
    localparam OP_BNE    = 6'b000101; 
    localparam OP_ADDI   = 6'b001000;
    localparam OP_LW     = 6'b100011;
    localparam OP_SW     = 6'b101011;

    localparam OP_TYPE_LW_SW = 2'b00;
    localparam OP_TYPE_BEQ   = 2'b01; 
    localparam OP_TYPE_R     = 2'b10;

    always @(*) begin
        // Defaults
        reg_write = 1'b0;
        mem_write = 1'b0;
        mem_read  = 1'b0;
        mem_to_reg= 1'b0;
        alu_src   = 1'b0;
        branch    = 1'b0;
        branch_ne = 1'b0;
        jump      = 1'b0; // Default 0
        alu_op_main = 2'bXX;

        case (opcode)
            OP_R_TYPE: begin
                reg_write = 1'b1;
                alu_src   = 1'b0;
                alu_op_main = OP_TYPE_R;
            end
            
            OP_ADDI: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_op_main = OP_TYPE_LW_SW; 
            end

            OP_LW: begin
                reg_write = 1'b1;
                mem_read  = 1'b1;
                mem_to_reg= 1'b1;
                alu_src   = 1'b1;
                alu_op_main = OP_TYPE_LW_SW;
            end

            OP_SW: begin
                mem_write = 1'b1;
                alu_src   = 1'b1;
                alu_op_main = OP_TYPE_LW_SW;
            end
            
            OP_BEQ: begin
                branch    = 1'b1;
                alu_src   = 1'b0;
                alu_op_main = OP_TYPE_BEQ;
            end

            OP_BNE: begin
                branch_ne = 1'b1;
                alu_src   = 1'b0;
                alu_op_main = OP_TYPE_BEQ;
            end

            // --- NEW: JUMP Instruction ---
            OP_J: begin
                jump = 1'b1; // Activate Jump signal
            end

            default: begin
                // NOP
            end
        endcase
    end

endmodule