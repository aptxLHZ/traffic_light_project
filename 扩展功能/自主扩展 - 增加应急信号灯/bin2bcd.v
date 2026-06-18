/*
 * 模块名: bin2bcd
 * 描述: 将5位二进制数转换为两位BCD码 (十位和个位)。
 *       (Verilog-2001兼容版本)
 */
`default_nettype none

module bin2bcd(
    input wire [4:0] bin,    // 5位二进制输入 (0-31)
    output reg [7:0] bcd     // 8位BCD输出, [7:4]为十位, [3:0]为个位
);

    integer i;
    
    // 【修正】将变量声明移到 always 块外部
    reg [3:0] temp_tens;
    reg [3:0] temp_ones;
    reg [4:0] temp_bin;

    always @(*) begin
        // 初始化变量
        temp_tens = 4'd0;
        temp_ones = 4'd0;
        temp_bin = bin;

        for (i = 0; i < 5; i = i + 1) begin
            // 移位前检查是否需要加3
            if (temp_tens >= 5) begin
                temp_tens = temp_tens + 3;
            end
            if (temp_ones >= 5) begin
                temp_ones = temp_ones + 3;
            end
            
            // 移位
            temp_tens = {temp_tens[2:0], temp_ones[3]};
            temp_ones = {temp_ones[2:0], temp_bin[4]};
            temp_bin = temp_bin << 1;
        end
        bcd = {temp_tens, temp_ones};
    end

endmodule