/*
 * 模块名: dvi_module
 * 描述: 【最终颜色修正版】DVI/VGA核心驱动模块。
 *       采用直接映射的方式生成像素颜色，解决了颜色混乱问题。
 */
`default_nettype none

module dvi_module (
    input   wire          clk,
    input   wire          reset_pix,

    // 图像输出信号
    output wire [2:0] video_red,
    output wire [2:0] video_green,
    output wire [1:0] video_blue,
    output wire       video_hsync,
    output wire       video_vsync,
    output wire       video_clk,
    output wire       video_de,

    // ASCII输入
    input wire [79:0] line_0_ascii,
    input wire [79:0] line_1_ascii,

    // 扩展的颜色状态输入
    input wire [1:0] main_s_color,
    input wire [1:0] main_l_color,
    input wire [1:0] side_s_color,
    input wire [1:0] side_l_color
);

    // --- 内部信号 ---
    wire [9:0] sx, sy;
    wire hsync, vsync, de;
    wire [3:0] char_col_index;
    wire [1:0] char_row_index;
    wire [7:0] current_ascii;
    wire [7:0] font_data;
    wire [2:0] pixel_in_char_x;
    wire [3:0] pixel_in_char_y;
    wire       draw_pixel;
    
    reg [2:0] paint_r, paint_g;
    reg [1:0] paint_b;

    // --- 模块例化 (不变) ---
    simple_480p u_simple_480p (
        .clk_pix(clk), .rst_pix(reset_pix),
        .sx(sx), .sy(sy), .hsync(hsync), .vsync(vsync), .de(de)
    );
    ascii_rom_async u_ascii_rom (
        .addr({current_ascii[6:0], pixel_in_char_y}),
        .data(font_data)
    );
    
    // --- 坐标和ASCII选择逻辑 (不变) ---
    assign char_col_index = sx / 64; 
    assign char_row_index = sy / 64;
    assign current_ascii = (char_row_index == 2'd0) ? line_0_ascii[79 - (char_col_index * 8) -: 8] :
                         (char_row_index == 2'd1) ? line_1_ascii[79 - (char_col_index * 8) -: 8] :
                         8'h20;
    assign pixel_in_char_x = (sx % 64) / 8;
    assign pixel_in_char_y = (sy % 64) / 4;
    assign draw_pixel = font_data[7 - pixel_in_char_x];

    // --- 【核心修正】直接映射的像素颜色生成逻辑 ---
    always @(*) begin
        // 默认颜色：深灰色背景
        {paint_r, paint_g, paint_b} = {3'b010, 3'b010, 2'b01};

        if (draw_pixel) begin
             // 默认文字颜色：白色 (用于未指定颜色的情况)
            {paint_r, paint_g, paint_b} = {3'b111, 3'b111, 2'b11}; 

            if (char_row_index == 2'd0) begin // 第一行: 主干道
                // 根据列位置判断是直行区还是左转区
                if (char_col_index < 5) begin // 左半部分: 主路直行
                    if (main_s_color == 2'b00)      {paint_r, paint_g, paint_b} = {3'b000, 3'b111, 2'b00}; // 绿色
                    else if (main_s_color == 2'b01) {paint_r, paint_g, paint_b} = {3'b111, 3'b111, 2'b00}; // 黄色
                    else if (main_s_color == 2'b10) {paint_r, paint_g, paint_b} = {3'b111, 3'b000, 2'b00}; // 红色
                end else begin // 右半部分: 主路左转
                    if (main_l_color == 2'b00)      {paint_r, paint_g, paint_b} = {3'b000, 3'b111, 2'b00}; // 绿色
                    else if (main_l_color == 2'b01) {paint_r, paint_g, paint_b} = {3'b111, 3'b111, 2'b00}; // 黄色
                    else if (main_l_color == 2'b10) {paint_r, paint_g, paint_b} = {3'b111, 3'b000, 2'b00}; // 红色
                end
            end else if (char_row_index == 2'd1) begin // 第二行: 支路
                if (char_col_index < 5) begin // 左半部分: 支路直行
                    if (side_s_color == 2'b00)      {paint_r, paint_g, paint_b} = {3'b000, 3'b111, 2'b00}; // 绿色
                    else if (side_s_color == 2'b01) {paint_r, paint_g, paint_b} = {3'b111, 3'b111, 2'b00}; // 黄色
                    else if (side_s_color == 2'b10) {paint_r, paint_g, paint_b} = {3'b111, 3'b000, 2'b00}; // 红色
                end else begin // 右半部分: 支路左转
                    if (side_l_color == 2'b00)      {paint_r, paint_g, paint_b} = {3'b000, 3'b111, 2'b00}; // 绿色
                    else if (side_l_color == 2'b01) {paint_r, paint_g, paint_b} = {3'b111, 3'b111, 2'b00}; // 黄色
                    else if (side_l_color == 2'b10) {paint_r, paint_g, paint_b} = {3'b111, 3'b000, 2'b00}; // 红色
                end
            end
        end
    end
    
    // --- 视频信号输出 (不变) ---
    assign video_red   = de ? paint_r : 3'b000;
    assign video_green = de ? paint_g : 3'b000;
    assign video_blue  = de ? paint_b : 2'b00;
    assign video_hsync = hsync;
    assign video_vsync = vsync;
    assign video_clk   = clk;
    assign video_de    = de;

endmodule