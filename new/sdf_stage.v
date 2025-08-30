// sdf_stage.v
`include "complex_pkg.v"
module SDFStage #(
    parameter STAGE = 0,         // stage index (0 is first)
    parameter N = 4096,
    parameter LOGN = 12          // for N=4096 -> LOGN=12
)(
    input  wire clk,
    input  wire rst,
    input  wire valid_in,
    input  wire signed [`WL-1:0] in_re,
    input  wire signed [`WL-1:0] in_im,
    output reg  valid_out,
    output reg  signed [`WL-1:0] out_re,
    output reg  signed [`WL-1:0] out_im
);
    // Each stage needs a delay of D = 2^(STAGE) (SDF behavior for radix-2^2)
    localparam integer D = (1 << STAGE);

    // Simple FIFO/shift register implementation for delay D
    reg signed [`WL-1:0] delay_re [0:D-1];
    reg signed [`WL-1:0] delay_im [0:D-1];
    integer i;

    // twiddle ROM for stage (addresses will be derived outside; here we'll use local counter)
    // For proper Radix-2^2 twiddle indices, caller must supply correct twiddle addresses.
    // We implement a local simple counter to pick twiddles matching streaming order.
    reg [$clog2(N)-1:0] tw_addr;
    wire signed [`WL-1:0] tw_re, tw_im;

    // instantiate shared TwiddleROM (global mem)
    TwiddleROM #(N) twrom (.addr(tw_addr), .tw_re(tw_re), .tw_im(tw_im));

    // complex multiply
    wire signed [`WL-1:0] mul_re, mul_im;
    ComplexMult cmul (.a_re(delay_re[D-1]), .a_im(delay_im[D-1]), .b_re(tw_re), .b_im(tw_im),
                      .y_re(mul_re), .y_im(mul_im));

    // butterfly results
    wire signed [`WL-1:0] y0_re, y0_im, y1_re, y1_im;
    Butterfly bf (.a_re(in_re), .a_im(in_im), .b_re(delay_re[D-1]), .b_im(delay_im[D-1]),
                  .y0_re(y0_re), .y0_im(y0_im), .y1_re(y1_re), .y1_im(y1_im));

    // control
    reg phase; // toggles each sample to alternate between feed and compute
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            phase <= 0;
            tw_addr <= 0;
            valid_out <= 0;
            out_re <= 0;
            out_im <= 0;
            for (i=0;i<D;i=i+1) begin
                delay_re[i] <= 0;
                delay_im[i] <= 0;
            end
        end else begin
            if (valid_in) begin
                // shift delay FIFO
                if (D>1) begin
                    for (i=D-1;i>0;i=i-1) begin
                        delay_re[i] <= delay_re[i-1];
                        delay_im[i] <= delay_im[i-1];
                    end
                end
                delay_re[0] <= in_re;
                delay_im[0] <= in_im;

                if (phase == 0) begin
                    // output direct y0 (a + b) -> non-twiddled
                    out_re <= y0_re;
                    out_im <= y0_im;
                    valid_out <= 1;
                    // no twiddle multiply yet
                end else begin
                    // apply twiddle to y1 branch (complex multiplication)
                    // mul_re/mul_im uses the delayed sample multiplied by twiddle
                    // output y1_twiddled = (a - b)*twiddle
                    // Note: here we multiply delayed value by twiddle; to be exact,
                    // a proper Radix-22 ordering and addresses are required. This skeleton
                    // uses tw_addr sequence to pick twiddle entries in streaming order.
                    out_re <= mul_re; // approximation: placing multiplied delayed sample
                    out_im <= mul_im;
                    valid_out <= 1;
                    tw_addr <= tw_addr + 1;
                end
                phase <= ~phase;
            end else begin
                valid_out <= 0;
            end
        end
    end
endmodule
