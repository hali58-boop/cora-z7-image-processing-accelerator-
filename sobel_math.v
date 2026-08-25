`timescale 1ns / 1ps

module sobel_math #(
    parameter DATA_WIDTH = 8   
    )
    (
    input wire clk,
    input wire ce,
    input wire [DATA_WIDTH-1:0] p11, input wire [DATA_WIDTH-1:0] p12, input wire [DATA_WIDTH-1:0] p13,
    input wire [DATA_WIDTH-1:0] p21, input wire [DATA_WIDTH-1:0] p22, input wire [DATA_WIDTH-1:0] p23,
    input wire [DATA_WIDTH-1:0] p31, input wire [DATA_WIDTH-1:0] p32, input wire [DATA_WIDTH-1:0] p33,
    output reg [DATA_WIDTH-1:0] sobel_out
    );
    reg signed [10:0] gx;
    reg signed [10:0] gy;
    reg [10:0] abs_gx;
    reg [10:0] abs_gy;
    reg [10:0] sum_g;
    always @ (posedge clk) begin
        if(ce) begin
        gx <= (p13 + (p23<<1) + p33) - (p11 + (p21<<1) + p31);
        gy <= (p31 + (p32<<1) + p33) - (p11 + (p12<<1) + p13);
        
        abs_gx <= (gx < 0) ? -gx : gx;
        abs_gy <= (gy < 0) ? -gy : gy;
        
        sum_g <= abs_gx + abs_gy;
        sobel_out <= (sum_g > 255) ? 8'd255 : sum_g[7:0];
        end
    end
endmodule
