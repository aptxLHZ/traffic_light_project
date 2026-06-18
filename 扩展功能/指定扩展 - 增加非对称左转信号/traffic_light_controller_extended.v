/*
 * 模块名: traffic_light_controller_extended
 * 描述: 【固定循环版】交通灯核心逻辑。
 *       严格按照预设时长进行8状态循环，不考虑车流传感器。
 */
`default_nettype none

module traffic_light_controller_extended (
    // 【简化】移除AS, BS输入，因为我们不再关心传感器
    input wire clk,
    input wire reset_n,

    // ... (所有输出端口不变)
    output wire AG_S, output wire AY_S, output wire AR_S,
    output wire BG_S, output wire BY_S, output wire BR_S,
    output wire AG_L, output wire AY_L, output wire AR_L,
    output wire BG_L, output wire BY_L, output wire BR_L,
    output wire [4:0] main_straight_time, output wire [4:0] main_left_time,
    output wire [4:0] side_straight_time, output wire [4:0] side_left_time,
    output wire [1:0] main_straight_color, output wire [1:0] main_left_color,
    output wire [1:0] side_straight_color, output wire [1:0] side_left_color
);

    wire clk_1hz;
    reg [2:0] current_state;
    // ... (8个状态参数定义不变)
    parameter S0=3'b000, S1=3'b001, S2=3'b010, S3=3'b011, S4=3'b100, S5=3'b101, S6=3'b110, S7=3'b111;

    reg AG_S_reg, AY_S_reg, AR_S_reg;
    reg BG_S_reg, BY_S_reg, BR_S_reg;
    reg AG_L_reg, AY_L_reg, AR_L_reg;
    reg BG_L_reg, BY_L_reg, BR_L_reg;
    
    // 我们只需要一个倒计时器，因为它在每个状态的意义都不同
    reg [4:0] countdown_reg;

    // --- 逻辑处理 ---
    assign {AG_S, AY_S, AR_S} = {AG_S_reg, AY_S_reg, AR_S_reg};
    assign {BG_S, BY_S, BR_S} = {BG_S_reg, BY_S_reg, BR_S_reg};
    assign {AG_L, AY_L, AR_L} = {AG_L_reg, AY_L_reg, AR_L_reg};
    assign {BG_L, BY_L, BR_L} = {BG_L_reg, BY_L_reg, BR_L_reg};
    
    // 【核心】将一个倒计时器根据当前状态分配给四个输出
    assign main_straight_time = (current_state==S0 || current_state==S1) ? countdown_reg : 0;
    assign main_left_time     = (current_state==S2 || current_state==S3) ? countdown_reg : 0;
    assign side_straight_time = (current_state==S4 || current_state==S5) ? countdown_reg : 0;
    assign side_left_time     = (current_state==S6 || current_state==S7) ? countdown_reg : 0;

    assign main_straight_color = AG_S_reg ? 2'b00 : (AY_S_reg ? 2'b01 : 2'b10);
    assign main_left_color     = AG_L_reg ? 2'b00 : (AY_L_reg ? 2'b01 : 2'b10);
    assign side_straight_color = BG_S_reg ? 2'b00 : (BY_S_reg ? 2'b01 : 2'b10);
    assign side_left_color     = BG_L_reg ? 2'b00 : (BY_L_reg ? 2'b01 : 2'b10);


//8个状态的含义 (这是关键): 这8个状态 (S0-S7) 构成了一个完整的、不可中断的交通循环：
//主路通行阶段 (Main Road Phase)
//S0 (000): 主路直行绿灯 (Main Straight Green) - 持续27秒。
//S1 (001): 主路直行黄灯 (Main Straight Yellow) - 持续3秒，为直行清场。
//S2 (010): 主路左转绿灯 (Main Left Green) - 持续12秒。
//S3 (011): 主路左转黄灯 (Main Left Yellow) - 持续3秒，为左转清场，准备切换到支路。
//支路通行阶段 (Side Road Phase)
//S4 (100): 支路直行绿灯 (Side Straight Green) - 持续17秒。
//S5 (101): 支路直行黄灯 (Side Straight Yellow) - 持续3秒。
//S6 (110): 支路左转绿灯 (Side Left Green) - 持续7秒。
//S7 (111): 支路左转黄灯 (Side Left Yellow) - 持续3秒，准备切换回主路。

    always @(posedge clk_1hz or negedge reset_n) begin
        if (!reset_n) begin
            current_state <= S0;
            countdown_reg <= 27;
            {AG_S_reg,AY_S_reg,AR_S_reg} <= 3'b100; {AG_L_reg,AY_L_reg,AR_L_reg} <= 3'b001;
            {BG_S_reg,BY_S_reg,BR_S_reg} <= 3'b001; {BG_L_reg,BY_L_reg,BR_L_reg} <= 3'b001;
        end else begin
            // 默认行为：倒计时减一
            countdown_reg <= countdown_reg - 1;
            
            // 状态转换逻辑，当倒计时即将为0时触发
            if (countdown_reg == 1) begin
                case (current_state)
                    S0: begin current_state <= S1; countdown_reg <= 3;  {AG_S_reg,AY_S_reg,AR_S_reg} <= 3'b010; end
                    S1: begin current_state <= S2; countdown_reg <= 12; {AG_S_reg,AY_S_reg,AR_S_reg} <= 3'b001; {AG_L_reg,AY_L_reg,AR_L_reg} <= 3'b100; end
                    S2: begin current_state <= S3; countdown_reg <= 3;  {AG_L_reg,AY_L_reg,AR_L_reg} <= 3'b010; end
                    S3: begin current_state <= S4; countdown_reg <= 17; {AG_L_reg,AY_L_reg,AR_L_reg} <= 3'b001; {BG_S_reg,BY_S_reg,BR_S_reg} <= 3'b100; end
                    S4: begin current_state <= S5; countdown_reg <= 3;  {BG_S_reg,BY_S_reg,BR_S_reg} <= 3'b010; end
                    S5: begin current_state <= S6; countdown_reg <= 7;  {BG_S_reg,BY_S_reg,BR_S_reg} <= 3'b001; {BG_L_reg,BY_L_reg,BR_L_reg} <= 3'b100; end
                    S6: begin current_state <= S7; countdown_reg <= 3;  {BG_L_reg,BY_L_reg,BR_L_reg} <= 3'b010; end
                    S7: begin current_state <= S0; countdown_reg <= 27; {BG_L_reg,BY_L_reg,BR_L_reg} <= 3'b001; {AG_S_reg,AY_S_reg,AR_S_reg} <= 3'b100; end
                endcase
            end
        end
    end

    freq_divider u_freq_divider (.clk_in(clk), .reset_n(reset_n), .clk_out(clk_1hz));
endmodule