`timescale 1ns / 1ps

module tb_debouncer;

    logic clk = 0;
    logic raw = 0;
    logic clean;

    always #5 clk = ~clk;                  // 100 MHz clock

    debouncer #(.STABLE(10)) dut (         // 10 ticks = 100 ns, instead of 10 ms
        .clk(clk),
        .raw(raw),
        .clean(clean)
    );

    initial begin
        #100;

        // a bouncy PRESS: flickers, then settles at 1
        raw = 1; #20;
        raw = 0; #30;
        raw = 1; #15;
        raw = 0; #25;
        raw = 1;
        #300;                              // hold the button

        // a bouncy RELEASE: flickers, then settles at 0
        raw = 0; #20;
        raw = 1; #30;
        raw = 0;
        #300;

        $finish;
    end

endmodule