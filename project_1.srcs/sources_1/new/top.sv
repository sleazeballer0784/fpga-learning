module top (
    input  logic [15:0] SW,
    output logic [15:0] LED,
    output logic CA, CB, CC, CD, CE, CF, CG, DP,
    output logic [7:0] AN
);
    logic [3:0] a, b;     // the two numbers
    logic [3:0] sum;      // bottom 4 bits of the answer
    logic       carry;    // 5th bit of the answer
    logic [6:0] seg;

    assign a = SW[3:0];
    assign b = SW[7:4];

    // YOUR JOB: write one line here that adds a and b,
    assign {carry, sum} = a + b;
    // putting the 5-bit answer into carry and sum together

    hex_to_7seg decoder (
        .hex(sum),        // the decoder now shows the sum, not the switches
        .seg(seg)
    );

    assign {CA, CB, CC, CD, CE, CF, CG} = ~seg;
    assign DP  = 1'b1;
    assign AN  = 8'b11111110;

    assign LED[3:0]  = sum;     // LEDs 0-3 show the sum in binary
    assign LED[4]    = carry;   // LED 4 = carry
    assign LED[15:5] = '0;      // the rest off
endmodule