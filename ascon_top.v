module ascon_top (
    input  wire clk, rst_n, start,
    input  wire mode_sel,      // 0: AEAD-128, 1: MAC
    input  wire [127:0] key, nonce, 
    input  wire [63:0]  data_in_0, data_in_1, data_in_2, data_in_3, 
    input  wire         data_valid, last_block, decrypt_mode, is_ad_phase,
    output reg  [63:0]  data_out,
    output reg  [127:0] tag,
    output reg          valid_out, ready
);
    // Định nghĩa các trạng thái FSM
    localparam IDLE=0, INIT_PERM=1, WAIT_DATA=2, RUN_PERM=3, FINALIZE=4, FINAL_PERM=5, DONE=6;
    
    reg [3:0] state;
    reg [3:0] round_cnt;
    reg [63:0] x0, x1, x2, x3, x4; 
    reg [127:0] key_reg;
    reg last_block_reg;
    reg ad_phase_reg;

    wire [63:0] x0_n, x1_n, x2_n, x3_n, x4_n;
    // Logic chọn vòng: MAC luôn 12 (p12), AEAD dùng p6 cho data xử lý
    wire [3:0] perm_idx = (mode_sel) ? round_cnt : 
                          ((state == RUN_PERM) ? (round_cnt + 4'd6) : round_cnt);

    ascon_permutation u_perm (
        .x0_in(x0), .x1_in(x1), .x2_in(x2), .x3_in(x3), .x4_in(x4), .round_idx(perm_idx),
        .x0_out(x0_n), .x1_out(x1_n), .x2_out(x2_n), .x3_out(x3_n), .x4_out(x4_n)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE; ready <= 1; valid_out <= 0;
            x0<=0; x1<=0; x2<=0; x3<=0; x4<=0;
            tag<=0; data_out<=0;
        end else begin
            case (state)
                IDLE: begin
                    ready <= 1; valid_out <= 0;
                    if (start) begin
                        ready <= 0; key_reg <= key; state <= INIT_PERM; round_cnt <= 0;
                        if (mode_sel) begin 
                            // Khởi tạo MAC theo tài liệu: IV | K | 0 [cite: 102]
                            x0 <= 64'h80808c0000000080; 
                            x1 <= key[127:64]; x2 <= key[63:0];
                            x3 <= 64'b0; x4 <= 64'b0;
                        end else begin
                            // Khởi tạo AEAD: IV | K | N [cite: 528, 529]
                            x0 <= 64'h80400c0600000000;
                            x1 <= key[127:64]; x2 <= key[63:0];
                            x3 <= nonce[127:64]; x4 <= nonce[63:0];
                        end
                    end
                end

                INIT_PERM: begin
                    if (round_cnt == 11) begin
                        x0<=x0_n; x1<=x1_n; x2<=x2_n;
                        // MAC khởi tạo khả nghịch, AEAD XOR key vào x3,x4 [cite: 268, 531]
                        x3 <= mode_sel ? x3_n : (x3_n ^ key_reg[127:64]); 
                        x4 <= mode_sel ? x4_n : (x4_n ^ key_reg[63:0]);
                        state <= WAIT_DATA; ready <= 1; round_cnt <= 0;
                    end else begin
                        x0<=x0_n; x1<=x1_n; x2<=x2_n; x3<=x3_n; x4<=x4_n;
                        round_cnt <= round_cnt + 1;
                    end
                end

						WAIT_DATA: begin
							  valid_out <= 0;
							  if (data_valid) begin
									ready <= 0; 
									round_cnt <= 0; 
									last_block_reg <= last_block;
									ad_phase_reg <= is_ad_phase;

									if (mode_sel) begin
										 // --- ASCON-MAC ---
										 // 1. Hấp thụ dữ liệu 256-bit (x0-x3) theo Rate ri=256
										 x0 <= x0 ^ data_in_0; 
										 x1 <= x1 ^ data_in_1;
										 x2 <= x2 ^ data_in_2; 
										 x3 <= x3 ^ data_in_3;
										 
										 // 2. DOMAIN SEPARATION MAC: XOR 1 vào bit cuối x4 TRƯỚC khi chạy hoán vị cuối
										 if (last_block) begin
											  x4 <= x4 ^ 64'h1; 
										 end
										 
										 state <= RUN_PERM;
									end else begin
										 // --- ASCON-AEAD ---
										 if (is_ad_phase) begin
											  x0 <= x0 ^ data_in_0;
											  state <= RUN_PERM;
											  // Không XOR x4 ở đây, AEAD cần chạy hoán vị xong mới XOR
										 end else begin
											  data_out <= x0 ^ data_in_0;
											  x0 <= decrypt_mode ? data_in_0 : (x0 ^ data_in_0);
											  valid_out <= 1;
											  state <= last_block ? FINALIZE : RUN_PERM;
										 end
									end
							  end
						 end

						 RUN_PERM: begin
							  // Kiểm tra kết thúc vòng lặp (MAC: p12 = 12 vòng, AEAD: p6 = 6 vòng)
							  if ((mode_sel && round_cnt == 11) || (!mode_sel && round_cnt == 5)) begin
									// Cập nhật trạng thái từ ngõ ra lõi hoán vị
									x0 <= x0_n; 
									x1 <= x1_n; 
									x2 <= x2_n; 
									x3 <= x3_n; 

									// --- LOGIC PHÂN TÁCH MIỀN CHO AEAD ---
									// Nếu là AEAD và vừa chạy xong khối AD cuối cùng -> XOR 1 vào x4 SAU hoán vị
									if (!mode_sel && ad_phase_reg && last_block_reg) begin
										 x4 <= x4_n ^ 64'h1;
									end else begin
										 x4 <= x4_n;
									end

									// Chuyển trạng thái tiếp theo
									if (mode_sel && last_block_reg) begin
										 state <= DONE; // MAC xong khối cuối là có Tag tại x0, x1
									end else if (!mode_sel && last_block_reg && !ad_phase_reg) begin
										 state <= FINALIZE; // AEAD xong khối PT cuối thì sang Finalize
									end else begin
										 state <= WAIT_DATA;
									end
									
									ready <= 1; 
									round_cnt <= 0;
							  end else begin
									// Đang trong quá trình hoán vị (chưa đủ số vòng)
									x0 <= x0_n; 
									x1 <= x1_n; 
									x2 <= x2_n; 
									x3 <= x3_n; 
									x4 <= x4_n;
									round_cnt <= round_cnt + 1;
							  end
						 end

                FINALIZE: begin
                    // Chỉ dùng cho AEAD [cite: 551]
                    x1 <= x1 ^ key_reg[127:64]; x2 <= x2 ^ key_reg[63:0];
                    state <= FINAL_PERM; round_cnt <= 0;
                end

                FINAL_PERM: begin
                    if (round_cnt == 11) begin
                        // AEAD trích xuất Tag từ x3,x4 [cite: 552]
                        tag <= { x3_n ^ key_reg[127:64], x4_n ^ key_reg[63:0] };
                        state <= DONE;
                    end else begin
                        x0<=x0_n; x1<=x1_n; x2<=x2_n; x3<=x3_n; x4<=x4_n;
                        round_cnt <= round_cnt + 1;
                    end
                end

                DONE: begin
                    ready <= 1; valid_out <= 1;
                    // MAC trích xuất Tag từ x0,x1 [cite: 124, 132]
                    if (mode_sel) tag <= {x0, x1}; 
						  if (mode_sel==0) tag <= tag ;
                    if (!start) state <= IDLE;
                end
            endcase
        end
    end
endmodule