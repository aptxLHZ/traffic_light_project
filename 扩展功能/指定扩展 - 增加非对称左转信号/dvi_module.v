/*
 * 模块名: dvi_module
 * 描述: 【带颜色控制版】DVI/VGA核心驱动模块。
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

    // 【新增】颜色控制输入
    input wire main_r_on, main_y_on, main_g_on, // 主路 红、黄、绿灯是否点亮
    input wire side_r_on, side_y_on, side_g_on,  // 支路 红、黄、绿灯是否点亮
    
    // 【新增】扩展的颜色状态输入 (4组，每组2位)
    input wire [1:0] main_s_color,
    input wire [1:0] main_l_color,
    input wire [1:0] side_s_color,
    input wire [1:0] side_l_color
);

    // ... (内部信号定义不变) ...
    wire [9:0] sx, sy;
    wire hsync, vsync, de;
    wire [3:0] char_col_index;
    wire [1:0] char_row_index;
    wire [7:0] current_ascii;
    wire [7:0] font_data;
    wire [2:0] pixel_in_char_x;
    wire [3:0] pixel_in_char_y;
    wire       draw_pixel;
    
    // 【修改】颜色信号改为 reg 类型，以便在 always 块中赋值
    reg [2:0] paint_r, paint_g;
    reg [1:0] paint_b;
     // 【修正】将变量声明移到 always 块的外部
    reg [1:0] current_color_code;
    
    // --- 模块例化 (不变) ---
    simple_480p u_simple_480p (
        .clk_pix(clk), .rst_pix(reset_pix),
        .sx(sx), .sy(sy), .hsync(hsync), .vsync(vsync), .de(de)
    );
    ascii_rom_async u_ascii_rom (
        .addr({current_ascii[6:0], pixel_in_char_y}),
        .data(font_data)
    );
    
    // ... (坐标和ASCII选择逻辑不变) ...
    assign char_col_index = sx / 64; 
    assign char_row_index = sy / 64;
    assign current_ascii = (char_row_index == 2'd0) ? line_0_ascii[79 - (char_col_index * 8) -: 8] :
                         (char_row_index == 2'd1) ? line_1_ascii[79 - (char_col_index * 8) -: 8] :
                         8'h20;
    assign pixel_in_char_x = (sx % 64) / 8;
    assign pixel_in_char_y = (sy % 64) / 4;
    assign draw_pixel = font_data[7 - pixel_in_char_x];

//    // --- 【核心修改】生成像素颜色 ---
//    always @(*) begin
//        // 默认颜色：深灰色背景
//        paint_r = 3'b010;
//        paint_g = 3'b010;
//        paint_b = 2'b01;
        
//        if (draw_pixel) begin // 只在需要绘制数字的地方判断颜色
//            if (char_row_index == 2'd0) begin // 第一行：主干道
//                if (char_col_index < 4 && main_r_on) begin // 红灯区域且红灯亮
//                    {paint_r, paint_g, paint_b} = {3'b111, 3'b000, 2'b00}; // 红色
//                end else if (char_col_index >= 4 && char_col_index < 8 && main_y_on) begin // 黄灯区域且黄灯亮
//                    {paint_r, paint_g, paint_b} = {3'b111, 3'b111, 2'b00}; // 黄色
//                end else if (char_col_index >= 8 && main_g_on) begin // 绿灯区域且绿灯亮
//                    {paint_r, paint_g, paint_b} = {3'b000, 3'b111, 2'b00}; // 绿色
//                end else begin
//                    {paint_r, paint_g, paint_b} = {3'b111, 3'b111, 2'b11}; // 默认白色
//                end
//            end else if (char_row_index == 2'd1) begin // 第二行：支路
//                if (char_col_index < 4 && side_r_on) begin // 红灯区域且红灯亮
//                    {paint_r, paint_g, paint_b} = {3'b111, 3'b000, 2'b00}; // 红色
//                end else if (char_col_index >= 4 && char_col_index < 8 && side_y_on) begin // 黄灯区域且黄灯亮
//                    {paint_r, paint_g, paint_b} = {3'b111, 3'b111, 2'b00}; // 黄色
//                end else if (char_col_index >= 8 && side_g_on) begin // 绿灯区域且绿灯亮
//                    {paint_r, paint_g, paint_b} = {3'b000, 3'b111, 2'b00}; // 绿色
//                end else begin
//                    {paint_r, paint_g, paint_b} = {3'b111, 3'b111, 2'b11}; // 默认白色
//                end
//            end else begin
//                {paint_r, paint_g, paint_b} = {3'b111, 3'b111, 2'b11}; // 默认白色
//            end
//        end
//    end
    
    
    // --- 核心修改：生成像素颜色 ---
    always @(*) begin
        // 默认颜色：深灰色背景
        {paint_r, paint_g, paint_b} = {3'b010, 3'b010, 2'b01};
        
        if (draw_pixel) begin
            // 变量已经移到外部，这里直接使用
            
            // 根据像素位置，选择对应的颜色状态码
            if (char_row_index == 2'd0) begin
                if (char_col_index < 5) current_color_code = main_s_color;
                else                    current_color_code = main_l_color;
            end else if (char_row_index == 2'd1) begin
                if (char_col_index < 5) current_color_code = side_s_color;
                else                    current_color_code = side_l_color;
            end else begin
                current_color_code = 2'b11; // 默认白色
            end
            
            // 根据颜色状态码，设置RGB值
            case (current_color_code)
                2'b00: {paint_r, paint_g, paint_b} = {3'b000, 3'b111, 2'b00}; // 绿色
                2'b01: {paint_r, paint_g, paint_b} = {3'b111, 3'b111, 2'b00}; // 黄色
                2'b10: {paint_r, paint_g, paint_b} = {3'b111, 3'b000, 2'b00}; // 红色
                default: {paint_r, paint_g, paint_b} = {3'b111, 3'b111, 2'b11}; // 白色
            endcase
        end
    end
    
    assign video_red   = de ? paint_r : 3'b000;
    
    // 在消隐区输出黑色
    assign video_red   = de ? paint_r : 3'b000;
    assign video_green = de ? paint_g : 3'b000;
    assign video_blue  = de ? paint_b : 2'b00;

    assign video_hsync = hsync;
    assign video_vsync = vsync;
    assign video_clk   = clk;
    assign video_de    = de;

endmodule