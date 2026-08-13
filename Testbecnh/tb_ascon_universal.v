`timescale 1ns / 1ps

module tb_ascon_universal;

  // -------------------------------------------------------------------------
  // 1. THAM SỐ CẤU HÌNH HỆ THỐNG
  // -------------------------------------------------------------------------
  parameter CLOCK_FREQUENCY = 50000000; // 50MHz
  parameter CLOCK_PERIOD    = 20;       // 20ns
  parameter MEMORY_FILENAME = "ascon_all_hash_debug.hex"; // Đổi tên file .hex tùy bài test của bạn

  // -------------------------------------------------------------------------
  // 2. TÍN HIỆU ĐƯỜNG TRUYỀN
  // -------------------------------------------------------------------------
  reg clk_i;
  reg rst_i;

  wire [31:0] gpio; 
  wire uart_tx, sclk, pico;
  wire [7:0] cs; 

  // Tách chân GPIO theo cấu trúc debug gốc của Đạt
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
  // 4. KẾT NỐI ĐỐI TƯỢNG KIỂM THỬ (MCU TOP CỦA ĐẠT)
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
      // Nhịp 0: Đón byte ID định danh
      if (byte_cnt == 0) begin
          saved_id = debug_data;
          byte_cnt = byte_cnt + 1;
      end
      // Nhịp 1 đến 8: Gom đủ 8 bytes dữ liệu (64-bit payload)
      else if (byte_cnt >= 1 && byte_cnt <= 8) begin
          collected_data = (collected_data << 8) | debug_data;
          byte_cnt = byte_cnt + 1;
      end
      // Nhịp 9: Đón byte đuôi (Tail) để xác thực và tiến hành bóc tách log
      else if (byte_cnt == 9) begin
          if (debug_data == 8'hEE) begin 
              
              case (saved_id)
                  // Group 0x0X: Trạng thái điều khiển tổng quan
                  8'h00: $display("[SYSTEM_START]   -> Mode: %h", collected_data);
                  8'h01: $display("[CORE_INIT_DONE] -> Mode Info: %h", collected_data);
                  
                  // Group 0xAX: Associated Data (Khối dữ liệu liên kết)
                  8'hA0, 8'hA1, 8'hA2, 8'hA3, 8'hA4, 8'hA5, 8'hA6, 8'hA7: 
                         $display("[INPUT_AD_%0d]     -> %h", saved_id - 8'hA0, collected_data);
                         
                  // Group 0xBX: Plaintext Input (Văn bản gốc nạp vào)
                  8'hB0, 8'hB1, 8'hB2, 8'hB3, 8'hB4, 8'hB5, 8'hB6, 8'hB7: 
                         $display("[INPUT_PT_%0d]     -> %h", saved_id - 8'hB0, collected_data);

                  // Group 0xCX: Ciphertext Output (Văn bản mã hóa bóc ra)
                  8'hC0, 8'hC1, 8'hC2, 8'hC3, 8'hC4, 8'hC5, 8'hC6, 8'hC7: 
                         $display("[OUTPUT_CT_%0d]    -> %h", saved_id - 8'hC0, collected_data);

                  // Group 0xDX: Mật mã đầu ra (Tag / MAC / PRF Output / Hash Digest)
                  8'hD1: $display("[TAG_DIGEST_HI]  -> %h", collected_data); // Nửa cao
                  8'hD2: $display("[TAG_DIGEST_LO]  -> %h", collected_data); // Nửa thấp
                  8'hD3: $display("[HASH_DIGEST_E3] -> %h", collected_data); // Cho Hash mở rộng 384-bit nếu có
                  8'hD4: $display("[HASH_DIGEST_E4] -> %h", collected_data);

                  // Group 0x4X: Plaintext Giải mã ngược (Dành riêng cho luồng Decrypt)
                  8'h44: $display("# [DECRYPTED_PT_0] -> %016x", collected_data);
						8'h45: $display("# [DECRYPTED_PT_1] -> %016x", collected_data);

                  // Group 0x7X: Kết quả kiểm tra xác thực (Check integrity)
                  8'h77: $display("[INTEGRITY_STAT] -> %s", (collected_data[7:0] == 8'h01) ? "SUCCESS / PASS" : "CORRUPTED / FAIL");

                  // Lệnh kết thúc vạn năng: Tự động đóng cửa sổ mô phỏng
                  8'hFF: begin
                      $display("\n[SYSTEM_FINISH]  -> Simulation execution completed.");
                      $display("=======================================================\n");
                      $finish; 
                  end

                  // Bẫy lỗi: Dành cho các ID lạ bạn tự chèn thêm sau này mà không lo treo mạch
                  default: $display("[UNKNOWN_ID_%h]  -> Raw Hex Payload: %h", saved_id, collected_data);
              endcase
              
          end
          
          // Reset bộ đếm nhịp để đón gói tin tiếp theo
          byte_cnt = 0;
          collected_data = 0;
      end
  end

endmodule