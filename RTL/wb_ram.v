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
// Module Name: wb_ram
// Project Name: RISC-V WISHBONE BUS
//////////////////////////////////////////////////////////////////////////////////

module wb_ram #(
  // Memory size in bytes
  parameter MEMORY_SIZE      = 8192,
  // Text file with program and data (one hex value per line)
  parameter MEMORY_INIT_FILE = "ascon_debug.hex"       
) (
  // Global signals
  input   wire          clk_i,
  input   wire          rst_i,
  
  // Wishbone signals
  input   wire [31:0]   adr_i,   // byte address
  input   wire [31:0]   dat_i,
  output  wire  [31:0]  dat_o,
  input   wire          we_i,
  input   wire [3:0]    sel_i,
  input   wire          stb_i,
  input   wire          cyc_i,
  output  wire          ack_o
);

  wire                        reset_internal;
  wire [31:0]                 effective_address;
  wire                        invalid_address;

  reg                         reset_reg = 0;
  reg [31:0]                  write_data_masked = 0;
  reg                         ack_o_reg = 0;
  wire                        ram_wren;
  
  reg [31:0] 						ram [0:(MEMORY_SIZE/4)-1];
  
  // Init File
  integer i;
  initial begin
    for (i = 0; i < MEMORY_SIZE/4; i = i + 1) ram[i] = 32'h00000000;
      $readmemh(MEMORY_INIT_FILE,ram);
  end
  
  // Address decoding
  assign reset_internal = rst_i | reset_reg;
  assign invalid_address = $unsigned(adr_i) >= $unsigned(MEMORY_SIZE);
  assign effective_address = $unsigned(adr_i[31:0] >> 2);

  // Register reset
  always @(posedge clk_i)
    reset_reg <= rst_i;

  // Wishbone ACK

  assign ack_o = ack_o_reg;
  
  always @(posedge clk_i) begin
        ack_o_reg <= 1'b0;
    if (!reset_internal && !invalid_address)
        ack_o_reg <= 1'b1;
  end
  
  // Read data output
  reg [31:0] ram_q;

  
  assign dat_o = (!invalid_address && ack_o_reg) ? ram_q : 32'h0;
  
  // Write enable for RAM
  assign ram_wren = cyc_i && stb_i && we_i && !invalid_address && |sel_i;

  // Write data masking
  always @(posedge clk_i) begin
    if (cyc_i && stb_i && we_i) begin
      if (sel_i[0])
        write_data_masked[7:0]   <= dat_i[7:0];
      if (sel_i[1])
        write_data_masked[15:8]  <= dat_i[15:8];
      if (sel_i[2])
        write_data_masked[23:16] <= dat_i[23:16];
      if (sel_i[3])
        write_data_masked[31:24] <= dat_i[31:24];
    end
  end
  
	always@(posedge clk_i) begin
	   if (ram_wren) ram[effective_address] <= write_data_masked;
	   else ram_q <= ram[effective_address];
	end
	
  // Avoid warnings about intentionally unused pins/wires
  wire unused_ok =
    &{1'b0,
      effective_address[31:11],
      1'b0};

endmodule