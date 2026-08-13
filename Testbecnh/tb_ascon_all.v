`timescale 1ns / 1ps

module tb_ascon_all;

  // -------------------------------------------------------------------------
  // 1. THAM SỐ CẤU HÌNH
  // -------------------------------------------------------------------------
  parameter CLOCK_FREQUENCY = 50000000; // 50MHz
  parameter CLOCK_PERIOD    = 20;       // 20ns
  parameter MEMORY_FILENAME = "ascon_all_debug.hex"; 

  // -------------------------------------------------------------------------
  // 2. TÍN HIỆU
  // -------------------------------------------------------------------------
  reg clk_i;
  reg rst_i;

  // GPIO Port
  wire [31:0] gpio; 
  
  // Các dây kết nối phụ
  wire uart_tx;
  wire sclk;
  wire pico;
  wire cs; // FIX: Sửa thành 1-bit để khớp với mcu_top.v

  // Tách tín hiệu Debug
  wire [7:0]  debug_data  = gpio[7:0];
  wire        debug_valid = gpio[31];

  // -------------------------------------------------------------------------
  // 3. TẠO CLOCK & RESET
  // -------------------------------------------------------------------------
  initial begin
    clk_i = 0;
    forever #(CLOCK_PERIOD / 2) clk_i = ~clk_i;
  end

  initial begin
    rst_i = 1;
    #200 rst_i = 0; 
  end

  // -------------------------------------------------------------------------
  // 4. KẾT NỐI MODULE MCU
  // -------------------------------------------------------------------------
  mcu_top #(
    .MEMORY_INIT_FILE(MEMORY_FILENAME),
    .CLOCK_FREQUENCY(CLOCK_FREQUENCY)
  ) dut (
    .clk_i(clk_i),
    .rst_i(rst_i),
    .halt(1'b0),      
    .uart_rx(1'b1),   
    .uart_tx(uart_tx),
    .gpio(gpio),      
    .sclk(sclk),      
    .pico(pico),      
    .poci(1'b0),      
    .cs(cs)           
  );

  // -------------------------------------------------------------------------
  // 5. GPIO DEBUG MONITOR (Giữ nguyên phong cách in thô của bạn)
  // -------------------------------------------------------------------------
  reg [3:0] byte_cnt;

  initial begin
      $display("\n==================================================");
      $display("      RISC-V STEEL ASCON DEBUG MONITOR           ");
      $display("==================================================\n");
      byte_cnt = 0;
  end

  always @(posedge debug_valid) begin
      // In giá trị Hex nhận được từ GPIO[7:0]
      $write("%h ", debug_data);

      // Nếu là byte đầu tiên (ID) của gói tin 10-byte
      if (byte_cnt == 0) begin
          if (debug_data == 8'h00) $write("\n[START] ");
          if (debug_data == 8'h01) $write("\n[AEAD] ");
          if (debug_data == 8'h02) $write("\n[MAC] ");
          if (debug_data == 8'hFF) $write("\n[END] ");
      end

      // Nếu là byte thứ 10 (Marker 0xEE)
      if (byte_cnt == 9) begin
          $write("\n");
          byte_cnt <= 0;
      end
      else begin
          byte_cnt <= byte_cnt + 1;
      end
  end

  // -------------------------------------------------------------------------
  // 6. TIMEOUT
  // -------------------------------------------------------------------------
  initial begin
    #5000000; // 5ms
    $display("\n\n[INFO] Simulation Finished.");
    $stop;
  end

endmodule