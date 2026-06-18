/*
 * 模块名: top_final
 * 描述: 最终版顶层模块，连接紧急按钮。
 */
`default_nettype none

module top_final (
    // --- FPGA板级物理端口 ---
    input wire clk_50M,
    input wire reset_n_btn,

    // 紧急按钮输入
    input wire [2:0] main_emergency_btns, // 主路 救护车、警车、消防车
    input wire [2:0] side_emergency_btns, // 支路 救护车、警车、消防车
    
    // 传感器端口 (保留接口，但在当前逻辑中未使用)
    input wire AS1, input wire AS2,
    input wire BS1, input wire BS2,

    // 灯光LED输出 (共10个独立控制的灯)
    output wire AG_S, output wire AY_S, output wire AR_S,
    output wire BG_S, output wire BY_S, output wire BR_S,
    output wire AG_L, output wire AY_L,
    output wire BG_L, output wire BY_L,

    // LCD 显示端口 (明确列出所有端口)
    output wire [2:0] video_red,
    output wire [2:0] video_green,
    output wire [1:0] video_blue,
    output wire       video_hsync,
    output wire       video_vsync,
    output wire       video_clk,
    output wire       video_de
);

    // --- 内部信号 ---
    
    // 复位信号转换 (低有效 -> 高有效)
    wire reset_p_btn;
    assign reset_p_btn = ~reset_n_btn;

    // 将多个按钮信号合并为单个请求信号
    wire main_emergency_req;
    wire side_emergency_req;
    assign main_emergency_req = |main_emergency_btns; // 或归约(OR reduction)
    assign side_emergency_req = |side_emergency_btns;
    
    // 用于连接两个子模块的数据总线
    wire [4:0] main_s_time, main_l_time, side_s_time, side_l_time;
    wire [1:0] main_s_color, main_l_color, side_s_color, side_l_color;
    wire AR_L_internal, BR_L_internal; // 来自核心逻辑的左转红灯信号

    // --- 模块例化 ---

    // 1. 例化最终版交通灯核心逻辑
    traffic_light_controller_final u_traffic_final (
        .clk(clk_50M), 
        .reset_n(reset_n_btn),
        .main_emergency_req(main_emergency_req),
        .side_emergency_req(side_emergency_req),
        
        // 连接所有灯光输出
        .AG_S(AG_S), .AY_S(AY_S), .AR_S(AR_S),
        .BG_S(BG_S), .BY_S(BY_S), .BR_S(BR_S),
        .AG_L(AG_L), .AY_L(AY_L), .AR_L(AR_L_internal),
        .BG_L(BG_L), .BY_L(BY_L), .BR_L(BR_L_internal),
        
        // 连接所有倒计时数值输出
        .main_straight_time(main_s_time),
        .main_left_time(main_l_time),
        .side_straight_time(side_s_time),
        .side_left_time(side_l_time),
        
        // 连接所有颜色状态输出
        .main_straight_color(main_s_color),
        .main_left_color(main_l_color),
        .side_straight_color(side_s_color),
        .side_left_color(side_l_color)
    );

    // 2. 例化LCD显示封装模块
    lcd_wrapper_extended u_lcd (
        .clk_50M(clk_50M), 
        .reset_btn(reset_p_btn),
        
        // 连接所有倒计时和颜色输入
        .main_s_time(main_s_time),
        .main_l_time(main_l_time),
        .side_s_time(side_s_time),
        .side_l_time(side_l_time),
        .main_s_color(main_s_color),
        .main_l_color(main_l_color),
        .side_s_color(side_s_color),
        .side_l_color(side_l_color),
        
        // 连接所有LCD视频信号输出
        .video_red(video_red),
        .video_green(video_green),
        .video_blue(video_blue),
        .video_hsync(video_hsync),
        .video_vsync(video_vsync),
        .video_clk(video_clk),
        .video_de(video_de)
    );

endmodule