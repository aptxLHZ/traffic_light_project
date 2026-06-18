`timescale 1ns / 1ps

module tb_traffic_light;

    // --- Testbench内部信号 ---
    // 输入信号 (reg类型)
    reg clk;
    reg reset_n;
    reg AS1, AS2, BS1, BS2;

    // 输出信号 (wire类型)
    wire AG, AY, AR;
    wire BG, BY, BR;

    // --- 实例化待测模块 (DUT: Device Under Test) ---
    traffic_light_controller_sub uut (
        .clk     (clk),
        .reset_n (reset_n),
        .AS1     (AS1),
        .AS2     (AS2),
        .BS1     (BS1),
        .BS2     (BS2),
        .AG      (AG),
        .AY      (AY),
        .AR      (AR),
        .BG      (BG),
        .BY      (BY),
        .BR      (BR)
    );

    // --- 参数覆盖以加速仿真 ---
    // 将50MHz分频到1Hz的计数值从25,000,000改为25。
    // 这样，仿真中的1秒将对应50个时钟周期，而不是50,000,000个。
//    defparam uut.u_freq_divider.MAX_COUNT = 25;

//    // --- 时钟生成 ---
//    parameter CLK_PERIOD = 20; // 50MHz时钟周期为20ns
    initial begin
        clk = 0;
        forever #1 clk = ~clk;
    end

    // --- 仿真激励序列 ---
    initial begin
        // --- 1. 初始化和复位 ---
        reset_n = 1'b0; // 进入复位状态
        AS1 = 1'b0;
        AS2 = 1'b0;
        BS1 = 1'b0;
        BS2 = 1'b0;
        #10; // 保持复位100ns
        reset_n = 1'b1; // 释放复位
       
        // 由于分频器的存在，等待一段时间让1Hz时钟稳定
        #20;

        // --- 2. 场景：主路有车，支路无车 (默认情况) ---
        $display("【场景1】 主路有车，支路无车。应保持主路绿灯。@ T=%0t ns", $time);
        AS1 = 1'b1;
        // 等待35秒的逻辑时间（仿真时间会短很多）
        // 1秒逻辑时间 = 50ns * 1 = 50ns (因为我们加速了分频)
        // 35秒逻辑时间 = 35 * 50ns = 1750ns
        #10;

        // --- 3. 场景：支路来车，等待主路27秒计时结束 ---
        $display("【场景2】 支路来车，主路绿灯计时未到。应等待。@ T=%0t ns", $time);
        BS1 = 1'b1;
        // 此时主路绿灯计时器已经在运行。我们会观察到它计时结束后切换
        // 等待一个完整周期 (主路绿->黄->支路绿->黄->主路绿)
        // 周期 = (27s+3s) + (27s+3s) = 60s
        // 60s * 50ns/s = 3000ns
        #1000;

        // --- 4. 场景：主路无车，支路来车 (应立即切换) ---
        $display("【场景3】 主路无车，支路来车。应立即从主路绿灯切换到黄灯。@ T=%0t ns", $time);
        AS1 = 1'b0; // 模拟主路车辆走完
        BS1 = 1'b1; // 支路有车
        // 状态应立即变为 S1 (主黄支红)
        // 等待3秒黄灯 + 5秒观察
        // 8s * 50ns/s = 400ns
        #10;

        // --- 5. 场景：双向均无车 ---
        $display("【场景4】 双向均无车。应恢复到默认主路绿灯。@ T=%0t ns", $time);
        AS1 = 1'b0;
        BS1 = 1'b0;
        // 系统应该会完成当前的循环，然后回到并保持在 S0 状态
        // 等待一个周期
        #10;

        // --- 6. 测试中途复位 ---
        $display("【场景5】 测试中途复位。@ T=%0t ns", $time);
        AS1 = 1'b1;
        BS1 = 1'b1;
        #50; // 运行一段时间
        $display("  -> 触发复位! @ T=%0t ns", $time);
        reset_n = 1'b0;
        #100;
        reset_n = 1'b1;
        $display("  -> 复位结束，应回到主路绿灯状态。@ T=%0t ns", $time);

        // --- 结束仿真 ---

        $display("【仿真结束】 @ T=%0t ns", $time);
        $finish;
    end
    
    // --- (可选) 监视信号变化 ---
    initial begin
        // 使用 $monitor 可以在信号变化时自动打印信息，便于调试
        $monitor("T=%0t ns | Reset_n=%b | Sensors(AS,BS)=%b,%b | Lights(Main:AG,AY,AR)=%b%b%b (Side:BG,BY,BR)=%b%b%b",
                 $time, reset_n, uut.AS, uut.BS, AG, AY, AR, BG, BY, BR);
    end

endmodule