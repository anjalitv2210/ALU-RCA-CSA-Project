// ============================================================
// Module  : tb_alu
// Purpose : Testbench for both ALU_RCA and ALU_CSA
// Usage   : Change DUT_RCA define to test either ALU
// ============================================================
`timescale 1ns/1ps

// Comment this line out to test ALU_CSA instead
//`define DUT_RCA

module tb_alu;

    // ---- inputs ----
    reg        clk;
    reg        rst_n;
    reg [15:0] A;
    reg [15:0] B;
    reg [2:0]  opcode;

    // ---- outputs ----
    wire [15:0] Y;
    wire        carry_out;
    wire        zero_flag;

    // ---- instantiate DUT ----
alu_csa dut (
        .clk(clk), .rst_n(rst_n),
        .A(A), .B(B), .opcode(opcode),
        .Y(Y), .carry_out(carry_out), .zero_flag(zero_flag)
    );

    // ---- clock generation ----
    initial clk = 0;
    always #5 clk = ~clk;   // 10ns period = 100MHz

    // ---- reference model ----
    reg [15:0] expected_Y;
    reg        expected_cout;
    reg [16:0] temp;
    integer    errors;
    integer    i;

    task check_result;
        input [15:0] exp_Y;
        input        exp_c;
        input [63:0] test_num;
        begin
            @(posedge clk); #1;
            if (Y !== exp_Y || carry_out !== exp_c) begin
                $display("FAIL test%0d: A=%h B=%h op=%b | got Y=%h cout=%b | exp Y=%h cout=%b",
                         test_num, A, B, opcode, Y, carry_out, exp_Y, exp_c);
                errors = errors + 1;
            end else begin
                $display("PASS test%0d: A=%h B=%h op=%b => Y=%h cout=%b zero=%b",
                         test_num, A, B, opcode, Y, carry_out, zero_flag);
            end
        end
    endtask

    initial begin
        // waveform dump
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_alu);

        errors = 0;

        // ---- reset ----
        rst_n = 0; A = 0; B = 0; opcode = 0;
        @(posedge clk); @(posedge clk);
        rst_n = 1;

        $display("\n=== DIRECTED TESTS ===");

        // ---- ADD tests ----
        // 2 + 3 = 5
        A = 16'd2;      B = 16'd3;      opcode = 3'b000;
        check_result(16'd5, 1'b0, 1);

        // 10 + 5 = 15
        A = 16'd10;     B = 16'd5;      opcode = 3'b000;
        check_result(16'd15, 1'b0, 2);

        // 0xFFFF + 1 = 0 with carry
        A = 16'hFFFF;   B = 16'h0001;   opcode = 3'b000;
        check_result(16'h0000, 1'b1, 3);

        // 0x8000 + 0x8000 = 0 with carry
        A = 16'h8000;   B = 16'h8000;   opcode = 3'b000;
        check_result(16'h0000, 1'b1, 4);

        // ---- SUB tests ----
        // 10 - 3 = 7
        A = 16'd10;     B = 16'd3;      opcode = 3'b001;
        check_result(16'd7, 1'b1, 5);

        // 5 - 5 = 0 (zero flag should be 1)
        A = 16'd5;      B = 16'd5;      opcode = 3'b001;
        check_result(16'd0, 1'b1, 6);

        // 3 - 10 = underflow
        A = 16'd3;      B = 16'd10;     opcode = 3'b001;
        check_result(16'hFFF9, 1'b0, 7);

        // ---- AND tests ----
        A = 16'hFF00;   B = 16'h0FF0;   opcode = 3'b010;
        check_result(16'h0F00, 1'b0, 8);

        A = 16'hAAAA;   B = 16'h5555;   opcode = 3'b010;
        check_result(16'h0000, 1'b0, 9);

        // ---- OR tests ----
        A = 16'hFF00;   B = 16'h00FF;   opcode = 3'b011;
        check_result(16'hFFFF, 1'b0, 10);

        A = 16'hAAAA;   B = 16'h5555;   opcode = 3'b011;
        check_result(16'hFFFF, 1'b0, 11);

        // ---- XOR tests ----
        A = 16'hFFFF;   B = 16'hFFFF;   opcode = 3'b100;
        check_result(16'h0000, 1'b0, 12);

        A = 16'hAAAA;   B = 16'h5555;   opcode = 3'b100;
        check_result(16'hFFFF, 1'b0, 13);

        $display("\n=== RANDOM TESTS ===");

        // ---- random tests ----
        for (i = 0; i < 300; i = i + 1) begin
            A      = $random;
            B      = $random;
            opcode = $random % 5;

            // compute reference
            case (opcode)
                3'b000: begin
                    temp         = {1'b0, A} + {1'b0, B};
                    expected_Y   = temp[15:0];
                    expected_cout = temp[16];
                end
                3'b001: begin
                    temp         = {1'b0, A} + {1'b0, ~B} + 1;
                    expected_Y   = temp[15:0];
                    expected_cout = temp[16];
                end
                3'b010: begin expected_Y = A & B; expected_cout = 0; end
                3'b011: begin expected_Y = A | B; expected_cout = 0; end
                3'b100: begin expected_Y = A ^ B; expected_cout = 0; end
                default: begin expected_Y = 0;    expected_cout = 0; end
            endcase

            @(posedge clk); #1;
            if (Y !== expected_Y || carry_out !== expected_cout) begin
                $display("FAIL random%0d: A=%h B=%h op=%b | got Y=%h cout=%b | exp Y=%h cout=%b",
                         i, A, B, opcode, Y, carry_out, expected_Y, expected_cout);
                errors = errors + 1;
            end
        end

        // ---- summary ----
        $display("\n=== SUMMARY ===");
        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("FAILED: %0d errors found", errors);

        $finish;
    end

endmodule
