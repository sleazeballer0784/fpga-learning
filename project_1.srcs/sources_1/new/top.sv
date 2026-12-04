module top (
    input  logic        CLK100MHZ,
    input  logic [15:0] SW,
    output logic [15:0] LED,
    output logic CA, CB, CC, CD, CE, CF, CG, DP,
    output logic [7:0] AN
);
    logic [25:0] count  = '0;      // LED[0] counter
    logic        blink  = 1'b0;    // LED[0] state
    logic [25:0] count2 = '0;      // LED[1] counter
    logic        blink2 = 1'b0;    // LED[1] state

    // LED[0]: flips every 0.5 s → 1 blink per second
    always_ff @(posedge CLK100MHZ) begin
        if (count == 26'd49_999_999) begin
            count <= '0;
            blink <= ~blink;
        end else begin
            count <= count + 1;
        end
    end

    // LED[1]: flips every 0.25 s → 2 blinks per second
    always_ff @(posedge CLK100MHZ) begin
        if (count2 == 26'd24_999_999) begin
            count2 <= '0;
            blink2 <= ~blink2;
        end else begin
            count2 <= count2 + 1;
        end
    end

    assign LED[0]    = blink;
    assign LED[1]    = blink2;
    assign LED[15:2] = '0;

    // 7-seg off
    assign {CA, CB, CC, CD, CE, CF, CG, DP} = 8'hFF;
    assign AN = 8'hFF;
endmodule