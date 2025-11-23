@echo off
setlocal
echo ========================================================
echo          MIPS MCU Verification Environment
echo ========================================================

REM --- Menu ---
echo.
echo [System Level Tests - Run on full MCU]
echo   1. Binary Counter (Visual: Staircase)
echo   2. Square Wave    (Visual: Toggling)
echo   3. ALU Basic      (Add/Sub check)
echo   4. Memory R/W     (Load/Store check)
echo   5. Branch Logic   (BEQ check)
echo   6. GPIO Blink     (Specific address write)
echo   7. UART TX        (Serial transmission)
echo.
echo [Unit Level Tests - Run on specific blocks]
echo   8. ALU Unit Test  (tb/alu_tb.v)
echo.
set /p choice="Select Test Case (1-8): "

REM --- Clear previous artifacts ---
if exist "inst_rom.hex" del "inst_rom.hex"
if exist "sim.vvp" del "sim.vvp"
if exist "wave.vcd" del "wave.vcd"

REM --- Routing ---
if "%choice%"=="1" goto SYS_COUNTER
if "%choice%"=="2" goto SYS_SQUARE
if "%choice%"=="3" goto SYS_ALU
if "%choice%"=="4" goto SYS_MEM
if "%choice%"=="5" goto SYS_BRANCH
if "%choice%"=="6" goto SYS_GPIO
if "%choice%"=="7" goto SYS_UART
if "%choice%"=="8" goto UNIT_ALU
goto ERROR

REM ==========================================
REM System Tests (Copy HEX -> Compile MCU)
REM ==========================================

:SYS_COUNTER
copy tests\counter.hex inst_rom.hex
goto COMPILE_SYS

:SYS_SQUARE
copy tests\square_wave.hex inst_rom.hex
goto COMPILE_SYS

:SYS_ALU
copy tests\alu_basic.hex inst_rom.hex
goto COMPILE_SYS

:SYS_MEM
copy tests\memory_rw.hex inst_rom.hex
goto COMPILE_SYS

:SYS_BRANCH
copy tests\branch_logic.hex inst_rom.hex
goto COMPILE_SYS

:SYS_GPIO
copy tests\gpio_blink.hex inst_rom.hex
goto COMPILE_SYS

:SYS_UART
copy tests\uart_tx.hex inst_rom.hex
goto COMPILE_SYS

:COMPILE_SYS
echo [Info] Compiling Full System (MCU)...
iverilog -o sim.vvp tb/mcu_tb.v rtl/mcu.v rtl/cpu.v rtl/gpio.v rtl/uart_tx.v rtl/memory.v rtl/alu.v rtl/control.v rtl/register_file.v rtl/alu_control_unit.v
goto RUN_SIM

REM ==========================================
REM Unit Tests (Compile specific TB + Module)
REM ==========================================

:UNIT_ALU
echo [Info] Compiling ALU Unit Test...
REM Note: Compiling only alu_tb and alu.v
iverilog -o sim.vvp tb/alu_tb.v rtl/alu.v
goto RUN_SIM

REM ==========================================
REM Execution & Visualization
REM ==========================================

:RUN_SIM
if %errorlevel% neq 0 (
    echo [Error] Compilation Failed.
    pause
    exit /b
)

echo [Info] Running Simulation...
vvp sim.vvp

echo [Info] Opening Waveform...
REM Try to find the VCD file (names might differ in TBs)
if exist "mcu_test.vcd" (
    gtkwave mcu_test.vcd
) else if exist "alu.vcd" (
    gtkwave alu.vcd
) else (
    echo [Warning] No VCD file found to open. Check your TB code.
)

goto END

:ERROR
echo [Error] Invalid Selection.

:END
endlocal
pause