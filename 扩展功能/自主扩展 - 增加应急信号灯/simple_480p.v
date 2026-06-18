/*
 * 模块名: simple_480p
 * 描述: 生成640x480@60Hz的VGA时序信号。(Verilog-2001兼容版本)
 */
`default_nettype none

module simple_480p (
    input  wire       clk_pix,  // 像素时钟 (~25.175MHz)
    input  wire       rst_pix,  // 同步复位
    output reg  [9:0] sx,       // 水平屏幕坐标 (0-799)
    output reg  [9:0] sy,       // 垂直屏幕坐标 (0-524)
    output wire       hsync,    // 水平同步
    output wire       vsync,    // 垂直同步
    output wire       de        // 数据使能 (有效显示区为高)
);
    // 水平时序参数 (单位: 像素时钟周期)
    localparam H_DISPLAY = 640; // 可见区域
    localparam H_FP      = 16;  // 前沿 (Front Porch)
    localparam H_SYNC    = 96;  // 同步脉冲
    localparam H_BP      = 48;  // 后沿 (Back Porch)
    localparam H_TOTAL   = H_DISPLAY + H_FP + H_SYNC + H_BP; // 800

    // 垂直时序参数 (单位: 行)
    localparam V_DISPLAY = 480; // 可见区域
    localparam V_FP      = 10;  // 前沿
    localparam V_SYNC    = 2;   // 同步脉冲
    localparam V_BP      = 33;  // 后沿
    localparam V_TOTAL   = V_DISPLAY + V_FP + V_SYNC + V_BP; // 525

    // 水平和垂直计数器
    // sx 和 sy 在 always 块中赋值，所以必须是 reg 类型
    initial begin
        sx = 0;
        sy = 0;
    end
    
    always @(posedge clk_pix) begin
        if (rst_pix) begin
            sx <= 0;
            sy <= 0;
        end else begin
            if (sx == H_TOTAL - 1) begin
                sx <= 0;
                if (sy == V_TOTAL - 1) begin
                    sy <= 0;
                end else begin
                    sy <= sy + 1;
                end
            end else begin
                sx <= sx + 1;
            end
        end
    end

    // 根据计数器生成同步信号
    // hsync, vsync, de 用 assign 赋值，所以可以是 wire 类型
    assign hsync = ~((sx >= H_DISPLAY + H_FP) && (sx < H_DISPLAY + H_FP + H_SYNC));
    assign vsync = ~((sy >= V_DISPLAY + V_FP) && (sy < V_DISPLAY + V_FP + V_SYNC));
    assign de    = (sx < H_DISPLAY) && (sy < V_DISPLAY);

endmodule