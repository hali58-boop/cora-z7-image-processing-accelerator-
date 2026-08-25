# cora-z7-image-processing-accelerator-
Hardware acceleration pipeline built on the AMD/Xilinx Zynq-7000 SoC (Cora Z7). Implements a custom convolution and image processing streaming in Verilog, using AXI4-Stream and AXI-DMA for low latency processing.

## Architectural Overview-
![Vivado Block Design showing custom IP and AXI stream connected to Zynq PS](block_design.png)
The system streams 512 x 512 RGB pixel data from DDR memory into a custom verilog processing core via AXI DMA, processes the frame in hardware, and writes the output back over the AXI4-Stream buses.

## Visual results
![Initial image](input_image.jpg)
![Grayscale image](output_grayscale_image.png)
![Edge detected image](output_sobel_image.png)

## Hardware Specifications-
 - Clock Frequency: 50 MHz
 - Throughput: 262,144 pixels processed -> 5.24 ms ~~ 190 FPS
 - Line Buffers: Block Ram (BRAM) dual row buffers provide continuous 3x3 sliding window
 - Calculation: 4 stage arithmetic pipeline using hardware bit shifts to eliminate multiplier overhead.

## Block Design-
 - Zynq Processing System (PS7): Controls software execution and memory management
 - AXI DMA: Handles simple memory transfer streams between RAM and custom IP
 - AXI Smartconnect and Interconnect: Seamless bridge between interfaces
 - Custom axis_sobel IP: Houses line buffer sliding window, Sobel matrix math, and Axi-Stream handshaking protocols.
   
## Function Explanation-
Image processing is the act of using an algorithm to manipulate the values which represent the RGB setting of a pixel for each pixel in an image. CPUs can accomplish this by performing the algorithm on each pixel sequentially. For a 1080p image with 2,000,000 pixels this could take millions of clock cycles. An FPGA can significantly speed up the processing of each pixel through the use of spatial parallelism, reading 9 pixels simultaneously without memory latency, the pipeline calculates 1 pixel per clock cycle.

Edge detection relies on the Sobel operator which looks at a pixel and the 8 pixels immediately surrounding it. If the pixels on one side are black, and the other side white, it detects an edge and turns the center pixel bright white.

The FPGA can provide a major speed up in this situation by looking at 3 rows of pixels at once using buffers. The AXI-Stream sends in 1 pixel at a time, we can use non blocking assignments along with our 2 line buffers to have a shifting 3x3 window. Once the value of all 9 pixels are known, the calculation is simple.

Gx = (P13 + 2P23 + P33) - (P11 + 2P21 + P31) 
Gy = (P31 + 2P32 + P33) - (P11 + 2P12 + P13)
|G| = |Gx| + |Gy|
|G| is clamped to 255 to prevent overflow and packed into standard RGB format.

### Latency synchronization
Because the calculation introduces a 4 clock cycle delay control signals pass through a 4 stage shift register, preventing truncations or phase mismatches.
