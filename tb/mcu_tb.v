`timescale 1ns/1ps

module mcu_tb;

    // --- Signals ---
    reg clk;
    reg rst;
    wire [31:0] gpio_pins;
    wire uart_tx;

    // --- Instantiate the DUT (Device Under Test) ---
    mcu dut (
        .clk(clk),
        .rst(rst),
        .gpio_pins(gpio_pins),
        .uart_tx_pin(uart_tx)
    );

    // --- Clock Generation (100MHz) ---
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // Toggle every 5ns
    end

    // --- Test Sequence ---
    initial begin
        // 1. Load the program (created by the .bat script)
        // Ensure "inst_rom.hex" exists in the simulation directory
        $readmemh("inst_rom.hex", dut.inst_mem.mem);

        // 2. Setup VCD Dump for GTKWave
        // The file name matches the one in your batch script
        $dumpfile("mcu_test.vcd");
        $dumpvars(0, mcu_tb);

        // 3. Reset Sequence
        $display("--- Simulation Started ---");
        rst = 1;
        #20;       // Hold reset for 20ns
        rst = 0;   // Release reset
        $display("--- Reset Released ---");

        // 4. Run Simulation
        // We run for a longer time to allow the Binary Counter to increment
        // The loop in assembly has a delay, so we need sufficient time.
        #5000; 

        $display("--- Simulation Finished ---");
        $display("Final GPIO Value: 0x%h", gpio_pins);
        $finish;
    end

endmodule