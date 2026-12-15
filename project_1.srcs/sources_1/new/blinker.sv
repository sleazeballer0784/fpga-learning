module blinker #(
    parameter int MAX = 49_999_999    // count limit; default = 0.5 s at 100 MHz
) (
    input  logic clk,
    output logic led
);
    logic [25:0] count = '0;
    logic        state = 1'b0;

    always_ff @(posedge clk) begin
        if (count == MAX) begin
            count <= '0;
            state <= ~state;
        end else begin
            count <= count + 1;
        end
    end

    assign led = state;
endmodule