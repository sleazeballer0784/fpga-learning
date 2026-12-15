module top (
    input  logic        CLK100MHZ,
    input  logic        BTNC,
    input  logic [15:0] SW,
    output logic [15:0] LED,
    output logic CA, CB, CC, CD, CE, CF, CG, DP,
    output logic [7:0] AN
);
    // 1. synchronizer: pass the button through two flip-flops
        logic btn;
    debouncer db (
        .clk(CLK100MHZ),
        .raw(BTNC),
        .clean(btn)
    );

    // 2. edge detection: one-tick pulse when the button goes down
    logic btn_prev = 1'b0;
    always_ff @(posedge CLK100MHZ)
        btn_prev <= btn;
    logic press;
    assign press = btn & ~btn_prev;

    // 3. the counter
    logic [3:0] count = '0;
    always_ff @(posedge CLK100MHZ)
        if (press)
            count <= count + 1;

    // 4. show it
    logic [6:0] seg;
    hex_to_7seg decoder (.hex(count), .seg(seg));

    assign {CA, CB, CC, CD, CE, CF, CG} = ~seg;
    assign DP  = 1'b1;
    assign AN  = 8'b11111110;
    assign LED[3:0]  = count;
    assign LED[15:4] = '0;
endmodule