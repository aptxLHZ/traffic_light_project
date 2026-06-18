/*
 * 模块名: lcd_wrapper
 * 描述: 【最终封装版】LCD显示系统的顶层封装模块。
 *       接收原始的二进制倒计时和颜色状态，内部完成所有数据转换和显示逻辑。
 */
`default_nettype none
`timescale 1ns / 1ps

module lcd_wrapper (
    // --- 输入 ---
    input wire clk_50M,
    input wire reset_btn, // 高电平有效复位

    // 【修改】输入改为最原始的数据
    input wire [4:0] main_road_time,
    input wire [4:0] side_road_time,
    input wire [1:0] main_road_color, // 00:G, 01:Y, 10:R
    input wire [1:0] side_road_color,

    // --- 图像输出信号 ---
    output wire [2:0] video_red,
    output wire [2:0] video_green,
    output wire [1:0] video_blue,
    output wire       video_hsync,
    output wire       video_vsync,
    output wire       video_clk,
    output wire       video_de
);

    // --- 内部信号 ---
    wire clk_pix;
    wire [79:0] line_0_ascii;
    wire [79:0] line_1_ascii;

    // BCD码信号，现在是模块内部信号
    wire [7:0] main_red_bcd, main_ylw_bcd, main_grn_bcd;
    wire [7:0] side_red_bcd, side_ylw_bcd, side_grn_bcd;
    
    // 【新增】用于颜色控制的1位信号
    wire main_r_on, main_y_on, main_g_on;
    wire side_r_on, side_y_on, side_g_on;

    // --- 模块例化 (将所有LCD相关的子模块和转换逻辑封装在此) ---

    // 1. 像素时钟分频器
    clock_divider u_clock_divider (
        .clk(clk_50M), .rst(reset_btn), .clk_div(clk_pix)
    );

//    // 2. DVI/VGA 核心显示模块
//    dvi_module u_dvi_module (
//        .clk(clk_pix), .reset_pix(reset_btn),
//        .video_red(video_red), .video_green(video_green), .video_blue(video_blue),
//        .video_hsync(video_hsync), .video_vsync(video_vsync),
//        .video_clk(video_clk), .video_de(video_de),
//        .line_0_ascii(line_0_ascii), .line_1_ascii(line_1_ascii)
//    );
    // 【修改】例化带颜色控制的dvi_module
    dvi_module u_dvi_module (
        .clk(clk_pix), .reset_pix(reset_btn),
        .video_red(video_red), .video_green(video_green), .video_blue(video_blue),
        .video_hsync(video_hsync), .video_vsync(video_vsync),
        .video_clk(video_clk), .video_de(video_de),
        .line_0_ascii(line_0_ascii), .line_1_ascii(line_1_ascii),
        // 连接新增的颜色控制端口
        .main_r_on(main_r_on), .main_y_on(main_y_on), .main_g_on(main_g_on),
        .side_r_on(side_r_on), .side_y_on(side_y_on), .side_g_on(side_g_on)
    );
    
    // 3. 【移入】二进制到BCD码的转换逻辑
    bin2bcd main_red_conv (.bin(main_road_color == 2'b10 ? main_road_time : 5'd0), .bcd(main_red_bcd));
    bin2bcd main_ylw_conv (.bin(main_road_color == 2'b01 ? main_road_time : 5'd0), .bcd(main_ylw_bcd));
    bin2bcd main_grn_conv (.bin(main_road_color == 2'b00 ? main_road_time : 5'd0), .bcd(main_grn_bcd));
    
    bin2bcd side_red_conv (.bin(side_road_color == 2'b10 ? side_road_time : 5'd0), .bcd(side_red_bcd));
    bin2bcd side_ylw_conv (.bin(side_road_color == 2'b01 ? side_road_time : 5'd0), .bcd(side_ylw_bcd));
    bin2bcd side_grn_conv (.bin(side_road_color == 2'b00 ? side_road_time : 5'd0), .bcd(side_grn_bcd));

    // --- 逻辑处理：格式化ASCII字符串 ---
    assign line_0_ascii = {
        (main_red_bcd[7:4] + 8'h30), (main_red_bcd[3:0] + 8'h30), 8'h20, 8'h20,
        (main_ylw_bcd[7:4] + 8'h30), (main_ylw_bcd[3:0] + 8'h30), 8'h20, 8'h20,
        (main_grn_bcd[7:4] + 8'h30), (main_grn_bcd[3:0] + 8'h30)
    };
    assign line_1_ascii = {
        (side_red_bcd[7:4] + 8'h30), (side_red_bcd[3:0] + 8'h30), 8'h20, 8'h20,
        (side_ylw_bcd[7:4] + 8'h30), (side_ylw_bcd[3:0] + 8'h30), 8'h20, 8'h20,
        (side_grn_bcd[7:4] + 8'h30), (side_grn_bcd[3:0] + 8'h30)
    };

    // 【新增】将2位的颜色编码转换为1位的使能信号
    assign main_g_on = (main_road_color == 2'b00); // 绿灯亮
    assign main_y_on = (main_road_color == 2'b01); // 黄灯亮
    assign main_r_on = (main_road_color == 2'b10); // 红灯亮
    
    assign side_g_on = (side_road_color == 2'b00);
    assign side_y_on = (side_road_color == 2'b01);
    assign side_r_on = (side_road_color == 2'b10);
endmodule