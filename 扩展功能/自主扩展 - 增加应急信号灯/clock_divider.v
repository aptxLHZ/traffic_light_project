/*
 * 模块名: clock_divider
 * 描述: 简单的二分频器。
 */
`default_nettype none

module clock_divider(
    input wire clk,
    input wire rst,     // 高电平有效复位
    output reg clk_div
);

    always @(posedge clk) begin
        if (rst) begin
            clk_div <= 1'b0;
        end else begin
            clk_div <= ~clk_div;
        end
    end
    
endmodule