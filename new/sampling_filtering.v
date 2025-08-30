// sampling_filtering.v
`include "complex_pkg.v"
module SamplingFiltering #(
    parameter NBUF = 8192,
    parameter COEFFS = 6
)(
    input clk,
    input rst,
    input valid_in,
    input signed [`WL-1:0] in_re,
    input signed [`WL-1:0] in_im,
    output reg valid_out,
    output reg signed [`WL-1:0] out_re,
    output reg signed [`WL-1:0] out_im
);
    reg signed [`WL-1:0] buffer_re [0:NBUF-1];
    reg signed [`WL-1:0] buffer_im [0:NBUF-1];
    reg signed [`WL-1:0] coeffs [0:COEFFS-1];
    integer i;

    initial begin
        // Example symmetric FIR (same as earlier). These are 32-bit hex values
        coeffs[0] = 32'h3E94FDF4;
        coeffs[1] = 32'h3E9E8489;
        coeffs[2] = 32'h3FC00000;
        coeffs[3] = 32'h3FC00000;
        coeffs[4] = 32'h3E9E8489;
        coeffs[5] = 32'h3E94FDF4;
    end

    reg signed [63:0] acc_re;
    reg signed [63:0] acc_im;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            valid_out <= 0;
            out_re <= 0;
            out_im <= 0;
            for (i=0;i<NBUF;i=i+1) begin
                buffer_re[i] <= 0;
                buffer_im[i] <= 0;
            end
        end else begin
            if (valid_in) begin
                // shift
                for (i=NBUF-1;i>0;i=i-1) begin
                    buffer_re[i] <= buffer_re[i-1];
                    buffer_im[i] <= buffer_im[i-1];
                end
                buffer_re[0] <= in_re;
                buffer_im[0] <= in_im;

                // FIR
                acc_re = 0;
                acc_im = 0;
                for (i=0;i<COEFFS;i=i+1) begin
                    acc_re = acc_re + buffer_re[i] * coeffs[i];
                    acc_im = acc_im + buffer_im[i] * coeffs[i];
                end
                // truncate to WL
                out_re <= acc_re >>> `FB;
                out_im <= acc_im >>> `FB;
                valid_out <= 1;
            end else begin
                valid_out <= 0;
            end
        end
    end
endmodule
