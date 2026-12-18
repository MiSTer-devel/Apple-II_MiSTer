/* verilator lint_off DECLFILENAME */
/* verilator lint_off UNUSEDSIGNAL */
// Silicon Systems SSI-263P / SSI-263AP Phoneme Speech Synthesizer
// Reference: Silicon Systems SSI-263A datasheet; Votrax SC-01A datasheet &
// Sweet Micro Systems Mockingboard Sound/Speech I schematic.

module ssi263_rom (
    input  wire       clk,
    input  wire [8:0] addr_a,
    output reg  [7:0] data_a,
    input  wire [8:0] addr_b,
    output reg  [7:0] data_b
);
    function [7:0] phoneme_rom(input [8:0] a);
        begin
            case (a)
                9'h000: phoneme_rom = 8'h70;
                9'h001: phoneme_rom = 8'h90;
                9'h002: phoneme_rom = 8'h0A;
                9'h003: phoneme_rom = 8'hC0;
                9'h008: phoneme_rom = 8'h20;
                9'h009: phoneme_rom = 8'hE1;
                9'h00A: phoneme_rom = 8'h0E;
                9'h00B: phoneme_rom = 8'hE0;
                9'h00D: phoneme_rom = 8'hC0;
                9'h010: phoneme_rom = 8'h50;
                9'h011: phoneme_rom = 8'hE1;
                9'h012: phoneme_rom = 8'h0E;
                9'h013: phoneme_rom = 8'hD0;
                9'h015: phoneme_rom = 8'hA0;
                9'h018: phoneme_rom = 8'h10;
                9'h019: phoneme_rom = 8'hD1;
                9'h01A: phoneme_rom = 8'h0E;
                9'h01B: phoneme_rom = 8'hE0;
                9'h01D: phoneme_rom = 8'hB0;
                9'h020: phoneme_rom = 8'h20;
                9'h021: phoneme_rom = 8'hC1;
                9'h022: phoneme_rom = 8'h0E;
                9'h023: phoneme_rom = 8'hB0;
                9'h025: phoneme_rom = 8'h60;
                9'h028: phoneme_rom = 8'h30;
                9'h029: phoneme_rom = 8'hE1;
                9'h02A: phoneme_rom = 8'h0E;
                9'h02B: phoneme_rom = 8'hE0;
                9'h02D: phoneme_rom = 8'hC0;
                9'h030: phoneme_rom = 8'h10;
                9'h031: phoneme_rom = 8'hF1;
                9'h032: phoneme_rom = 8'h0E;
                9'h033: phoneme_rom = 8'hF0;
                9'h035: phoneme_rom = 8'h90;
                9'h038: phoneme_rom = 8'h50;
                9'h039: phoneme_rom = 8'hA1;
                9'h03A: phoneme_rom = 8'h0E;
                9'h03B: phoneme_rom = 8'hC0;
                9'h03D: phoneme_rom = 8'h80;
                9'h040: phoneme_rom = 8'h60;
                9'h041: phoneme_rom = 8'hB1;
                9'h042: phoneme_rom = 8'h0E;
                9'h043: phoneme_rom = 8'hB0;
                9'h045: phoneme_rom = 8'h80;
                9'h048: phoneme_rom = 8'h60;
                9'h049: phoneme_rom = 8'h91;
                9'h04A: phoneme_rom = 8'h0E;
                9'h04B: phoneme_rom = 8'hA0;
                9'h04D: phoneme_rom = 8'h80;
                9'h050: phoneme_rom = 8'h90;
                9'h051: phoneme_rom = 8'h81;
                9'h052: phoneme_rom = 8'h0E;
                9'h053: phoneme_rom = 8'hB0;
                9'h055: phoneme_rom = 8'h80;
                9'h058: phoneme_rom = 8'hA0;
                9'h059: phoneme_rom = 8'h91;
                9'h05A: phoneme_rom = 8'h0E;
                9'h05B: phoneme_rom = 8'hB0;
                9'h05D: phoneme_rom = 8'h80;
                9'h060: phoneme_rom = 8'hD0;
                9'h061: phoneme_rom = 8'h91;
                9'h062: phoneme_rom = 8'h0E;
                9'h063: phoneme_rom = 8'hB0;
                9'h065: phoneme_rom = 8'h60;
                9'h068: phoneme_rom = 8'hF0;
                9'h069: phoneme_rom = 8'h71;
                9'h06A: phoneme_rom = 8'h0E;
                9'h06B: phoneme_rom = 8'hB0;
                9'h06D: phoneme_rom = 8'h60;
                9'h070: phoneme_rom = 8'hF0;
                9'h071: phoneme_rom = 8'h31;
                9'h072: phoneme_rom = 8'h0E;
                9'h073: phoneme_rom = 8'hB0;
                9'h075: phoneme_rom = 8'h60;
                9'h078: phoneme_rom = 8'hF0;
                9'h079: phoneme_rom = 8'h41;
                9'h07A: phoneme_rom = 8'h0E;
                9'h07B: phoneme_rom = 8'hB0;
                9'h07D: phoneme_rom = 8'h70;
                9'h080: phoneme_rom = 8'hD0;
                9'h081: phoneme_rom = 8'h21;
                9'h082: phoneme_rom = 8'h0E;
                9'h083: phoneme_rom = 8'hA0;
                9'h085: phoneme_rom = 8'h60;
                9'h088: phoneme_rom = 8'h70;
                9'h089: phoneme_rom = 8'h11;
                9'h08A: phoneme_rom = 8'h0E;
                9'h08B: phoneme_rom = 8'hB0;
                9'h08D: phoneme_rom = 8'h80;
                9'h090: phoneme_rom = 8'h50;
                9'h091: phoneme_rom = 8'h11;
                9'h092: phoneme_rom = 8'h0E;
                9'h093: phoneme_rom = 8'hB0;
                9'h095: phoneme_rom = 8'h90;
                9'h098: phoneme_rom = 8'h80;
                9'h099: phoneme_rom = 8'h21;
                9'h09A: phoneme_rom = 8'h0E;
                9'h09B: phoneme_rom = 8'hA0;
                9'h09D: phoneme_rom = 8'h80;
                9'h0A0: phoneme_rom = 8'h30;
                9'h0A1: phoneme_rom = 8'h61;
                9'h0A2: phoneme_rom = 8'h0E;
                9'h0A3: phoneme_rom = 8'hA0;
                9'h0A5: phoneme_rom = 8'hA0;
                9'h0A8: phoneme_rom = 8'h40;
                9'h0A9: phoneme_rom = 8'h41;
                9'h0AA: phoneme_rom = 8'h0E;
                9'h0AB: phoneme_rom = 8'hA0;
                9'h0AD: phoneme_rom = 8'h90;
                9'h0B0: phoneme_rom = 8'h30;
                9'h0B1: phoneme_rom = 8'h11;
                9'h0B2: phoneme_rom = 8'h0E;
                9'h0B3: phoneme_rom = 8'h80;
                9'h0B5: phoneme_rom = 8'hA0;
                9'h0B8: phoneme_rom = 8'h10;
                9'h0B9: phoneme_rom = 8'h01;
                9'h0BA: phoneme_rom = 8'h0E;
                9'h0BB: phoneme_rom = 8'h70;
                9'h0BD: phoneme_rom = 8'hA0;
                9'h0C0: phoneme_rom = 8'h80;
                9'h0C1: phoneme_rom = 8'h41;
                9'h0C2: phoneme_rom = 8'h0E;
                9'h0C3: phoneme_rom = 8'hB0;
                9'h0C5: phoneme_rom = 8'hA0;
                9'h0C8: phoneme_rom = 8'hA0;
                9'h0C9: phoneme_rom = 8'h31;
                9'h0CA: phoneme_rom = 8'h0E;
                9'h0CB: phoneme_rom = 8'hB0;
                9'h0CD: phoneme_rom = 8'h80;
                9'h0D0: phoneme_rom = 8'hC0;
                9'h0D1: phoneme_rom = 8'h31;
                9'h0D2: phoneme_rom = 8'h0E;
                9'h0D3: phoneme_rom = 8'hB0;
                9'h0D5: phoneme_rom = 8'h60;
                9'h0D8: phoneme_rom = 8'hC0;
                9'h0D9: phoneme_rom = 8'h51;
                9'h0DA: phoneme_rom = 8'h0E;
                9'h0DB: phoneme_rom = 8'hB0;
                9'h0DD: phoneme_rom = 8'h70;
                9'h0E0: phoneme_rom = 8'h60;
                9'h0E1: phoneme_rom = 8'h41;
                9'h0E2: phoneme_rom = 8'h0E;
                9'h0E3: phoneme_rom = 8'h30;
                9'h0E5: phoneme_rom = 8'h80;
                9'h0E8: phoneme_rom = 8'h30;
                9'h0E9: phoneme_rom = 8'h11;
                9'h0EA: phoneme_rom = 8'h0E;
                9'h0EB: phoneme_rom = 8'h10;
                9'h0ED: phoneme_rom = 8'h80;
                9'h0F0: phoneme_rom = 8'h20;
                9'h0F1: phoneme_rom = 8'h31;
                9'h0F2: phoneme_rom = 8'h0E;
                9'h0F3: phoneme_rom = 8'h40;
                9'h0F5: phoneme_rom = 8'h80;
                9'h0F8: phoneme_rom = 8'h70;
                9'h0F9: phoneme_rom = 8'h61;
                9'h0FA: phoneme_rom = 8'h0E;
                9'h0FB: phoneme_rom = 8'h90;
                9'h0FD: phoneme_rom = 8'h60;
                9'h100: phoneme_rom = 8'h30;
                9'h101: phoneme_rom = 8'h31;
                9'h102: phoneme_rom = 8'h0E;
                9'h103: phoneme_rom = 8'hE0;
                9'h105: phoneme_rom = 8'h70;
                9'h108: phoneme_rom = 8'h10;
                9'h109: phoneme_rom = 8'h51;
                9'h10A: phoneme_rom = 8'h0E;
                9'h10B: phoneme_rom = 8'hF0;
                9'h10D: phoneme_rom = 8'hF0;
                9'h110: phoneme_rom = 8'h50;
                9'h111: phoneme_rom = 8'h11;
                9'h112: phoneme_rom = 8'h0E;
                9'h113: phoneme_rom = 8'hE0;
                9'h115: phoneme_rom = 8'h90;
                9'h118: phoneme_rom = 8'h30;
                9'h119: phoneme_rom = 8'h01;
                9'h11A: phoneme_rom = 8'h0E;
                9'h11B: phoneme_rom = 8'h90;
                9'h11D: phoneme_rom = 8'h80;
                9'h120: phoneme_rom = 8'h10;
                9'h121: phoneme_rom = 8'h31;
                9'h122: phoneme_rom = 8'h0C;
                9'h123: phoneme_rom = 8'hC0;
                9'h125: phoneme_rom = 8'h80;
                9'h128: phoneme_rom = 8'h10;
                9'h129: phoneme_rom = 8'h91;
                9'h12A: phoneme_rom = 8'h0C;
                9'h12B: phoneme_rom = 8'hE0;
                9'h12D: phoneme_rom = 8'h80;
                9'h130: phoneme_rom = 8'h30;
                9'h131: phoneme_rom = 8'hA1;
                9'h132: phoneme_rom = 8'h0E;
                9'h133: phoneme_rom = 8'h80;
                9'h135: phoneme_rom = 8'hA0;
                9'h138: phoneme_rom = 8'h41;
                9'h139: phoneme_rom = 8'h20;
                9'h13A: phoneme_rom = 8'h0C;
                9'h13B: phoneme_rom = 8'h80;
                9'h13E: phoneme_rom = 8'hF0;
                9'h140: phoneme_rom = 8'h41;
                9'h141: phoneme_rom = 8'h90;
                9'h142: phoneme_rom = 8'h04;
                9'h143: phoneme_rom = 8'hE0;
                9'h146: phoneme_rom = 8'hF0;
                9'h148: phoneme_rom = 8'h31;
                9'h149: phoneme_rom = 8'hA0;
                9'h14A: phoneme_rom = 8'h0C;
                9'h14B: phoneme_rom = 8'h80;
                9'h14E: phoneme_rom = 8'h40;
                9'h150: phoneme_rom = 8'h70;
                9'h151: phoneme_rom = 8'h91;
                9'h152: phoneme_rom = 8'h0A;
                9'h153: phoneme_rom = 8'hC0;
                9'h155: phoneme_rom = 8'h60;
                9'h158: phoneme_rom = 8'h70;
                9'h159: phoneme_rom = 8'h91;
                9'h15A: phoneme_rom = 8'h08;
                9'h15B: phoneme_rom = 8'hC0;
                9'h15D: phoneme_rom = 8'hF0;
                9'h160: phoneme_rom = 8'h71;
                9'h161: phoneme_rom = 8'h90;
                9'h162: phoneme_rom = 8'h0A;
                9'h163: phoneme_rom = 8'hC0;
                9'h166: phoneme_rom = 8'h80;
                9'h168: phoneme_rom = 8'h71;
                9'h169: phoneme_rom = 8'h90;
                9'h16A: phoneme_rom = 8'h08;
                9'h16B: phoneme_rom = 8'hC0;
                9'h16E: phoneme_rom = 8'h80;
                9'h170: phoneme_rom = 8'h70;
                9'h171: phoneme_rom = 8'h91;
                9'h172: phoneme_rom = 8'h3A;
                9'h173: phoneme_rom = 8'hC0;
                9'h175: phoneme_rom = 8'h40;
                9'h178: phoneme_rom = 8'h30;
                9'h179: phoneme_rom = 8'h20;
                9'h17A: phoneme_rom = 8'h06;
                9'h17B: phoneme_rom = 8'hD0;
                9'h17D: phoneme_rom = 8'h20;
                9'h17E: phoneme_rom = 8'hF0;
                9'h180: phoneme_rom = 8'h01;
                9'h181: phoneme_rom = 8'h70;
                9'h182: phoneme_rom = 8'h06;
                9'h183: phoneme_rom = 8'hC0;
                9'h186: phoneme_rom = 8'hF0;
                9'h188: phoneme_rom = 8'h20;
                9'h189: phoneme_rom = 8'hB0;
                9'h18A: phoneme_rom = 8'h0E;
                9'h18B: phoneme_rom = 8'hE0;
                9'h18D: phoneme_rom = 8'h20;
                9'h18E: phoneme_rom = 8'hF0;
                9'h190: phoneme_rom = 8'h21;
                9'h191: phoneme_rom = 8'hB0;
                9'h192: phoneme_rom = 8'h0E;
                9'h193: phoneme_rom = 8'hE0;
                9'h196: phoneme_rom = 8'h90;
                9'h198: phoneme_rom = 8'h20;
                9'h199: phoneme_rom = 8'h30;
                9'h19A: phoneme_rom = 8'h0E;
                9'h19B: phoneme_rom = 8'h90;
                9'h19D: phoneme_rom = 8'h60;
                9'h19E: phoneme_rom = 8'h80;
                9'h1A0: phoneme_rom = 8'h21;
                9'h1A1: phoneme_rom = 8'h30;
                9'h1A2: phoneme_rom = 8'h0E;
                9'h1A3: phoneme_rom = 8'h90;
                9'h1A6: phoneme_rom = 8'h80;
                9'h1A8: phoneme_rom = 8'h30;
                9'h1A9: phoneme_rom = 8'h70;
                9'h1AA: phoneme_rom = 8'h06;
                9'h1AB: phoneme_rom = 8'hE0;
                9'h1AD: phoneme_rom = 8'h20;
                9'h1AE: phoneme_rom = 8'h40;
                9'h1B0: phoneme_rom = 8'h51;
                9'h1B1: phoneme_rom = 8'h80;
                9'h1B2: phoneme_rom = 8'h06;
                9'h1B3: phoneme_rom = 8'hA0;
                9'h1B6: phoneme_rom = 8'h60;
                9'h1B9: phoneme_rom = 8'h31;
                9'h1BA: phoneme_rom = 8'h3E;
                9'h1BB: phoneme_rom = 8'h90;
                9'h1BD: phoneme_rom = 8'hF0;
                9'h1C1: phoneme_rom = 8'h81;
                9'h1C2: phoneme_rom = 8'h3E;
                9'h1C3: phoneme_rom = 8'hD0;
                9'h1C5: phoneme_rom = 8'hF0;
                9'h1C8: phoneme_rom = 8'h20;
                9'h1C9: phoneme_rom = 8'hC1;
                9'h1CA: phoneme_rom = 8'h3E;
                9'h1CB: phoneme_rom = 8'hE0;
                9'h1CD: phoneme_rom = 8'h80;
                9'h1D0: phoneme_rom = 8'h70;
                9'h1D1: phoneme_rom = 8'h91;
                9'h1D2: phoneme_rom = 8'h0E;
                9'h1D3: phoneme_rom = 8'hA0;
                9'h1D5: phoneme_rom = 8'h80;
                9'h1D8: phoneme_rom = 8'h20;
                9'h1D9: phoneme_rom = 8'h81;
                9'h1DA: phoneme_rom = 8'h0E;
                9'h1DB: phoneme_rom = 8'h90;
                9'h1DD: phoneme_rom = 8'h60;
                9'h1E0: phoneme_rom = 8'h10;
                9'h1E1: phoneme_rom = 8'h71;
                9'h1E2: phoneme_rom = 8'h0E;
                9'h1E3: phoneme_rom = 8'h90;
                9'h1E5: phoneme_rom = 8'hA0;
                9'h1E9: phoneme_rom = 8'h91;
                9'h1EA: phoneme_rom = 8'h0E;
                9'h1EB: phoneme_rom = 8'hA0;
                9'h1ED: phoneme_rom = 8'hA0;
                9'h1F0: phoneme_rom = 8'h60;
                9'h1F1: phoneme_rom = 8'h71;
                9'h1F2: phoneme_rom = 8'h0E;
                9'h1F3: phoneme_rom = 8'hA0;
                9'h1F5: phoneme_rom = 8'h70;
                9'h1F8: phoneme_rom = 8'h10;
                9'h1F9: phoneme_rom = 8'h11;
                9'h1FA: phoneme_rom = 8'h0E;
                9'h1FB: phoneme_rom = 8'hE0;
                9'h1FD: phoneme_rom = 8'hF0;
                default: phoneme_rom = 8'h00;
            endcase
        end
    endfunction

    (* ramstyle = "M10K" *) reg [7:0] phoneme_mem [0:511];
    integer rom_init_i;
    initial begin
        for (rom_init_i = 0; rom_init_i < 512; rom_init_i = rom_init_i + 1)
            phoneme_mem[rom_init_i] = phoneme_rom(rom_init_i[8:0]);
    end

    always @(posedge clk) begin
        data_a <= phoneme_mem[addr_a];
        data_b <= phoneme_mem[addr_b];
    end

