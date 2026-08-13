`timescale 1ns / 1ps

module tb_ascon_uart;

  // -------------------------------------------------------------------------
  // 1. THAM SỐ CẤU HÌNH HỆ THỐNG
  // -------------------------------------------------------------------------
  parameter CLOCK_FREQUENCY = 50000000; // 50MHz
  parameter CLOCK_PERIOD    = 20;       // 20ns
  parameter MEMORY_FILENAME = "test_gpio_uart.hex"; // Đổi tên file .hex tùy bài test

  // -------------------------------------------------------------------------
  // 2. TÍN HIỆU ĐƯỜNG TRUYỀN
  // -------------------------------------------------------------------------
  reg clk_i;
  reg rst_i;

  wire [31:0] gpio; 
  wire uart_tx, sclk, pico;
  wire [7:0] cs;
  wire [7:0]  debug_data  = gpio[7:0];
  wire        debug_valid = gpio[31];

  // -------------------------------------------------------------------------
  // 3. KHỞI TẠO XUNG CLOCK & RESET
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
  // 4. KẾT NỐI ĐỐI TƯỢNG KIỂM THỬ (MCU TOP)
  // -------------------------------------------------------------------------
  mcu_top #(
    .MEMORY_INIT_FILE(MEMORY_FILENAME),
    .CLOCK_FREQUENCY(CLOCK_FREQUENCY)
  ) mcu (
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
  // 5. BỘ GIÁM SÁT VẠN NĂNG (UNIVERSAL LOG DECODER)
  // -------------------------------------------------------------------------
  integer byte_cnt = 0;
  reg [7:0]  saved_id = 0;
  reg [63:0] collected_data = 0;

  initial begin
      $display("\n=======================================================");
      $display("          ASCON UNIVERSAL IP-CORE MONITOR              ");
      $display("    (Works for AEAD, MAC, PRF, HASH without changes)   ");
      $display("=======================================================\n");
  end

  always @(posedge debug_valid) begin
      if (byte_cnt == 0) begin
          saved_id = debug_data;
          byte_cnt = byte_cnt + 1;
      end
      else if (byte_cnt >= 1 && byte_cnt <= 8) begin
          collected_data = (collected_data << 8) | debug_data;
          byte_cnt = byte_cnt + 1;
      end
      else if (byte_cnt == 9) begin
          if (debug_data == 8'hEE) begin 
              case (saved_id)
                  8'h00: $display("[SYSTEM_START]   -> Mode: %h", collected_data);
                  8'h01: $display("[CORE_INIT_DONE] -> Mode Info: %h", collected_data);
                  8'hA0, 8'hA1, 8'hA2, 8'hA3, 8'hA4, 8'hA5, 8'hA6, 8'hA7: 
                         $display("[INPUT_AD_%0d]     -> %h", saved_id - 8'hA0, collected_data);
                  8'hB0, 8'hB1, 8'hB2, 8'hB3, 8'hB4, 8'hB5, 8'hB6, 8'hB7: 
                         $display("[INPUT_PT_%0d]     -> %h", saved_id - 8'hB0, collected_data);
                  8'hC0, 8'hC1, 8'hC2, 8'hC3, 8'hC4, 8'hC5, 8'hC6, 8'hC7: 
                         $display("[OUTPUT_CT_%0d]    -> %h", saved_id - 8'hC0, collected_data);
                  8'hD1: $display("[TAG_DIGEST_HI]  -> %h", collected_data);
                  8'hD2: $display("[TAG_DIGEST_LO]  -> %h", collected_data);
                  8'hD3: $display("[HASH_DIGEST_E3] -> %h", collected_data);
                  8'hD4: $display("[HASH_DIGEST_E4] -> %h", collected_data);
                  8'h44: $display("# [DECRYPTED_PT_0] -> %016x", collected_data);
                  8'h45: $display("# [DECRYPTED_PT_1] -> %016x", collected_data);
                  8'h77: $display("[INTEGRITY_STAT] -> %s", (collected_data[7:0] == 8'h01) ? "SUCCESS" : "FAIL");
                  8'hFF: begin
                      $display("\n[SYSTEM_FINISH]  -> Simulation execution completed.");
                      $display("=======================================================\n");
                      $stop; 
                  end
                  default: $display("[UNKNOWN_ID_%h]  -> Raw Hex Payload: %h", saved_id, collected_data);
              endcase
          end
          byte_cnt = 0;
          collected_data = 0;
      end
  end

  // -------------------------------------------------------------------------
  // 6. BỘ GIẢI MÃ UART (ĐỂ HIỂN THỊ CHỮ TRÊN WAVEFORM GIỐNG HÌNH MẪU)
  // -------------------------------------------------------------------------
  localparam BAUD_RATE = 9600;
  localparam CLOCKS_PER_BIT = CLOCK_FREQUENCY / BAUD_RATE; // = 5208 cycles
  localparam BIT_PERIOD_NS = CLOCKS_PER_BIT * CLOCK_PERIOD; // = 104160 ns (Giống hệt ảnh của ông!)

  reg [7:0] received_data = 8'h00; // Tín hiệu này dùng để kéo ra Waveform
  integer bit_idx;

  // Khối này chuyên rình xem uart_tx có truyền dữ liệu không
  always begin
      @(negedge uart_tx); // Đợi sườn xuống (Báo hiệu có Start bit)
      #(BIT_PERIOD_NS / 2); // Chờ nửa chu kỳ để lấy mẫu ở chính giữa bit
      
      if (uart_tx == 1'b0) begin // Xác nhận đúng là Start bit
          for (bit_idx = 0; bit_idx < 8; bit_idx = bit_idx + 1) begin
              #(BIT_PERIOD_NS); // Nhảy đến giữa bit tiếp theo
              received_data[bit_idx] = uart_tx; // Gom từng bit vào mảng 8-bit
          end
          #(BIT_PERIOD_NS); // Đợi kết thúc Stop bit
          
          // In trực tiếp ký tự ra màn hình Transcript để làm "thanh tiến trình"
          // Ông nhìn vào sẽ thấy nó gõ từng chữ một, không lo bị treo nữa!
          $write("%c", received_data); 
      end
  end

endmodule