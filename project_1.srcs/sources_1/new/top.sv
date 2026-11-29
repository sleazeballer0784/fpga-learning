module top (
    input  logic [15:0] SW,
    output logic [15:0] LED
);
    always_comb begin
    for (int i = 0; i < 16; i++) 
    LED[i] = SW[15 - i];
    end
   // assign LED[0] = SW[0] & SW[1];   // AND: on only if both switches are up
    //assign LED[1] = SW[0] | SW[1];   // OR: on if either is up
    //assign LED[2] = SW[0] ^ SW[1];   // XOR: on if exactly one is up
   // assign LED[15:3] = '0;           // turn the other LEDs off
    // assign LED[0] = (SW[0] & SW[1]) | (SW[1] & SW[2]) | (SW[0] & SW[2]);
endmodule