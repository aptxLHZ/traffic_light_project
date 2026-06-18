/*
 * 模块名: top_extended
 * 描述: 【扩展版】最终顶层模块。
 *       例化交通灯核心逻辑模块和LCD封装模块，并将它们连接起来。
 */
`default_nettype none

module top_extended (
    // --- FPGA板级物理端口 ---
    // 时钟和复位
    input wire clk_50M,
    input wire reset_n_btn,

    // 传感器 (假设只区分有无车)
    input wire AS1, input wire AS2, // 主路传感器
    input wire BS1, input wire BS2, // 支路传感器

    // 灯光LED输出 (共12个，但红灯通常共用)
    // 直行灯
    output wire AG_S, output wire AY_S, output wire AR_S,
    output wire BG_S, output wire BY_S, output wire BR_S,
    // 左转灯
    output wire AG_L, output wire AY_L, // 左转绿、黄灯
    output wire BG_L, output wire BY_L,

    // LCD 显示端口
    output wire [2:0] video_red,
    output wire [2:0] video_green,
    output wire [1:0] video_blue,
    output wire       video_hsync,
    output wire       video_vsync,
    output wire       video_clk,
    output wire       video_de
);

    // --- 内部信号 ---
    // 复位信号转换
    wire reset_p_btn;
    assign reset_p_btn = ~reset_n_btn;
    
    // 传感器信号合并
    wire AS, BS;
    assign AS = AS1 | AS2;
    assign BS = BS1 | BS2;

    // 用于连接两个子模块的数据总线
    wire [4:0] main_s_time, main_l_time, side_s_time, side_l_time;
    wire [1:0] main_s_color, main_l_color, side_s_color, side_l_color;
    
    // 左转红灯通常与直行红灯联动
    wire AR_L_internal, BR_L_internal;


    // --- 模块例化 ---

    // 1. 例化扩展版交通灯核心逻辑模块
    traffic_light_controller_extended u_traffic_extended (
        .clk(clk_50M), .reset_n(reset_n_btn),
//        .AS(AS), .BS(BS),

        // 连接直行灯
        .AG_S(AG_S), .AY_S(AY_S), .AR_S(AR_S),
        .BG_S(BG_S), .BY_S(BY_S), .BR_S(BR_S),

        // 连接左转灯
        .AG_L(AG_L), .AY_L(AY_L), .AR_L(AR_L_internal),
        .BG_L(BG_L), .BY_L(BY_L), .BR_L(BR_L_internal),

        // 连接倒计时数值
        .main_straight_time(main_s_time), .main_left_time(main_l_time),
        .side_straight_time(side_s_time), .side_left_time(side_l_time),
        
        // 连接颜色状态
        .main_straight_color(main_s_color), .main_left_color(main_l_color),
        .side_straight_color(side_s_color), .side_left_color(side_l_color)
    );

    // 2. 例化扩展版LCD显示封装模块
    lcd_wrapper_extended u_lcd (
        .clk_50M(clk_50M), .reset_btn(reset_p_btn),
        
        // 传入4组倒计时和颜色状态
        .main_s_time(main_s_time), .main_l_time(main_l_time),
        .side_s_time(side_s_time), .side_l_time(side_l_time),
        .main_s_color(main_s_color), .main_l_color(main_l_color),
        .side_s_color(side_s_color), .side_l_color(side_l_color),
        
        // 连接LCD视频信号输出
        .video_red(video_red), .video_green(video_green), .video_blue(video_blue),
        .video_hsync(video_hsync), .video_vsync(video_vsync),
        .video_clk(video_clk), .video_de(video_de)
    );

endmodule