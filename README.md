# cora-z7-image-processing-accelerator

Hardware acceleration pipeline built on the AMD/Xilinx Zynq-7000 SoC (Cora Z7). Implements a custom convolution and image processing streaming in Verilog, using AXI4-Stream and AXI DMA for low-latency processing.

## Architectural Overview

![Vivado Block Design showing custom IP and AXI stream connected to Zynq PS](block_design.png)

The system streams $512 \times 512$ RGB pixel data from DDR memory into a custom Verilog processing core via AXI DMA, processes the frame in hardware, and writes the output back over the AXI4-Stream buses.

## Visual Results

| Initial Input | Grayscale Output | Edge Detected Output | 
| :---: | :---: | :---: | 
| <img src="input_image.jpg" width="250" alt="Initial Image"> | <img src="output_grayscale_image.png" width="250" alt="Grayscale Image"> | <img src="output_sobel_image.png" width="250" alt="Sobel Edge Output"> | 

## Hardware Specifications

* **Clock Frequency:** $50\text{ MHz}$
* **Throughput:** $262,144\text{ pixels processed} \rightarrow 5.24\text{ ms} \quad (\approx 190\text{ FPS})$
* **Line Buffers:** Block RAM (BRAM) dual row buffers provide a continuous $3 \times 3$ sliding window
* **Calculation:** $4$-stage arithmetic pipeline using hardware bit shifts to eliminate multiplier overhead

## Block Design

* **Zynq Processing System (PS7):** Controls software execution and memory management
* **AXI DMA:** Handles simple memory transfer streams between RAM and custom IP
* **AXI SmartConnect & Interconnect:** Seamless bridge between interfaces
* **Custom `axis_sobel` IP:** Houses line buffer sliding window, Sobel matrix math, and AXI-Stream handshaking protocols

## Function Explanation

Image processing is the act of using an algorithm to manipulate the values which represent the RGB setting of a pixel for each pixel in an image. CPUs can accomplish this by performing the algorithm on each pixel sequentially. For a $1080\text{p}$ image with $2,000,000\text{ pixels}$ this could take millions of clock cycles. An FPGA can significantly speed up the processing of each pixel through the use of spatial parallelism, reading $9\text{ pixels}$ simultaneously without memory latency, the pipeline calculates $1\text{ pixel}$ per clock cycle.

Edge detection relies on the Sobel operator which looks at a pixel and the $8\text{ pixels}$ immediately surrounding it. If the pixels on one side are black, and the other side white, it detects an edge and turns the center pixel bright white.

The FPGA can provide a major speed up in this situation by looking at $3\text{ rows}$ of pixels at once using buffers. The AXI-Stream sends in $1\text{ pixel}$ at a time, we can use non-blocking assignments along with our $2\text{ line buffers}$ to have a shifting $3 \times 3$ window. Once the value of all $9\text{ pixels}$ are known, the calculation is simple:

$$
G_x = (P_{13} + 2P_{23} + P_{33}) - (P_{11} + 2P_{21} + P_{31})
$$

$$
G_y = (P_{31} + 2P_{32} + P_{33}) - (P_{11} + 2P_{12} + P_{13})
$$

$$
\vert{}G\vert{} = \vert{}G_x\vert{} + \vert{}G_y\vert{}
$$

$\vert{}G\vert{}$ is clamped to $255$ to prevent overflow and packed into standard RGB format.

### Latency Synchronization

Because the calculation introduces a $4$ clock cycle delay control signals pass through a $4$-stage shift register, preventing truncations or phase mismatches.
