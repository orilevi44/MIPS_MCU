// rtl/mcu.v
module mcu (
    input         clk,
    input         rst,
    inout  [31:0] gpio_pins,
    output        uart_tx_pin
);

    // --- Internal Wires ---
    wire [31:0] inst_addr;
    wire [31:0] inst_in;
    wire [31:0] data_addr;
    wire [31:0] data_out;
    wire        data_mem_write;
    wire        data_mem_read;
    wire [31:0] data_in;
    
    wire [31:0] ram_read_data;
    wire [31:0] gpio_read_data;
    wire [31:0] uart_read_data;
    
    wire cs_ram;
    wire cs_gpio;
    wire cs_uart;
    wire uart_tx_busy;

    // --- 1. CPU ---
    cpu the_cpu (
        .clk(clk),
        .rst(rst),
        .inst_in(inst_in),
        .inst_addr(inst_addr),
        .data_in(data_in),
        .data_addr(data_addr),
        .data_out(data_out),
        .data_mem_write(data_mem_write),
        .data_mem_read(data_mem_read)
    );

    // --- 2. Instruction Memory (ROM) ---
    memory #(
        .MEM_INIT_FILE("inst_rom.hex") 
    ) inst_mem (
        .clk(clk),
        .write_enable(1'b0), 
        .addr(inst_addr[11:2]), 
        .write_data(32'd0),
        .read_data(inst_in)
    );
    
    // --- 3. Address Decoder ---
    assign cs_ram  = (data_addr < 32'h0000_1000);
    assign cs_gpio = (data_addr >= 32'h0000_1000) && (data_addr < 32'h0000_1008);
    assign cs_uart = (data_addr >= 32'h0000_1008) && (data_addr < 32'h0000_1010);

    // --- 4. Data Memory (RAM) ---
    memory #(
        .MEM_INIT_FILE("") 
    ) data_mem (
        .clk(clk),
        .write_enable(data_mem_write & cs_ram),
        .addr(data_addr[11:2]), 
        .write_data(data_out),
        .read_data(ram_read_data)
    );

    // --- 5. GPIO ---
    gpio gpio_controller (
        .clk(clk),
        .rst(rst),
        .chip_select(cs_gpio),
        .write_enable(data_mem_write),
        
        // --- CRITICAL FIX: Connect bits [2:1] to addr ---
        // Address 0x1000 -> [2:1]=00 (ADDR_DIR)
        // Address 0x1004 -> [2:1]=10 (ADDR_DATA)
        .addr(data_addr[2:1]), 
        
        .write_data(data_out),
        .read_data(gpio_read_data),
        .pins(gpio_pins)
    );

    
// --- 6. UART TX (Updated) ---
    uart_tx uart_transmitter (
        .clk(clk),
        .rst(rst),
        .chip_select(cs_uart),          
        .write_enable(data_mem_write),  
        .addr(data_addr[2]),            
        .write_data(data_out),          
        .tx_busy(uart_tx_busy),
        .tx_serial_out(uart_tx_pin)
    );
    assign uart_read_data = {{31'd0}, uart_tx_busy};

    // --- 7. Data MUX ---
    assign data_in = (cs_ram)  ? ram_read_data :
                     (cs_gpio) ? gpio_read_data :
                     (cs_uart) ? uart_read_data :
                     32'h0;

endmodule