module top (
    input  logic        CLK100MHZ,
    input  logic [15:0] SW,
    output logic [15:0] LED,
    output logic CA, CB, CC, CD, CE, CF, CG, DP,
    output logic [7:0] AN
);
    blinker #(.MAX(49_999_999)) slow (.clk(CLK100MHZ), .led(LED[0]));
    blinker #(.MAX(24_999_999)) fast (.clk(CLK100MHZ), .led(LED[1]));

    assign LED[15:2] = '0;
    assign {CA, CB, CC, CD, CE, CF, CG, DP} = 8'hFF;
    assign AN = 8'hFF;
endmodule