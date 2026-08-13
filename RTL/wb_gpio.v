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
// Module Name: wb_gpio
// Project Name: RISC-V WISHBONE BUS
//////////////////////////////////////////////////////////////////////////////////

module wb_gpio #(
  parameter GPIO_WIDTH = 1
) (
  // Global signals
  input  wire                    clk_i,        // Clock input
  input  wire                    rst_i,        // Reset input

  // Wishbone interface
  input  wire [4:0]              adr_i,        // Address input
  input  wire [31:0]             dat_i,        // Data input
  output reg  [31:0]             dat_o,        // Data output
  input  wire                    we_i,         // Write enable
  input  wire [3:0]              sel_i,        // Byte select
  input  wire                    stb_i,        // Strobe input
  input  wire                    cyc_i,        // Cycle input
  output reg                     ack_o,        // Acknowledge output

  // I/O signals
  input  wire [GPIO_WIDTH-1:0]   gpio_input,   // GPIO input
  output wire [GPIO_WIDTH-1:0]   gpio_oe,      // GPIO output enable
  output wire [GPIO_WIDTH-1:0]   gpio_output   // GPIO output
);

  // Map registers
  localparam REG_ADDR_WIDTH = 3;

  localparam REG_IN  = 3'd0;
  localparam REG_OE  = 3'd1;
  localparam REG_OUT = 3'd2;
  localparam REG_CLR = 3'd3;
  localparam REG_SET = 3'd4;

  // Output Enable
  reg oe_update = 1'b0;
  reg [GPIO_WIDTH-1:0] oe = {GPIO_WIDTH{1'b0}};

  // Output data
  reg out_update = 1'b0;
  reg [GPIO_WIDTH-1:0] out = {GPIO_WIDTH{1'b0}};

  // Clear mask
  reg clr_update = 1'b0;

  // Set mask
  reg set_update = 1'b0;

  // GPIO assignments
  assign gpio_oe = oe;
  assign gpio_output = out;

  // Wishbone bus conditions
  wire address_aligned;
  assign address_aligned = (~|adr_i[1:0]);

  wire write_word;
  assign write_word = (&sel_i);

  wire valid_transaction;
  assign valid_transaction = stb_i & cyc_i;

  wire [REG_ADDR_WIDTH-1:0] address;
  assign address = adr_i[2 +: REG_ADDR_WIDTH];

  // Register updates
  always @(posedge clk_i) begin
    if (rst_i) begin
      oe <= {GPIO_WIDTH{1'b0}};
      out <= {GPIO_WIDTH{1'b0}};
    end else begin
      if (oe_update) begin
        oe <= dat_i[0 +: GPIO_WIDTH];
      end
      if (out_update) begin
        out <= dat_i[0 +: GPIO_WIDTH];
      end
      if (clr_update) begin
        out <= out & ~dat_i[0 +: GPIO_WIDTH];
      end
      if (set_update) begin
        out <= out | dat_i[0 +: GPIO_WIDTH];
      end
    end
  end

  // Wishbone acknowledge
  always @(posedge clk_i) begin
    if (rst_i) begin
      ack_o <= 1'b0;
    end else begin
      ack_o <= valid_transaction & address_aligned;
    end
  end

  // Wishbone read
  always @(posedge clk_i) begin
    if (rst_i) begin
      dat_o <= 32'd0;
    end else begin
      if (valid_transaction && address_aligned && !we_i) begin
        case (address)
          REG_IN:    dat_o <= {{32-GPIO_WIDTH{1'b0}}, gpio_input};
          REG_OE:    dat_o <= {{32-GPIO_WIDTH{1'b0}}, oe};
          REG_OUT:   dat_o <= {{32-GPIO_WIDTH{1'b0}}, out};
          REG_CLR:   dat_o <= 32'd0;
          REG_SET:   dat_o <= 32'd0;
          default:   dat_o <= 32'd0;
        endcase
      end else begin
        dat_o <= 32'd0;
      end
    end
  end

  // Wishbone write control
  always @(*) begin
    oe_update  = 1'b0;
    out_update = 1'b0;
    clr_update = 1'b0;
    set_update = 1'b0;

    if (valid_transaction && address_aligned && we_i && write_word) begin
      case (address)
        REG_OE:    oe_update  = 1'b1;
        REG_OUT:   out_update = 1'b1;
        REG_CLR:   clr_update = 1'b1;
        REG_SET:   set_update = 1'b1;
        default:   begin end
      endcase
    end
  end

endmodule