// ========================================================
// ASCON-HASH256 v1.2 Core (Đã Fix lỗi mất tín hiệu msg_last)
// ========================================================

module ascon_hash (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        start,      
    
    input  wire [63:0] msg_data,   
    input  wire        msg_valid,  
    output reg         msg_ready,  
    input  wire        msg_last,   
    
    output reg [255:0] hash_out,
    output reg         done
);

    reg [63:0] x0, x1, x2, x3, x4;

    reg [2:0] fsm;
    localparam IDLE         = 3'd0,
               ABSORB       = 3'd1,
               ABSORB_PERM  = 3'd2,
               SQUEEZE_OUT  = 3'd3,
               SQUEEZE_PERM = 3'd4,
               FINISH       = 3'd5;

    reg [3:0] round_cnt;   
    reg [2:0] squeeze_cnt; 
    reg       is_last_block; // <-- THANH GHI MỚI ĐỂ LƯU TRẠNG THÁI

    wire [63:0] x0_out, x1_out, x2_out, x3_out, x4_out;

    ascon_permutation perm (
        .x0_in (x0), .x1_in (x1), .x2_in (x2), .x3_in (x3), .x4_in (x4),
        .round_idx (round_cnt),
        .x0_out (x0_out), .x1_out (x1_out), .x2_out (x2_out),
        .x3_out (x3_out), .x4_out (x4_out)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            x0 <= 0; x1 <= 0; x2 <= 0; x3 <= 0; x4 <= 0;
            fsm           <= IDLE;
            round_cnt     <= 0;
            squeeze_cnt   <= 0;
            done          <= 0;
            hash_out      <= 0;
            msg_ready     <= 0;
            is_last_block <= 0; // Reset thanh ghi mới
        end else begin
            case (fsm)
                IDLE: begin
                    done <= 0;
                    if (start) begin
                        x0 <= 64'hee9398aadb67f03d;
                        x1 <= 64'h8bb21831c60f1002;
                        x2 <= 64'hb48a92db98d5da62;
                        x3 <= 64'h43189921b8f8e3e8;
                        x4 <= 64'h348fa5c9d525e140;
                        
                        round_cnt   <= 0;
                        squeeze_cnt <= 0;
                        msg_ready   <= 1;
                        fsm         <= ABSORB;
                    end
                end

                ABSORB: begin
                    if (msg_valid && msg_ready) begin
                        msg_ready <= 0;
                        x0 <= x0 ^ msg_data; 
                        
                        is_last_block <= msg_last; // <-- CHỐT TÍN HIỆU NGAY KHI NHẬN DATA
                        
                        round_cnt <= 0;
                        fsm       <= ABSORB_PERM;
                    end
                end

                ABSORB_PERM: begin
                    if (round_cnt == 11) begin
                        x0 <= x0_out; x1 <= x1_out; x2 <= x2_out; x3 <= x3_out; x4 <= x4_out;
                        round_cnt <= 0;
                        
                        if (is_last_block) begin // <-- DÙNG THANH GHI ĐÃ CHỐT
                            fsm <= SQUEEZE_OUT; 
                        end else begin
                            msg_ready <= 1;     
                            fsm       <= ABSORB;
                        end
                    end else begin
                        x0 <= x0_out; x1 <= x1_out; x2 <= x2_out; x3 <= x3_out; x4 <= x4_out;
                        round_cnt <= round_cnt + 1;
                    end
                end

                SQUEEZE_OUT: begin
                    case (squeeze_cnt)
                        3'd0: hash_out[255:192] <= x0;
                        3'd1: hash_out[191:128] <= x0;
                        3'd2: hash_out[127:64]  <= x0;
                        3'd3: hash_out[63:0]    <= x0;
                    endcase

                    if (squeeze_cnt == 3'd3) begin
                        done <= 1;
                        fsm  <= FINISH;
                    end else begin
                        round_cnt <= 0;
                        fsm       <= SQUEEZE_PERM;
                    end
                end

                SQUEEZE_PERM: begin
                    if (round_cnt == 11) begin
                        x0 <= x0_out; x1 <= x1_out; x2 <= x2_out; x3 <= x3_out; x4 <= x4_out;
                        round_cnt   <= 0;
                        squeeze_cnt <= squeeze_cnt + 1;
                        fsm         <= SQUEEZE_OUT; 
                    end else begin
                        x0 <= x0_out; x1 <= x1_out; x2 <= x2_out; x3 <= x3_out; x4 <= x4_out;
                        round_cnt <= round_cnt + 1;
                    end
                end

                FINISH: begin
                    if (!start) begin
                        fsm <= IDLE;
                    end
                end
                
                default: fsm <= IDLE;
            endcase
        end
    end

endmodule