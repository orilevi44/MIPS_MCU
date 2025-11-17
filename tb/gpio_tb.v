// gpio_tb.v
// Testbench for the 32-bit GPIO controller.
// This testbench verifies:
// 1. Output driving functionality (Test 2)
// 2. Input reading functionality (Test 3)
// 3. Tri-state logic (Input vs. Output) (Test 4)
`timescale 1ns/1ps

module gpio_tb;

    // --- Testbench Registers (CPU simulation) ---
    reg         tb_clk;
    reg         tb_rst;
    reg         tb_chip_select;
    reg         tb_write_enable;
    reg [1:0]   tb_addr;
    reg [31:0]  tb_write_data;

    // --- Testbench Wires (CPU simulation) ---
    wire [31:0] tb_read_data;

    // --- Testbench Wires (External World simulation) ---
    // 'tb_pins' represents the physical pins. We use 'wire' because
    // it can be driven by either the DUT (when output) or
    // by our external simulation (when input).
    wire [31:0] tb_pins;

    // --- DUT Instantiation ---
    gpio dut (
        .clk(tb_clk),
        .rst(tb_rst),
        .chip_select(tb_chip_select),
        .write_enable(tb_write_enable),
        .addr(tb_addr),
        .write_data(tb_write_data),
        .read_data(tb_read_data),
        .pins(tb_pins)
    );

    // --- Parameters ---
    // Use the same parameters as the DUT for consistency
    localparam ADDR_DIR  = 2'b00; // Address for Direction Register
    localparam ADDR_DATA = 2'b10; // Address for Data Register

    // --- External World Simulation ---
    // Simulate external pull-resistors.
    // This allows us to test the 'Z' (high-impedance) state.
    assign tb_pins[7] = 1'b0; // Simulate a pull-down resistor on pin 7
    assign tb_pins[8] = 1'b1; // Simulate a pull-up resistor on pin 8
    // All other pins are floating ('Z') by default.

    // --- Clock Generator (100MHz) ---
    initial begin
        tb_clk = 1'b0;
    end
    always begin
        #5 tb_clk = ~tb_clk; // 10ns period
    end

    // --- Main Test Sequence ---
    initial begin
        // 1. Setup VCD dump
        $dumpfile("gpio.vcd");
        $dumpvars(0, gpio_tb);
        
        $display("--- Starting GPIO Test ---");

        // 2. Reset the DUT
        // Hold reset active for one full clock cycle
        tb_rst = 1'b1;
        tb_chip_select = 1'b0;
        tb_write_enable = 1'b0;
        @(posedge tb_clk);
        tb_rst = 1'b0;
        $display("--- Reset Released ---");
        // At this point, all direction_reg bits should be 0 (inputs)

        // 3. Test 1: Set pin 5 and pin 7 to OUTPUT
        $display("--- Test 1: Setting pins 5 and 7 to OUTPUT ---");
        @(posedge tb_clk);
        tb_chip_select = 1'b1;
        tb_write_enable = 1'b1;
        tb_addr = ADDR_DIR;
        tb_write_data = 32'h000000A0; // Sets pin 7 (bit 7) and pin 5 (bit 5)
        @(posedge tb_clk);
        tb_chip_select = 1'b0;
        tb_write_enable = 1'b0;

        // 4. Test 2: Write '1' to pin 5 and '0' to pin 7
        $display("--- Test 2: Writing 1 to pin 5, 0 to pin 7 ---");
        @(posedge tb_clk);
        tb_chip_select = 1'b1;
        tb_write_enable = 1'b1;
        tb_addr = ADDR_DATA;
        tb_write_data = 32'h00000020; // Sets pin 5 to 1, all others 0
        @(posedge tb_clk);
        tb_chip_select = 1'b0;
        tb_write_enable = 1'b0;
        #1; // Wait for combinational logic to propagate
        
        // Check the physical pin state
        if (tb_pins[5] !== 1'b1 || tb_pins[7] !== 1'b0) begin
            $display("--- !!! TEST FAILED: Output Write !!! ---");
            $display("    Pin 5: %b (Expected 1), Pin 7: %b (Expected 0)",
                     tb_pins[5], tb_pins[7]);
            $finish;
        end
        $display("--- Test Passed: Output Write (Pin 5=1, Pin 7=0) ---");


        // 5. Test 3: Read the Data Register
        // This test confirms that reading from ADDR_DATA
        // returns the *external pin values*, not the internal data_reg.
        $display("--- Test 3: Reading external input pins ---");
        @(posedge tb_clk);
        tb_chip_select = 1'b1;
        tb_write_enable = 1'b0; // Read mode
        tb_addr = ADDR_DATA;    // Read from Data Register address
        @(posedge tb_clk);
        #1; // Wait for read logic to propagate
        
        // We expect to read:
        // - Pin 8 = 1 (from our external pull-up)
        // - Pin 7 = 0 (from our own driver, set in Test 2)
        if (tb_read_data[8] !== 1'b1 || tb_read_data[7] !== 1'b0) begin
             $display("--- !!! TEST FAILED: Input Read !!! ---");
             $display("    Read Data: 0x%h", tb_read_data);
             $finish;
        end
        $display("--- Test Passed: Input Read (Pin 8=1, Pin 7=0) ---");
        
        tb_chip_select = 1'b0;


        // 6. Test 4: Verify Tri-State (Input vs Output) on Pin 8
        $display("--- Test 4: Verifying Tri-State logic on Pin 8 ---");
        
        // --- Part 1: Verify Input Mode ---
        // (This is a repeat of Test 3, but focused only on pin 8)
        // Pin 8 direction is still 0 (Input) from reset.
        $display("    Part 1: Reading Pin 8 in Input Mode...");
        @(posedge tb_clk);
        tb_chip_select = 1'b1;
        tb_write_enable = 1'b0; // Read mode
        tb_addr = ADDR_DATA;
        @(posedge tb_clk);
        #1;
        if (tb_read_data[8] != 1'b1) begin
            $display("--- !!! TEST 4 FAILED (Part 1): Input Read !!! ---");
            $display("    Read Data[8] was %b. Expected 1 (from pull-up)", tb_read_data[8]);
            $finish;
        end
        $display("    ...Part 1 Passed: Pin 8 reads '1' (from external pull-up).");

        // --- Part 2: Verify Output Mode (Driver "Fight") ---
        // Now, set pin 8 to OUTPUT and try to drive it to 0,
        // fighting the external pull-up.
        
        // Step 2a: Set Pin 8 to OUTPUT
        $display("    Part 2: Setting Pin 8 to OUTPUT...");
        @(posedge tb_clk);
        tb_chip_select = 1'b1;
        tb_write_enable = 1'b1; // Write mode
        tb_addr = ADDR_DIR;
        tb_write_data = 32'h00000100; // Set bit 8 to 1 (Output)
        
        // Step 2b: Drive Pin 8 to 0
        $display("    Part 2: Driving '0' to Pin 8...");
        @(posedge tb_clk);
        tb_addr = ADDR_DATA;
        tb_write_data = 32'h00000000; // Set bit 8 to 0
        
        // Step 2c: Finish write cycle and check
        @(posedge tb_clk);
        tb_chip_select = 1'b0;
        tb_write_enable = 1'b0;
        #1; // Wait for output driver to stabilize

        // Check the *physical pin* value. The '0' from the DUT
        // should be stronger than the '1' from the pull-up.
        if (tb_pins[8] == 1'b1) begin
            $display("--- !!! TEST 4 FAILED (Part 2): Output Drive !!! ---");
            $display("    tb_pins[8] is 1. The external pull-up won (this is bad).");
            $finish;
        end
        $display("    ...Part 2 Passed: Pin 8 is '0' (DUT driver won).");
        $display("--- Test 4 Passed: Tri-State logic verified ---");

        
        $display("--- All GPIO Tests Passed! ---");
        $finish;
    end

endmodule