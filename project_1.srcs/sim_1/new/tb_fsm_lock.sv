`timescale 1ns / 1ps 
module tb_fsm_lock;
    logic clk = 0;
    logic rst = 0;
    logic up = 0;
    logic down = 0;
    logic right = 0;
    logic left = 0;
    logic centre = 0;
    logic unlocked;
    logic wrong;
    logic [3:0] progress;
    int errors = 0;
    int fails = 0;

    lock_fsm dut(
        .clk(clk),
        .rst(rst),
        .up(up),
        .down(down),
        .right(right),
        .left(left),
        .centre(centre),
        .unlocked(unlocked),
        .wrong(wrong),
        .progress(progress)
    );

    always #5 clk = ~clk;

// reusable code check
    task automatic check(input logic exp_unlocked, input logic exp_wrong, input logic [3:0] exp_progress, input string name);
    if (unlocked !== exp_unlocked || wrong !== exp_wrong || progress !== exp_progress) begin
        errors++;
        $display("FAIL: %s: got unlocked=%b wrong=%b progress=%b , expected unlocked=%b wrong=%b progress=%b", name, unlocked, wrong, progress, exp_unlocked, exp_wrong, exp_progress);
        fails++;
    end else
        $display("PASS: %s", name);
endtask

// calling it:
// check(1'b1, 4'b0011, "some scenario");

initial begin
    $display("simulation fsm_lock");
    //scenario 1
    @(negedge clk) rst = 1;
    @(negedge clk);
    @(negedge clk) rst = 0;
    check(1'b0, 1'b0, 4'b0000, "after reset");
    //scenario 2
    @(negedge clk) up = 1;
    @(negedge clk) up = 0;
    @(negedge clk) up = 1;
    @(negedge clk) up = 0;
    @(negedge clk) left = 1;
    @(negedge clk) left = 0;
    @(negedge clk) right = 1;
    @(negedge clk) right = 0;
    check(1'b1, 1'b0, 4'b1111, "U U L R unlocks");
    //scenario 3
    @(negedge clk) centre = 1;
    @(negedge clk) centre = 0;
    check(1'b0, 1'b0, 4'b0000, "centre locks again");
    //scenario 4
    @(negedge clk) up = 1;
    @(negedge clk) up = 0;
    @(negedge clk) down = 1;
    @(negedge clk) down = 0;
    check(1'b0, 1'b1, 4'b0000, "U D is wrong");
    //scenario 5
    @(negedge clk) centre = 1;
    @(negedge clk) centre = 0;
    @(negedge clk) up = 1;
    @(negedge clk) up = 0;
    @(negedge clk) up = 1;
    @(negedge clk) up = 0;
    @(negedge clk) left = 1;
    @(negedge clk) left = 0;
    @(negedge clk) left = 1;
    @(negedge clk) left = 0;
    check(1'b0, 1'b1, 4'b0000, "wrong on last press");
    //scenario 6
    @(negedge clk) centre = 1;
    @(negedge clk) centre = 0;
    @(negedge clk) up = 1;
    @(negedge clk) up = 0;
    @(negedge clk) up = 1;
    @(negedge clk) up = 0;
    check(1'b0, 1'b0, 4'b0011, "two correct presses");
    //scenario 7
    @(negedge clk) rst = 1;
    @(negedge clk) rst = 0;
    check(1'b0, 1'b0, 4'b0000, "reset mid-sequence");
    if (errors == 0) begin
        $display("All checks passed");
    end else begin
        $display("%0d checks Failed", fails);
    end
$finish;
end
endmodule