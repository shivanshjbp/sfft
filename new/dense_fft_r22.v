// dense_fft_r22.v
`include "complex_pkg.v"
module DenseFFT_R22 #(
    parameter N = 4096,
    parameter LOGN = 12
)(
    input  wire clk,
    input  wire rst,
    input  wire valid_in,
    input  wire signed [`WL-1:0] in_re,
    input  wire signed [`WL-1:0] in_im,
    output wire valid_out,
    output wire signed [`WL-1:0] out_re,
    output wire signed [`WL-1:0] out_im
);
    // We instantiate LOGN stages of Radix-2 per normal SDF.
    // For Radix-2^2 we pair two adjacent Radix-2 stages into one SDFStage,
    // so number of SDFStage instances = LOGN/2 (assume LOGN even).
    localparam integer STAGES = LOGN/2;
    genvar gi;
    wire signed [`WL-1:0] stage_re [0:STAGES];
    wire signed [`WL-1:0] stage_im [0:STAGES];
    wire stage_valid [0:STAGES];
    integer idx;

    // Tie inputs
    assign stage_re[0] = in_re;
    assign stage_im[0] = in_im;
    assign stage_valid[0] = valid_in;

    // Instantiate stages
    generate
        for (gi = 0; gi < STAGES; gi = gi + 1) begin : SDF_STAGES
            wire s_valid_out;
            wire signed [`WL-1:0] s_out_re;
            wire signed [`WL-1:0] s_out_im;

            SDFStage #(.STAGE(gi), .N(N), .LOGN(LOGN)) stage_i (
                .clk(clk),
                .rst(rst),
                .valid_in(stage_valid[gi]),
                .in_re(stage_re[gi]),
                .in_im(stage_im[gi]),
                .valid_out(s_valid_out),
                .out_re(s_out_re),
                .out_im(s_out_im)
            );

            // Hook next stage inputs (simple pass-through; a more advanced design
            // inserts buffers or adapts valid signals timing)
            assign stage_re[gi+1] = s_out_re;
            assign stage_im[gi+1] = s_out_im;
            assign stage_valid[gi+1] = s_valid_out;
        end
    endgenerate

    // Final outputs
    assign valid_out = stage_valid[STAGES];
    assign out_re = stage_re[STAGES];
    assign out_im = stage_im[STAGES];

endmodule
