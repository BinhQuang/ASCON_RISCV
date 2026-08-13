`timescale 1ns / 1ps

module tb_ascon;

  // -------------------------------------------------------------------------
  // 1. CONFIGURATION PARAMETERS
  // -------------------------------------------------------------------------
  parameter CLOCK_FREQUENCY = 50000000; // 50MHz
  parameter CLOCK_PERIOD    = 20;       // 20ns
  parameter MEMORY_FILENAME = "ascon_all_mac_debug.hex"; 

  // -------------------------------------------------------------------------
  // 2. SIGNALS
  // -------------------------------------------------------------------------
  reg clk_i;
  reg rst_i;

  // GPIO Port
  wire [31:0] gpio; 
  
  // Peripheral wires for SoC compatibility
  wire uart_tx;
  wire sclk;
  wire pico;
  wire [7:0] cs; 

  // Extract Debug Signals from GPIO Port
  wire [7:0]  debug_data  = gpio[7:0];
  wire        debug_valid = gpio[31]; 

  // -------------------------------------------------------------------------
  // 3. CLOCK & RESET GENERATION
  // -------------------------------------------------------------------------
  initial begin
    clk_i = 0;
    forever #(CLOCK_PERIOD / 2) clk_i = ~clk_i;
  end

  initial begin
    rst_i = 1;
    #200 rst_i = 0; // Active-high reset
  end

  // -------------------------------------------------------------------------
  // 4. MCU TOP INSTANTIATION
  // -------------------------------------------------------------------------
  mcu_top #(
    .MEMORY_INIT_FILE(MEMORY_FILENAME),
    .CLOCK_FREQUENCY(CLOCK_FREQUENCY)
  ) u_mcu (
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
  // 5. SIMPLE RAW GPIO DEBUG MONITOR (Fixes the byte_cnt glitch)
  // -------------------------------------------------------------------------
  integer byte_cnt; // Thao tác toán học bằng integer để blocking tức thì

  initial begin
      $display("\n==================================================");
      $display("          RISC-V STEEL ASCON RAW MONITOR          ");
      $display("        (Gives Raw Bytes Directly From GPIO)      ");
      $display("==================================================\n");
      $display("Format: [ID_Byte] [8 Bytes of Data] [Tail_Byte]");
      byte_cnt = 0;
  end

  // Triggers exactly when CPU toggles gpio[31] to High
  always @(posedge debug_valid) begin
      
      // 1. Luôn in giá trị Hex thô từ chân gpio[7:0] ra màn hình, thêm khoảng trắng
      $write("%h ", debug_data);

      // 2. Định dạng xuống dòng bằng toán tử Blocking (=) để không bao giờ lệch nhịp
      if (byte_cnt == 0) begin
          if (debug_data == 8'h00) $write(" <- [START TEST] ");
          else if (debug_data == 8'h01) $write(" <- [INIT DONE]  ");
          else if (debug_data == 8'h0F) $write(" <- [AD/PT BOUND]");
          else if (debug_data == 8'h0E) $write(" <- [ENC DONE]   ");
          else if (debug_data == 8'h77) $write(" <- [VERIFY]     ");
          else if (debug_data == 8'hFF) $write(" <- [FINISH TEST]");
          
          byte_cnt = byte_cnt + 1;
      end
      else if (byte_cnt == 9) begin
          // Đã đủ 10 bytes (1 ID + 8 Data + 1 Tail). Tiến hành xuống dòng.
          if (debug_data == 8'hEE) begin
              $write("<- [OK]\n");
          end else begin
              $write("<- [FRAME ERROR! Expected EE]\n");
          end
          
          // Reset bộ đếm ngay lập tức về 0 để đón gói sau
          byte_cnt = 0; 
      end
      else begin
          // Đang nằm ở các byte dữ liệu từ 1 đến 8, chỉ tăng bộ đếm
          byte_cnt = byte_cnt + 1;
      end
  end

  // -------------------------------------------------------------------------
  // 6. TIMEOUT MECHANISM
  // -------------------------------------------------------------------------
  initial begin
    #10000000; // 10ms Simulation timeout
    $display("\n\n[INFO] Simulation Timeout reached.");
    $stop;
  end

endmodule