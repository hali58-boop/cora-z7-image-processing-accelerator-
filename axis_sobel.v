
`timescale 1 ns / 1 ps

	module axis_sobel #
	(
		// Users to add parameters here

		// User parameters ends
		// Do not modify the parameters beyond this line


		// Parameters of Axi Slave Bus Interface S00_AXIS
		parameter integer C_S00_AXIS_TDATA_WIDTH	= 32,

		// Parameters of Axi Master Bus Interface M00_AXIS
		parameter integer C_M00_AXIS_TDATA_WIDTH	= 32,
		parameter integer C_M00_AXIS_START_COUNT	= 32
	)
	(
		// Users to add ports here

		// User ports ends
		// Do not modify the ports beyond this line


		// Ports of Axi Slave Bus Interface S00_AXIS
		input wire  s00_axis_aclk,
		input wire  s00_axis_aresetn,
		output wire  s00_axis_tready,
		input wire [C_S00_AXIS_TDATA_WIDTH-1 : 0] s00_axis_tdata,
		input wire [(C_S00_AXIS_TDATA_WIDTH/8)-1 : 0] s00_axis_tstrb,
		input wire  s00_axis_tlast,
		input wire  s00_axis_tvalid,

		// Ports of Axi Master Bus Interface M00_AXIS
		input wire  m00_axis_aclk,
		input wire  m00_axis_aresetn,
		output wire  m00_axis_tvalid,
		output wire [C_M00_AXIS_TDATA_WIDTH-1 : 0] m00_axis_tdata,
		output wire [(C_M00_AXIS_TDATA_WIDTH/8)-1 : 0] m00_axis_tstrb,
		output wire  m00_axis_tlast,
		input wire  m00_axis_tready
	);
    
    
    
	// Add user logic here
    wire [7:0] gray_in = (s00_axis_tdata[23:16] >> 2) + (s00_axis_tdata[15:8] >> 1) + (s00_axis_tdata[7:0] >> 2);
    wire [7:0] p11, p12, p13;
    wire [7:0] p21, p22, p23;
    wire [7:0] p31, p32, p33; 
    
    wire axis_ce = s00_axis_tvalid && m00_axis_tready;
    
    line_buffer #(
        .DATA_WIDTH(8),
        .IMG_WIDTH(512)
    )
    line_buf_inst(
        .clk(s00_axis_aclk),
        .ce(axis_ce),
        .pixel_in(gray_in),
        .p11(p11), .p12(p12), .p13(p13),
        .p21(p21), .p22(p22), .p23(p23),
        .p31(p31), .p32(p32), .p33(p33)
        );
        
    wire [7:0] sobel_out;
    sobel_math #(
        .DATA_WIDTH(8)
    ) sobel_math_inst(
        .clk(s00_axis_aclk),
        .ce(axis_ce),
        .p11(p11), .p12(p12), .p13(p13),
        .p21(p21), .p22(p22), .p23(p23),
        .p31(p31), .p32(p32), .p33(p33),
        .sobel_out(sobel_out)
        );
        
    assign m00_axis_tdata = {8'h00, sobel_out, sobel_out, sobel_out};
    
    reg [3:0] valid_pipe;
    reg [3:0] last_pipe;

    always @(posedge s00_axis_aclk) begin
      if (!s00_axis_aresetn) begin
        valid_pipe <= 4'b0;
        last_pipe  <= 4'b0;
      end else if (axis_ce) begin
        valid_pipe <= {valid_pipe[2:0], s00_axis_tvalid};
        last_pipe  <= {last_pipe[2:0], s00_axis_tlast};
      end
    end

    assign m00_axis_tvalid = valid_pipe[3];
    assign m00_axis_tlast  = last_pipe[3];
    assign s00_axis_tready = m00_axis_tready;
    assign m00_axis_tstrb  = s00_axis_tstrb;
        
  
	// User logic ends

	endmodule
