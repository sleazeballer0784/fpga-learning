module debouncer #(
    parameter int STABLE = 1_000_000   // ticks the input must stay the same (10 ms)
) (
    input  logic clk,
    input  logic raw,      // the bouncy button
    output logic clean     // the debounced button
);
    // synchronizer: pass the outside signal through two flip-flops
    logic [1:0] sync = '0;
    always_ff @(posedge clk)
        sync <= {sync[0], raw};

    logic [19:0] count = '0;   // 20 bits holds up to ~1 million
    logic        state = 1'b0; // the value we currently trust

    always_ff @(posedge clk) begin
        if (sync[1] == state) begin
            count <= '0;                   // input agrees with state: nothing to do
        end else if (count == STABLE - 1) begin
            state <= sync[1];              // stayed different long enough: accept it
            count <= '0;
        end else begin
            count <= count + 1;            // different, but not for long enough yet
        end
    end

    assign clean = state;
endmodule