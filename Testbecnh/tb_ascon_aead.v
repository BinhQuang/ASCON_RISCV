`timescale 1ns / 1ps

module tb_ascon_aead;

  // -------------------------------------------------------------------------
  // 1. THAM SỐ CẤU HÌNH
  // -------------------------------------------------------------------------
  parameter CLOCK_FREQUENCY = 50000000; // 50MHz
  parameter CLOCK_PERIOD    = 20;       // 20ns
  parameter MEMORY_FILENAME = "ascon_all_mac_debug.hex"; // Tên file .hex mới của bạn

  // -------------------------------------------------------------------------
  // 2. TÍN HIỆU
  // -------------------------------------------------------------------------
  reg clk_i;
  reg rst_i;

  wire [31:0] gpio; 
  wire uart_tx, sclk, pico;
  wire [7:0] cs; 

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
  // 5. GPIO DEBUG MONITOR (CHỈ LOG HIỂN THỊ KẾT QUẢ AEAD)
  // -------------------------------------------------------------------------
  integer byte_cnt;
  reg [7:0]  saved_id;
  reg [63:0] collected_data;

  initial begin
      $display("\n==================================================");
      $display("          ASCON AEAD EXTRACTOR MONITOR            ");
      $display("==================================================\n");
      byte_cnt = 0;
      saved_id = 0;
      collected_data = 0;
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
                  8'h00: $display("[START]   -> %h", collected_data);
                  
                  // Tự động nhận diện ID để in thẳng kết quả thu được từ RAM
                  8'hC0: $display("[CIPHER_0]-> %h", collected_data); // 8 bytes đầu của Ciphertext
                  8'hC1: $display("[CIPHER_1]-> %h (Upper bytes)", collected_data[63:48]); // 2 bytes cuối
                  
                  8'hD1: $display("[TAG_HI]  -> %h", collected_data); // 8 bytes cao của Tag
                  8'hD2: $display("[TAG_LO]  -> %h", collected_data); // 8 bytes thấp của Tag
                  
                  // Trạng thái Verify (Báo PASS/FAIL dựa trên giá trị biến status từ C đẩy ra)
                  8'h77: $display("[VERIFY]  -> Status: %s", (collected_data[7:0] == 8'h01) ? "PASS" : "FAIL");
                  
                  // Khi gặp gói kết thúc 0xFF, tự động ngắt mô phỏng luôn, không cần Timeout
                  8'hFF: begin
                      $display("[FINISH]  -> Simulation completed.");
                      $finish; 
                  end
                  default: ; 
              endcase
          end
          
          byte_cnt = 0;
          collected_data = 0;
      end
  end

endmodule