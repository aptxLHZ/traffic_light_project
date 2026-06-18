/*
 * Testbench - 针对【带左转灯的扩展版】的极限加速版 (总仿真时间 < 2000ns)
 *
 * 【重要】使用本文件前，必须将 freq_divider.v 中的 MAX_COUNT 参数修改为 1。
 *
 * Vivado波形图观察指南:
 * 1. 运行仿真后，需要【手动放大】波形图才能看清时钟跳变细节。
 * 2. 在 uut -> u_traffic_extended 内部观察以下信号:
 *    - current_state (观察8个状态的跳转)
 *    - countdown_reg (观察统一倒计时器的变化)
 *    - 所有以 `_reg` 结尾的灯光信号 (观察灯光状态)
 * 3. 将 countdown_reg 右键 -> Radix -> Unsigned Decimal。
 *
 * 测试流程: 完整覆盖所有8个状态的固定循环。
 */
`default_nettype none
`timescale 1ns / 1ps

module tb_extended_2000ns;

    // --- Testbench 内部信号 ---
    reg clk_50M; // 仿真中实际为 500MHz
    reg reset_n_btn;
    // 传感器输入 (在固定循环逻辑中未使用，设为0即可)
    reg AS1, AS2, BS1, BS2;

    // --- 实例化待测模块 (DUT) ---
    top_extended uut (
        .clk_50M(clk_50M),
        .reset_n_btn(reset_n_btn),
        .AS1(AS1), .AS2(AS2),
        .BS1(BS1), .BS2(BS2)
        // 所有输出端口在Testbench中悬空即可，我们通过波形图深入内部观察
    );

    // --- 时钟生成 (超快速: 周期 2ns) ---
    initial begin
        clk_50M = 0;
        forever #1 clk_50M = ~clk_50M; // clk 周期为 2ns
    end
    
    // --- 仿真时间定义 ---
    // 1个逻辑秒 = MAX_COUNT * 2 * clk_period = 1 * 2 * 2ns = 4ns
    localparam integer T_1S = 4; // 1个逻辑秒等于 4ns 仿真时间

    // --- 测试激励序列 ---
    initial begin
        // --- 1. 启动并进入固定循环 ---
        // 时间: 0 ns
        {AS1, AS2, BS1, BS2} = 4'b0000;
        reset_n_btn = 1'b0;
        #(100); // 复位100ns
        reset_n_btn = 1'b1;
        
        // --- 2. 运行一个完整的周期 ---
        // 总周期: 45s (主路) + 30s (支路) = 75s
        // 仿真时长: 75 * T_1S = 75 * 4ns = 300ns
        // 我们运行80个逻辑秒，以确保完整记录
        #(80 * T_1S); // 80 * 4ns = 320ns

        // --- 结束仿真 ---
        // 总时间: 100ns (复位) + 320ns (运行) = 420ns
        // 420ns 远小于 2000ns 的要求
        #(200); // 额外等待一段时间
        $finish;
    end

endmodule