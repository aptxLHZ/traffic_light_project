/*
 * 模块名: traffic_light_controller_top
 * 描述: 【最终极致模块化版】顶层模块。
 *       只包含两个子模块的例化和它们之间的连线。
 *       没有任何额外的逻辑。
 */
`default_nettype none
`timescale 1ns / 1ps

module traffic_light_controller_top (
    // --- 板级物理端口 ---
    input wire clk_50M,
    input wire reset_n_btn,

    input wire AS1, input wire AS2,
    input wire BS1, input wire BS2,

    output wire AG, output wire AY, output wire AR,
    output wire BG, output wire BY, output wire BR,
    output wire led_blink,
    
    output wire [2:0] video_red,
    output wire [2:0] video_green,
    output wire [1:0] video_blue,
    output wire       video_hsync,
    output wire       video_vsync,
    output wire       video_clk,
    output wire       video_de
);

    // --- 内部连线：用于连接两个子模块 ---
    wire reset_p_btn;
    wire [4:0] main_road_time;
    wire [4:0] side_road_time;
    wire [1:0] main_road_color;
    wire [1:0] side_road_color;

    // 逻辑：将低电平有效的复位信号反相，以供LCD模块使用
    assign reset_p_btn = ~reset_n_btn;

    // --- 模块例化 ---

    // 模块1: 交通灯核心逻辑
    traffic_light_controller_sub u_traffic_sub (
        .clk             (clk_50M),
        .reset_n         (reset_n_btn),
        .AS1(AS1), .AS2(AS2), .BS1(BS1), .BS2(BS2),
        .AG(AG), .AY(AY), .AR(AR),
        .BG(BG), .BY(BY), .BR(BR),
        .led_blink       (led_blink),
        .main_road_time  (main_road_time),
        .side_road_time  (side_road_time),
        .main_road_color (main_road_color),
        .side_road_color (side_road_color)
    );

    // 模块2: LCD显示封装模块
    lcd_wrapper u_lcd (
        .clk_50M         (clk_50M),
        .reset_btn       (reset_p_btn),
        .main_road_time  (main_road_time),
        .side_road_time  (side_road_time),
        .main_road_color (main_road_color),
        .side_road_color (side_road_color),
        .video_red(video_red), .video_green(video_green), .video_blue(video_blue),
        .video_hsync(video_hsync), .video_vsync(video_vsync),
        .video_clk(video_clk), .video_de(video_de)
    );

endmodule