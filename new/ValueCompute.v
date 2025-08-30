// value_compute.v
`include "complex_pkg.v"
module ValueCompute #(
    parameter N = 4096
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
    // simple accumulation + count
    reg signed [63:0] acc_re [0:N-1];
    reg signed [63:0] acc_im [0:N-1];
    reg [15:0] acc_count [0:N-1];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            valid_out <= 0;
        end else if (valid_in) begin
            acc_re[in_index] <= acc_re[in_index] + in_re;
            acc_im[in_index] <= acc_im[in_index] + in_im;
            acc_count[in_index] <= acc_count[in_index] + 1;

            // produce averaged value
            out_index <= in_index;
            out_re <= acc_re[in_index] / acc_count[in_index];
            out_im <= acc_im[in_index] / acc_count[in_index];
            valid_out <= 1;
        end else begin
            valid_out <= 0;
        end
    end
endmodule
