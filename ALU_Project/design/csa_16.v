// ============================================================
// Module  : csa_16
// Purpose : 16-bit Carry-Select Adder (4 x 4-bit blocks)
// ============================================================
module csa_16 (
    input  wire [15:0] a,
    input  wire [15:0] b,
    input  wire        cin,
    output wire [15:0] sum,
    output wire        cout
);
    wire c4, c8, c12;

    // Block 0 : bits [3:0]
    wire [3:0] sum0;
    wire       cout0;
    rca_4 b0 (.a(a[3:0]),   .b(b[3:0]),   .cin(cin),  .sum(sum0), .cout(cout0));
    assign sum[3:0] = sum0;
    assign c4       = cout0;

    // Block 1 : bits [7:4]
    wire [3:0] s1_ci0, s1_ci1;
    wire       co1_ci0, co1_ci1;
    rca_4 b1_0 (.a(a[7:4]),   .b(b[7:4]),   .cin(1'b0), .sum(s1_ci0), .cout(co1_ci0));
    rca_4 b1_1 (.a(a[7:4]),   .b(b[7:4]),   .cin(1'b1), .sum(s1_ci1), .cout(co1_ci1));
    assign sum[7:4] = c4 ? s1_ci1  : s1_ci0;
    assign c8       = c4 ? co1_ci1 : co1_ci0;

    // Block 2 : bits [11:8]
    wire [3:0] s2_ci0, s2_ci1;
    wire       co2_ci0, co2_ci1;
    rca_4 b2_0 (.a(a[11:8]),  .b(b[11:8]),  .cin(1'b0), .sum(s2_ci0), .cout(co2_ci0));
    rca_4 b2_1 (.a(a[11:8]),  .b(b[11:8]),  .cin(1'b1), .sum(s2_ci1), .cout(co2_ci1));
    assign sum[11:8] = c8 ? s2_ci1  : s2_ci0;
    assign c12       = c8 ? co2_ci1 : co2_ci0;

    // Block 3 : bits [15:12]
    wire [3:0] s3_ci0, s3_ci1;
    wire       co3_ci0, co3_ci1;
    rca_4 b3_0 (.a(a[15:12]), .b(b[15:12]), .cin(1'b0), .sum(s3_ci0), .cout(co3_ci0));
    rca_4 b3_1 (.a(a[15:12]), .b(b[15:12]), .cin(1'b1), .sum(s3_ci1), .cout(co3_ci1));
    assign sum[15:12] = c12 ? s3_ci1  : s3_ci0;
    assign cout       = c12 ? co3_ci1 : co3_ci0;

endmodule

// ------------------------------------------------------------
// Helper : 4-bit ripple-carry adder used inside CSA blocks
// ------------------------------------------------------------
module rca_4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);
    wire [4:0] c;
    assign c[0] = cin;
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : FA4
            full_adder_1bit fa (
                .a    (a[i]),
                .b    (b[i]),
                .cin  (c[i]),
                .sum  (sum[i]),
                .cout (c[i+1])
            );
        end
    endgenerate
    assign cout = c[4];
endmodule