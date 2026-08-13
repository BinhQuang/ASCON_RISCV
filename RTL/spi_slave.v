
module spi_slave(
    input wire sclk,      // SPI clock
    input wire cs,        // Chip Select (active low)
    output wire miso,      // Master In Slave Out (MISO)
    input  wire  mosi,
    output reg [31:0] data_out // D? li?u đ?c đư?c
);
    parameter num_bits = 32; // S? lư?ng bit c?n đ?c (t?i đa 32 bit)
    reg [4:0] bit_count = 5'b0;   // Bi?n đ?m s? bit đ? đ?c
    reg tx_bit = 1'b0;
    reg [31:0] data_reg = 32'b0;
    reg recieve = 1'b0;
    always @(posedge sclk or posedge cs) begin
        if (cs == 1'b1) begin
            // CS high, d?ng nh?n d? li?u, reset bit_count
            bit_count <= 5'b0;
            data_reg <= 32'b0;
        end else if (cs == 1'b0 && bit_count < num_bits) begin
            // Nh?n d? li?u khi CS v?n low và bit_count nh? hơn num_bits
            data_reg <= {data_reg[30:0], mosi}; // D?ch và lưu d? li?u MOSI
            bit_count <= bit_count + 1;         // Tăng b? đ?m bit
        end
    end
    always @(negedge sclk) begin
       if (!cs) tx_bit <= data_reg[31];
       else recieve <= 1'b0;
       if(bit_count == 7 || bit_count == 15 || bit_count == 31)     
            recieve <=  1'b1;
       if (recieve)  begin
            data_out <= data_reg ;
            recieve <= 1'b0;
       end 
    end
    assign miso = cs ? 1'bZ : tx_bit;  
    
endmodule
