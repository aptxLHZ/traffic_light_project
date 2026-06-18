/*
 * 模块名: timer_n
 * 描述: 一个更健壮的 N 秒计时器。
 *       当 enable 为高时，定时器开始或继续计时。
 *       当 enable 为低时，定时器暂停，保持当前计数值。
 *       只有在全局复位时，计数器才会被清零。
 */
module timer_n #(
    parameter MAX_COUNT = 27 // 默认值为27
) (
    input wire clk_1hz,
    input wire reset_n,
    input wire enable,     // 计数使能/启动信号
    output wire timeout    // 定时到达信号
);

    reg [$clog2(MAX_COUNT):0] counter; //智能计算位数 MAX_COUNT=27  -> 5   MAX_COUNT=15 -> 4
    reg counting_done; // 一个标志位，表示计时是否已完成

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

    // 当计时完成标志位为高，并且使能信号依然有效时，输出timeout
    assign timeout = counting_done && enable;

endmodule