// max_selector.v
`include "complex_pkg.v"
module MaxSelector #(
    parameter N = 4096,
    parameter BUCKETS = 512,             // number of buckets
    parameter BUCKET_SIZE = N/BUCKETS    // bins per bucket
)(
    input  wire clk,
    input  wire rst,
    input  wire valid_in,
    input  wire [$clog2(N)-1:0] bin_index,
    input  wire signed [`WL-1:0] in_re,
    input  wire signed [`WL-1:0] in_im,

    output reg valid_out,
    output reg [$clog2(N)-1:0] out_index,
    output reg signed [`WL-1:0] out_re,
    output reg signed [`WL-1:0] out_im
);
    // local
    reg [$clog2(BUCKET_SIZE)-1:0] count;
    reg [63:0] max_mag;
    reg [$clog2(N)-1:0] max_idx;
    reg signed [`WL-1:0] max_re, max_im;

    wire [63:0] cur_mag;
    MagSquared msq(.in_re(in_re), .in_im(in_im), .mag2(cur_mag));

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            count <= 0;
            valid_out <= 0;
            max_mag <= 0;
            max_idx <= 0;
            max_re <= 0;
            max_im <= 0;
        end else if (valid_in) begin
            if (count == 0) begin
                // reset bucket max
                max_mag <= cur_mag;
                max_idx <= bin_index;
                max_re <= in_re;
                max_im <= in_im;
            end else begin
                if (cur_mag > max_mag) begin
                    max_mag <= cur_mag;
                    max_idx <= bin_index;
                    max_re <= in_re;
                    max_im <= in_im;
                end
            end

            if (count == BUCKET_SIZE-1) begin
                // bucket done → output max
                out_index <= max_idx;
                out_re <= max_re;
                out_im <= max_im;
                valid_out <= 1;
                count <= 0;
            end else begin
                count <= count + 1;
                valid_out <= 0;
            end
        end else begin
            valid_out <= 0;
        end
    end
endmodule
