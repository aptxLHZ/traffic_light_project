/*
 * 模块名: traffic_light_controller_sub
 * 描述: 交通灯控制系统顶层模块，例化并连接所有子模块。
 */
module traffic_light_controller_sub (
    // 全局输入
    input wire clk,          // 系统时钟 (例如 50MHz)
    input wire reset_n,      // 异步复位, 低电平有效

    // 车辆传感器输入
    input wire AS1,          // 主道传感器1
    input wire AS2,          // 主道传感器2
    input wire BS1,          // 支道传感器1
    input wire BS2,          // 支道传感器2

    // 交通灯输出
    output wire AG, AY, AR,  // 主道 绿, 黄, 红灯
    output wire BG, BY, BR,  // 支道 绿, 黄, 红灯
    
    // [MODIFICATION 1] 添加一个新的输出端口用于心跳LED
    output wire led_blink    // 用于D16 LED每秒闪烁
);

    // 内部信号连线
    wire clk_1hz;            // 1Hz 时钟信号
    wire AS, BS;             // 合并后的主/支道车辆检测信号
    wire T3, T27;            // 3秒和27秒定时到达信号
    wire C3, C27;            // 3秒和27秒定时器使能信号

    // --- 逻辑处理 ---

    // (a) 合并传感器信号
    assign AS = AS1 | AS2;
    assign BS = BS1 | BS2;

    // [MODIFICATION 2] 将1Hz时钟直接连接到心跳LED端口
    // clk_1hz信号周期为1秒（0.5秒高电平，0.5秒低电平），正好实现每秒闪烁一次
    assign led_blink = clk_1hz;

    // --- 模块例化 ---

    // 1. 分频器: 产生 1Hz 时钟
    freq_divider #(.MAX_COUNT(25'd25_000_000)) u_freq_divider (
        .clk_in   (clk),
        .reset_n  (reset_n),
        .clk_out  (clk_1hz)
    );

    // 2. 27秒定时器
    timer_n #(.MAX_COUNT(27)) u_timer_27s (
        .clk_1hz  (clk_1hz),
        .reset_n  (reset_n),
        .enable   (C27),     // 由控制器使能
        .timeout  (T27)      // 定时到达后输出高电平
    );

    // 3. 3秒定时器
    timer_n #(.MAX_COUNT(3)) u_timer_3s (
        .clk_1hz  (clk_1hz),
        .reset_n  (reset_n),
        .enable   (C3),      // 由控制器使能
        .timeout  (T3)       // 定时到达后输出高电平
    );

    // 4. 核心控制器 (状态机)
    controller u_controller (
        .clk_1hz  (clk_1hz),
        .reset_n  (reset_n),
        .AS       (AS),
        .BS       (BS),
        .T3       (T3),
        .T27      (T27),
        .AG       (AG),
        .AY       (AY),
        .AR       (AR),
        .BG       (BG),
        .BY       (BY),
        .BR       (BR),
        .C3       (C3),
        .C27      (C27)
    );

endmodule