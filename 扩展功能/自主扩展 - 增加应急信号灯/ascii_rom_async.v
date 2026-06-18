/*
 * Ä£¿éÃû: ascii_rom_async
 * ÃèÊö: Òì²½8x16 ASCII×Ö¿âROM£¬°üº¬Êı×Ö0-9ºÍÃ°ºÅ¡£
 */
`default_nettype none

module ascii_rom_async (
    input  wire  [10:0] addr,
    output reg   [7:0] data
);

    // addr[10:4] is ASCII code, addr[3:0] is row
    
    // For a more flexible design, use $readmemh("font.mem", rom_array);
    
always @(*) begin
    case (addr)
        // code 0x30 ('0')
        11'h300: data = 8'h00; 11'h301: data = 8'h3C; 11'h302: data = 8'h42; 11'h303: data = 8'h42;
        11'h304: data = 8'h42; 11'h305: data = 8'h42; 11'h306: data = 8'h42; 11'h307: data = 8'h42;
        11'h308: data = 8'h42; 11'h309: data = 8'h42; 11'h30A: data = 8'h42; 11'h30B: data = 8'h42;
        11'h30C: data = 8'h3C; 11'h30D: data = 8'h00; 11'h30E: data = 8'h00; 11'h30F: data = 8'h00;
        // code 0x31 ('1')
        11'h310: data = 8'h00; 11'h311: data = 8'h18; 11'h312: data = 8'h28; 11'h313: data = 8'h18;
        11'h314: data = 8'h18; 11'h315: data = 8'h18; 11'h316: data = 8'h18; 11'h317: data = 8'h18;
        11'h318: data = 8'h18; 11'h319: data = 8'h18; 11'h31A: data = 8'h18; 11'h31B: data = 8'h18;
        11'h31C: data = 8'h3C; 11'h31D: data = 8'h00; 11'h31E: data = 8'h00; 11'h31F: data = 8'h00;
        // code 0x32 ('2')
        11'h320: data = 8'h00; 11'h321: data = 8'h3C; 11'h322: data = 8'h42; 11'h323: data = 8'h02;
        11'h324: data = 8'h04; 11'h325: data = 8'h08; 11'h326: data = 8'h10; 11'h327: data = 8'h20;
        11'h328: data = 8'h20; 11'h329: data = 8'h40; 11'h32A: data = 8'h42; 11'h32B: data = 8'h42;
        11'h32C: data = 8'h3E; 11'h32D: data = 8'h00; 11'h32E: data = 8'h00; 11'h32F: data = 8'h00;
        // code 0x33 ('3')
        11'h330: data = 8'h00; 11'h331: data = 8'h3C; 11'h332: data = 8'h42; 11'h333: data = 8'h02;
        11'h334: data = 8'h02; 11'h335: data = 8'h1C; 11'h336: data = 8'h02; 11'h337: data = 8'h02;
        11'h338: data = 8'h02; 11'h339: data = 8'h02; 11'h33A: data = 8'h42; 11'h33B: data = 8'h42;
        11'h33C: data = 8'h3C; 11'h33D: data = 8'h00; 11'h33E: data = 8'h00; 11'h33F: data = 8'h00;
        // code 0x34 ('4')
        11'h340: data = 8'h00; 11'h341: data = 8'h08; 11'h342: data = 8'h18; 11'h343: data = 8'h28;
        11'h344: data = 8'h48; 11'h345: data = 8'h44; 11'h346: data = 8'h42; 11'h347: data = 8'h7E;
        11'h348: data = 8'h02; 11'h349: data = 8'h02; 11'h34A: data = 8'h02; 11'h34B: data = 8'h02;
        11'h34C: data = 8'h02; 11'h34D: data = 8'h00; 11'h34E: data = 8'h00; 11'h34F: data = 8'h00;
        // code 0x35 ('5')
        11'h350: data = 8'h00; 11'h351: data = 8'h7E; 11'h352: data = 8'h40; 11'h353: data = 8'h40;
        11'h354: data = 8'h40; 11'h355: data = 8'h7C; 11'h356: data = 8'h02; 11'h357: data = 8'h02;
        11'h358: data = 8'h02; 11'h359: data = 8'h02; 11'h35A: data = 8'h42; 11'h35B: data = 8'h42;
        11'h35C: data = 8'h3C; 11'h35D: data = 8'h00; 11'h35E: data = 8'h00; 11'h35F: data = 8'h00;
        // code 0x36 ('6')
        11'h360: data = 8'h00; 11'h361: data = 8'h3C; 11'h362: data = 8'h42; 11'h363: data = 8'h40;
        11'h364: data = 8'h40; 11'h365: data = 8'h7C; 11'h366: data = 8'h42; 11'h367: data = 8'h42;
        11'h368: data = 8'h42; 11'h369: data = 8'h42; 11'h36A: data = 8'h42; 11'h36B: data = 8'h42;
        11'h36C: data = 8'h3C; 11'h36D: data = 8'h00; 11'h36E: data = 8'h00; 11'h36F: data = 8'h00;
        // code 0x37 ('7')
        11'h370: data = 8'h00; 11'h371: data = 8'h7E; 11'h372: data = 8'h02; 11'h373: data = 8'h04;
        11'h374: data = 8'h08; 11'h375: data = 8'h10; 11'h376: data = 8'h20; 11'h377: data = 8'h20;
        11'h378: data = 8'h20; 11'h379: data = 8'h20; 11'h37A: data = 8'h20; 11'h37B: data = 8'h20;
        11'h37C: data = 8'h20; 11'h37D: data = 8'h00; 11'h37E: data = 8'h00; 11'h37F: data = 8'h00;
        // code 0x38 ('8')
        11'h380: data = 8'h00; 11'h381: data = 8'h3C; 11'h382: data = 8'h42; 11'h383: data = 8'h42;
        11'h384: data = 8'h42; 11'h385: data = 8'h3C; 11'h386: data = 8'h42; 11'h387: data = 8'h42;
        11'h388: data = 8'h42; 11'h389: data = 8'h42; 11'h38A: data = 8'h42; 11'h38B: data = 8'h42;
        11'h38C: data = 8'h3C; 11'h38D: data = 8'h00; 11'h38E: data = 8'h00; 11'h38F: data = 8'h00;
        // code 0x39 ('9')
        11'h390: data = 8'h00; 11'h391: data = 8'h3C; 11'h392: data = 8'h42; 11'h393: data = 8'h42;
        11'h394: data = 8'h42; 11'h395: data = 8'h42; 11'h396: data = 8'h42; 11'h397: data = 8'h3E;
        11'h398: data = 8'h02; 11'h399: data = 8'h02; 11'h39A: data = 8'h02; 11'h39B: data = 8'h42;
        11'h39C: data = 8'h3C; 11'h39D: data = 8'h00; 11'h39E: data = 8'h00; 11'h39F: data = 8'h00;
        // code 0x20 (' ')
        11'h200: data = 8'h00; 11'h201: data = 8'h00; 11'h202: data = 8'h00; 11'h203: data = 8'h00;
        11'h204: data = 8'h00; 11'h205: data = 8'h00; 11'h206: data = 8'h00; 11'h207: data = 8'h00;
        11'h208: data = 8'h00; 11'h209: data = 8'h00; 11'h20A: data = 8'h00; 11'h20B: data = 8'h00;
        11'h20C: data = 8'h00; 11'h20D: data = 8'h00; 11'h20E: data = 8'h00; 11'h20F: data = 8'h00;
        default: data = 8'h00; // Default to blank for unknown characters
    endcase
end

endmodule