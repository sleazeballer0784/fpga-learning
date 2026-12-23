module lock_fsm(
    input logic clk,
    input logic rst,
    input logic up,
    input logic down,
    input logic right,
    input logic left,
    input logic centre,
    output logic unlocked,
    output logic wrong,
    output logic [3:0] progress
);

    typedef enum logic [2:0] {IDLE, GOT1, GOT2, GOT3, OPEN, WRONG} state_t;
    state_t state, next;


    always_ff @(posedge clk)
        if (rst) state <= IDLE;
        else state <= next;
    
    always_comb begin
        next = state;
        if (centre) begin
            next = IDLE;
        end
        else begin
        case(state)
            IDLE: if (up) begin
                    next = GOT1;
            end
                   else if (down | right | left) begin
                    next = WRONG;
                  end
            GOT1: if (up) begin
                    next = GOT2;
            end
                  else if (down | right | left) begin 
                    next = WRONG;
            end
            GOT2: if (left) begin
                    next = GOT3;
            end
                  else if (down | right | up) begin
                    next = WRONG;
            end
            GOT3: if (right) begin
                next = OPEN;
            end
                  else if (down | up | left) begin
                     next = WRONG;
                  end
            OPEN:  ;   // stay until centre or reset
            WRONG: ;   // stay until centre or reset
            default: next = IDLE;
        endcase
        end
    end

    // outputs: depend only on state
    always_comb begin
        case(state)
            IDLE:    begin progress = 4'b0000; unlocked = 0; wrong = 0; end
            GOT1:    begin progress = 4'b0001; unlocked = 0; wrong = 0; end
            GOT2:    begin progress = 4'b0011; unlocked = 0; wrong = 0; end
            GOT3:    begin progress = 4'b0111; unlocked = 0; wrong = 0; end
            OPEN:    begin progress = 4'b1111; unlocked = 1; wrong = 0; end
            WRONG:   begin progress = 4'b0000; unlocked = 0; wrong = 1; end
            default: begin progress = 4'b0000; unlocked = 0; wrong = 0; end
        endcase
    end
endmodule
