// cpu.v
module cpu (
    input clk,
    input rst,
    
    input  [31:0] inst_in,
    output [31:0] inst_addr,

    input  [31:0] data_in,
    output [31:0] data_addr,
    output [31:0] data_out,
    output        data_mem_write,
    output        data_mem_read
);

    // --- Internal Wires ---
    reg  [31:0] pc;
    wire [31:0] pc_plus_4;
    wire [31:0] branch_addr;
    
    // --- JUMP WIRES (NEW) ---
    wire [31:0] jump_addr;      
    wire [31:0] next_pc_branch; 
    wire [31:0] next_pc;        
    
    wire        pc_src;

    wire [31:0] instruction;
    wire [5:0]  opcode;
    wire [5:0]  funct; 

    wire        reg_write;
    wire [1:0]  alu_op_main; 
    wire [3:0]  alu_control_final;
    wire        mem_write;
    wire        mem_read;
    wire        mem_to_reg;
    wire        alu_src;
    wire        branch;     
    wire        branch_ne;
    wire        jump;       // NEW: Jump Control Signal

    wire [4:0]  rs_addr;
    wire [4:0]  rt_addr;
    wire [4:0]  rd_addr;
    wire [4:0]  write_reg_addr;
    wire [31:0] rs_data;
    wire [31:0] rt_data;
    wire [31:0] write_reg_data;

    wire [31:0] alu_in_b;
    wire [31:0] alu_result;
    wire        alu_zero;

    wire [15:0] immediate;
    wire [31:0] sign_extended_imm;

    // Force initialization
    initial begin
        pc = 32'd0;
    end

    // --- 1. Program Counter ---
    always @(posedge clk) begin  
        if (rst)
            pc <= 32'd0;
        else
            pc <= next_pc;
    end
    
    assign pc_plus_4 = pc + 32'd4;
    
    // --- Branch Logic ---
    assign pc_src = (branch & alu_zero) | (branch_ne & ~alu_zero);
    assign branch_addr = pc_plus_4 + (sign_extended_imm << 2);
    
    // --- NEW: Jump Logic ---
    // 1. Calculate Jump Address: { PC+4[31:28], instruction[25:0], 00 }
    assign jump_addr = {pc_plus_4[31:28], instruction[25:0], 2'b00};

    // 2. First MUX: Choose between Branch and PC+4
    assign next_pc_branch = (pc_src) ? branch_addr : pc_plus_4;
    
    // 3. Second MUX (Final): Choose between Jump and previous result
    assign next_pc = (jump) ? jump_addr : next_pc_branch;
    
    
    // --- 2. Fetch ---
    assign inst_addr = pc;
    assign instruction = inst_in;

    // --- 3. Decode ---
    assign opcode  = instruction[31:26];
    assign rs_addr = instruction[25:21];
    assign rt_addr = instruction[20:16];
    assign rd_addr = instruction[15:11];
    assign immediate = instruction[15:0];
    assign funct = instruction[5:0];
    

    // --- Control ---
    control main_control (
        .opcode(opcode),
        .reg_write(reg_write),
        .mem_write(mem_write), 
        .mem_read(mem_read),   
        .mem_to_reg(mem_to_reg),
        .alu_src(alu_src),
        .branch(branch),
        .branch_ne(branch_ne),
        .jump(jump),           // NEW: Connected Jump Signal
        .alu_op_main(alu_op_main)
    );
    
    assign data_mem_write = mem_write;
    assign data_mem_read = mem_read;

    alu_control_unit alu_decoder (
        .funct(funct),                
        .alu_op_main(alu_op_main),    
        .alu_control_out(alu_control_final)
    );

    // --- 4. Registers ---
    assign write_reg_addr = (opcode == 6'b000000) ? rd_addr : rt_addr;

    register_file reg_file (
        .clk(clk),
        .rst(rst),
        .reg_write(reg_write),
        .read_addr1(rs_addr),
        .read_addr2(rt_addr),
        .write_addr(write_reg_addr),
        .write_data(write_reg_data),
        .read_data1(rs_data),
        .read_data2(rt_data)
    );
    
    // --- 5. Execute ---
    assign sign_extended_imm = {{16{immediate[15]}}, immediate};
    assign alu_in_b = (alu_src) ? sign_extended_imm : rt_data;

    alu main_alu (
        .a(rs_data),
        .b(alu_in_b),
        .alu_control(alu_control_final),
        .result(alu_result),
        .zero(alu_zero)
    );

    // --- 6. Memory Access ---
    assign data_addr = alu_result;
    assign data_out = rt_data;

    // --- 7. Write Back ---
    assign write_reg_data = (mem_to_reg) ? data_in : alu_result;

endmodule