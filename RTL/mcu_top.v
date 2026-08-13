// ----------------------------------------------------------------------------
// Copyright (c) 2020-2025 RVX contributors
//
// This work is licensed under the MIT License, see LICENSE file for details.
// SPDX-License-Identifier: MIT
// ----------------------------------------------------------------------------

//////////////////////////////////////////////////////////////////////////////////
// Company: ASIC LAB - UIT
// Engineer: Thinh Tran 
//
// Design Name: 
// Module Name: mcu
// Project Name: RISC-V WISHBONE BUS
//////////////////////////////////////////////////////////////////////////////////
// CPU wrapper wishbone bus                                                     //
// RISCV_CPU <-> CPU2WB <-> WB_inter <-> WB_Device                              //
//////////////////////////////////////////////////////////////////////////////////


module mcu_top #(
    // Frequency of 'clk_i' signal
    parameter CLOCK_FREQUENCY = 50000000  ,
    // Desired baud rate for UART unit
    parameter UART_BAUD_RATE = 9600       ,
    // Memory size in bytes - must be a power of 2
    parameter MEMORY_SIZE = 8192          ,
    // Text file with program and data (one hex value per line)
    parameter MEMORY_INIT_FILE = "ascon_all_debug.hex"       ,
    // Address of the first instruction to fetch from memory
    parameter BOOT_ADDRESS = 32'h00000000 ,
    // Number of available I/O ports
    parameter GPIO_WIDTH = 32              ,
    // Number of CS (Chip Select) pins for the SPI controller
    parameter SPI_NUM_CHIP_SELECT = 1
    
    ) (
    input   wire                            clk_i         ,
    input   wire                            rst_i         ,
    input   wire                            halt          ,
    // UART physical
    input   wire                            uart_rx       ,
    output  wire                            uart_tx       ,
    // SPI physical
    output  wire                            sclk          ,
    output  wire                            pico          ,
    input   wire                            poci          ,
    output  wire  [SPI_NUM_CHIP_SELECT-1:0] cs            ,    
	// GPIO physical
    inout  wire  [GPIO_WIDTH-1:0]           gpio 
    
    );

    // GPIO signals
    wire [GPIO_WIDTH-1:0] gpio_input;
    wire [GPIO_WIDTH-1:0] gpio_oe;
    wire [GPIO_WIDTH-1:0] gpio_output;
 
    genvar i;
    generate
    for (i = 0; i < GPIO_WIDTH; i=i+1) begin :gengpio
    assign gpio_input[i] = gpio_oe[i] == 1'b1 ? gpio_output[i] : gpio[i];
    assign gpio[i] = gpio_oe[i] == 1'b1 ? gpio_output[i] : 1'bZ;
    end
    endgenerate

    // Push-button debouncing
    reg reset_debounced;
    reg halt_debounced;

  always @(posedge clk_i) begin
		reset_debounced <= rst_i;
		halt_debounced  <= halt;
  end 

  mcu #(

  // Please adjust these two parameters accordingly
  .CLOCK_FREQUENCY          (CLOCK_FREQUENCY    ), //50000000
  .UART_BAUD_RATE           (UART_BAUD_RATE     ),
  .MEMORY_SIZE              (MEMORY_SIZE        ),
  .MEMORY_INIT_FILE         (MEMORY_INIT_FILE   ),
  .GPIO_WIDTH               (GPIO_WIDTH         ),
  .SPI_NUM_CHIP_SELECT		(SPI_NUM_CHIP_SELECT)
  ) mcu_instance (

  // Note that unused inputs are hardwired to zero,
  // while unused outputs are left open.

  .clk_i                    (clk_i                      ),
  .rst_i                    (reset_debounced            ),
  .halt                     (halt_debounced             ),

  .uart_rx                  (uart_rx                    ),
  .uart_tx                  (uart_tx                    ),
  .gpio_input               (gpio_input                 ),
  .gpio_oe                  (gpio_oe   				     ),
  .gpio_output              (gpio_output   				  ),
  .sclk                     (sclk                       ),
  .pico                     (pico                       ),
  .poci                     (poci                       ),
  .cs                       (cs                         )
  );

endmodule