`timescale 1ns / 1ps

module line_buffer #(
    parameter DATA_WIDTH = 8,
    parameter IMG_WIDTH = 512
    )(
    input wire clk,
    input wire ce,
    input wire [DATA_WIDTH-1:0] pixel_in,
    output reg [DATA_WIDTH-1:0] p11, output reg [DATA_WIDTH-1:0] p12, output reg [DATA_WIDTH-1:0] p13,
    output reg [DATA_WIDTH-1:0] p21, output reg [DATA_WIDTH-1:0] p22, output reg [DATA_WIDTH-1:0] p23,
    output reg [DATA_WIDTH-1:0] p31, output reg [DATA_WIDTH-1:0] p32, output reg [DATA_WIDTH-1:0] p33 
    );
    
    reg [DATA_WIDTH-1:0] line_buf1[IMG_WIDTH-1:0];
    reg [DATA_WIDTH-1:0] line_buf2[IMG_WIDTH-1:0];
    reg [8:0] wr_ptr = 0;
    wire[DATA_WIDTH-1:0] lb1_out = line_buf1[wr_ptr];
    wire[DATA_WIDTH-1:0] lb2_out = line_buf2[wr_ptr];
    
    always @(posedge clk) begin 
        if(ce) begin
            line_buf2[wr_ptr] <= pixel_in;
            line_buf1[wr_ptr] <= lb2_out;
            
            if(wr_ptr == IMG_WIDTH-1) 
                wr_ptr <= 0;
            else 
                wr_ptr <= wr_ptr + 1'b1;
                
            p31 <= p32;
            p32 <= p33;
            p33 <= pixel_in;
            
            p21 <= p22;
            p22 <= p23;
            p23 <= lb2_out;
            
            p11 <= p12;
            p12 <= p13;
            p13 <= lb1_out;
       end
   end                           
endmodule
