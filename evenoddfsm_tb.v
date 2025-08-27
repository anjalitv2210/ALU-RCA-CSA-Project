`timescale 1ns / 1ps

module tb_evenoddfsm;

    reg clk;
    reg reset;
    reg in_valid;
    reg [7:0] data_in;

    wire even;
    wire odd;

    // Instantiate DUT
    evenoddfsm dut (
        .clk(clk),
        .reset(reset),
        .in_valid(in_valid),
        .data_in(data_in),
        .even(even),
        .odd(odd)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test procedure
    initial begin
        $dumpfile("evenoddfsm.vcd");
        $dumpvars(0, tb_evenoddfsm);

        reset = 1;
        in_valid = 0;
        data_in = 0;
        #12 reset = 0;

        // Test cases
        @(negedge clk); in_valid = 1; data_in = 8'd0;
        @(posedge clk); #1 $display("[Time %0t] Input=%3d | in_valid=%b | EVEN=%b | ODD=%b | Expected=01",
                                    $time, data_in, in_valid, even, odd);

        @(negedge clk); in_valid = 1; data_in = 8'd1;
        @(posedge clk); #1 $display("[Time %0t] Input=%3d | in_valid=%b | EVEN=%b | ODD=%b | Expected=10",
                                    $time, data_in, in_valid, even, odd);

        @(negedge clk); in_valid = 1; data_in = 8'd2;
        @(posedge clk); #1 $display("[Time %0t] Input=%3d | in_valid=%b | EVEN=%b | ODD=%b | Expected=01",
                                    $time, data_in, in_valid, even, odd);

        @(negedge clk); in_valid = 1; data_in = 8'd255;
        @(posedge clk); #1 $display("[Time %0t] Input=%3d | in_valid=%b | EVEN=%b | ODD=%b | Expected=10",
                                    $time, data_in, in_valid, even, odd);

        $display("All test cases executed.");
        #20 $finish;
    end

endmodule
