// voter.v
`include "complex_pkg.v"
module Voter #(
    parameter N = 4096,
    parameter THRESH = 2
)(
    input  wire clk,
    input  wire rst,
    input  wire valid_in,
    input  wire [$clog2(N)-1:0] in_index,
    input  wire signed [`WL-1:0] in_re,
    input  wire signed [`WL-1:0] in_im,

    output reg valid_out,
    output reg [$clog2(N)-1:0] out_index,
    output reg signed [`WL-1:0] out_re,
    output reg signed [`WL-1:0] out_im
);
    reg [7:0] vote_count [0:N-1]; // simplistic RAM-based counter

    integer i;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            valid_out <= 0;
            out_index <= 0;
            out_re <= 0;
            out_im <= 0;
            for (i=0; i<N; i=i+1) vote_count[i] <= 0;
        end else if (valid_in) begin
            vote_count[in_index] <= vote_count[in_index] + 1;

            if (vote_count[in_index] >= THRESH) begin
                valid_out <= 1;
                out_index <= in_index;
                out_re <= in_re;
                out_im <= in_im;
            end else begin
                valid_out <= 0;
            end
        end else begin
            valid_out <= 0;
        end
    end
endmodule
