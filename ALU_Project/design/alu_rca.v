// ============================================================
// Module  : alu_rca
// Purpose : 16-bit ALU using Ripple-Carry Adder
// Opcodes : 000=ADD 001=SUB 010=AND 011=OR 100=XOR
// ============================================================
module alu_rca (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [15:0] A,
    input  wire [15:0] B,
    input  wire [2:0]  opcode,
    output reg  [15:0] Y,
    output reg         carry_out,
    output reg         zero_flag
);
    wire [15:0] b_mux;
    wire        cin_mux;
    assign b_mux   = (opcode == 3'b001) ? ~B   : B;
    assign cin_mux = (opcode == 3'b001) ? 1'b1 : 1'b0;

    wire [15:0] adder_sum;
    wire        adder_cout;
    rca_16 u_rca (
        .a    (A),
        .b    (b_mux),
        .cin  (cin_mux),
        .sum  (adder_sum),
        .cout (adder_cout)
    );

    reg [15:0] Y_comb;
    reg        cout_comb;
    always @(*) begin
        case (opcode)
            3'b000: begin Y_comb = adder_sum; cout_comb = adder_cout; end
            3'b001: begin Y_comb = adder_sum; cout_comb = adder_cout; end
            3'b010: begin Y_comb = A & B;     cout_comb = 1'b0;       end
            3'b011: begin Y_comb = A | B;     cout_comb = 1'b0;       end
            3'b100: begin Y_comb = A ^ B;     cout_comb = 1'b0;       end
            default: begin Y_comb = 16'b0;    cout_comb = 1'b0;       end
        endcase
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            Y         <= 16'b0;
            carry_out <= 1'b0;
            zero_flag <= 1'b0;
        end else begin
            Y         <= Y_comb;
            carry_out <= cout_comb;
            zero_flag <= (Y_comb == 16'b0);
        end
    end
endmodule