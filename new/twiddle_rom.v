// twiddle_rom.v
`include "complex_pkg.v"
module TwiddleROM #(
    parameter N = 4096
)(
    input  wire [$clog2(N)-1:0] addr,
    output reg  signed [`WL-1:0] tw_re,
    output reg  signed [`WL-1:0] tw_im
);
    // Memory arrays
    reg [31:0] mem_re [0:N-1];
    reg [31:0] mem_im [0:N-1];

    initial begin
        // Make sure these files are present in the synthesis/sim folder
        $readmemh("tw_re.mem", mem_re);
        $readmemh("tw_im.mem", mem_im);
    end

    always @(*) begin
        tw_re = $signed(mem_re[addr]);
        tw_im = $signed(mem_im[addr]);
    end
endmodule
