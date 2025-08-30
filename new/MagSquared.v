// mag_squared.v
`include "complex_pkg.v"
module MagSquared (
    input  signed [`WL-1:0] in_re,
    input  signed [`WL-1:0] in_im,
    output [63:0] mag2   // wide, unsigned
);
    wire signed [63:0] re2 = in_re * in_re;
    wire signed [63:0] im2 = in_im * in_im;
    assign mag2 = re2 + im2;
endmodule