endmodule

module ssi263 #(
    parameter signed [7:0] OUTPUT_GAIN = 8'sd3,
    parameter [0:0]        SSI263_AP   = 1'b1,
    parameter [0:0]        ENABLE_SC01 = 1'b0
) (
    input  wire               clk,
    input  wire               reset,       // System warm /RESET
    input  wire               cold_reset,  // Power-on / cold reset
    input  wire               ph0_en,      // 1.022727 MHz PHI0 enable
    input  wire               bus_ce,      // CPU bus commit enable
    input  wire               wr_sel,      // Write chip select ($Cn40/$Cn20)
    input  wire        [2:0]  reg_addr,    // Register select addr[2:0]
    input  wire        [7:0]  din,         // CPU write data
    input  wire               sc01_wr_sel, // Votrax SC-01A VIA1 ORB (PCR=$B0) strobe
    input  wire        [7:0]  sc01_din,    // DDRB-pulled-up VIA1 Port B byte
    output wire        [8:0]  rom_addr,    // Synchronous phoneme ROM address
    input  wire        [7:0]  rom_data,    // Synchronous phoneme ROM readback
    output reg                d7,          // Status bit 7 (!A/!R, unmasked by DR=00)
    output wire               ar_n,        // Physical A/!R pin (active-low IRQ request)
    output reg                sc01_ar,     // Votrax SC-01A A/!R pin (idle 1, 0->1 on done)
    output reg                native_used, // Sticky flag: audible native SSI speech played
    output wire signed [15:0] audio_out    // Mono 16-bit signed PCM
);

    // 3-valued cold latch encoding: 2'b00 = ZERO, 2'b01 = ONE, 2'b10 = UNKNOWN
    localparam [1:0] L_ZERO = 2'b00;
    localparam [1:0] L_ONE  = 2'b01;
    localparam [1:0] L_UNK  = 2'b10;

    function [1:0] l_and(input [1:0] a, input [1:0] b);
        begin
            if (a == L_ZERO || b == L_ZERO)
                l_and = L_ZERO;
            else if (a == L_UNK || b == L_UNK)
                l_and = L_UNK;
            else
                l_and = L_ONE;
        end
    endfunction

    function [1:0] l_or(input [1:0] a, input [1:0] b);
        begin
            if (a == L_ONE || b == L_ONE)
                l_or = L_ONE;
            else if (a == L_UNK || b == L_UNK)
                l_or = L_UNK;
            else
                l_or = L_ZERO;
        end
    endfunction

    function [1:0] l_not(input [1:0] a);
        begin
            if (a == L_ZERO)
                l_not = L_ONE;
            else if (a == L_ONE)
                l_not = L_ZERO;
            else
                l_not = L_UNK;
        end
    endfunction

    function [1:0] l_load(input [1:0] old_v, input [1:0] en_v, input val_bit);
        reg [1:0] new_v;
        begin
            new_v = val_bit ? L_ONE : L_ZERO;
            if (en_v == L_ONE)
                l_load = new_v;
            else if (en_v == L_ZERO || old_v == new_v)
                l_load = old_v;
            else
                l_load = L_UNK;
        end
    endfunction

    function [5:0] votrax_to_ssi263(input [5:0] p);
        begin
            case (p)
                6'h00: votrax_to_ssi263 = 6'h02;
                6'h01: votrax_to_ssi263 = 6'h0A;
                6'h02: votrax_to_ssi263 = 6'h0B;
                6'h03: votrax_to_ssi263 = 6'h00;
                6'h04: votrax_to_ssi263 = 6'h28;
                6'h05: votrax_to_ssi263 = 6'h08;
                6'h06: votrax_to_ssi263 = 6'h08;
                6'h07: votrax_to_ssi263 = 6'h2F;
                6'h08: votrax_to_ssi263 = 6'h0E;
                6'h09: votrax_to_ssi263 = 6'h07;
                6'h0A: votrax_to_ssi263 = 6'h07;
                6'h0B: votrax_to_ssi263 = 6'h07;
                6'h0C: votrax_to_ssi263 = 6'h37;
                6'h0D: votrax_to_ssi263 = 6'h38;
                6'h0E: votrax_to_ssi263 = 6'h24;
                6'h0F: votrax_to_ssi263 = 6'h33;
                6'h10: votrax_to_ssi263 = 6'h32;
                6'h11: votrax_to_ssi263 = 6'h32;
                6'h12: votrax_to_ssi263 = 6'h2F;
                6'h13: votrax_to_ssi263 = 6'h10;
                6'h14: votrax_to_ssi263 = 6'h39;
                6'h15: votrax_to_ssi263 = 6'h0F;
                6'h16: votrax_to_ssi263 = 6'h13;
                6'h17: votrax_to_ssi263 = 6'h13;
                6'h18: votrax_to_ssi263 = 6'h20;
                6'h19: votrax_to_ssi263 = 6'h29;
                6'h1A: votrax_to_ssi263 = 6'h25;
                6'h1B: votrax_to_ssi263 = 6'h2C;
                6'h1C: votrax_to_ssi263 = 6'h26;
                6'h1D: votrax_to_ssi263 = 6'h34;
                6'h1E: votrax_to_ssi263 = 6'h25;
                6'h1F: votrax_to_ssi263 = 6'h30;
                6'h20: votrax_to_ssi263 = 6'h08;
                6'h21: votrax_to_ssi263 = 6'h09;
                6'h22: votrax_to_ssi263 = 6'h03;
                6'h23: votrax_to_ssi263 = 6'h1B;
                6'h24: votrax_to_ssi263 = 6'h0E;
                6'h25: votrax_to_ssi263 = 6'h27;
                6'h26: votrax_to_ssi263 = 6'h11;
                6'h27: votrax_to_ssi263 = 6'h07;
                6'h28: votrax_to_ssi263 = 6'h16;
                6'h29: votrax_to_ssi263 = 6'h05;
                6'h2A: votrax_to_ssi263 = 6'h28;
                6'h2B: votrax_to_ssi263 = 6'h1D;
                6'h2C: votrax_to_ssi263 = 6'h01;
                6'h2D: votrax_to_ssi263 = 6'h23;
                6'h2E: votrax_to_ssi263 = 6'h0C;
                6'h2F: votrax_to_ssi263 = 6'h0D;
                6'h30: votrax_to_ssi263 = 6'h10;
                6'h31: votrax_to_ssi263 = 6'h1A;
                6'h32: votrax_to_ssi263 = 6'h19;
                6'h33: votrax_to_ssi263 = 6'h18;
                6'h34: votrax_to_ssi263 = 6'h11;
                6'h35: votrax_to_ssi263 = 6'h11;
                6'h36: votrax_to_ssi263 = 6'h14;
                6'h37: votrax_to_ssi263 = 6'h14;
                6'h38: votrax_to_ssi263 = 6'h35;
                6'h39: votrax_to_ssi263 = 6'h36;
                6'h3A: votrax_to_ssi263 = 6'h1C;
                6'h3B: votrax_to_ssi263 = 6'h0A;
                6'h3C: votrax_to_ssi263 = 6'h01;
                6'h3D: votrax_to_ssi263 = 6'h10;
                default: votrax_to_ssi263 = 6'h00;
            endcase
        end
    endfunction

    // Host Registers & Response/Duration Interrupt Timing State
    reg [7:0]  r0; // DURPHON
    reg [7:0]  r1; // INFLECT
    reg [7:0]  r2; // RATEINF
    reg [7:0]  r3; // CTTRAMP (bit 7 = CTL)
    reg [7:0]  r4; // FILFREQ (mirrored at R4..R7)

    reg [1:0]  func_mode;
    reg        enable_ints;
    reg        resp_active;
    reg [3:0]  resp_phase;
    reg [3:0]  dur_phase;
    reg [14:0] resp_rem;
    reg [14:0] dur_rem;
    reg        prev_warm_reset;
    reg        sc01_active;

    assign ar_n = ~((!r3[7]) && enable_ints && d7);

    function [14:0] calc_resp_period(input [3:0] rate);
        reg [4:0] inv_rate;
        begin
            inv_rate = 5'd16 - {1'b0, rate};
            calc_resp_period = {2'b00, inv_rate, 8'd0};
        end
    endfunction

    function [14:0] calc_dur_period(input [1:0] dr, input [3:0] rate);
        reg [4:0] inv_rate;
        reg [2:0] mult_dr;
        reg [6:0] prod_dr;
        begin
            inv_rate = 5'd16 - {1'b0, rate};
            mult_dr  = 3'd4  - {1'b0, dr};
            prod_dr  = inv_rate * mult_dr;
            calc_dur_period = {prod_dr, 8'd0};
        end
    endfunction

    function [14:0] calc_art_period(input [2:0] art);
        reg [3:0] inv_art;
        begin
            inv_art = 4'd8 - {1'b0, art};
            calc_art_period = {inv_art, 11'd0};
        end
    endfunction

    function [14:0] calc_amp_period(input dr1, input [3:0] rate);
        reg [4:0] inv_rate;
        begin
            inv_rate = 5'd16 - {1'b0, rate};
            if (dr1)
                calc_amp_period = {3'b000, inv_rate, 7'd0};
            else
                calc_amp_period = {2'b00, inv_rate, 8'd0};
        end
    endfunction

    // Control DDA, Latches & Pitch Glide State
    reg [3:0]  ramp_val    [0:6];
    reg [3:0]  ramp_step   [0:6];
    reg [3:0]  ramp_frac   [0:6];
    reg [3:0]  ramp_target [0:6];
    reg        ramp_up     [0:6];
    reg [3:0]  ctrl_codes  [0:6];

    reg [1:0]  ctrl_pw0;
    reg [1:0]  ctrl_pw1;
    reg [1:0]  ctrl_pw2;
    reg [1:0]  ctrl_pw3;
    reg [1:0]  ctrl_pw5;
    reg [1:0]  ctrl_route;
    reg [1:0]  ctrl_fric1;
    reg [1:0]  ctrl_fric2;

    reg        ctrl_active;
    reg        ctrl_phone_valid;
    reg [1:0]  ctrl_function;
    reg [3:0]  ctrl_dur_phase;
    reg [14:0] ctrl_dur_left;
    reg [14:0] ctrl_art_left;
    reg [14:0] ctrl_amp_left;

    reg        pend_phone_setup;
    reg        pend_ctrl_setup;
    reg        pend_art;
    reg        pend_amp;
    reg        pend_dur;

    reg        win_phone_setup;
    reg        win_ctrl_setup;
    reg        win_art;
    reg        win_amp;
    reg        win_dur;

    reg [2:0]  ctrl_selector;
    reg [3:0]  ctrl_scan_phase;
    reg [8:0]  ctrl_filter_left;
    reg        ctrl_filter_phase;
    reg        ctrl_filter_edge;

    reg [7:0]  glide;
    reg        pitch_seeded;
    reg [5:0]  glide_sel1;
    reg [4:0]  glide_rate_left;
    reg [3:0]  glide_move_left;
    reg        glide_rate_clk;

    // Source State & Registered FilterEvent into Tract
    reg        src_go;
    reg [3:0]  src_noise1;
    reg [4:0]  src_noise2;
    reg [3:0]  src_noise3;
    reg [4:0]  src_noise4;
    reg [3:0]  src_noise_cnt;
    reg [14:0] src_voice_left;
    reg [3:0]  src_voice_cnt;
    reg [3:0]  src_amplitude;
    reg        src_voice_toggle;
    reg        src_env_clk;
    reg        src_noise_clk;
    reg        src_pitch_sync;
    reg        src_load_pend;

    reg        ev_phase;
    reg        ev_phase_edge;
    reg        ev_output_open;
    reg        ev_fric1;
    reg        ev_fric2;
    reg [3:0]  ev_f1;
    reg [3:0]  ev_f2;
    reg [3:0]  ev_f2q;
    reg [3:0]  ev_f3;
    reg [3:0]  ev_f4;
    reg [3:0]  ev_voice_amp;
    reg [3:0]  ev_fric_amp;
    reg [3:0]  ev_filter_amp;
    reg signed [23:0] ev_voice_drive;
    reg signed [23:0] ev_fric_drive;

    wire src_amp_zero = (src_amplitude[3:1] == 3'b000);
    wire bus_wr       = bus_ce && wr_sel;
    wire sc01_wr      = ENABLE_SC01 && bus_ce && sc01_wr_sel && !wr_sel;
    wire [5:0] sc01_mapped_phon = votrax_to_ssi263(sc01_din[5:0]);

    // Next-state combinational wires for Control::Tick
    wire [3:0] next_scan_phase = ctrl_scan_phase + 4'd1;
    wire [2:0] next_selector   = (next_scan_phase == 4'd0) ? (ctrl_selector + 3'd1) : ctrl_selector;
    wire       promote_windows = (next_scan_phase == 4'd0) && (ctrl_selector == 3'd3);

    assign rom_addr = {r0[5:0], next_selector};
    wire [3:0] rom_nib_hi   = rom_data[7:4];
    wire [3:0] rom_flags    = rom_data[3:0];

    wire [11:0] active_inflection = (ctrl_function == 2'd3) ? {r2[3], glide, r2[2:0]}
                                                            : {r2[3], r1,    r2[2:0]};
    reg         src_pd;
    reg  [11:0] src_inflection;

    // Source::Settle single-pass combinational helper
    // Packed 30-bit vector: [29:25]=n4, [24]=chg, [23]=vTog, [22:19]=amp,
    //                       [18]=eClk, [17]=nClk, [16:13]=nCnt, [12:9]=n1,
    //                       [8:4]=n2, [3:0]=n3
    function automatic [29:0] settle_pass(
        input [29:0] st_in,
        input [1:0]  pw3_in,
        input [2:0]  sel_in,
        input [3:0]  v_amp_in,
        input [3:0]  f_amp_in
    );
        reg [4:0] n4_v;
        reg       chg_v;
        reg       vtog_v;
        reg [3:0] amp_v;
        reg       eclk_v;
        reg       nclk_v;
        reg [3:0] ncnt_v;
        reg [3:0] n1_v;
        reg [4:0] n2_v;
        reg [3:0] n3_v;

        reg       closed_0, up_0, rst_v;
        reg       closed_1, up_1, not_term, clk_new;
        reg       nclk_new;
        reg       force_b, fb_b;
        begin
            n4_v   = st_in[29:25];
            chg_v  = 1'b0;
            vtog_v = st_in[23];
            amp_v  = st_in[22:19];
            eclk_v = st_in[18];
            nclk_v = st_in[17];
            ncnt_v = st_in[16:13];
            n1_v   = st_in[12:9];
            n2_v   = st_in[8:4];
            n3_v   = st_in[3:0];

            closed_0 = (pw3_in == L_ONE) && !vtog_v;
            up_0     = !closed_0 && ((v_amp_in != 4'd0) || (f_amp_in != 4'd0));
            rst_v    = closed_0 || (up_0 ? (amp_v != 4'd15) : (amp_v != 4'd0));
            if (rst_v && vtog_v) begin
                vtog_v = 1'b0;
                chg_v  = 1'b1;
            end

            closed_1 = (pw3_in == L_ONE) && !vtog_v;
            up_1     = !closed_1 && ((v_amp_in != 4'd0) || (f_amp_in != 4'd0));
            not_term = up_1 ? (amp_v != 4'd15) : (amp_v != 4'd0);
            clk_new  = sel_in[2] && !((!not_term && up_1) || (!up_1 && (amp_v[3:1] == 3'b000)));

            if (clk_new && !eclk_v) begin
                amp_v = amp_v + (up_1 ? 4'd1 : 4'd15);
                chg_v = 1'b1;
            end
            if (clk_new != eclk_v)
                chg_v = 1'b1;
            eclk_v = clk_new;

            nclk_new = !((pw3_in == L_ONE) && !vtog_v) && !sel_in[1] && (f_amp_in != 4'd0);
            if (nclk_new && !nclk_v) begin
                ncnt_v = (ncnt_v == 4'd15) ? 4'd1 : (ncnt_v + 4'd1);
            end else if (!nclk_new && nclk_v) begin
                force_b = (ncnt_v[3:2] == 2'b00);
                fb_b    = force_b ^ n1_v[3] ^ n2_v[4] ^ n4_v[3] ^ n4_v[4];
                n1_v    = {st_in[11:9], st_in[3]};
                n2_v    = {st_in[7:4],  st_in[29]};
                n3_v    = {st_in[2:0],  st_in[8]};
                n4_v    = {st_in[28:25], fb_b};
            end
            nclk_v = nclk_new;

            settle_pass = {n4_v, chg_v, vtog_v, amp_v, eclk_v, nclk_v, ncnt_v, n1_v, n2_v, n3_v};
        end
    endfunction

    // Combinational Source::Tick network (evaluated when src_go == 1)
    wire [3:0] s_f1       = (!ctrl_filter_phase) ? ctrl_codes[0] : ev_f1;
    wire [3:0] s_f3       = (!ctrl_filter_phase) ? ctrl_codes[3] : ev_f3;
    wire [3:0] s_vamp     = (!ctrl_filter_phase) ? ctrl_codes[5] : ev_voice_amp;
    wire [3:0] s_f2       = ( ctrl_filter_phase) ? ctrl_codes[1] : ev_f2;
    wire [3:0] s_f2q      = ( ctrl_filter_phase) ? ctrl_codes[2] : ev_f2q;
    wire [3:0] s_f4       = ( ctrl_filter_phase) ? ctrl_codes[3] : ev_f4;
    wire [3:0] s_famp     = ( ctrl_filter_phase) ? ctrl_codes[6] : ev_fric_amp;
    wire       s_fric1    = (ctrl_fric1 == L_UNK) ? ev_fric1 : (ctrl_fric1 == L_ONE);
    wire       s_fric2    = (ctrl_fric2 == L_UNK) ? ev_fric2 : (ctrl_fric2 == L_ONE);

    wire [29:0] st_init   = {src_noise4, 1'b0, src_voice_toggle, src_amplitude,
                             src_env_clk, src_noise_clk, src_noise_cnt,
                             src_noise1, src_noise2, src_noise3};
    wire [29:0] st_a0     = settle_pass(st_init, ctrl_pw3, ctrl_selector, s_vamp, s_famp);
    wire [29:0] st_a1     = st_a0[24] ? settle_pass(st_a0, ctrl_pw3, ctrl_selector, s_vamp, s_famp) : st_a0;
    wire [29:0] st_a2     = (st_a0[24] && st_a1[24]) ? settle_pass(st_a1, ctrl_pw3, ctrl_selector, s_vamp, s_famp) : st_a1;

    wire        vleft_zero = (src_voice_left == 15'd1);
    wire        a2_vtog    = st_a2[23];
    wire [3:0]  a2_amp     = st_a2[22:19];
    wire        a2_closed  = (ctrl_pw3 == L_ONE) && !a2_vtog;
    wire        a2_up      = !a2_closed && ((s_vamp != 4'd0) || (s_famp != 4'd0));
    wire        a2_rst     = a2_closed || (a2_up ? (a2_amp != 4'd15) : (a2_amp != 4'd0));
    wire        post_vtog  = (vleft_zero && !a2_rst) ? ~a2_vtog : a2_vtog;

    wire [29:0] st_b_in   = {st_a2[29:24], post_vtog, st_a2[22:0]};
    wire [29:0] st_b0     = settle_pass(st_b_in, ctrl_pw3, ctrl_selector, s_vamp, s_famp);
    wire [29:0] st_b1     = st_b0[24] ? settle_pass(st_b0, ctrl_pw3, ctrl_selector, s_vamp, s_famp) : st_b0;
    wire [29:0] st_b2     = (st_b0[24] && st_b1[24]) ? settle_pass(st_b1, ctrl_pw3, ctrl_selector, s_vamp, s_famp) : st_b1;

    wire        fin_vtog   = st_b2[23];
    wire [3:0]  fin_amp    = st_b2[22:19];
    wire        fin_n3_msb = st_b2[3];
    wire        fin_closed = (ctrl_pw3 == L_ONE) && !fin_vtog;
    wire        fin_noise  = !(fin_n3_msb || fin_closed) && (!fin_vtog || (s_vamp == 4'd0));

    integer ri;
    always @(posedge clk) begin
        src_go <= 1'b0;

        if (cold_reset) begin
            r0                <= 8'hC0;
            r1                <= 8'h00;
            r2                <= 8'h00;
            r3                <= 8'h80;
            r4                <= 8'hFF;
            func_mode         <= 2'd3;
            enable_ints       <= 1'b0;
            d7                <= 1'b0;
            resp_active       <= 1'b0;
            resp_phase        <= 4'd0;
            dur_phase         <= 4'd0;
            resp_rem          <= 15'd4096;
            dur_rem           <= 15'd4096;
            prev_warm_reset   <= 1'b0;
            sc01_active       <= 1'b0;
            sc01_ar           <= 1'b1;
            native_used       <= 1'b0;

            for (ri = 0; ri < 7; ri = ri + 1) begin
                ramp_val[ri]    <= 4'd0;
                ramp_step[ri]   <= 4'd0;
                ramp_frac[ri]   <= 4'd8;
                ramp_target[ri] <= 4'd0;
                ramp_up[ri]     <= 1'b1;
                ctrl_codes[ri]  <= 4'd0;
            end

            ctrl_pw0          <= L_UNK;
            ctrl_pw1          <= L_UNK;
            ctrl_pw2          <= L_UNK;
            ctrl_pw3          <= L_UNK;
            ctrl_pw5          <= L_UNK;
            ctrl_route        <= L_UNK;
            ctrl_fric1        <= L_UNK;
            ctrl_fric2        <= L_UNK;

            ctrl_active       <= 1'b0;
            ctrl_phone_valid  <= 1'b0;
            ctrl_function     <= 2'd3;
            ctrl_dur_phase    <= 4'd0;
            ctrl_dur_left     <= 15'd4096;
            ctrl_art_left     <= 15'd16384;
            ctrl_amp_left     <= 15'd2048;

            pend_phone_setup  <= 1'b0;
            pend_ctrl_setup   <= 1'b0;
            pend_art          <= 1'b0;
            pend_amp          <= 1'b0;
            pend_dur          <= 1'b0;

            win_phone_setup   <= 1'b0;
            win_ctrl_setup    <= 1'b0;
            win_art           <= 1'b0;
            win_amp           <= 1'b0;
            win_dur           <= 1'b0;

            ctrl_selector     <= 3'd0;
            ctrl_scan_phase   <= 4'd0;
            ctrl_filter_left  <= 9'd1;
            ctrl_filter_phase <= 1'b0;
            ctrl_filter_edge  <= 1'b0;

            glide             <= 8'd0;
            pitch_seeded      <= 1'b0;
            glide_sel1        <= 6'd0;
            glide_rate_left   <= 5'd16;
            glide_move_left   <= 4'd8;
            glide_rate_clk    <= 1'b0;

            src_noise1        <= 4'd1;
            src_noise2        <= 5'd0;
            src_noise3        <= 4'd0;
            src_noise4        <= 5'd0;
            src_noise_cnt     <= 4'd15;
            src_voice_left    <= 15'd16384;
            src_voice_cnt     <= 4'd15;
            src_amplitude     <= 4'd0;
            src_voice_toggle  <= 1'b0;
            src_env_clk       <= 1'b0;
            src_noise_clk     <= 1'b0;
            src_pitch_sync    <= 1'b0;
            src_load_pend     <= 1'b0;
            src_pd            <= 1'b1;
            src_inflection    <= 12'd0;

            ev_phase          <= 1'b0;
            ev_phase_edge     <= 1'b0;
            ev_output_open    <= 1'b1;
            ev_fric1          <= 1'b1;
            ev_fric2          <= 1'b0;
            ev_f1             <= 4'd0;
            ev_f2             <= 4'd0;
            ev_f2q            <= 4'd0;
            ev_f3             <= 4'd0;
            ev_f4             <= 4'd0;
            ev_voice_amp      <= 4'd0;
            ev_fric_amp       <= 4'd0;
            ev_filter_amp     <= 4'd0;
            ev_voice_drive    <= 24'sd0;
            ev_fric_drive     <= 24'sd0;
        end else if (SSI263_AP && reset) begin
            // SSI-263AP !PD/!RST wired to Apple /RESET: powers down speech
            // (CTL=1) and releases D7, A/!R, and SC-01 A/!R while preserving
            // DURPHON (r0), INFLECT (r1), RATEINF (r2), FILFREQ (r4), and
            // pitch-glide state so software can resume by lowering CTL.
            r3[7]           <= 1'b1;
            d7              <= 1'b0;
            enable_ints     <= 1'b0;
            resp_active     <= 1'b0;
            ctrl_active     <= 1'b0;
            src_pd          <= 1'b1;
            ev_voice_drive  <= 24'sd0;
            ev_fric_drive   <= 24'sd0;
            sc01_active     <= 1'b0;
            sc01_ar         <= 1'b1;
            prev_warm_reset <= 1'b1;
        end else begin
            // SSI-263P warm-reset survival (only active when SSI263_AP == 0):
            // active phoneme continues playing uninterrupted, and if CTL==0,
            // device mode & interrupt enable relatch from R0[7:6].
            prev_warm_reset <= reset;
            if (!SSI263_AP && reset && !prev_warm_reset && !r3[7]) begin
                if (r0[7:6] != 2'b00) begin
                    func_mode     <= r0[7:6];
                    ctrl_function <= r0[7:6];
                    enable_ints   <= 1'b1;
                end else begin
                    enable_ints   <= 1'b0;
                end
            end

            // Per-PHI0 (1.023 MHz) Response Timer, Control::Tick & Pitch Glide
            if (ph0_en) begin : ph0_blk
                reg [3:0]  eff_rate_reload;
                reg        resp_wrapped;
                reg        dur_wrapped;
                reg        next_fphase;
                reg [1:0]  prev_route_v;
                reg [1:0]  new_route_v;
                reg [3:0]  tgt_nib;
                reg        do_setup;
                reg        do_step;
                reg        active_exc;
                reg [1:0]  exc_latch;
                reg [4:0]  dda_sum;
                reg [1:0]  settled_l;
                reg [1:0]  route_en_l;

                src_go <= 1'b1;
                if (!sc01_active && !r3[7] && (r3[3:0] != 4'd0) && (r0[5:0] != 6'h00))
                    native_used <= 1'b1;

                // 1. Response & Duration IRQ timing
                eff_rate_reload = sc01_wr ? 4'hA : ((bus_wr && reg_addr == 3'd2) ? din[7:4] : r2[7:4]);
                resp_wrapped    = 1'b0;
                dur_wrapped     = 1'b0;

                if (resp_active) begin
                    if (resp_rem <= 15'd1) begin
                        resp_rem   <= calc_resp_period(eff_rate_reload);
                        resp_phase <= resp_phase + 4'd1;
                        if (resp_phase == 4'd15 && func_mode == 2'd1)
                            resp_wrapped = 1'b1;
                    end else begin
                        resp_rem <= resp_rem - 15'd1;
                    end

                    if (dur_rem <= 15'd1) begin
                        dur_rem   <= calc_dur_period(r0[7:6], eff_rate_reload);
                        dur_phase <= dur_phase + 4'd1;
                        if (dur_phase == 4'd15 && (func_mode == 2'd2 || func_mode == 2'd3))
                            dur_wrapped = 1'b1;
                    end else begin
                        dur_rem <= dur_rem - 15'd1;
                    end

                    if ((resp_wrapped || dur_wrapped) && !r3[7]) begin
                        if (ENABLE_SC01 && sc01_active) begin
                            if (dur_wrapped && !sc01_wr && !bus_wr) begin
                                sc01_ar     <= 1'b1;
                                sc01_active <= 1'b0;
                                r3[7]       <= 1'b1;
                                resp_active <= 1'b0;
                                ctrl_active <= 1'b0;
                            end
                        end else if (!(bus_wr && ((reg_addr <= 3'd2) || (reg_addr == 3'd3 && din[7])))) begin
                            d7 <= 1'b1;
                        end
                    end
                end

                // 2. Control::Tick
                prev_route_v = ctrl_route;
                new_route_v  = ctrl_route;

                if (ctrl_active && ctrl_phone_valid) begin
                    if (ctrl_dur_left <= 15'd1) begin
                        ctrl_dur_left  <= calc_dur_period(r0[7:6], eff_rate_reload);
                        ctrl_dur_phase <= ctrl_dur_phase + 4'd1;
                        pend_dur       <= 1'b1;
                    end else begin
                        ctrl_dur_left <= ctrl_dur_left - 15'd1;
                    end

                    if (ctrl_art_left <= 15'd1) begin
                        ctrl_art_left <= calc_art_period(r3[6:4]);
                        pend_art      <= 1'b1;
                    end else begin
                        ctrl_art_left <= ctrl_art_left - 15'd1;
                    end

                    if (ctrl_amp_left <= 15'd1) begin
                        ctrl_amp_left <= calc_amp_period(r0[7], eff_rate_reload);
                        pend_amp      <= 1'b1;
                    end else begin
                        ctrl_amp_left <= ctrl_amp_left - 15'd1;
                    end
                end

                ctrl_scan_phase <= next_scan_phase;
                ctrl_selector   <= next_selector;

                if (promote_windows) begin
                    win_phone_setup  <= pend_phone_setup;
                    win_ctrl_setup   <= pend_ctrl_setup;
                    win_art          <= (ctrl_active && ctrl_phone_valid && ctrl_art_left <= 15'd1) ? 1'b1 : pend_art;
                    win_amp          <= (ctrl_active && ctrl_phone_valid && ctrl_amp_left <= 15'd1) ? 1'b1 : pend_amp;
                    win_dur          <= (ctrl_active && ctrl_phone_valid && ctrl_dur_left <= 15'd1) ? 1'b1 : pend_dur;
                    pend_phone_setup <= 1'b0;
                    pend_ctrl_setup  <= 1'b0;
                    pend_art         <= 1'b0;
                    pend_amp         <= 1'b0;
                    pend_dur         <= 1'b0;
                end

                if (next_scan_phase == 4'd2 && ctrl_phone_valid && next_selector != 3'd7) begin
                    if (next_selector == 3'd4)
                        tgt_nib = r3[3:0];
                    else if ((next_selector == 3'd5 || next_selector == 3'd6) && (r3[3:0] == 4'd0))
                        tgt_nib = 4'd0;
                    else
                        tgt_nib = rom_nib_hi;

                    do_setup = (win_phone_setup && (next_selector != 3'd4)) ||
                               (win_ctrl_setup && (next_selector >= 3'd4) && (next_selector <= 3'd6) &&
                                ((next_selector != 3'd4) || (r3[3:0] != 4'd0)));

                    active_exc = r0[5] || (ctrl_codes[5] != 4'd0) || (ctrl_codes[6] != 4'd0);
                    exc_latch  = active_exc ? L_ONE : L_ZERO;

                    case (next_selector)
                        3'd0, 3'd1, 3'd3: do_step = win_art && (l_and(ctrl_pw5, exc_latch) == L_ZERO);
                        3'd2:             do_step = win_art;
                        3'd4:             do_step = win_dur && (r3[3:0] != 4'd0);
                        3'd5:             do_step = win_amp && (ctrl_pw0 == L_ONE);
                        3'd6:             do_step = win_amp && (ctrl_pw1 == L_ONE);
                        default:          do_step = 1'b0;
                    endcase

                    if (do_setup) begin
                        ramp_target[next_selector] <= tgt_nib;
                        ramp_step[next_selector]   <= tgt_nib - ramp_val[next_selector];
                        ramp_frac[next_selector]   <= 4'd8;
                        ramp_up[next_selector]     <= (tgt_nib >= ramp_val[next_selector]);
                    end else if (!pend_phone_setup && ctrl_active && do_step) begin
                        if (ramp_val[next_selector] != ramp_target[next_selector]) begin
                            dda_sum = {1'b0, ramp_step[next_selector]} + {1'b0, ramp_frac[next_selector]};
                            ramp_frac[next_selector] <= dda_sum[3:0];
                            if (ramp_up[next_selector] && dda_sum[4])
                                ramp_val[next_selector] <= ramp_val[next_selector] + 4'd1;
                            else if (!ramp_up[next_selector] && !dda_sum[4])
                                ramp_val[next_selector] <= ramp_val[next_selector] - 4'd1;
                        end
                    end
                end

                if ((next_scan_phase == 4'd10 || next_scan_phase == 4'd11) && ctrl_phone_valid) begin
                    if (next_selector != 3'd7)
                        ctrl_codes[next_selector] <= ramp_val[next_selector];

                    if (next_selector == 3'd0 && ctrl_dur_phase == (rom_flags[0] ? 4'd2 : 4'd6))
                        ctrl_pw0 <= L_ONE;
                    if (next_selector == 3'd1 && ctrl_dur_phase == (rom_flags[0] ? 4'd2 : 4'd6))
                        ctrl_pw1 <= L_ONE;
                    if (next_selector == 3'd2) begin
                        ctrl_pw3 <= l_load(ctrl_pw3, ctrl_pw1, (r3[7] || !rom_flags[1]));
                        if (next_scan_phase == 4'd10) begin
                            settled_l  = l_or(l_and(l_and(ctrl_pw0, ctrl_pw1), src_amp_zero ? L_ONE : L_ZERO),
                                              (ctrl_codes[6] == 4'd0) ? L_ONE : L_ZERO);
                            route_en_l = l_and(l_and(ctrl_pw1, l_or(ctrl_pw2, rom_flags[2] ? L_ONE : L_ZERO)),
                                               settled_l);
                            new_route_v = l_load(ctrl_route, route_en_l, rom_flags[3]);
                            ctrl_route  <= new_route_v;
                            ctrl_pw2    <= rom_flags[2] ? L_ONE : L_ZERO;
                            ctrl_pw5    <= rom_flags[2] ? L_ZERO : L_ONE;
                        end
                    end
                end

                if (ctrl_filter_left <= 9'd1) begin
                    ctrl_filter_left  <= 9'd256 - {1'b0, r4};
                    next_fphase       = ~ctrl_filter_phase;
                    ctrl_filter_phase <= next_fphase;
                    ctrl_filter_edge  <= 1'b1;
                    if (!next_fphase)
                        ctrl_fric2 <= l_not(prev_route_v);
                end else begin
                    ctrl_filter_left <= ctrl_filter_left - 9'd1;
                    next_fphase      = ctrl_filter_phase;
                    ctrl_filter_edge <= 1'b0;
                end

                if (next_fphase)
                    ctrl_fric1 <= new_route_v;

                // 3. AdvanceGlide & latch atomic Source::Tick inputs
                src_pd         <= r3[7];
                src_inflection <= active_inflection;
                if (glide_sel1 != 6'd63) begin
                    glide_sel1 <= glide_sel1 + 6'd1;
                end else begin
                    glide_sel1 <= 6'd0;
                    if (glide_rate_left != 5'd1) begin
                        glide_rate_left <= glide_rate_left - 5'd1;
                    end else begin
                        glide_rate_left <= 5'd16 - {1'b0, r2[7:4]};
                        glide_rate_clk  <= ~glide_rate_clk;
                        if (!glide_rate_clk) begin
                            if (glide_move_left != 4'd1) begin
                                glide_move_left <= glide_move_left - 4'd1;
                            end else begin
                                glide_move_left <= 4'd8 - {1'b0, r1[2:0]};
                                if (glide < {r1[7:3], 3'b000}) begin
                                    glide <= glide + 8'd1;
                                    if (ctrl_function == 2'd3)
                                        src_inflection <= {r2[3], (glide + 8'd1), r2[2:0]};
                                end else if (glide > {r1[7:3], 3'b000}) begin
                                    glide <= glide - 8'd1;
                                    if (ctrl_function == 2'd3)
                                        src_inflection <= {r2[3], (glide - 8'd1), r2[2:0]};
                                end
                            end
                        end
                    end
                end
            end

            // Host CPU Register Writes (R0..R4, with R4..R7 mirrored to R4)
            if (bus_wr) begin
                sc01_active <= 1'b0;
                sc01_ar     <= 1'b1;
                if (reg_addr <= 3'd2)
                    d7 <= 1'b0;

                if (reg_addr[2]) begin
                    r4 <= din;
                end else begin
                    case (reg_addr[1:0])
                        2'd0: begin
                            r0               <= din;
                            ctrl_phone_valid <= 1'b1;
                            ctrl_pw0         <= L_ZERO;
                            ctrl_pw1         <= L_ZERO;
                            pend_phone_setup <= 1'b1;
                            ctrl_dur_phase   <= 4'd0;
                            ctrl_dur_left    <= calc_dur_period(din[7:6], r2[7:4]);
                            pend_dur         <= 1'b0;
                            win_dur          <= 1'b0;
                            if (!r3[7]) begin
                                if ((r3[3:0] != 4'd0) && (din[5:0] != 6'h00))
                                    native_used <= 1'b1;
                                resp_active <= 1'b1;
                                resp_phase  <= 4'd0;
                                dur_phase   <= 4'd0;
                                resp_rem    <= calc_resp_period(r2[7:4]);
                                dur_rem     <= calc_dur_period(din[7:6], r2[7:4]);
                                if (ctrl_function == 2'd3 && !pitch_seeded) begin
                                    glide        <= {r1[7:3], 3'b000};
                                    pitch_seeded <= 1'b1;
                                end
                            end
                        end
                        2'd1: begin
                            r1 <= din;
                        end
                        2'd2: begin
                            r2 <= din;
                        end
                        2'd3: begin
                            r3               <= din;
                            pend_ctrl_setup  <= 1'b1;
                            ctrl_active      <= ~din[7];
                            if (!din[7] && (din[3:0] != 4'd0) && (r0[5:0] != 6'h00))
                                native_used  <= 1'b1;
                            if (r3[7] && !din[7]) begin
                                // CTL 1 -> 0: Wake from standby/power-down
                                if (r0[7:6] != 2'b00) begin
                                    func_mode     <= r0[7:6];
                                    ctrl_function <= r0[7:6];
                                    enable_ints   <= 1'b1;
                                end else begin
                                    enable_ints   <= 1'b0;
                                end
                                if (((r0[7:6] != 2'b00) ? r0[7:6] : ctrl_function) == 2'd3 && !pitch_seeded) begin
                                    glide        <= {r1[7:3], 3'b000};
                                    pitch_seeded <= 1'b1;
                                end
                                resp_active    <= 1'b1;
                                resp_phase     <= 4'd0;
                                dur_phase      <= 4'd0;
                                resp_rem       <= calc_resp_period(r2[7:4]);
                                dur_rem        <= calc_dur_period(r0[7:6], r2[7:4]);

                                ctrl_dur_phase <= 4'd0;
                                ctrl_dur_left  <= calc_dur_period(r0[7:6], r2[7:4]);
                                ctrl_art_left  <= calc_art_period(din[6:4]);
                                ctrl_amp_left  <= calc_amp_period(r0[7], r2[7:4]);
                                pend_dur       <= 1'b0;
                                pend_art       <= 1'b0;
                                pend_amp       <= 1'b0;
                                win_dur        <= 1'b0;
                                win_art        <= 1'b0;
                                win_amp        <= 1'b0;
                            end
                            if (din[7]) begin
                                d7 <= 1'b0;
                            end
                        end
                    endcase
                end
            end else if (sc01_wr) begin
                // Votrax SC-01A phoneme write via VIA1 ORB ($Cn00, PCR[7:4]=$B):
                // Translates 6-bit Votrax phoneme + 2-bit I2:I1 inflection pitch
                // (PB7:PB6) into one-shot SSI-263 speech (98,304 PH0 ticks @
                // DR=00/RATE=10) and drops A/!R (sc01_ar) low until completion
                // raises sc01_ar 0->1 on VIA1.CB1.
                sc01_active      <= 1'b1;
                sc01_ar          <= 1'b0;
                d7               <= 1'b0;
                enable_ints      <= 1'b0;
                r0               <= {2'b00, sc01_mapped_phon};
                case (sc01_din[7:6])
                    2'b00: r1 <= 8'h41;
                    2'b01: r1 <= 8'h4D;
                    2'b10: r1 <= 8'h55;
                    2'b11: r1 <= 8'h61;
                endcase
                r2               <= 8'hA8;
                r3               <= (sc01_mapped_phon == 6'h00) ? 8'h50 : 8'h5C;
                r4               <= 8'hE7;
                func_mode        <= 2'd2;
                ctrl_function    <= 2'd2;
                ctrl_phone_valid <= 1'b1;
                ctrl_active      <= 1'b1;
                resp_active      <= 1'b1;
                resp_phase       <= 4'd0;
                dur_phase        <= 4'd0;
                resp_rem         <= calc_resp_period(4'hA);
                dur_rem          <= calc_dur_period(2'b00, 4'hA);
                ctrl_dur_phase   <= 4'd0;
                ctrl_dur_left    <= calc_dur_period(2'b00, 4'hA);
                ctrl_art_left    <= calc_art_period(3'd5);
                ctrl_amp_left    <= calc_amp_period(1'b0, 4'hA);
                ctrl_pw0         <= L_ZERO;
                ctrl_pw1         <= L_ZERO;
                pend_phone_setup <= 1'b1;
                pend_ctrl_setup  <= 1'b1;
                pend_dur         <= 1'b0;
                pend_art         <= 1'b0;
                pend_amp         <= 1'b0;
                win_dur          <= 1'b0;
                win_art          <= 1'b0;
                win_amp          <= 1'b0;
            end

            // Pipeline Stage 1 (ph0_en + 1 tick): Source::Tick
            if (src_go) begin : src_blk
                reg next_load_pend;
                reg [3:0] next_vcnt;

                ev_phase       <= ctrl_filter_phase;
                ev_phase_edge  <= ctrl_filter_edge;
                ev_output_open <= ctrl_filter_edge && !ctrl_filter_phase;
                ev_fric1       <= s_fric1;
                ev_fric2       <= s_fric2;
                ev_f1          <= s_f1;
                ev_f2          <= s_f2;
                ev_f2q         <= s_f2q;
                ev_f3          <= s_f3;
                ev_f4          <= s_f4;
                ev_voice_amp   <= s_vamp;
                ev_fric_amp    <= s_famp;

                src_noise4       <= st_b2[29:25];
                src_voice_toggle <= st_b2[23];
                src_amplitude    <= st_b2[22:19];
                src_env_clk      <= st_b2[18];
                src_noise_clk    <= st_b2[17];
                src_noise_cnt    <= st_b2[16:13];
                src_noise1       <= st_b2[12:9];
                src_noise2       <= st_b2[8:4];
                src_noise3       <= st_b2[3:0];

                if (vleft_zero)
                    src_voice_left <= {(13'd4096 - {1'b0, src_inflection}), 2'b00};
                else
                    src_voice_left <= src_voice_left - 15'd1;

                next_load_pend = src_load_pend;
                if (src_pd) begin
                    src_pitch_sync <= 1'b0;
                    next_load_pend = 1'b0;
                end else if (ctrl_filter_edge && !ctrl_filter_phase) begin
                    src_pitch_sync <= fin_vtog;
                    if (fin_vtog && !src_pitch_sync)
                        next_load_pend = 1'b1;
                end

                next_vcnt = src_voice_cnt;
                if (ctrl_filter_edge) begin
                    if (ctrl_filter_phase) begin
                        if (!src_pd && next_load_pend) begin
                            next_vcnt      = 4'd11;
                            next_load_pend = 1'b0;
                        end else if (src_voice_cnt != 4'd15) begin
                            next_vcnt = src_voice_cnt + 4'd1;
                        end
                    end else begin
                        ev_filter_amp <= ctrl_codes[4] & {fin_amp[3:1], ~fin_closed};
                    end
                end

                src_load_pend  <= next_load_pend;
                src_voice_cnt  <= next_vcnt;
                ev_voice_drive <= (!src_pd && next_vcnt != 4'd15) ? -24'sd16384 : 24'sd0;
                ev_fric_drive  <= src_pd ? 24'sd0 : (fin_noise ? 24'sd301 : -24'sd301);
            end
        end
    end

    // Pipeline Stage 2 (ph0_en + 2..13 ticks): Zero-M10K MLAB SC-02 Vocal Tract
    reg tract_go;
    always @(posedge clk) begin
        if (cold_reset)
            tract_go <= 1'b0;
        else
            tract_go <= src_go;
    end

    // 8 x 96-bit capacitor plate banks stored in 4 parallel 8 x 24-bit Cyclone V M10Ks
    // (synchronous pre-addressed read 1 state ahead; zero read-during-write hazards)
    (* ramstyle = "M10K, no_rw_check" *) reg signed [23:0] plate_ram0 [0:7];
    (* ramstyle = "M10K, no_rw_check" *) reg signed [23:0] plate_ram1 [0:7];
    (* ramstyle = "M10K, no_rw_check" *) reg signed [23:0] plate_ram2 [0:7];
    (* ramstyle = "M10K, no_rw_check" *) reg signed [23:0] plate_ram3 [0:7];

    localparam [4:0]
        ST_IDLE  = 5'd0,
        ST_P0_1  = 5'd1,
        ST_P0_2  = 5'd2,
        ST_P0_3  = 5'd3,
        ST_P0_4  = 5'd4,
        ST_P0_5  = 5'd5,
        ST_P0_6  = 5'd6,
        ST_P0_7  = 5'd7,
        ST_P0_8  = 5'd8,
        ST_P0_9  = 5'd9,
        ST_P1_1  = 5'd10,
        ST_P1_2  = 5'd11,
        ST_P1_3  = 5'd12,
        ST_P1_4  = 5'd13,
        ST_P1_5  = 5'd14,
        ST_P1_6  = 5'd15,
        ST_P1_7  = 5'd16,
        ST_P1_8  = 5'd17,
        ST_P1_9  = 5'd18,
        ST_P1_10 = 5'd19,
        ST_P1_11 = 5'd20,
        ST_INIT  = 5'd21;

    (* syn_encoding = "user" *) reg [4:0] t_state;
    reg [2:0] init_idx;

    reg        has_excitation;
    reg        app_phase;
    reg        app_output_open;
    reg        app_fric1;
    reg        app_fric2;
    reg [3:0]  app_f1;
    reg [3:0]  app_f2;
    reg [3:0]  app_f2q;
    reg [3:0]  app_f3;
    reg [3:0]  app_f4;
    reg [3:0]  app_voice_amp;
    reg [3:0]  app_fric_amp;
    reg [3:0]  app_filter_amp;
    reg signed [23:0] app_voice_drive;
    reg signed [23:0] app_fric_drive;

    reg        tr_phi0;
    reg        tr_phi1;
    reg [3:0]  tr_old_f2q;
    reg signed [23:0] tr_old_fric;
    reg signed [23:0] tr_old_voice;
    reg signed [23:0] tr_old_f1;
    reg signed [23:0] tr_delta;
    reg signed [23:0] tr_edge_delta;

    reg signed [23:0] m_voice;
    reg signed [23:0] m_fric1;
    reg signed [23:0] m_fric2_source;
    reg signed [23:0] m_fric2_shape;
    reg signed [23:0] m_c143_plate;
    reg signed [23:0] m_c151_plate;
    reg signed [23:0] m_c150_delta;
    reg signed [24:0] m_c151_delta;
    reg signed [23:0] m_output;
    reg signed [23:0] m_reconstruction;

    reg signed [23:0] f1_out, f1_hist, f1_fixed;
    reg signed [23:0] f2_out, f2_hist, f2_fixed;
    reg signed [23:0] f3_out, f3_hist, f3_fixed;
    reg signed [23:0] f4_out, f4_hist, f4_fixed;
    reg signed [23:0] f5_out, f5_hist, f5_fixed;

    initial begin
        d7               = 1'b0;
        sc01_active      = 1'b0;
        sc01_ar          = 1'b1;
        native_used      = 1'b0;
        r0               = 8'hC0;
        r1               = 8'h00;
        r2               = 8'h00;
        r3               = 8'h80;
        r4               = 8'hFF;
        func_mode        = 2'd3;
        enable_ints      = 1'b0;
        resp_active      = 1'b0;
        t_state          = ST_INIT;
        init_idx         = 3'd0;
        m_output         = 24'sd0;
        m_reconstruction = 24'sd0;
    end

    function signed [23:0] sat24(input signed [25:0] v);
        begin
            if (v > 26'sd8388607)
                sat24 = 24'sd8388607;
            else if (v < -26'sd8388608)
                sat24 = -24'sd8388607 - 24'sd1;
            else
                sat24 = v[23:0];
        end
    endfunction

    function [12:0] capsum_voice(input [3:0] m);
        begin
            capsum_voice = (m[0] ? 13'd220  : 13'd0) +
                           (m[1] ? 13'd430  : 13'd0) +
                           (m[2] ? 13'd870  : 13'd0) +
                           (m[3] ? 13'd1800 : 13'd0);
        end
    endfunction

    function [12:0] capsum_fric2(input [3:0] m);
        begin
            capsum_fric2 = (m[0] ? 13'd270  : 13'd0) +
                           (m[1] ? 13'd530  : 13'd0) +
                           (m[2] ? 13'd1082 : 13'd0) +
                           (m[3] ? 13'd2160 : 13'd0);
        end
    endfunction

    // 28-entry exact 26-bit reciprocal LUT: M37 = floor(2^37 / den) (fits 27x27 DSP)
    function [25:0] recip_m37(input [13:0] d);
        begin
            case (d)
                14'd2750:  recip_m37 = 26'h2FA99C9;
                14'd3300:  recip_m37 = 26'h27B8027;
                14'd3450:  recip_m37 = 26'h25FDEC1;
                14'd3730:  recip_m37 = 26'h2323D38;
                14'd3900:  recip_m37 = 26'h219BB35;
                14'd4300:  recip_m37 = 26'h1E7B5B3;
                14'd4500:  recip_m37 = 26'h1D208A5;
                14'd4700:  recip_m37 = 26'h1BE33DA;
                14'd4900:  recip_m37 = 26'h1ABFD7E;
                14'd6800:  recip_m37 = 26'h134679A;
                14'd7000:  recip_m37 = 26'h12B97D8;
                14'd7220:  recip_m37 = 26'h12276DA;
                14'd7430:  recip_m37 = 26'h11A4130;
                14'd7650:  recip_m37 = 26'h1122334;
                14'd7870:  recip_m37 = 26'h10A7965;
                14'd8090:  recip_m37 = 26'h1033A49;
                14'd8300:  recip_m37 = 26'h0FCAB3E;
                14'd8520:  recip_m37 = 26'h0F62504;
                14'd8800:  recip_m37 = 26'h0EE500E;
                14'd9020:  recip_m37 = 26'h0E8800E;
                14'd9230:  recip_m37 = 26'h0E335DC;
                14'd9450:  recip_m37 = 26'h0DDEBBC;
                14'd9670:  recip_m37 = 26'h0D8DF39;
                14'd9890:  recip_m37 = 26'h0D40C37;
                14'd10100: recip_m37 = 26'h0CFA389;
                14'd10320: recip_m37 = 26'h0CB3660;
                14'd11500: recip_m37 = 26'h0B65C6D;
                default:   recip_m37 = 26'h0B33E67; // 11700
            endcase
        end
    endfunction

    // Synchronous M10K read (pre-addressed 1 state ahead) & shared 6-term MAC + Exact Reciprocal Divider
    reg [2:0]          next_rd_bank;
    reg [2:0]          rd_bank;
    reg                p_en;
    reg                p_weighted;
    reg                p_neg;
    reg [3:0]          p_mask;
    reg signed [24:0]  p_target;
    reg signed [15:0]  s0_c, s1_c, s2_c, s3_c;
    reg signed [25:0]  s0_v, s1_v, s2_v, s3_v;
    reg [13:0]         div_den;

    reg signed [23:0]  rd_p0, rd_p1, rd_p2, rd_p3;
    always @(*) begin
        case (t_state)
            ST_P0_4:  next_rd_bank = 3'd1;
            ST_P0_5:  next_rd_bank = 3'd2;
            ST_P0_6:  next_rd_bank = 3'd5;
            ST_P0_8:  next_rd_bank = 3'd7;
            ST_P1_3:  next_rd_bank = 3'd0;
            ST_P1_5:  next_rd_bank = 3'd4;
            ST_P1_7:  next_rd_bank = 3'd6;
            ST_P1_10: next_rd_bank = 3'd3;
            default:  next_rd_bank = 3'd0;
        endcase
    end

    reg [11:0] cap0, cap1, cap2, cap3;
    always @(*) begin
        case (rd_bank)
            3'd0, 3'd2: begin cap0 = 12'd220; cap1 = 12'd430; cap2 = 12'd870;  cap3 = 12'd1800; end
            3'd1:       begin cap0 = 12'd270; cap1 = 12'd512; cap2 = 12'd1068; cap3 = 12'd2160; end
            3'd3:       begin cap0 = 12'd76;  cap1 = 12'd150; cap2 = 12'd300;  cap3 = 12'd600;  end
            3'd4:       begin cap0 = 12'd160; cap1 = 12'd330; cap2 = 12'd660;  cap3 = 12'd1300; end
            3'd5:       begin cap0 = 12'd280; cap1 = 12'd560; cap2 = 12'd1120; cap3 = 12'd2300; end
            3'd6:       begin cap0 = 12'd210; cap1 = 12'd420; cap2 = 12'd820;  cap3 = 12'd1640; end
            3'd7:       begin cap0 = 12'd200; cap1 = 12'd400; cap2 = 12'd820;  cap3 = 12'd1620; end
        endcase
    end

    wire [3:0]  f2q_new_mask = (~tr_old_f2q) & app_f2q;
    wire [3:0]  f2q_keep     = tr_old_f2q & app_f2q;
    wire [13:0] f2q_den      = 14'd7000 + {1'b0, capsum_voice(app_f2q)};
    wire [13:0] f2q_keep_den = 14'd7000 + {1'b0, capsum_voice(f2q_keep)};
    wire [12:0] fric2_csum   = capsum_fric2(app_fric_amp);

    // Two shared 25-bit pre-MAC subtractors across all t_state steps (Auto Resource Sharing = Off)
    reg signed [23:0] sub0_a, sub0_b;
    reg signed [23:0] sub1_a, sub1_b;
    wire signed [24:0] sub0_25 = $signed({sub0_a[23], sub0_a}) - $signed({sub0_b[23], sub0_b});
    wire signed [24:0] sub1_25 = $signed({sub1_a[23], sub1_a}) - $signed({sub1_b[23], sub1_b});
    wire signed [25:0] sub0_26 = {sub0_25[24], sub0_25};
    wire signed [25:0] sub1_26 = {sub1_25[24], sub1_25};

    always @(*) begin
        sub0_a = 24'sd0; sub0_b = 24'sd0;
        sub1_a = 24'sd0; sub1_b = 24'sd0;
        case (t_state)
            ST_P0_3, ST_P1_2: begin
                sub0_a = app_fric_drive; sub0_b = tr_old_fric;
            end
            ST_P0_6: begin
                sub1_a = f2_out;         sub1_b = f1_out;
            end
            ST_P0_7: begin
                sub0_a = f2_hist;        sub0_b = f2_fixed;
                sub1_a = m_c143_plate;   sub1_b = m_fric1;
            end
            ST_P0_8: begin
                sub1_a = f4_out;         sub1_b = f3_out;
            end
            ST_P0_9: begin
                sub0_a = f4_hist;        sub0_b = f4_fixed;
            end
            ST_P1_3: begin
                sub1_a = m_fric2_source; sub1_b = m_c151_plate;
            end
            ST_P1_5: begin
                sub0_a = m_voice;        sub0_b = tr_old_voice;
                sub1_a = f1_out;         sub1_b = m_voice;
            end
            ST_P1_6: begin
                sub0_a = f1_hist;        sub0_b = f1_fixed;
            end
            ST_P1_7: begin
                sub0_a = f1_out;         sub0_b = tr_old_f1;
                sub1_a = f3_out;         sub1_b = f2_out;
            end
            ST_P1_8: begin
                sub0_a = f3_hist;        sub0_b = f3_fixed;
            end
            ST_P1_9: begin
                sub1_a = f5_out;         sub1_b = f4_out;
            end
            ST_P1_10: begin
                sub0_a = f5_hist;        sub0_b = f5_fixed;
            end
            default: ;
        endcase
    end

    always @(*) begin
        rd_bank    = 3'd0;
        p_en       = 1'b0;
        p_weighted = 1'b0;
        p_neg      = 1'b0;
        p_mask     = 4'h0;
        p_target   = 25'sd0;
        s0_c       = 16'sd0; s0_v = 26'sd0;
        s1_c       = 16'sd0; s1_v = 26'sd0;
        s2_c       = 16'sd0; s2_v = 26'sd0;
        s3_c       = 16'sd0; s3_v = 26'sd0;
        div_den    = 14'd3900;

        case (t_state)
            ST_P0_1: begin
                s0_c    = 16'sd3600;
                s0_v    = {{2{m_fric2_shape[23]}}, m_fric2_shape};
                div_den = 14'd3900;
            end
            ST_P0_2: begin
                s0_c    = -16'sd5700;
                s0_v    = {{2{tr_delta[23]}}, tr_delta};
                div_den = 14'd3900;
            end
            ST_P0_3, ST_P1_2: begin
                s0_c    = -$signed({3'b000, fric2_csum});
                s0_v    = sub0_26;
                div_den = 14'd3900;
            end
            ST_P0_4: begin
                s0_c    = -16'sd5700;
                s0_v    = {{2{tr_edge_delta[23]}}, tr_edge_delta};
                div_den = 14'd3900;
            end
            ST_P0_5: begin
                rd_bank  = 3'd1;
                p_en     = 1'b1;
                p_mask   = app_fric_amp;
                p_target = {app_fric_drive[23], app_fric_drive};
                div_den  = 14'd3900;
            end
            ST_P0_6: begin
                rd_bank    = 3'd2;
                p_en       = 1'b1;
                p_weighted = 1'b1;
                div_den    = f2q_den;
                if (tr_phi0) begin
                    p_mask = app_f2q;
                    s0_c   = 16'sd6800;
                    s0_v   = {{2{f2_hist[23]}}, f2_hist};
                    s1_c   = 16'sd4700;
                    s1_v   = sub1_26;
                end else begin
                    p_mask = f2q_new_mask;
                    s0_c   = $signed({2'b00, f2q_keep_den});
                    s0_v   = {{2{f2_hist[23]}}, f2_hist};
                end
            end
            ST_P0_7: begin
                rd_bank  = 3'd5;
                p_en     = 1'b1;
                p_mask   = app_f2;
                p_target = {f2_hist[23], f2_hist};
                s0_c     = 16'sd500;
                s0_v     = sub0_26;
                s1_c     = -16'sd1000;
                s1_v     = app_fric1 ? sub1_26 : 26'sd0;
                div_den  = 14'd6800;
            end
            ST_P0_8: begin
                s0_c    = 16'sd4300;
                s0_v    = {{2{f4_hist[23]}}, f4_hist};
                s1_c    = 16'sd4700;
                s1_v    = sub1_26;
                div_den = 14'd4500;
            end
            ST_P0_9: begin
                rd_bank  = 3'd7;
                p_en     = 1'b1;
                p_mask   = app_f4;
                p_target = {f4_hist[23], f4_hist};
                s0_c     = 16'sd1670;
                s0_v     = sub0_26;
                div_den  = 14'd4300;
            end

            ST_P1_1: begin
                s0_c    = -16'sd3600;
                s0_v    = {{2{m_fric2_source[23]}}, m_fric2_source};
                div_den = 14'd3900;
            end
            ST_P1_3: begin
                s0_c    = -16'sd9300;
                s0_v    = {{2{tr_edge_delta[23]}}, tr_edge_delta};
                div_den = 14'd3900;
            end
            ST_P1_4: begin
                rd_bank  = 3'd0;
                p_en     = 1'b1;
                p_mask   = app_voice_amp;
                p_target = {app_voice_drive[23], app_voice_drive};
                div_den  = 14'd3300;
            end
            ST_P1_5: begin
                div_den = 14'd11700;
                if (tr_phi1) begin
                    s0_c = 16'sd11500;
                    s0_v = {{2{f1_hist[23]}}, f1_hist};
                    s1_c = 16'sd2700;
                    s1_v = sub1_26;
                    s2_c = -16'sd2700;
                    s2_v = {{2{m_voice[23]}}, m_voice};
                end else begin
                    s0_c = -16'sd5400;
                    s0_v = sub0_26;
                end
            end
            ST_P1_6: begin
                rd_bank  = 3'd4;
                p_en     = 1'b1;
                p_mask   = app_f1;
                p_target = {f1_hist[23], f1_hist};
                s0_c     = 16'sd250;
                s0_v     = sub0_26;
                div_den  = 14'd11500;
            end
            ST_P1_7: begin
                div_den = 14'd4900;
                if (tr_phi1) begin
                    s0_c = 16'sd4700;
                    s0_v = {{2{f3_hist[23]}}, f3_hist};
                    s1_c = 16'sd3900;
                    s1_v = sub1_26;
                    s2_c = -16'sd2000;
                    s2_v = sub0_26;
                end else begin
                    s0_c = -16'sd2000;
                    s0_v = sub0_26;
                end
            end
            ST_P1_8: begin
                rd_bank  = 3'd6;
                p_en     = 1'b1;
                p_mask   = app_f3;
                p_target = {f3_hist[23], f3_hist};
                s0_c     = 16'sd820;
                s0_v     = sub0_26;
                div_den  = 14'd4700;
            end
            ST_P1_9: begin
                div_den = 14'd3730;
                s2_c    = -16'sd1150;
                s2_v    = {{2{m_c150_delta[23]}}, m_c150_delta};
                s3_c    = -16'sd3700;
                s3_v    = {m_c151_delta[24], m_c151_delta};
                if (tr_phi1) begin
                    s0_c = 16'sd3450;
                    s0_v = {{2{f5_hist[23]}}, f5_hist};
                    s1_c = 16'sd4700;
                    s1_v = sub1_26;
                end
            end
            ST_P1_10: begin
                s0_c    = 16'sd4700;
                s0_v    = sub0_26;
                div_den = 14'd3450;
            end
            ST_P1_11: begin
                rd_bank  = 3'd3;
                p_en     = 1'b1;
                p_neg    = tr_phi1;
                p_mask   = app_filter_amp;
                p_target = {f5_out[23], f5_out};
                div_den  = 14'd2750;
                if (tr_phi1) begin
                    s0_c = 16'sd2700;
                    s0_v = {{2{m_output[23]}}, m_output};
                end
            end
            default: ;
        endcase
    end

    // Shared 6-input multiplier tree (4 plate terms reused for s2/s3 when p_en==0)
    wire signed [24:0] rp0_s = $signed({rd_p0[23], rd_p0});
    wire signed [24:0] rp1_s = $signed({rd_p1[23], rd_p1});
    wire signed [24:0] rp2_s = $signed({rd_p2[23], rd_p2});
    wire signed [24:0] rp3_s = $signed({rd_p3[23], rd_p3});

    wire signed [24:0] pt0 = (p_en && p_mask[0]) ? (p_weighted ? rp0_s : (p_target - rp0_s)) : 25'sd0;
    wire signed [24:0] pt1 = (p_en && p_mask[1]) ? (p_weighted ? rp1_s : (p_target - rp1_s)) : 25'sd0;
    wire signed [24:0] pt2 = (p_en && p_mask[2]) ? (p_weighted ? rp2_s : (p_target - rp2_s)) : 25'sd0;
    wire signed [24:0] pt3 = (p_en && p_mask[3]) ? (p_weighted ? rp3_s : (p_target - rp3_s)) : 25'sd0;

    wire signed [15:0] sc0 = p_neg ? -$signed({4'd0, cap0}) : $signed({4'd0, cap0});
    wire signed [15:0] sc1 = p_neg ? -$signed({4'd0, cap1}) : $signed({4'd0, cap1});
    wire signed [15:0] sc2 = p_neg ? -$signed({4'd0, cap2}) : $signed({4'd0, cap2});
    wire signed [15:0] sc3 = p_neg ? -$signed({4'd0, cap3}) : $signed({4'd0, cap3});

    wire signed [15:0] mc0 = p_en ? sc0 : s2_c;
    wire signed [25:0] mv0 = p_en ? $signed({pt0[24], pt0}) : s2_v;
    wire signed [15:0] mc1 = p_en ? sc1 : s3_c;
    wire signed [25:0] mv1 = p_en ? $signed({pt1[24], pt1}) : s3_v;
    wire signed [25:0] mv2 = $signed({pt2[24], pt2});
    wire signed [25:0] mv3 = $signed({pt3[24], pt3});

    wire signed [41:0] prod0 = mc0 * mv0;
    wire signed [41:0] prod1 = mc1 * mv1;
    wire signed [41:0] prod2 = sc2 * mv2;
    wire signed [41:0] prod3 = sc3 * mv3;
    wire signed [41:0] prod4 = s0_c * s0_v;
    wire signed [41:0] prod5 = s1_c * s1_v;

    wire signed [43:0] div_num = $signed({{2{prod0[41]}}, prod0}) +
                                 $signed({{2{prod1[41]}}, prod1}) +
                                 $signed({{2{prod2[41]}}, prod2}) +
                                 $signed({{2{prod3[41]}}, prod3}) +
                                 $signed({{2{prod4[41]}}, prod4}) +
                                 $signed({{2{prod5[41]}}, prod5});

    wire [13:0]        half_den  = {1'b0, div_den[13:1]};
    wire signed [43:0] half_adj  = div_num[43] ? -$signed({30'd0, half_den}) : $signed({30'd0, half_den});
    wire signed [43:0] rounded   = div_num + half_adj;
    wire               div_neg   = rounded[43];
    wire [43:0]        rounded_u = rounded;
    wire [43:0]        abs_n     = div_neg ? (44'd0 - rounded_u) : rounded_u;
    wire [25:0]        m37_val   = recip_m37(div_den);
    wire [51:0]        mul_hi    = abs_n[36:11] * m37_val;
    wire [36:0]        mul_lo    = abs_n[10:0]  * m37_val;
    wire [62:0]        mul_full  = {mul_hi, 11'd0} + {26'd0, mul_lo};
    wire [23:0]        q0_mag    = {1'b0, mul_full[59:37]};
    wire [23:0]        q1_mag    = q0_mag + 24'd1;
    wire [37:0]        q1_prod   = q1_mag * div_den;
    wire [23:0]        q_mag     = ({6'd0, q1_prod} <= abs_n) ? q1_mag : q0_mag;
    wire signed [24:0] q_pos25   = $signed({1'b0, q_mag});
    wire signed [24:0] q_sgn25   = div_neg ? -q_pos25 : q_pos25;
    wire signed [23:0] q_signed  = q_sgn25[23:0];

    wire signed [23:0] div_q = (div_num == 44'sd0)               ? 24'sd0 :
                               (abs_n >= {7'd0, div_den, 23'd0}) ? (div_neg ? (-24'sd8388607 - 24'sd1) : 24'sd8388607) :
                               q_signed;

    // MLAB write-port signals (single write address/value + 4-bit per-plate enable)
    reg [2:0]          wr_bank;
    reg [3:0]          wr_mask;
    reg signed [23:0]  wr_val;

    always @(*) begin
        wr_bank = 3'd0;
        wr_mask = 4'h0;
        wr_val  = 24'sd0;
        case (t_state)
            ST_INIT:  begin wr_bank = init_idx; wr_mask = 4'hF;           wr_val = 24'sd0;          end
            ST_P0_1:  begin wr_bank = 3'd0;     wr_mask = app_voice_amp;  wr_val = 24'sd0;          end
            ST_P0_2:  begin wr_bank = 3'd4;     wr_mask = app_f1;         wr_val = 24'sd0;          end
            ST_P0_3:  begin wr_bank = 3'd6;     wr_mask = app_f3;         wr_val = 24'sd0;          end
            ST_P0_4:  begin wr_bank = 3'd3;     wr_mask = app_filter_amp; wr_val = f5_out;          end
            ST_P0_5:  begin wr_bank = 3'd1;     wr_mask = app_fric_amp;   wr_val = app_fric_drive;  end
            ST_P0_6:  begin
                wr_bank = 3'd2;
                wr_mask = (tr_phi0 || (f2q_new_mask != 4'h0)) ? app_f2q : 4'h0;
                wr_val  = div_q;
            end
            ST_P0_7:  begin wr_bank = 3'd5;     wr_mask = app_f2;         wr_val = f2_hist;         end
            ST_P0_9:  begin wr_bank = 3'd7;     wr_mask = app_f4;         wr_val = f4_hist;         end

            ST_P1_1:  begin wr_bank = 3'd1;     wr_mask = app_fric_amp;   wr_val = 24'sd0;          end
            ST_P1_2:  begin wr_bank = 3'd2;     wr_mask = app_f2q;        wr_val = 24'sd0;          end
            ST_P1_3:  begin wr_bank = 3'd5;     wr_mask = app_f2;         wr_val = 24'sd0;          end
            ST_P1_4:  begin wr_bank = 3'd0;     wr_mask = app_voice_amp;  wr_val = app_voice_drive; end
            ST_P1_5:  begin wr_bank = 3'd7;     wr_mask = app_f4;         wr_val = 24'sd0;          end
            ST_P1_6:  begin wr_bank = 3'd4;     wr_mask = app_f1;         wr_val = f1_hist;         end
            ST_P1_8:  begin wr_bank = 3'd6;     wr_mask = app_f3;         wr_val = f3_hist;         end
            ST_P1_11: begin wr_bank = 3'd3;     wr_mask = app_filter_amp; wr_val = f5_out;          end
            default: ;
        endcase
    end

    // Shared post-divider 26-bit accumulator + saturator across all t_state steps
    reg signed [23:0] acc_base;
    reg               acc_sub;
    always @(*) begin
        acc_base = 24'sd0;
        acc_sub  = 1'b0;
        case (t_state)
            ST_P0_1, ST_P0_3, ST_P1_2:          begin acc_base = m_fric2_source; acc_sub = 1'b0; end
            ST_P0_2, ST_P0_4, ST_P1_1, ST_P1_3: begin acc_base = m_fric2_shape;  acc_sub = 1'b0; end
            ST_P0_5:                            begin acc_base = m_fric1;        acc_sub = 1'b1; end
            ST_P0_7:                            begin acc_base = f2_out;         acc_sub = 1'b1; end
            ST_P0_9:                            begin acc_base = f4_out;         acc_sub = 1'b1; end
            ST_P1_4:                            begin acc_base = m_voice;        acc_sub = 1'b1; end
            ST_P1_5:                            begin acc_base = f1_hist;        acc_sub = 1'b0; end
            ST_P1_6:                            begin acc_base = f1_out;         acc_sub = 1'b1; end
            ST_P1_7:                            begin acc_base = f3_hist;        acc_sub = 1'b0; end
            ST_P1_8:                            begin acc_base = f3_out;         acc_sub = 1'b1; end
            ST_P1_9:                            begin acc_base = f5_hist;        acc_sub = 1'b0; end
            ST_P1_10:                           begin acc_base = f5_out;         acc_sub = 1'b1; end
            ST_P1_11:                           begin acc_base = m_output;       acc_sub = 1'b1; end
            default: ;
        endcase
    end
    wire signed [25:0] acc_base_26 = $signed({{2{acc_base[23]}}, acc_base});
    wire signed [25:0] acc_divq_26 = acc_sub ? -$signed({{2{div_q[23]}}, div_q}) : $signed({{2{div_q[23]}}, div_q});
    wire signed [23:0] acc_sat     = sat24(acc_base_26 + acc_divq_26);

    always @(posedge clk) begin
        if (wr_mask[0]) plate_ram0[wr_bank] <= wr_val;
        if (wr_mask[1]) plate_ram1[wr_bank] <= wr_val;
        if (wr_mask[2]) plate_ram2[wr_bank] <= wr_val;
        if (wr_mask[3]) plate_ram3[wr_bank] <= wr_val;
        rd_p0 <= plate_ram0[next_rd_bank];
        rd_p1 <= plate_ram1[next_rd_bank];
        rd_p2 <= plate_ram2[next_rd_bank];
        rd_p3 <= plate_ram3[next_rd_bank];
    end

    wire ev_changed = ev_phase_edge ||
                      (ev_phase       != app_phase) ||
                      (ev_fric1       != app_fric1) ||
                      (ev_fric2       != app_fric2) ||
                      (ev_f1          != app_f1) ||
                      (ev_f2          != app_f2) ||
                      (ev_f2q         != app_f2q) ||
                      (ev_f3          != app_f3) ||
                      (ev_f4          != app_f4) ||
                      (ev_voice_amp   != app_voice_amp) ||
                      (ev_fric_amp    != app_fric_amp) ||
                      (ev_filter_amp  != app_filter_amp) ||
                      (ev_voice_drive != app_voice_drive) ||
                      (ev_fric_drive  != app_fric_drive);

    always @(posedge clk) begin
        if (cold_reset || (SSI263_AP && reset)) begin
            t_state          <= ST_INIT;
            init_idx         <= 3'd0;
            has_excitation   <= 1'b0;
            app_phase        <= 1'b0;
            app_output_open  <= 1'b1;
            app_fric1        <= 1'b1;
            app_fric2        <= 1'b0;
            app_f1           <= 4'd0;
            app_f2           <= 4'd0;
            app_f2q          <= 4'd0;
            app_f3           <= 4'd0;
            app_f4           <= 4'd0;
            app_voice_amp    <= 4'd0;
            app_fric_amp     <= 4'd0;
            app_filter_amp   <= 4'd0;
            app_voice_drive  <= 24'sd0;
            app_fric_drive   <= 24'sd0;

            tr_phi0          <= 1'b0;
            tr_phi1          <= 1'b0;
            tr_old_f2q       <= 4'd0;
            tr_old_fric      <= 24'sd0;
            tr_old_voice     <= 24'sd0;
            tr_old_f1        <= 24'sd0;
            tr_delta         <= 24'sd0;
            tr_edge_delta    <= 24'sd0;

            m_voice          <= 24'sd0;
            m_fric1          <= 24'sd0;
            m_fric2_source   <= 24'sd0;
            m_fric2_shape    <= 24'sd0;
            m_c143_plate     <= 24'sd0;
            m_c151_plate     <= 24'sd0;
            m_c150_delta     <= 24'sd0;
            m_c151_delta     <= 25'sd0;
            m_output         <= 24'sd0;
            m_reconstruction <= 24'sd0;

            f1_out <= 24'sd0; f1_hist <= 24'sd0; f1_fixed <= 24'sd0;
            f2_out <= 24'sd0; f2_hist <= 24'sd0; f2_fixed <= 24'sd0;
            f3_out <= 24'sd0; f3_hist <= 24'sd0; f3_fixed <= 24'sd0;
            f4_out <= 24'sd0; f4_hist <= 24'sd0; f4_fixed <= 24'sd0;
            f5_out <= 24'sd0; f5_hist <= 24'sd0; f5_fixed <= 24'sd0;
        end else begin
            case (t_state)
                ST_INIT: begin
                    if (init_idx == 3'd7)
                        t_state <= ST_IDLE;
                    else
                        init_idx <= init_idx + 3'd1;
                end

                ST_IDLE: begin
                    if (tract_go) begin
                        if (!has_excitation && ev_voice_drive == 24'sd0 && ev_fric_drive == 24'sd0) begin
                            app_phase       <= ev_phase;
                            app_output_open <= ev_output_open;
                            app_fric1       <= ev_fric1;
                            app_fric2       <= ev_fric2;
                            app_f1          <= ev_f1;
                            app_f2          <= ev_f2;
                            app_f2q         <= ev_f2q;
                            app_f3          <= ev_f3;
                            app_f4          <= ev_f4;
                            app_voice_amp   <= ev_voice_amp;
                            app_fric_amp    <= ev_fric_amp;
                            app_filter_amp  <= ev_filter_amp;
                            app_voice_drive <= ev_voice_drive;
                            app_fric_drive  <= ev_fric_drive;
                        end else begin
                            has_excitation <= 1'b1;
                            if (!ev_changed) begin
                                if (ev_output_open)
                                    m_reconstruction <= m_output;
                                app_output_open <= ev_output_open;
                            end else begin
                                tr_phi0       <= ev_phase_edge && !ev_phase;
                                tr_phi1       <= ev_phase_edge &&  ev_phase;
                                tr_old_f2q    <= app_f2q;
                                tr_old_fric   <= app_fric_drive;

                                app_phase       <= ev_phase;
                                app_output_open <= ev_output_open;
                                app_fric1       <= ev_fric1;
                                app_fric2       <= ev_fric2;
                                app_f1          <= ev_f1;
                                app_f2          <= ev_f2;
                                app_f2q         <= ev_f2q;
                                app_f3          <= ev_f3;
                                app_f4          <= ev_f4;
                                app_voice_amp   <= ev_voice_amp;
                                app_fric_amp    <= ev_fric_amp;
                                app_filter_amp  <= ev_filter_amp;
                                app_voice_drive <= ev_voice_drive;
                                app_fric_drive  <= ev_fric_drive;

                                if (!ev_phase) begin
                                    m_voice  <= 24'sd0;
                                    f1_fixed <= 24'sd0;
                                    f3_fixed <= 24'sd0;
                                    f5_fixed <= 24'sd0;
                                    t_state  <= ST_P0_1;
                                end else begin
                                    m_fric1      <= 24'sd0;
                                    f2_fixed     <= 24'sd0;
                                    f4_fixed     <= 24'sd0;
                                    if (ev_fric1)
                                        m_c143_plate <= 24'sd0;
                                    tr_old_voice <= m_voice;
                                    t_state      <= ST_P1_1;
                                end
                            end
                        end
                    end
                end

                // Phi0 Sequential Charge-Transfer Steps (9 ticks)
                ST_P0_1: begin
                    if (tr_phi0) begin
                        tr_delta       <= div_q;
                        m_fric2_source <= acc_sat;
                    end
                    t_state <= ST_P0_2;
                end
                ST_P0_2: begin
                    if (tr_phi0)
                        m_fric2_shape <= acc_sat;
                    t_state <= ST_P0_3;
                end
                ST_P0_3: begin
                    tr_edge_delta  <= div_q;
                    m_fric2_source <= acc_sat;
                    m_c150_delta   <= 24'sd0;
                    m_c151_delta   <= 25'sd0;
                    t_state        <= ST_P0_4;
                end
                ST_P0_4: begin
                    m_fric2_shape <= acc_sat;
                    if (app_fric2)
                        m_c151_plate <= m_fric2_source;
                    t_state <= ST_P0_5;
                end
                ST_P0_5: begin
                    m_fric1 <= acc_sat;
                    t_state <= ST_P0_6;
                end
                ST_P0_6: begin
                    if (tr_phi0 || (f2q_new_mask != 4'h0))
                        f2_hist <= div_q;
                    t_state <= ST_P0_7;
                end
                ST_P0_7: begin
                    f2_out   <= acc_sat;
                    f2_fixed <= f2_hist;
                    if (app_fric1)
                        m_c143_plate <= m_fric1;
                    t_state  <= ST_P0_8;
                end
                ST_P0_8: begin
                    if (tr_phi0)
                        f4_hist <= div_q;
                    t_state <= ST_P0_9;
                end
                ST_P0_9: begin
                    f4_out   <= acc_sat;
                    f4_fixed <= f4_hist;
                    if (app_output_open)
                        m_reconstruction <= m_output;
                    t_state  <= ST_IDLE;
                end

                // Phi1 Sequential Charge-Transfer Steps (11 ticks)
                ST_P1_1: begin
                    if (tr_phi1)
                        m_fric2_shape <= acc_sat;
                    t_state <= ST_P1_2;
                end
                ST_P1_2: begin
                    tr_edge_delta  <= div_q;
                    m_fric2_source <= acc_sat;
                    m_c150_delta   <= div_q;
                    t_state        <= ST_P1_3;
                end
                ST_P1_3: begin
                    m_fric2_shape <= acc_sat;
                    m_c151_delta  <= app_fric2 ? sub1_25 : 25'sd0;
                    if (app_fric2)
                        m_c151_plate <= m_fric2_source;
                    t_state <= ST_P1_4;
                end
                ST_P1_4: begin
                    m_voice <= acc_sat;
                    t_state <= ST_P1_5;
                end
                ST_P1_5: begin
                    f1_hist   <= tr_phi1 ? div_q : acc_sat;
                    tr_old_f1 <= f1_out;
                    t_state   <= ST_P1_6;
                end
                ST_P1_6: begin
                    f1_out   <= acc_sat;
                    f1_fixed <= f1_hist;
                    t_state  <= ST_P1_7;
                end
                ST_P1_7: begin
                    f3_hist <= tr_phi1 ? div_q : acc_sat;
                    t_state <= ST_P1_8;
                end
                ST_P1_8: begin
                    f3_out   <= acc_sat;
                    f3_fixed <= f3_hist;
                    t_state  <= ST_P1_9;
                end
                ST_P1_9: begin
                    f5_hist <= tr_phi1 ? div_q : acc_sat;
                    t_state <= ST_P1_10;
                end
                ST_P1_10: begin
                    f5_out   <= acc_sat;
                    f5_fixed <= f5_hist;
                    t_state  <= ST_P1_11;
                end
                ST_P1_11: begin
                    m_output <= tr_phi1 ? div_q : acc_sat;
                    if (app_output_open)
                        m_reconstruction <= tr_phi1 ? div_q : acc_sat;
                    t_state <= ST_IDLE;
                end

                default: t_state <= ST_IDLE;
            endcase
        end
    end

    wire signed [31:0] scaled_out  = m_reconstruction * OUTPUT_GAIN;
    wire signed [30:0] shifted_out = scaled_out[31:1];
    assign audio_out = (shifted_out > 31'sd32767)  ? 16'sh7FFF :
                       (shifted_out < -31'sd32768) ? 16'sh8000 : shifted_out[15:0];

endmodule
/* verilator lint_on UNUSEDSIGNAL */
/* verilator lint_on DECLFILENAME */
