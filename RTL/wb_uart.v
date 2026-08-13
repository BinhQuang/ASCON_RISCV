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
// Module Name: wb_uart_bau
// Project Name: RISC-V WISHBONE BUS
//////////////////////////////////////////////////////////////////////////////////

module wb_uart_bau #(
  parameter CLOCK_FREQUENCY = 50000000,
  parameter UART_BAUD_RATE  = 9600
)(
  // UART physical
  input  wire        uart_rx,
  output wire        uart_tx,

  // Wishbone interface
  input  wire        clk_i,
  input  wire        rst_i,
  input  wire [4:0]  adr_i,
  input  wire [31:0] dat_i,
  output reg  [31:0] dat_o,
  input  wire        we_i,
  input  wire [3:0]  sel_i,
  input  wire        stb_i,
  input  wire        cyc_i,
  output wire        ack_o,

  // Optional IRQ
  output reg         uart_irq,
  input  wire        uart_irq_response
);

  localparam CYCLES_PER_BAUD = CLOCK_FREQUENCY / UART_BAUD_RATE;
  reg [31:0] cycles_baud;
  
  // Register Map
  localparam REG_WDATA = 5'h00;
  localparam REG_RDATA = 5'h04;
  localparam REG_READY = 5'h08;
  localparam REG_RXSTATUS = 5'h0c;
  localparam REG_BAUD_RATE = 5'h10;

  reg [31:0] tx_cycle_counter = 32'b0;
  reg [31:0] rx_cycle_counter = 32'b0;
  reg [3:0]  tx_bit_counter = 4'b0;
  reg [3:0]  rx_bit_counter = 4'b0;
  reg [9:0]  tx_register = 10'b1111111111;
  reg [7:0]  rx_register = 8'b0;
  reg [7:0]  rx_data = 8'b0;
  reg        rx_active = 1'b0;
  reg        reset_reg = 1'b0;
  wire       reset_internal;
  

  //Reset signal
  always @(posedge clk_i)
    reset_reg <= rst_i;

  assign reset_internal = rst_i | reset_reg;

  //READ WRITE control
  wire	reg_write, reg_read;
  assign reg_write = cyc_i && stb_i &&  we_i ;
  assign reg_read  = cyc_i && stb_i && !we_i ;


  // Wishbone ACK
  reg stb_prev;

  always @(posedge clk_i) begin
    if (reset_internal)
      stb_prev <= 1'b0;
    else
      stb_prev <= stb_i & cyc_i;
  end

  wire new_transaction = (cyc_i & stb_i) & ~stb_prev;
  assign ack_o = (!rst_i && new_transaction) ? 1'b1 : 1'b0;



  //caculate cycle from code
  always @(posedge clk_i) begin
    if (reset_internal) begin
      cycles_baud <= CYCLES_PER_BAUD;
    end  
    else if (adr_i == REG_BAUD_RATE && we_i == 1'b1) begin
      cycles_baud <= (dat_i != 0) ? dat_i : CYCLES_PER_BAUD;
    end
  end
		


  assign uart_tx = tx_register[0];

  always @(posedge clk_i) begin
    if (reset_internal) begin
      tx_cycle_counter <= 0;
      tx_register <= 10'b1111111111;
      tx_bit_counter <= 0;
    end
    else if (tx_bit_counter == 0 &&
             adr_i == REG_WDATA &&
             reg_write == 1'b1) begin
      tx_cycle_counter <= 0;
      tx_register <= {1'b1, dat_i[7:0], 1'b0};
      tx_bit_counter <= 10;
    end
    else begin
      if (tx_cycle_counter < cycles_baud) begin
        tx_cycle_counter <= tx_cycle_counter + 1;
        tx_register <= tx_register;
        tx_bit_counter <= tx_bit_counter;
      end
      else begin
        tx_cycle_counter <= 0;
        tx_register <= {1'b1, tx_register[9:1]};
        tx_bit_counter <= tx_bit_counter > 0 ? tx_bit_counter - 1 : 0;
      end
    end
  end

  always @(posedge clk_i) begin
    if (reset_internal) begin
      rx_cycle_counter <= 0;
      rx_register <= 8'h00;
      rx_data <= 8'h00;
      rx_bit_counter <= 0;
      uart_irq <= 1'b0;
      rx_active <= 1'b0;
    end
    else if (uart_irq == 1'b1) begin
      if (uart_irq_response == 1'b1 || 
          (adr_i == REG_RDATA &&
           reg_read == 1'b1)) begin
        rx_cycle_counter <= 0;
        rx_register <= 8'h00;
        rx_data <= rx_data;
        rx_bit_counter <= 0;
        uart_irq <= 1'b0;
        rx_active <= 1'b0;
      end
      else begin
        rx_cycle_counter <= 0;
        rx_register <= 8'h00;
        rx_data <= rx_data;
        rx_bit_counter <= 0;
        uart_irq <= 1'b1;
        rx_active <= 1'b0;
      end
    end
    else if (rx_bit_counter == 0 && rx_active == 1'b0) begin
      if (uart_rx == 1'b1) begin
        rx_cycle_counter <= 0;
        rx_register <= 8'h00;
        rx_data <= rx_data;
        rx_bit_counter <= 0;
        uart_irq <= 1'b0;
        rx_active <= 1'b0;
      end
      else if (uart_rx == 1'b0) begin
        if (rx_cycle_counter < cycles_baud / 2) begin
          rx_cycle_counter <= rx_cycle_counter + 1;
          rx_register <= 8'h00;
          rx_data <= rx_data;
          rx_bit_counter <= 0;
          uart_irq <= 1'b0;
          rx_active <= 1'b0;
        end
        else begin
          rx_cycle_counter <= 0;
          rx_register <= 8'h00;
          rx_data <= rx_data;
          rx_bit_counter <= 8;
          uart_irq <= 1'b0;
          rx_active <= 1'b1;
        end
      end
    end
    else begin
      if (rx_cycle_counter < CYCLES_PER_BAUD) begin
        rx_cycle_counter <= rx_cycle_counter + 1;
        rx_register <= rx_register;
        rx_data <= rx_data;
        rx_bit_counter <= rx_bit_counter;
        uart_irq <= 1'b0;
        rx_active <= 1'b1;
      end
      else begin
        rx_cycle_counter <= 0;
        rx_register <= {uart_rx, rx_register[7:1]};
        rx_data <= (rx_bit_counter == 0) ? rx_register : rx_data;
        rx_bit_counter <= rx_bit_counter > 0 ? rx_bit_counter - 1 : 0;
        uart_irq <= (rx_bit_counter == 0) ? 1'b1 : 1'b0;
        rx_active <= 1'b1;
      end
    end
  end

  always @(posedge clk_i) begin
    if (reset_internal)
      dat_o <= 32'h00000000;
    else if (adr_i == REG_RDATA && reg_read == 1'b1)
      dat_o <= {24'b0, rx_data};
    else if (adr_i == REG_READY && reg_read == 1'b1)
      dat_o <= {31'b0, tx_bit_counter == 0};
    else if (adr_i == REG_RXSTATUS && reg_read == 1'b1)
      dat_o <= {31'b0, uart_irq};
    else
      dat_o <= 32'h00000000;
  end
endmodule