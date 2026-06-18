/*
 * 模块名: traffic_light_controller_sub
 * 描述: 【最终完美版】
 *       增加了在任何状态下，当车流消失时，
 *       系统都能安全过渡回默认空闲状态（主绿支红）的逻辑。
 */
`default_nettype none

module traffic_light_controller_sub (
    // ... (端口定义不变) ...
    input wire clk,
    input wire reset_n,
    input wire AS1, input wire AS2, input wire BS1, input wire BS2,
    output wire AG, output wire AY, output wire AR,
    output wire BG, output wire BY, output wire BR,
    output wire led_blink,
    output wire [4:0] main_road_time,
    output wire [4:0] side_road_time,
    output wire [1:0] main_road_color,
    output wire [1:0] side_road_color
);

    // ... (内部信号和参数定义不变) ...
    wire clk_1hz;
    wire AS, BS;
    reg [1:0] current_state;
    parameter S0 = 2'b00;
    parameter S1 = 2'b01;
    parameter S2 = 2'b10;
    parameter S3 = 2'b11;
    reg AG_reg, AY_reg, AR_reg;
    reg BG_reg, BY_reg, BR_reg;
    reg [4:0] main_cnt_reg, side_cnt_reg;

    assign AS = AS1 | AS2;
    assign BS = BS1 | BS2;
    assign led_blink = clk_1hz;

    assign AG = AG_reg; assign AY = AY_reg; assign AR = AR_reg;
    assign BG = BG_reg; assign BY = BY_reg; assign BR = BR_reg;
    assign main_road_time = main_cnt_reg;
    assign side_road_time = side_cnt_reg;
    assign main_road_color = AG_reg ? 2'b00 : (AY_reg ? 2'b01 : 2'b10);
    assign side_road_color = BG_reg ? 2'b00 : (BY_reg ? 2'b01 : 2'b10);
    
    wire enable_countdown;
    assign enable_countdown = AS && BS;

    // --- 统一的同步时序逻辑块 ---
    always @(posedge clk_1hz or negedge reset_n) begin
        if (!reset_n) begin
            current_state <= S0;
            main_cnt_reg  <= 27;
            side_cnt_reg  <= 30;
            {AG_reg, AY_reg, AR_reg} <= 3'b100;
            {BG_reg, BY_reg, BR_reg} <= 3'b001;
        end else begin
            // 默认行为：如果启用倒计时，则减一
            if (enable_countdown) begin
                if (main_cnt_reg > 0) main_cnt_reg <= main_cnt_reg - 1;
                if (side_cnt_reg > 0) side_cnt_reg <= side_cnt_reg - 1;
            end
            
            case (current_state)
                S0: begin // 主绿，支红
                    // 【新增】最高优先级：如果从有车变没车了，主路需要清场以回到默认状态
                    // (仅当BS为0时，AS也为0才触发)
                    if (!BS && !AS && main_cnt_reg != 27) begin
                        // 此条件理论上不会触发，因为S2到S0后就已经是空闲状态
                        // 但作为安全冗余保留
                    end 
                    // 其次优先级：双向有车模式
                    else if (enable_countdown) begin
                        if (main_cnt_reg == 1) begin
                            current_state <= S1;
                            main_cnt_reg  <= 3;
                            {AG_reg, AY_reg, AR_reg} <= 3'b010;
                        end
                    end 
                    // 最低优先级：从空闲/主路有车模式，响应支路来车
                    else if (BS) begin
                        current_state <= S1;
                        main_cnt_reg  <= 3;
                        side_cnt_reg  <= 30; // 准备
                        {AG_reg, AY_reg, AR_reg} <= 3'b010;
                    end
                end
                
                S1: begin // 主黄，支红 (必须倒计时)
                    if (main_cnt_reg == 1) begin
                        current_state <= S2;
                        main_cnt_reg  <= 30;
                        side_cnt_reg  <= 27;
                        {AG_reg, AY_reg, AR_reg} <= 3'b001;
                        {BG_reg, BY_reg, BR_reg} <= 3'b100;
                    end else begin
                         main_cnt_reg <= main_cnt_reg - 1;
                    end
                end
                
                S2: begin // 主红，支绿
                    // 【新增】最高优先级：如果车流消失，支路需要清场以回到默认状态
                    if (!AS && !BS) begin
                        current_state <= S3;
                        side_cnt_reg  <= 3; // 立即切换到黄灯清场
                        main_cnt_reg  <= 30;
                        {BG_reg, BY_reg, BR_reg} <= 3'b010;
                    end
                    // 其次优先级：双向有车模式
                    else if (enable_countdown) begin
                        if (side_cnt_reg == 1) begin
                            current_state <= S3;
                            side_cnt_reg  <= 3;
                            {BG_reg, BY_reg, BR_reg} <= 3'b010;
                        end
                    end 
                    // 最低优先级：从仅支路有车模式，响应主路来车
                    else if (AS) begin
                        current_state <= S3;
                        side_cnt_reg  <= 3;
                        main_cnt_reg  <= 30;
                        {BG_reg, BY_reg, BR_reg} <= 3'b010;
                    end
                end

                S3: begin // 主红，支黄 (必须倒计时)
                    if (side_cnt_reg == 1) begin
                        current_state <= S0;
                        main_cnt_reg  <= 27;
                        side_cnt_reg  <= 30;
                        {AG_reg, AY_reg, AR_reg} <= 3'b100;
                        {BG_reg, BY_reg, BR_reg} <= 3'b001;
                    end else begin
                        side_cnt_reg <= side_cnt_reg - 1;
                    end
                end
            endcase
        end
    end

    // --- 模块例化 ---
    freq_divider #(.MAX_COUNT(25'd25_000_000)) u_freq_divider (
        .clk_in(clk), 
        .reset_n(reset_n), 
        .clk_out(clk_1hz)
    );
    
endmodule