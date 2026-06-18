// 文件: timer_n.v (修改版)
module timer_n #(
    parameter MAX_COUNT = 27
) (
    input wire clk_1hz,
    input wire reset_n,
    input wire enable,
    output wire timeout,
    output wire [$clog2(MAX_COUNT):0] count_out // <--- 新增输出端口
);
    // ... (原有逻辑不变)
    reg [$clog2(MAX_COUNT):0] counter;
    reg counting_done; // 一个标志位，表示计时是否已完成
    // ...
    always @(posedge clk_1hz or negedge reset_n) begin
        if (!reset_n) begin
            // 全局复位，清零所有状态
            counter <= 0;
            counting_done <= 1'b0;
        end else if (!enable) begin
            // 当定时器不被使能时（例如在S0->S1转换后），
            // 清零计数器和完成标志，为下一次计时做准备。
            counter <= 0;
            counting_done <= 1'b0;
        end else if (!counting_done) begin
            // 当定时器被使能，且尚未计时完成时
            if (counter == MAX_COUNT - 1) begin
                counting_done <= 1'b1; // 计时完成，设置标志位
            end else begin
                counter <= counter + 1; // 继续计数
            end
        end
    end
    assign timeout = counting_done && enable;
    assign count_out = counter; // <--- 将内部计数值赋给输出端口
endmodule