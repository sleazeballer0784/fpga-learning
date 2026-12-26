module btn_pulse #(
    parameter int STABLE = 1_000_000
) (
    input logic clk,
    input logic raw,
    output logic pulse
);

//debouncer
logic clean;
logic btn_prev = 1'b0;
debouncer #(.STABLE(STABLE)) db (.clk(clk),
                                 .raw(raw),
                                 .clean(clean));

//edge detection
    always_ff @(posedge clk)
        btn_prev <= clean;
    assign pulse = clean & ~btn_prev;
endmodule