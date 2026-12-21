// contains signals, ONE instance of alu, initial block that sets inputs and checks outputs
//note: initial block runs line by line like a c program.
module tb_alu;
    logic [3:0] a;
    logic [3:0] b;
    logic [2:0] op;
    logic [3:0] result;
    logic [3:0] expected;
    int errors = 0;
    int tests = 0;

    alu dut(
        .a(a),
        .b(b),
        .op(op),
        .result(result)
    );

    initial begin
        $display("welcome!");
        for (int i = 0; i < 6; i++) begin
            op = i;
            for (int j = 0; j < 16; j++) begin
                a = j;
                for (int k = 0; k < 16; k++) begin
                    b = k;
                    case(op)
                        3'd0: begin
                            expected = a + b;
                        end
                        3'd1: begin
                            expected = a - b;
                        end
                        3'd2: begin
                            expected = a & b;
                        end
                        3'd3: begin
                            expected = a | b;
                        end
                        3'd4: begin
                            expected = a ^ b;
                        end
                        3'd5: begin
                            if (a < b) begin
                                expected = 1;
                            end
                            else begin
                                expected = 0;
                            end
                        end
                    endcase
                    #1;
                    tests++;
                    if (result !== expected) begin
                        errors++;
                        $display("FAIL: op=%b a=%d b=%d -> got %d, expected %d", op, a, b, result, expected);
                    end
                end           
            end
        end
        
        if (errors == 0) begin 
            $display("All %0d tests passed", tests);
        end else begin 
            $display("%d tests failed", errors);
        end 
        $finish;
    end
endmodule

