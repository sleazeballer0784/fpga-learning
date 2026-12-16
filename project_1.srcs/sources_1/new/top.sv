module top (
    input  logic        CLK100MHZ,
    input logic BTNU,
    input logic BTND,
    input logic CPU_RESETN,
    input  logic [15:0] SW,
    output logic [15:0] LED,
    output logic CA, CB, CC, CD, CE, CF, CG, DP,
    output logic [7:0] AN
);
    //reset 
    logic rst;
    debouncer reset (
    .clk(CLK100MHZ), 
    .raw(~CPU_RESETN),
    .clean(rst)
    );
    
  
   //synchroniser
        logic btn;
    debouncer db (
        .clk(CLK100MHZ),
        .raw(BTNU),
        .clean(btn)
    );
        logic btn2;
   debouncer db2 (
        .clk(CLK100MHZ),
        .raw(BTND),
        .clean(btn2)
        );

    // edge detection
    logic btn_prev = 1'b0;
    always_ff @(posedge CLK100MHZ)
        btn_prev <= btn;
    logic press;
    assign press = btn & ~btn_prev;
    
        logic btn_prev2 = 1'b0;
    always_ff @(posedge CLK100MHZ)
        btn_prev2 <= btn2;
    logic press2;
    assign press2 = btn2 & ~btn_prev2;

    //  change count
    logic [3:0] count = '0;
    always_ff @(posedge CLK100MHZ)
        if (rst) 
        count <= '0;
        else if (press)
            count <= count + 1;
        else if (press2) 
            count <= count - 1;

   // 7seg
    logic [6:0] seg;
    hex_to_7seg decoder (.hex(count), .seg(seg));

    assign {CA, CB, CC, CD, CE, CF, CG} = ~seg;
    assign DP  = 1'b1;
    assign AN  = 8'b11111110;
    assign LED[3:0]  = count;
    assign LED[15:4] = '0;
endmodule