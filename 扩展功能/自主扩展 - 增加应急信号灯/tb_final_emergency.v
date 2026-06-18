/*
 * =======================================================================
 * == Final Testbench - Extreme Speed Version (Logic second ≈ 10ns)   ==
 * == 最终版Testbench - 极限加速版 (1个逻辑秒 ≈ 8ns)                  ==
 * =======================================================================
 *
 * 【重要】使用本文件前，必须将 freq_divider.v 中的 MAX_COUNT 参数修改为 1。
 * 本文件【不包含 defparam】，以确保源文件中的修改生效。
 *
 * Vivado波形图观察指南:
 * 1. 运行仿真后，需要【手动放大】波形图才能看清时钟跳变细节。
 * 2. 在 uut -> u_traffic_final 内部观察以下信号:
 *    - main_emergency_req, side_emergency_req, main_granted, side_granted
 *    - emergency_clearing, prev_in_emergency, current_state, countdown_reg
 * 3. 将 countdown_reg 右键 -> Radix -> Unsigned Decimal。
 *
 * 测试流程: 完整覆盖常规循环和紧急模式。
 */
`default_nettype none
`timescale 1ns / 1ps

module tb_final_10ns_speed;

    // --- Testbench 内部信号 ---
    reg clk_50M; // 仿真中实际为 250MHz
    reg reset_n_btn;
    reg [2:0] main_emergency_btns;
    reg [2:0] side_emergency_btns;
    reg AS1, AS2, BS1, BS2;

    // --- 实例化待测模块 (DUT) ---
    top_final uut (
        .clk_50M(clk_50M),
        .reset_n_btn(reset_n_btn),
        .main_emergency_btns(main_emergency_btns),
        .side_emergency_btns(side_emergency_btns),
        .AS1(AS1), .AS2(AS2),
        .BS1(BS1), .BS2(BS2)
    );

    // --- 时钟生成 (超快速: 周期 4ns) ---
    initial begin
        clk_50M = 0;
        forever #2 clk_50M = ~clk_50M; // clk 周期为 4ns
    end
    
    // --- 仿真时间定义 ---
    // 1个逻辑秒 = MAX_COUNT * 2 * clk_period = 1 * 2 * 4ns = 8ns
    localparam integer T_1S = 8; // 1个逻辑秒等于 8ns 仿真时间

    // --- 测试激励序列 ---
    initial begin
        // --- 1. 系统启动并进入常规循环 ---
        main_emergency_btns = 3'b000;
        side_emergency_btns = 3'b000;
        reset_n_btn = 1'b0;
        #(100); // 复位100ns
        reset_n_btn = 1'b1;
        
        // 运行35个逻辑秒，让系统进入主路左转绿灯(S2)状态
        #(15 * T_1S); // 35 * 8ns = 280ns

        // --- 2. 触发主路紧急请求 ---
        main_emergency_btns[0] = 1'b1;
        // 保持10个逻辑秒，观察冻结
        #(10 * T_1S); // 10 * 8ns = 80ns

        // --- 3. 触发支路请求 (测试仲裁) ---
        side_emergency_btns[0] = 1'b1;
        // 保持5个逻辑秒，观察仲裁
        #(20 * T_1S); // 5 * 8ns = 40ns
        
        // --- 4. 取消主路，支路接管 ---
        main_emergency_btns[0] = 1'b0;
        // 等待清场(3s) + 绿灯(5s) = 8个逻辑秒
        #(8 * T_1S); // 8 * 8ns = 64ns
        
        // --- 5. 取消所有，恢复常规 ---
        side_emergency_btns[0] = 1'b0;
        // 运行一个完整的常规周期(75s)以观察恢复情况
        #(80 * T_1S); // 80 * 8ns = 640ns

        // --- 结束仿真 ---
        // 总时间: 100 + 280 + 80 + 40 + 64 + 640 = 1204ns
        $finish;
    end

endmodule