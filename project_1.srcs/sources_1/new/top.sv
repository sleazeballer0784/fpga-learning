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

    //assign switches to hex display. a-d stores binary value up to 16
    logic [3:0] a, b, c, d;
    assign a = SW[3:0];
    assign b = SW[7:4];
    assign c = SW[11:8];
    assign d = SW[15:12];
   
    //reset button, increment and decrement button, accounting for debounce error
    logic rst;
    debouncer reset (
        .clk(CLK100MHZ), 
        .raw(~CPU_RESETN),
        .clean(rst)
    );
    
    logic btn;
    debouncer increment (
        .clk(CLK100MHZ),
        .raw(BTNU),
        .clean(btn)
    );

    logic btn2;
    debouncer decrement (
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

    //update digit every 2^17 seconds? so a quarter of a full scan spent displaying each 7seg display
    logic [1:0] digit;
    logic [18:0] refresh = '0;
    assign digit = refresh[18:17];

    // update count 
    always_ff @(posedge CLK100MHZ)
        refresh <= refresh + 1;

    // button counter: reset to 0, BTNU +1, BTND -1
    logic [3:0] count = '0;
    always_ff @(posedge CLK100MHZ)
        if (rst)
        count <= '0;
        else if (press)
        count <= count + 1;
        else if (press2)
        count <= count - 1;

   // 7seg chooses which number to display
    logic [3:0] hex;
        always_comb begin
            case (digit)
                2'd0: begin
                    hex = a;
                    AN = 8'b11111110;
                end
                default: begin
                    hex = 4'd0;
                    AN = 8'b11111111;
                end
                2'd1: begin
                    hex = b;
                    AN = 8'b11111101;
                end
                2'd2: begin
                    hex = c;
                    AN = 8'b11111011;
                end
                2'd3: begin
                    hex = d;
                    AN = 8'b11110111;
                end
        endcase 
    end
    // convert the binary switch values to hexadecimal and then display in the 7seg
    logic [6:0] seg;
    hex_to_7seg decoder (.hex(hex), .seg(seg));
    assign {CA, CB, CC, CD, CE, CF, CG} = ~seg;
    assign DP = 1'b1;
    assign LED[3:0] = count;
    assign LED[15:4] = '0;
endmodule