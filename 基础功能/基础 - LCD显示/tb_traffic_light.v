/*
 * Testbench - 针对【基础版+LCD】的极限加速版 (总仿真时间 < 1000ns)
 *
 * 【重要】使用本文件前，必须将 freq_divider.v 中的 MAX_COUNT 参数修改为 1。
 *
 * Vivado波形图设置提示:
 * 1. 运行仿真后，需要【手动放大】波形图才能看清时钟跳变细节。
 * 2. 观察顶层信号 `main_road_time` 和 `side_road_time`。
 * 3. 将它们右键 -> Radix -> Unsigned Decimal。
 *
 * 测试流程: 完整覆盖所有智能模式，并在1000ns内结束。
 */
`default_nettype none
`timescale 1ns / 1ps

module tb_base_lcd_1000ns;

    // --- Testbench 内部信号 ---
    reg clk_50M; // 仿真中实际为 500MHz
    reg reset_n_btn;
    reg AS1, AS2, BS1, BS2;

    // --- 实例化待测模块 (DUT) ---
    traffic_light_controller_top uut (
        .clk_50M(clk_50M),
        .reset_n_btn(reset_n_btn),
        .AS1(AS1), .AS2(AS2),
        .BS1(BS1), .BS2(BS2)
        // 所有输出端口在Testbench中悬空即可，我们通过波形图观察
    );

    // --- 时钟生成 (超快速: 周期 2ns) ---
    initial begin
        clk_50M = 0;
        forever #1 clk_50M = ~clk_50M; // clk 周期为 2ns
    end
    
    // --- 仿真时间定义 ---
    // 1个逻辑秒 = MAX_COUNT * 2 * clk_period = 1 * 2 * 2ns = 4ns
    localparam integer T_1S = 4; // 1个逻辑秒等于 4ns 仿真时间

    // --- 测试激励序列 (总时长约 700 ns) ---
    initial begin
        // --- 场景 1: 启动与空闲 (持续 5 * 4ns = 20ns) ---
        // 时间: 0 ns
        {AS1, AS2, BS1, BS2} = 4'b0000;
        reset_n_btn = 1'b0;
        #(100); // 复位100ns
        reset_n_btn = 1'b1;
        #(5 * T_1S);
        
        // --- 场景 2: 单向锁定 (持续 5 * 4ns = 20ns) ---
        // 时间: 120 ns
        AS1 = 1'b1;
        #(5 * T_1S);
        
        // --- 场景 3: 响应支路 (持续 10 * 4ns = 40ns) ---
        // 时间: 140 ns
        AS1 = 1'b0;
        BS1 = 1'b1;
        #(10 * T_1S);
        
        // --- 场景 4: 双向循环 (持续 60 * 4ns = 240ns) ---
        // 时间: 180 ns
        AS1 = 1'b1;
        #(60 * T_1S); // 运行一个完整的基础周期
        
        // --- 场景 5: 回到单向锁定 (持续 10 * 4ns = 40ns) ---
        // 时间: 420 ns
        BS1 = 1'b0; // 支路车流消失
        #(10 * T_1S);
        
        // --- 场景 6: 安全回归空闲 (持续 35 * 4ns = 140ns) ---
        // 时间: 460 ns
        BS1 = 1'b1; // 重新进入双向
        #(30 * T_1S); // 等待系统运行到支路绿灯(S2)附近
        {AS1, AS2, BS1, BS2} = 4'b0000; // 所有车流消失
        #(5 * T_1S); // 等待清场+稳定

        // --- 结束仿真 ---
        // 总时间: 100 + 20 + 20 + 40 + 240 + 40 + 120 + 20 = 600ns < 1000ns
        #(100); // 额外等待，确保总时间远小于1000ns
        $finish;
    end

endmodule