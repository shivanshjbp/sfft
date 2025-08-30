// sfft_top.v
`include "complex_pkg.v"

module SFFT_Top (
    input clk,
    input rst,
    input valid_in,
    input signed [`WL-1:0] in_re,
    input signed [`WL-1:0] in_im,

    output wire valid_out,
    output wire [$clog2(4096)-1:0] out_index,
    output wire signed [`WL-1:0] out_re,
    output wire signed [`WL-1:0] out_im
);
    // stage wires
    wire s_valid;
    wire signed [`WL-1:0] s_re, s_im;

    wire fft_valid;
    wire signed [`WL-1:0] fft_re, fft_im;
    reg [$clog2(4096)-1:0] fft_idx;
    always @(posedge clk or posedge rst) begin
        if (rst) fft_idx <= 0;
        else if (fft_valid) fft_idx <= fft_idx + 1;
    end

    wire ms_valid;
    wire [$clog2(4096)-1:0] ms_idx;
    wire signed [`WL-1:0] ms_re, ms_im;

    wire vt_valid;
    wire [$clog2(4096)-1:0] vt_idx;
    wire signed [`WL-1:0] vt_re, vt_im;

    // --- Pipeline ---
    SamplingFiltering SF (
        .clk(clk), .rst(rst),
        .valid_in(valid_in),
        .in_re(in_re), .in_im(in_im),
        .valid_out(s_valid),
        .out_re(s_re), .out_im(s_im)
    );

    DenseFFT_R22 #(.N(4096), .LOGN(12)) FFT (
        .clk(clk), .rst(rst),
        .valid_in(s_valid),
        .in_re(s_re), .in_im(s_im),
        .valid_out(fft_valid),
        .out_re(fft_re), .out_im(fft_im)
    );

    MaxSelector #(.N(4096), .BUCKETS(512)) MS (
        .clk(clk), .rst(rst),
        .valid_in(fft_valid),
        .bin_index(fft_idx),
        .in_re(fft_re), .in_im(fft_im),
        .valid_out(ms_valid),
        .out_index(ms_idx),
        .out_re(ms_re), .out_im(ms_im)
    );

    Voter #(.N(4096), .THRESH(2)) VT (
        .clk(clk), .rst(rst),
        .valid_in(ms_valid),
        .in_index(ms_idx),
        .in_re(ms_re), .in_im(ms_im),
        .valid_out(vt_valid),
        .out_index(vt_idx),
        .out_re(vt_re), .out_im(vt_im)
    );

    ValueCompute #(.N(4096)) VC (
        .clk(clk), .rst(rst),
        .valid_in(vt_valid),
        .in_index(vt_idx),
        .in_re(vt_re), .in_im(vt_im),
        .valid_out(valid_out),
        .out_index(out_index),
        .out_re(out_re), .out_im(out_im)
    );

endmodule
