module alu (
    input  logic [3:0] a,
    input  logic [3:0] b,
    input  logic [2:0] op,       // which operation
    output logic [3:0] result
);
    always_comb begin
        case (op)
            3'b000: result = a + b;      // ADD
            3'b001: result = a - b;
3'b010: result = a & b;
3'b100: result = a ^ b;
3'b011: result = a | b;
3'b101: result = a < b;

            // YOUR JOB: add lines for 001 SUB, 010 AND, 011 OR, 100 XOR, 101 SLT
            default: result = 4'b0000;   // unused op codes give 0
        endcase
    end
endmodule
