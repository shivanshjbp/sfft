// butterfly.v
`include "complex_pkg.v"
module Butterfly (
    input  signed [`WL-1:0] a_re,
    input  signed [`WL-1:0] a_im,
    input  signed [`WL-1:0] b_re,
    input  signed [`WL-1:0] b_im,
    output signed [`WL-1:0] y0_re,
    output signed [`WL-1:0] y0_im,
    output signed [`WL-1:0] y1_re,
    output signed [`WL-1:0] y1_im
);
    // y0 = a + b
    assign y0_re = a_re + b_re;
    assign y0_im = a_im + b_im;
    // y1 = a - b
    assign y1_re = a_re - b_re;
    assign y1_im = a_im - b_im;
endmodule
