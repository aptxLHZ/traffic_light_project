/*
 * 模块名: freq_divider
 * 描述: 通用分频器, 将输入时钟分频产生一个较慢的输出时钟。
 *       对于50MHz输入时钟，要得到1Hz输出，计数器需要在0到24,999,999之间循环。
 */
module freq_divider #(
    parameter MAX_COUNT = 25'd25_000_000 // 50MHz / 2 = 25,000,000
) (
    input  wire clk_in,
    input  wire reset_n,
    output reg  clk_out
);

    reg [24:0] counter; // 计数器位宽需要能容纳 MAX_COUNT

    always @(posedge clk_in or negedge reset_n) begin
        if (!reset_n) begin
            counter <= 25'd0;
            clk_out <= 1'b0;
        end else if (counter == MAX_COUNT - 1) begin
            counter <= 25'd0;
            clk_out <= ~clk_out; // 计数到最大值时，翻转输出时钟
        end else begin
            counter <= counter + 1;
        end
    end

endmodule