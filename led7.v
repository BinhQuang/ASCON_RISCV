
module led7(
	 input reset,
    input wire [31:0] hex_value, 
	 output reg [6:0] HEX0,    // 7-segment display for least significant hex digit
    output reg [6:0] HEX1,    // 7-segment display for next hex digit
    output reg [6:0] HEX2,    // ...
    output reg [6:0] HEX3,    
    output reg [6:0] HEX4,    
    output reg [6:0] HEX5,    
    output reg [6:0] HEX6,    
    output reg [6:0] HEX7     // 7-segment display for most significant hex digit
);

//parameter [31:0] hex_value = 32'h12345678;
wire [31:0] hex_reg;
assign hex_reg = (hex_value == hex_value) ? hex_value : hex_reg;
// Function to convert 4-bit hex digit to 7-segment display
function [6:0] hex_to_7seg;
    input [3:0] hex_digit;
    begin
        case (hex_digit)
            4'h0: hex_to_7seg = 7'b1000000; // 0
            4'h1: hex_to_7seg = 7'b1111001; // 1
            4'h2: hex_to_7seg = 7'b0100100; // 2
            4'h3: hex_to_7seg = 7'b0110000; // 3
            4'h4: hex_to_7seg = 7'b0011001; // 4
            4'h5: hex_to_7seg = 7'b0010010; // 5
            4'h6: hex_to_7seg = 7'b0000010; // 6
            4'h7: hex_to_7seg = 7'b1111000; // 7
            4'h8: hex_to_7seg = 7'b0000000; // 8
            4'h9: hex_to_7seg = 7'b0010000; // 9
            4'hA: hex_to_7seg = 7'b0001000; // A
            4'hB: hex_to_7seg = 7'b0000011; // B
            4'hC: hex_to_7seg = 7'b1000110; // C
            4'hD: hex_to_7seg = 7'b0100001; // D
            4'hE: hex_to_7seg = 7'b0000110; // E
            4'hF: hex_to_7seg = 7'b0001110; // F
            default: hex_to_7seg = 7'b1111111; // Blank
        endcase
    end
endfunction

// Assign each nibble of the 32-bit hex value to the corresponding 7-segment display
always @(*) begin

//    HEX0 = hex_to_7seg(hex_value[3:0]);   // Least significant nibble
//    HEX1 = hex_to_7seg(hex_value[7:4]);
//    HEX2 = hex_to_7seg(hex_value[11:8]);
//    HEX3 = hex_to_7seg(hex_value[15:12]);
//    HEX4 = hex_to_7seg(hex_value[19:16]);
//    HEX5 = hex_to_7seg(hex_value[23:20]);
//    HEX6 = hex_to_7seg(hex_value[27:24]);
//    HEX7 = hex_to_7seg(hex_value[31:28]); // Most significant nibble
	 if (reset) begin
		HEX0 = 7'b1111111;
		HEX1 = 7'b1111111;
		HEX2 = 7'b1111111;
		HEX3 = 7'b1111111;
		HEX4 = 7'b1111111;
		HEX5 = 7'b1111111;
		HEX6 = 7'b1111111;
		HEX7 = 7'b1111111;
	 end
	 HEX0 = hex_to_7seg(hex_reg[3:0]);   // Least significant nibble
    HEX1 = hex_to_7seg(hex_reg[7:4]);
    HEX2 = hex_to_7seg(hex_reg[11:8]);
    HEX3 = hex_to_7seg(hex_reg[15:12]);
    HEX4 = hex_to_7seg(hex_reg[19:16]);
    HEX5 = hex_to_7seg(hex_reg[23:20]);
    HEX6 = hex_to_7seg(hex_reg[27:24]);
    HEX7 = hex_to_7seg(hex_reg[31:28]); // Most significant nibble
end

endmodule
