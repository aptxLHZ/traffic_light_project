/*
 * 模块名: traffic_light_controller_final
 * 描述: 【最终调试版】交通灯核心逻辑。
 *       1. 修正了颜色输出逻辑，确保所有相位颜色正确。
 *       2. 修正了紧急模式下黄灯清场倒计时卡住的问题。
 */
`default_nettype none

module traffic_light_controller_final (
    input wire clk,
    input wire reset_n,
    input wire main_emergency_req,
    input wire side_emergency_req,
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
    parameter S0=3'b000, S1=3'b001, S2=3'b010, S3=3'b011, S4=3'b100, S5=3'b101, S6=3'b110, S7=3'b111;

    reg main_granted, side_granted;
    // 【新增】一个状态标志，用于区分"开始清场"和"正在清场"
    reg emergency_clearing; 
    
    reg AG_S_reg, AY_S_reg, AR_S_reg; reg BG_S_reg, BY_S_reg, BR_S_reg;
    reg AG_L_reg, AY_L_reg, AR_L_reg; reg BG_L_reg, BY_L_reg, BR_L_reg;
    reg [4:0] countdown_reg;
    reg prev_in_emergency; // <-- 【新增】这个寄存器，用于记住上一秒是否在紧急模式

    assign {AG_S,AY_S,AR_S} = {AG_S_reg,AY_S_reg,AR_S_reg}; assign {BG_S,BY_S,BR_S} = {BG_S_reg,BY_S_reg,BR_S_reg};
    assign {AG_L,AY_L,AR_L} = {AG_L_reg,AY_L_reg,AR_L_reg}; assign {BG_L,BY_L,BR_L} = {BG_L_reg,BY_L_reg,BR_L_reg};
    
    assign main_straight_time = (current_state==S0 || current_state==S1) ? countdown_reg : 0;
    assign main_left_time     = (current_state==S2 || current_state==S3) ? countdown_reg : 0;
    assign side_straight_time = (current_state==S4 || current_state==S5) ? countdown_reg : 0;
    assign side_left_time     = (current_state==S6 || current_state==S7) ? countdown_reg : 0;
    
    // --- 【颜色修正】补全所有颜色状态的 assign 语句 ---
    assign main_straight_color = AG_S_reg ? 2'b00 : (AY_S_reg ? 2'b01 : 2'b10);
    assign main_left_color     = AG_L_reg ? 2'b00 : (AY_L_reg ? 2'b01 : 2'b10);
    assign side_straight_color = BG_S_reg ? 2'b00 : (BY_S_reg ? 2'b01 : 2'b10);
    assign side_left_color     = BG_L_reg ? 2'b00 : (BY_L_reg ? 2'b01 : 2'b10);

    always @(posedge clk_1hz or negedge reset_n) begin
        if (!reset_n) begin
            current_state <= S0;
            countdown_reg <= 27;
            {AG_S_reg,AY_S_reg,AR_S_reg} <= 3'b100; {AG_L_reg,AY_L_reg,AR_L_reg} <= 3'b001;
            {BG_S_reg,BY_S_reg,BR_S_reg} <= 3'b001; {BG_L_reg,BY_L_reg,BR_L_reg} <= 3'b001;
            main_granted <= 1'b0;
            side_granted <= 1'b0;
            emergency_clearing <= 1'b0;
            prev_in_emergency <= 1'b0; // <-- 【新增】在复位时清零
        end else begin
            // --- 【新增】在所有逻辑开始前，记录当前是否处于紧急模式 ---
            prev_in_emergency <= main_granted || side_granted;

            // --- 1. 紧急请求仲裁 ---
            if (!main_granted && !side_granted) begin
                if (main_emergency_req)      main_granted <= 1'b1;
                else if (side_emergency_req) side_granted <= 1'b1;
            end else if (main_granted && !main_emergency_req) begin
                main_granted <= 1'b0;
                if (side_emergency_req) side_granted <= 1'b1;
            end else if (side_granted && !side_emergency_req) begin
                side_granted <= 1'b0;
                if (main_emergency_req) main_granted <= 1'b1;
            end

            // --- 2. 状态机主逻辑 ---
            if (main_granted) begin
                // === 主路紧急优先 ===
                if (emergency_clearing) begin // 如果【正在】清场
                    countdown_reg <= countdown_reg - 1;
                    if (countdown_reg == 1) begin
                        emergency_clearing <= 1'b0; // 清场结束
                        {AG_S_reg,AY_S_reg,AR_S_reg} <= 3'b100; // 给予主路全绿
                        {AG_L_reg,AY_L_reg,AR_L_reg} <= 3'b100;
                        {BG_S_reg,BY_S_reg,BR_S_reg} <= 3'b001;
                        {BG_L_reg,BY_L_reg,BR_L_reg} <= 3'b001;
                    end
                end else if (!AG_S_reg && !AG_L_reg) begin // 如果需要【开始】清场
                    emergency_clearing <= 1'b1; // 进入清场状态
                    countdown_reg <= 3; // 加载3秒
                    {BG_S_reg,BY_S_reg,BR_S_reg} <= 3'b010; // 对方黄灯
                    {BG_L_reg,BY_L_reg,BR_L_reg} <= 3'b010;
                end
                // 如果已经是主路绿灯，则什么也不做，冻结状态
            end 
            else if (side_granted) begin
                // === 支路紧急优先 ===
                if (emergency_clearing) begin // 如果【正在】清场
                    countdown_reg <= countdown_reg - 1;
                    if (countdown_reg == 1) begin
                        emergency_clearing <= 1'b0; // 清场结束
                        {BG_S_reg,BY_S_reg,BR_S_reg} <= 3'b100; // 给予支路全绿
                        {BG_L_reg,BY_L_reg,BR_L_reg} <= 3'b100;
                        {AG_S_reg,AY_S_reg,AR_S_reg} <= 3'b001;
                        {AG_L_reg,AY_L_reg,AR_L_reg} <= 3'b001;
                    end
                end else if (!BG_S_reg && !BG_L_reg) begin // 如果需要【开始】清场
                    emergency_clearing <= 1'b1;
                    countdown_reg <= 3;
                    {AG_S_reg,AY_S_reg,AR_S_reg} <= 3'b010;
                    {AG_L_reg,AY_L_reg,AR_L_reg} <= 3'b010;
                end
            end 
              else begin
                // === 常规模式 ===
                emergency_clearing <= 1'b0;

                // 【核心修改】判断是否是刚从紧急模式恢复
                if (prev_in_emergency) begin
                    // 如果是，则安全地恢复到常规循环的起点
                    current_state <= S0;
                    countdown_reg <= 27;
                    {AG_S_reg,AY_S_reg,AR_S_reg} <= 3'b100; {AG_L_reg,AY_L_reg,AR_L_reg} <= 3'b001;
                    {BG_S_reg,BY_S_reg,BR_S_reg} <= 3'b001; {BG_L_reg,BY_L_reg,BR_L_reg} <= 3'b001;
                end else begin
                    // 如果不是恢复，则是正常的常规循环
                    countdown_reg <= countdown_reg - 1;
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

        end
    end

    freq_divider u_freq_divider (.clk_in(clk), .reset_n(reset_n), .clk_out(clk_1hz));
endmodule