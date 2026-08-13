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
// Module Name: wb_timer
// Project Name: RISC-V WISHBONE BUS
//////////////////////////////////////////////////////////////////////////////////

module wb_timer (
  // Global signals
  input  wire          clk_i,        // clk_i input
  input  wire          rst_i,        // Reset input

  // Wishbone interface
  input  wire [4:0]    adr_i,        // Address input
  input  wire [31:0]   dat_i,        // Data input
  output reg  [31:0]   dat_o,        // Data output
  input  wire          we_i,         // Write enable
  input  wire [3:0]    sel_i,        // Byte select
  input  wire          stb_i,        // Strobe input
  input  wire          cyc_i,        // Cycle input
  output wire          ack_o,        // Acknowledge output

  // Interrupt signaling
  output reg           irq           // Timer interrupt
);

  localparam REG_ADDR_WIDTH = 3;

  // Map registers
  localparam REG_CR         = 3'd0;
  localparam REG_MTIMEL     = 3'd1;
  localparam REG_MTIMEH     = 3'd2;
  localparam REG_MTIMECMPL  = 3'd3;
  localparam REG_MTIMECMPH  = 3'd4;

  // Map bits
  // CR
  localparam BIT_CR_EN      = 5'd0;
  localparam BIT_CR_WIDTH   = 5'd1;
  localparam CR_PADDING     = {32-BIT_CR_WIDTH{1'b0}};

  // Control register
  reg cr_update;
  reg cr_en;

  // mtime
  reg mtime_l_update;
  reg mtime_h_update;
  reg [63:0] mtime;

  // mtimecmp
  reg mtimecmp_l_update;
  reg mtimecmp_h_update;
  reg [63:0] mtimecmp;

  // Wishbone bus conditions
  wire address_aligned;
  assign address_aligned = (~|adr_i[1:0]);

  wire write_word;
  assign write_word = (&sel_i);

  wire valid_transaction;
  assign valid_transaction = stb_i & cyc_i;

  wire [REG_ADDR_WIDTH-1:0] address;
  assign address = adr_i[2 +: REG_ADDR_WIDTH];

  // Control register
  always @(posedge clk_i) begin
    if (rst_i) begin
      cr_en <= 1'b0;
    end else begin
      if (cr_update) begin
        cr_en <= dat_i[BIT_CR_EN];
      end
    end
  end

  // mtime
  wire [63:0] mtime_plus_1 = mtime + 1'd1;
  always @(posedge clk_i) begin
    if (rst_i) begin
      mtime <= {64{1'b0}};
    end else begin
      if (mtime_l_update) begin
        mtime[31:0] <= dat_i;
        mtime[63:32] <= mtime_plus_1[63:32];
      end else if (mtime_h_update) begin
        mtime[31:0] <= mtime_plus_1[31:0];
        mtime[63:32] <= dat_i;
      end else if (cr_en) begin
        mtime <= mtime_plus_1;
      end
    end
  end

  // mtimecmp
  always @(posedge clk_i) begin
    if (rst_i) begin
      mtimecmp <= 64'hffff_ffff_ffff_ffff; // Initially max value
    end else begin
      if (mtimecmp_l_update) begin
        mtimecmp[31:0] <= dat_i;
      end
      if (mtimecmp_h_update) begin
        mtimecmp[63:32] <= dat_i;
      end
    end
  end

  // IRQ
  always @(posedge clk_i) begin
    if (rst_i) begin
      irq <= 1'b0;
    end else begin
      if (~(mtime_l_update | mtime_h_update | mtimecmp_l_update | mtimecmp_h_update)) begin
        irq <= (mtime >= mtimecmp);
      end
    end
  end


  // Wishbone ACK
  reg stb_prev;

  always @(posedge clk_i) begin
    if (rst_i)
      stb_prev <= 1'b0;
    else
      stb_prev <= stb_i & cyc_i;
  end

  wire new_transaction = (cyc_i & stb_i) & ~stb_prev;
  assign ack_o = (!rst_i && new_transaction) ? 1'b1 : 1'b0;

  // Wishbone read
  always @(posedge clk_i) begin
    if (rst_i) begin
      dat_o <= 32'd0;
    end else begin
      if (valid_transaction && address_aligned && !we_i) begin
        case (address)
          REG_CR:        dat_o <= {CR_PADDING, cr_en};
          REG_MTIMEL:    dat_o <= mtime[31:0];
          REG_MTIMEH:    dat_o <= mtime[63:32];
          REG_MTIMECMPL: dat_o <= mtimecmp[31:0];
          REG_MTIMECMPH: dat_o <= mtimecmp[63:32];
          default:       dat_o <= 32'd0;
        endcase
      end else begin
        dat_o <= 32'd0;
      end
    end
  end

  // Wishbone write control
  always @(*) begin
    cr_update         = 1'b0;
    mtime_l_update    = 1'b0;
    mtime_h_update    = 1'b0;
    mtimecmp_l_update = 1'b0;
    mtimecmp_h_update = 1'b0;

    if (valid_transaction && address_aligned && we_i && write_word) begin
      case (address)
        REG_CR:        cr_update         = 1'b1;
        REG_MTIMEL:    mtime_l_update    = 1'b1;
        REG_MTIMEH:    mtime_h_update    = 1'b1;
        REG_MTIMECMPL: mtimecmp_l_update = 1'b1;
        REG_MTIMECMPH: mtimecmp_h_update = 1'b1;
        default:       begin end
      endcase
    end
  end

endmodule