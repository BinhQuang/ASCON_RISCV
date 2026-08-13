module ascon_de2_top #(
    parameter GPIO_WIDTH = 32,
    parameter SPI_NUM_CHIP_SELECT = 1
) (
    input  [3:0]    KEY,
    input           CLOCK_50,
    input  [17:0]   SW,
    output [17:0]   LEDR,
    output [8:0]    LEDG,
    inout  [35:0]   GPIO_0,
    inout  [35:0]   GPIO_1,
    input           UART_RXD,
    output          UART_TXD,
    output wire [6:0] HEX0,    // 7-segment display for least significant hex digit
    output wire [6:0] HEX1,    // 7-segment display for next hex digit
    output wire [6:0] HEX2,    // ...
    output wire [6:0] HEX3,    
    output wire [6:0] HEX4,    
    output wire [6:0] HEX5,    
    output wire [6:0] HEX6,    
    output wire [6:0] HEX7     // 7-segment display for most significant hex digit
);
    
    wire   [31:0]   data_out;
   
    
    // Push-button debouncing
    reg reset_debounced;
    wire reset_internal;
    reg halt_debounced;
    wire halt_internal;

    always @(posedge CLOCK_50) begin
        reset_debounced <= ~KEY[0];
        halt_debounced  <= SW[0];
    end 
  
    assign reset_internal = reset_debounced;
    assign halt_internal  = halt_debounced; 
    assign LEDG[7] = reset_internal;
    assign LEDG[6] = reset_debounced;
  
    // GPIO signals
    wire [GPIO_WIDTH-1:0] gpio_input;
    wire [GPIO_WIDTH-1:0] gpio_oe;
    wire [GPIO_WIDTH-1:0] gpio_output;

    assign gpio_input[11] = ~KEY[3];
    assign gpio_input[12] = ~KEY[2];
    assign gpio_input[13] = SW[3];
    assign gpio_input[14] = SW[4];
    assign gpio_input[15] = SW[5];
 
    assign LEDR[0] = gpio_output[0];
    assign LEDR[1] = gpio_output[1];
    assign LEDR[2] = gpio_output[2];
    assign LEDR[3] = gpio_output[3];
    assign LEDR[4] = gpio_output[4];
    assign LEDR[5] = gpio_output[5];

    // =========================================================
    // KHỞI TẠO HỆ THỐNG RVX MCU (ĐÃ TÍCH HỢP ASCON)
    // =========================================================
    mcu #(
        .CLOCK_FREQUENCY      (50000000),           // Xung nhịp 50MHz của DE2
        .UART_BAUD_RATE       (9600),               // Tốc độ Baud cho UART
        .MEMORY_SIZE          (32768),              // RAM 32KB
		  .MEMORY_INIT_FILE ("test_ascon_prf_kit.hex"),
        .GPIO_WIDTH           (GPIO_WIDTH),
        .SPI_NUM_CHIP_SELECT  (SPI_NUM_CHIP_SELECT)
    ) mcu_instance (
        .clk_i          (CLOCK_50),
        .rst_i          (reset_internal),
        .halt           (halt_internal),
        //.uart_rx        (GPIO_0[0]),                // Chân cắm RX ngoại vi
        //.uart_tx        (GPIO_0[1]),                // Chân cắm TX ngoại vi (nối mạch USB-to-TTL vào đây)
		  .uart_rx  		(UART_RXD),							//Dùng usb - rs232
		  .uart_tx  		(UART_TXD),
        .gpio_input     (gpio_input),
        .gpio_oe        (gpio_oe),
        .gpio_output    (gpio_output),
        .sclk           (),
        .pico           (),
        .poci           (1'b0),
        .cs             ()
    );
  
    
    // =========================================================
    // KHỐI GIẢI MÃ HIỂN THỊ LED 7 ĐOẠN
    // =========================================================
    led7 led_dut (
        .reset      (reset_internal),
        .hex_value  (gpio_output),                     // Bắn dữ liệu 32-bit lên 8 LED
        .HEX0       (HEX0), 
        .HEX1       (HEX1), 
        .HEX2       (HEX2), 
        .HEX3       (HEX3),  
        .HEX4       (HEX4),  
        .HEX5       (HEX5),  
        .HEX6       (HEX6),  
        .HEX7       (HEX7)  
    );

endmodule