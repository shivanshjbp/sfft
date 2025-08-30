// complex_mult.v
`include "complex_pkg.v"
module ComplexMult (
    input  signed [`WL-1:0] a_re,
    input  signed [`WL-1:0] a_im,
    input  signed [`WL-1:0] b_re,
    input  signed [`WL-1:0] b_im,
    output signed [`WL-1:0] y_re,
    output signed [`WL-1:0] y_im
);
    // Use 64-bit accumulators for intermediate products
    wire signed [63:0] p0 = a_re * b_re; // real*real
    wire signed [63:0] p1 = a_im * b_im; // imag*imag
    wire signed [63:0] p2 = a_re * b_im; // real*imag
    wire signed [63:0] p3 = a_im * b_re; // imag*real

    // (a_re + j a_im) * (b_re + j b_im) = (p0 - p1) + j(p3 + p2)
    // After multiplication we need to shift right by FB fractional bits
    wire signed [63:0] r_re = (p0 - p1);
    wire signed [63:0] r_im = (p3 + p2);

    // Rounding/truncation: take bits [FB+WL-1:FB] (signed)
    assign y_re = r_re >>> `FB;
    assign y_im = r_im >>> `FB;
endmodule
