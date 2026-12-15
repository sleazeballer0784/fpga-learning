`timescale 1ns / 1ps

module tb_blinker;

    logic clk = 0;
    logic led;

    always #5 clk = ~clk;          // fake 100 MHz clock (simulation only)

    blinker #(.MAX(4)) dut (       // dut = "device under test"
        .clk(clk),
        .led(led)
    );

    initial begin
        #200;                      // run for 200 ns
        $finish;
    end

endmodule