module top (
    input  logic        CLK100MHZ,
    input logic BTNU,
    input logic BTND,
    input logic BTNR,
    input logic BTNL,
    input logic BTNC,
    input logic CPU_RESETN,
    input  logic [15:0] SW,
    output logic [15:0] LED,
    output logic CA, CB, CC, CD, CE, CF, CG, DP,
    output logic [7:0] AN
);

    //split the switches into 4 groups of 4 bits, one per digit. each holds 0 to 15
    logic [3:0] a, b, c, d;
    assign a = SW[3:0];
    assign b = SW[7:4];
    assign c = SW[11:8];
    assign d = SW[15:12];
   
    //reset: debounced level (1 while CPU_RESET is held)
    logic rst;
    debouncer reset (
        .clk(CLK100MHZ), 
        .raw(~CPU_RESETN),
        .clean(rst)
    );
    
   //btn pulse for each button: debounced, then a one-clock pulse per press
   logic up_p, down_p, right_p, left_p, centre_p;
   btn_pulse z_up     (.clk(CLK100MHZ), .raw(BTNU), .pulse(up_p));
   btn_pulse z_down   (.clk(CLK100MHZ), .raw(BTND), .pulse(down_p));
   btn_pulse z_right  (.clk(CLK100MHZ), .raw(BTNR), .pulse(right_p));
   btn_pulse z_left   (.clk(CLK100MHZ), .raw(BTNL), .pulse(left_p));
   btn_pulse z_centre (.clk(CLK100MHZ), .raw(BTNC), .pulse(centre_p));

   //combination lock FSM
   logic unlocked, wrong;
   logic [3:0] progress;
   lock_fsm locky (
       .clk(CLK100MHZ), .rst(rst),
       .up(up_p), .down(down_p), .right(right_p), .left(left_p), .centre(centre_p),
       .unlocked(unlocked), .wrong(wrong), .progress(progress)
   );

    //digit = top 2 bits of refresh: changes every 2^17 clock cycles (~1.31 ms),
    //so each digit is lit for a quarter of a full scan (~5.24 ms)
    logic [1:0] digit;
    logic [18:0] refresh = '0;
    assign digit = refresh[18:17];

    // refresh counter: +1 every clock, wraps around
    always_ff @(posedge CLK100MHZ)
        refresh <= refresh + 1;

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
    // decode the 4-bit value into 7 segment on/off signals (inverted: active-low)
    logic [6:0] seg;
    hex_to_7seg decoder (.hex(hex), .seg(seg));
    assign {CA, CB, CC, CD, CE, CF, CG} = ~seg;
    assign DP = 1'b1;

    // LEDs: lock status
    assign LED[3:0] = progress;
    assign LED[4] = wrong;
    assign LED[7:5] = '0;
    assign LED[15:8] = {8{unlocked}};
endmodule