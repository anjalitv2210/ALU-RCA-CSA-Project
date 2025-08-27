
`timescale 1ns / 1ps

module evenoddfsm(
    input clk,
    input reset,
    input in_valid,
    input [7:0] data_in,
    output reg even,
    output reg odd
);

    // State encoding
    parameter IDLE = 2'b00,
              EVEN = 2'b01,
              ODD  = 2'b10;

    reg [1:0] state, next_state;

    // Next-state logic
    always @(*) begin
        next_state = state; // default
        if (in_valid) begin
            if (data_in[0] == 1'b0) // LSB = 0 → even
                next_state = EVEN;
            else
                next_state = ODD;
        end
    end

    // State register
    always @(posedge clk or posedge reset) begin
        if (reset)
            state <= IDLE;
        else
            state <= next_state;
    end

    // Output logic
    always @(*) begin
        even = 0;
        odd  = 0;
        case (state)
            EVEN: even = 1;
            ODD:  odd  = 1;
            default: begin
                even = 0;
                odd  = 0;
            end
        endcase
    end

endmodule
