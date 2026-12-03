module top (
    input  logic [15:0] SW,
    output logic [15:0] LED,
    output logic CA, CB, CC, CD, CE, CF, CG, DP,
    output logic [7:0] AN
);
    logic [3:0] a, b, result;
    logic [2:0] op;
    logic [6:0] seg;

    assign a  = SW[3:0];
    assign b  = SW[7:4];
    assign op = SW[10:8];

    alu u_alu (
        .a(a),
        .b(b),
        .op(op),
        .result(result)
    );

    hex_to_7seg decoder (
        .hex(result),     // display shows the ALU's answer
        .seg(seg)
    );

    assign {CA, CB, CC, CD, CE, CF, CG} = ~seg;
    assign DP  = 1'b1;
    assign AN  = 8'b11111110;

    assign LED[3:0]  = result;           // result in binary
    assign LED[14:4] = '0;
    assign LED[15]   = (result == 4'b0); // zero flag
endmodule