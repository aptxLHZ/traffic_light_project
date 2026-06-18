/*
 * 模块名: lcd_wrapper_extended
 * 描述: 【最终版】LCD显示封装模块。
 */
`default_nettype none

module lcd_wrapper_extended (
    input wire clk_50M,
    input wire reset_btn,
    input wire [4:0] main_s_time, input wire [4:0] main_l_time,
    input wire [4:0] side_s_time, input wire [4:0] side_l_time,
    input wire [1:0] main_s_color, input wire [1:0] main_l_color,
    input wire [1:0] side_s_color, input wire [1:0] side_l_color,
    output wire [2:0] video_red, output wire [2:0] video_green, output wire [1:0] video_blue,
    output wire video_hsync, output wire video_vsync, output wire video_clk, output wire video_de
);

    wire clk_pix;
    wire [79:0] line_0_ascii;
    wire [79:0] line_1_ascii;
    wire [7:0] main_s_bcd, main_l_bcd, side_s_bcd, side_l_bcd;

    // --- 模块例化 ---
    clock_divider u_clock_divider (.clk(clk_50M), .rst(reset_btn), .clk_div(clk_pix));
    dvi_module u_dvi_module (
        .clk(clk_pix), .reset_pix(reset_btn),
        .video_red(video_red), .video_green(video_green), .video_blue(video_blue),
        .video_hsync(video_hsync), .video_vsync(video_vsync), .video_clk(video_clk), .video_de(video_de),
        .line_0_ascii(line_0_ascii), .line_1_ascii(line_1_ascii),
        .main_s_color(main_s_color), .main_l_color(main_l_color),
        .side_s_color(side_s_color), .side_l_color(side_l_color)
    );
    
    bin2bcd main_s_conv (.bin(main_s_time), .bcd(main_s_bcd));
    bin2bcd main_l_conv (.bin(main_l_time), .bcd(main_l_bcd));
    bin2bcd side_s_conv (.bin(side_s_time), .bcd(side_s_bcd));
    bin2bcd side_l_conv (.bin(side_l_time), .bcd(side_l_bcd));

    // --- 屏幕布局: ---
    // 行0: 主路直行: XX     主路左转: XX
    // 行1: 支路直行: XX     支路左转: XX
    assign line_0_ascii = {
        8'h53, 8'h3A,                                      // "S:"
        (main_s_bcd[7:4] + 8'h30), (main_s_bcd[3:0] + 8'h30),
        8'h20, 8'h20,                                      // "  " (2个空格)
        8'h4C, 8'h3A,                                      // "L:"
        (main_l_bcd[7:4] + 8'h30), (main_l_bcd[3:0] + 8'h30),
        8'h20, 8'h20                                       // 最后的空格
    };
    assign line_1_ascii = {
        8'h53, 8'h3A,
        (side_s_bcd[7:4] + 8'h30), (side_s_bcd[3:0] + 8'h30),
        8'h20, 8'h20,
        8'h4C, 8'h3A,
        (side_l_bcd[7:4] + 8'h30), (side_l_bcd[3:0] + 8'h30),
        8'h20, 8'h20
    };

endmodule