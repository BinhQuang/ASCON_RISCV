`timescale 1ns / 1ps

module ascon_permutation_tb;

    // --- 1. Khai báo tín hiệu ---
    reg [63:0] x0, x1, x2, x3, x4; // Thanh ghi lưu trạng thái hiện tại (Current State)
    reg [3:0]  round_idx;          // Chỉ số vòng hiện tại

    // Output từ module DUT (Device Under Test)
    wire [63:0] x0_out, x1_out, x2_out, x3_out, x4_out;

    // --- 2. Kết nối Module (Instantiate) ---
    ascon_permutation uut (
        .x0_in(x0), 
        .x1_in(x1), 
        .x2_in(x2), 
        .x3_in(x3), 
        .x4_in(x4),
        .round_idx(round_idx),
        .x0_out(x0_out), 
        .x1_out(x1_out), 
        .x2_out(x2_out), 
        .x3_out(x3_out), 
        .x4_out(x4_out)
    );

    // --- 3. Task: Hàm chạy Permutation tổng quát ---
    // start_r: Vòng bắt đầu (0 cho P12, 6 cho P6)
    // num_r:   Số lượng vòng (12 hoặc 6)
    task run_permutation;
        input integer start_r;
        input integer num_r;
        integer i;
        begin
            $display("Starting Permutation: Start Round = %0d, Count = %0d", start_r, num_r);
            
            // Chạy vòng lặp mô phỏng phần cứng
            for (i = 0; i < num_r; i = i + 1) begin
                // Tính round index thực tế
                // Nếu chạy P12: i=0 -> round_idx=0
                // Nếu chạy P6:  i=0 -> round_idx=6
                round_idx = start_r + i;

                // Chờ 10ns để logic tổ hợp tính toán xong (mô phỏng delay)
                #10; 

                // Debug: In ra kết quả từng vòng (nếu cần)
                // $display("  -> Round %0d Done. x0_out: %h", round_idx, x0_out);

                // CẬP NHẬT TRẠNG THÁI (Feedback Loop)
                // Lấy output gán ngược lại vào input cho vòng sau
                x0 = x0_out;
                x1 = x1_out;
                x2 = x2_out;
                x3 = x3_out;
                x4 = x4_out;
            end
        end
    endtask

    // --- 4. Kịch bản kiểm tra (Main Test) ---
    initial begin
        // ==========================================
        // TEST CASE 1: Kiểm tra P12 (12 Vòng)
        // ==========================================
        $display("\n========================================");
        $display("TEST CASE 1: ASCON PERMUTATION 12 (P12)");
        $display("========================================");

        // Khởi tạo Input (Giống code C)
        x0 = 64'h80400c0600000000;
        x1 = 64'h3c013303528d36c5; // Giả sử Key
        x2 = 64'h2ce05980deb562cc; // Giả sử Key
        x3 = 64'hd510e4797ec2fec7; // Giả sử Nonce
        x4 = 64'h0fceb957d919ab39; // Giả sử Nonce

        // Gọi Task chạy P12: Bắt đầu từ 0, chạy 12 vòng
        run_permutation(6, 6);

        // In kết quả cuối cùng
        $display("FINAL OUTPUT (P12):");
        $display("x0: %16h", x0);
        $display("x1: %16h", x1);
        $display("x2: %16h", x2);
        $display("x3: %16h", x3);
        $display("x4: %16h", x4);

        $finish;
    end

endmodule