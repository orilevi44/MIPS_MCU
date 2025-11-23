module uart_tx (
    input clk,
    input rst,
    
    input        chip_select,   
    input        write_enable,  
    input        addr,          
    input [31:0] write_data,    
    
    output reg   tx_busy,       
    output reg   tx_serial_out 
);

    reg [15:0] clk_div_limit; 
    reg [15:0] clk_counter;
    
    // FSM
    localparam STATE_IDLE = 3'b000;
    localparam STATE_START= 3'b001;
    localparam STATE_DATA = 3'b010;
    localparam STATE_STOP = 3'b011;

    reg [2:0] state;
    reg [3:0] bit_index;
    reg [7:0] data_reg;  
    reg       tx_start_local;   

    // --- (CPU Interface) ---
    always @(posedge clk) begin
        if (rst) begin
            clk_div_limit <= 16'd868; // Default to 115200 at 100 MHz
            tx_start_local <= 1'b0;
            data_reg <= 8'd0;
        end 
        else begin
            tx_start_local <= 1'b0; 
            
            if (chip_select && write_enable) begin
                if (addr == 1'b0) begin
                    if (!tx_busy) begin
                        data_reg <= write_data[7:0];
                        tx_start_local <= 1'b1;
                    end
                end 
                else if (addr == 1'b1) begin
                    //(Baud Rate)
                    clk_div_limit <= write_data[15:0];
                end
            end
        end
    end

    reg tick;

    // --- UART Core Logic ---
    always @(posedge clk) begin 
        if (rst) begin
            state <= STATE_IDLE;
            clk_counter <= 0;
            bit_index <= 0;
            tx_busy <= 1'b0;
            tx_serial_out <= 1'b1; 
        end 
        else begin
            tick <= 1'b0;
            
            if (state != STATE_IDLE) begin
                if (clk_counter >= clk_div_limit) begin
                    clk_counter <= 0;
                    tick <= 1'b1;
                end else begin
                    clk_counter <= clk_counter + 1;
                end
            end else begin
                clk_counter <= 0;
            end

            // FSM
            case (state)
                STATE_IDLE: begin
                    tx_serial_out <= 1'b1;
                    tx_busy <= 1'b0;
                    if (tx_start_local) begin
                        state <= STATE_START;
                        tx_busy <= 1'b1;
                        clk_counter <= 0;  
                    end
                end
                
                STATE_START: begin
                    tx_serial_out <= 1'b0;
                    if (tick) state <= STATE_DATA;
                end
                
                STATE_DATA: begin
                    tx_serial_out <= data_reg[bit_index];
                    if (tick) begin
                        if (bit_index == 7) begin
                            bit_index <= 0;
                            state <= STATE_STOP;
                        end else begin
                            bit_index <= bit_index + 1;
                        end
                    end
                end
                
                STATE_STOP: begin
                    tx_serial_out <= 1'b1;
                    if (tick) state <= STATE_IDLE;
                end
            endcase
        end
    end
endmodule