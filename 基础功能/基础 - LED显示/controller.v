`default_nettype none

module controller (
    // 输入
    input wire clk_1hz,
    input wire reset_n,
    input wire AS,       // 主道有车
    input wire BS,       // 支道有车
    input wire T3,       // 3秒定时到
    input wire T27,      // 27秒定时到

    // 输出
    output reg AG, AY, AR, // 主道灯
    output reg BG, BY, BR, // 支道灯
    
    // 【关键】确保这两个输出端口存在
    output reg C3, C27     // 定时器使能
);

    // FSM 状态定义
    parameter S0 = 2'b00;//主道绿灯，支道红灯。这是系统的默认和主要通行状态。
    parameter S1 = 2'b01;//主道黄灯，支道红灯。这是主道从绿灯切换到红灯的过渡状态，用于清空路口。
    parameter S2 = 2'b10;//主道红灯，支道绿灯。轮到支路通行。
    parameter S3 = 2'b11;//主道红灯，支道黄灯。这是支路从绿灯切换到红灯的过渡状态。

    reg [1:0] current_state, next_state;

    // 状态转换条件
    wire AK, BK; // AK 主干道（A道）是否应该结束绿灯；BK 代表支路（B道）是否应该结束绿灯
    assign AK = BS & (T27 | ~AS); //支道有车 且（主道绿灯倒计时定时到 或 主道没车）
    assign BK = (AS & T27) | ~BS; //（主道有车 且 支道绿灯倒计时到） 或 支道没车

    // 1. 状态转移逻辑 (时序逻辑)
    always @(posedge clk_1hz or negedge reset_n) begin
        if (!reset_n) begin
            current_state <= S0;
        end else begin
            current_state <= next_state;
        end
    end

    // 2. 次态逻辑 (组合逻辑)
    always @(*) begin
        next_state = current_state; 
        case (current_state)
            S0: if (AK) next_state = S1; //主道绿灯倒计时结束
            S1: if (T3) next_state = S2; //主道黄灯倒计时结束
            S2: if (BK) next_state = S3; //支道绿灯倒计时结束
            S3: if (T3) next_state = S0; //支道黄灯倒计时结束
            default: next_state = S0;
        endcase
    end

    // 3. 输出逻辑 (组合逻辑)
    always @(*) begin
        {AG, AY, AR} = 3'b001;
        {BG, BY, BR} = 3'b001;
        {C3, C27}    = 2'b00; // 默认关闭定时器

        case (current_state)
            S0: begin {AG, AY, AR} = 3'b100; {BG, BY, BR} = 3'b001; C27 = 1'b1; end // 使能27秒定时器
            S1: begin {AG, AY, AR} = 3'b010; {BG, BY, BR} = 3'b001; C3  = 1'b1; end // 使能3秒定时器
            S2: begin {AG, AY, AR} = 3'b001; {BG, BY, BR} = 3'b100; C27 = 1'b1; end // 使能27秒定时器
            S3: begin {AG, AY, AR} = 3'b001; {BG, BY, BR} = 3'b010; C3  = 1'b1; end // 使能3秒定时器
        endcase
    end

endmodule