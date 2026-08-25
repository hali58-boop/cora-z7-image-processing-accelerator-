#include <stdio.h>
#include <xaxidma_hw.h>
#include <xstatus.h>
#include "xil_types.h"
#include "xil_printf.h"
#include "xparameters.h"
#include "xaxidma.h"
#include "xil_cache.h"
#include "image_data.h" 

// Set image size 
#define NUM_PIXELS 262144
#define BUFFER_BYTES (NUM_PIXELS * sizeof(u32))

// Define RAM buffer locations aligned to 32-byte cache line boundaries
u32 tx_buffer[NUM_PIXELS] __attribute__ ((aligned(32)));
u32 rx_buffer[NUM_PIXELS] __attribute__ ((aligned(32)));

XAxiDma AxiDma;

int init_dma(void){
    XAxiDma_Config *CfgPtr;
    int status;
    // Look up hardware settings
    #ifdef XPAR_XAXIDMA_0_BASEADDR 
    CfgPtr = XAxiDma_LookupConfig(XPAR_XAXIDMA_0_BASEADDR);
    #else 
    CfgPtr = XAxiDma_LookupConfig(XPAR_AXI_DMA_0_DEVICE_ID);
    #endif

    if(!CfgPtr){
        xil_printf("Error: No DMA Config found\r\n");
        return XST_FAILURE;
    }

    // Initialize driver with hardware config
    status = XAxiDma_CfgInitialize(&AxiDma, CfgPtr);
    if(status != XST_SUCCESS){
        xil_printf("Error: DMA Initialization Failed\r\n");
        return XST_FAILURE;
    }
    // 3. Ensure Scatter-Gather mode is disabled
    if (XAxiDma_HasSg(&AxiDma)) {
        xil_printf("Error: DMA configed for Scatter-Gather mode, expected Simple Mode\r\n");
        return XST_FAILURE;
    }

        return XST_SUCCESS;
    }

    void populate_test_pixels(void){ // 32 bit pixel 0x 00 red green blue
        for(int i = 0; i<NUM_PIXELS; i++){
            tx_buffer[i] = input_image[i];
        }
    }

int main(void){
    int status;
    xil_printf("-Starting Grayscale DMA Test-");
    status = init_dma();
    if(status != XST_SUCCESS){
        xil_printf("DMA Initialiation Failed\r\n");
        return XST_FAILURE;
    }
    populate_test_pixels();
    Xil_DCacheFlushRange((UINTPTR)tx_buffer, BUFFER_BYTES);

    // Open receive before transfer to prevent data spill
    xil_printf("rx_buffer RAM Address: 0x%08X\r\n", (UINTPTR)rx_buffer);
    status = XAxiDma_SimpleTransfer(&AxiDma, (UINTPTR)rx_buffer, BUFFER_BYTES, XAXIDMA_DEVICE_TO_DMA);
    if(status != XST_SUCCESS){
        xil_printf("Error Starting RX DMA Transfer\r\n");
        return XST_FAILURE;
    }
    
    status = XAxiDma_SimpleTransfer(&AxiDma, (UINTPTR)tx_buffer, BUFFER_BYTES, XAXIDMA_DMA_TO_DEVICE);
    if(status != XST_SUCCESS){
        xil_printf("Error Starting TX DMA Transfer\r\n");
        return XST_FAILURE;
    }
     
    while(XAxiDma_Busy(&AxiDma, XAXIDMA_DMA_TO_DEVICE) || XAxiDma_Busy(&AxiDma, XAXIDMA_DEVICE_TO_DMA)){
    }    
    Xil_DCacheInvalidateRange((UINTPTR)rx_buffer, BUFFER_BYTES);

    xil_printf("\r\n DMA Transfer Complete - Printing 50 Test Pixels \r\n");
    xil_printf("Pixel #| Input | Output(Grayscale)\r\n");
    xil_printf("----\r\n");
    for(int i = 0; i < 50; i++){
        xil_printf("%2d  |  0x%08x  |  0x%08x  |\r\n", i, (unsigned int) tx_buffer[i], (unsigned int) rx_buffer[i]);
    }
    xil_printf("----\r\n");
    return XST_SUCCESS;
}
