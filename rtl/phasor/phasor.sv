/* verilator lint_off DECLFILENAME */
/* verilator lint_off PINCONNECTEMPTY */
// Applied Engineering Phasor 12-Voice Stereo Sound Card (Phasor / Mockingboard / Echo+)
// Reference: Applied Engineering Phasor manual & PH1/PH2 PAL/GAL equations;
// Sweet Micro Systems Mockingboard Sound II & Sound/Speech I schematics.

module phasor_speech (
    input  wire               clk,
    input  wire               reset,
    input  wire               cold_reset,
    input  wire               ph0_en,
    input  wire               bus_ce,
    input  wire               ssi1_wr_sel,
    input  wire               ssi2_wr_sel,
    input  wire        [2:0]  reg_addr,
    input  wire        [7:0]  din,
    input  wire               sc01_wr_sel,
    input  wire        [7:0]  sc01_din,
    output wire               ssi1_d7,
    output wire               ssi2_d7,
    output wire               ssi1_ar_n,
    output wire               ssi2_ar_n,
    output wire               sc01_ar,
    output wire               ssi1_native_used,
    output wire               ssi2_native_used,
    output wire signed [15:0] ssi1_audio,
    output wire signed [15:0] ssi2_audio
);

    wire [8:0] ssi1_rom_addr;
    wire [7:0] ssi1_rom_data;
    wire [8:0] ssi2_rom_addr;
    wire [7:0] ssi2_rom_data;

    ssi263_rom ssi_rom_inst (
        .clk    (clk),
        .addr_a (ssi1_rom_addr),
        .data_a (ssi1_rom_data),
        .addr_b (ssi2_rom_addr),
        .data_b (ssi2_rom_data)
    );

    ssi263 #(
        .SSI263_AP   (1'b1),
        .ENABLE_SC01 (1'b0)
    ) ssi263_1 (
        .clk         (clk),
        .reset       (reset),
        .cold_reset  (cold_reset),
        .ph0_en      (ph0_en),
        .bus_ce      (bus_ce),
        .wr_sel      (ssi1_wr_sel),
        .reg_addr    (reg_addr),
        .din         (din),
        .sc01_wr_sel (1'b0),
        .sc01_din    (8'h00),
        .rom_addr    (ssi1_rom_addr),
        .rom_data    (ssi1_rom_data),
        .d7          (ssi1_d7),
        .ar_n        (ssi1_ar_n),
        .sc01_ar     (),
        .native_used (ssi1_native_used),
        .audio_out   (ssi1_audio)
    );

    ssi263 #(
        .SSI263_AP   (1'b1),
        .ENABLE_SC01 (1'b1)
    ) ssi263_2 (
        .clk         (clk),
        .reset       (reset),
        .cold_reset  (cold_reset),
        .ph0_en      (ph0_en),
        .bus_ce      (bus_ce),
        .wr_sel      (ssi2_wr_sel),
        .reg_addr    (reg_addr),
        .din         (din),
        .sc01_wr_sel (sc01_wr_sel),
        .sc01_din    (sc01_din),
        .rom_addr    (ssi2_rom_addr),
        .rom_data    (ssi2_rom_data),
        .d7          (ssi2_d7),
        .ar_n        (ssi2_ar_n),
        .sc01_ar     (sc01_ar),
        .native_used (ssi2_native_used),
        .audio_out   (ssi2_audio)
    );

endmodule

module phasor_card (
    input  wire               clk,
    input  wire               reset,
    input  wire               cold_reset,
    input  wire               ph0_en,
    input  wire               q3_en,
    input  wire               bus_ce,
    input  wire        [1:0]  card_mode,  // 0=Off, 1=Phasor (SW), 2=Mockingboard, 3=Echo+
    input  wire        [1:0]  vol_sel,    // 0=100%, 1=75%, 2=50%, 3=25%
    input  wire               io_sel,     // /IOSEL ($Cn00-$CnFF)
    input  wire               dev_sel,    // /DEVSEL ($C0n0-$C0nF)
    input  wire               we,         // 1=write, 0=read
    input  wire        [7:0]  addr,
    input  wire        [7:0]  din,
    input  wire        [7:0]  float_bus,
    output reg         [7:0]  dout,
    output reg                dout_oe,
    output wire               irq,
    output wire signed [15:0] audio_l,
    output wire signed [15:0] audio_r,

    output wire               ssi1_wr_sel,
    output wire               ssi2_wr_sel,
    output wire        [2:0]  ssi_reg_addr,
    output wire        [7:0]  ssi_din,
    output wire               sc01_wr_sel,
    output wire        [7:0]  sc01_din,
    input  wire               ssi1_d7,
    input  wire               ssi2_d7,
    input  wire               ssi1_ar_n,
    input  wire               ssi2_ar_n,
    input  wire               sc01_ar,
    input  wire               ssi1_native_used,
    input  wire               ssi2_native_used,
    input  wire signed [15:0] ssi1_audio,
    input  wire signed [15:0] ssi2_audio
);

    localparam [2:0] MODE_MB     = 3'b000;
    localparam [2:0] MODE_PHASOR = 3'b101;
    localparam [2:0] MODE_ECHO   = 3'b111;

    wire card_en = (card_mode != 2'd0);

    // PH1 GAL 3-bit mode register ($C0n0-$C0nF read/write) & DIP switch locks
    reg [2:0] gal_mode;
    initial gal_mode = MODE_MB;

    always @(posedge clk) begin
        if (reset || !card_en) begin
            gal_mode <= MODE_MB;
        end else if (bus_ce && dev_sel && (card_mode == 2'd1)) begin
            gal_mode <= (addr[3] ? 3'b000 : gal_mode) | addr[2:0];
        end
    end

    wire [2:0] eff_mode = (card_mode == 2'd2) ? MODE_MB :
                          (card_mode == 2'd3) ? MODE_ECHO :
                          (card_mode == 2'd1) ? gal_mode : MODE_MB;

    wire psg_ce = (eff_mode == MODE_PHASOR) ? q3_en : ph0_en;

    // $Cn00-$CnFF (/IOSEL) VIA chip-select decode
    reg via1_cs;
    reg via2_cs;

    always @(*) begin
        via1_cs = 1'b0;
        via2_cs = 1'b0;
        if (card_en && io_sel) begin
            case (eff_mode)
                MODE_MB: begin
                    via1_cs = ~addr[7];
                    via2_cs =  addr[7];
                end
                MODE_PHASOR: begin
                    via1_cs = addr[4];
                    via2_cs = addr[7];
                end
                MODE_ECHO: begin
                    via1_cs = 1'b0;
                    via2_cs = 1'b1;
                end
                default: begin
                    via1_cs = 1'b0;
                    via2_cs = 1'b0;
                end
            endcase
        end
    end

    // Speech socket decode ($Cn40 Primary, $Cn20 Secondary, $Cn60 Both) &
    // Votrax SC-01A decode on VIA1 ORB ($Cn00, PCR[7:4]=$B -> VIA1.CB1)
    wire [7:0] via1_ddrb;
    wire [7:0] via1_pcr;

    assign ssi1_wr_sel  = card_en && io_sel && we && (eff_mode != MODE_ECHO) && addr[6];
    assign ssi2_wr_sel  = card_en && io_sel && we && (eff_mode != MODE_ECHO) && addr[5];
    assign ssi_reg_addr = addr[2:0];
    assign ssi_din      = din;

    wire   ssi_rd_sel   = card_en && io_sel && !we &&
                          (eff_mode == MODE_PHASOR) &&
                          !addr[7] && !addr[4] && (addr[6] || addr[5]);

    assign sc01_wr_sel  = card_en && io_sel && we &&
                          (eff_mode == MODE_MB) &&
                          !addr[7] && !addr[6] && !addr[5] && (addr[3:0] == 4'h0) &&
                          (via1_pcr[7:4] == 4'hB);
    assign sc01_din     = (din & via1_ddrb) | (~via1_ddrb);

    wire   ssi_rd_d7      = (addr[6] & ssi1_d7) | (addr[5] & ssi2_d7);
    wire   via1_ca1       = (eff_mode == MODE_MB) ? ssi2_ar_n : 1'b1;
    wire   via1_cb1       = (eff_mode == MODE_MB) ? sc01_ar   : 1'b1;
    wire   via2_ca1       = (eff_mode == MODE_MB) ? ssi1_ar_n : 1'b1;
    wire   ssi_direct_irq = (eff_mode == MODE_PHASOR) && ((~ssi1_ar_n) | (~ssi2_ar_n));

    // 2x Rockwell R6522 VIAs
    wire [7:0] via1_dout;
    wire [7:0] via2_dout;
    wire       via1_irq;
    wire       via2_irq;

    wire [7:0] via1_pa_in;
    wire [7:0] via1_pa_out;
    wire [7:0] via1_pb_out;

    wire [7:0] via2_pa_in;
    wire [7:0] via2_pa_out;
    wire [7:0] via2_pb_out;

    via6522 via1 (
        .clk        (clk),
        .reset      (reset | ~card_en),
        .cold_reset (cold_reset | ~card_en),
        .ph0_en     (ph0_en),
        .bus_ce     (bus_ce),
        .cs         (via1_cs),
        .we         (we),
        .addr       (addr[3:0]),
        .din        (din),
        .dout       (via1_dout),
        .irq        (via1_irq),
        .pa_in      (via1_pa_in),
        .pa_out     (via1_pa_out),
        .ddra       (),
        .pb_in      (8'hFF),
        .pb_out     (via1_pb_out),
        .ddrb       (via1_ddrb),
        .ca1_in     (via1_ca1),
        .ca2_in     (1'b1),
        .ca2_out    (),
        .ca2_oe     (),
        .cb1_in     (via1_cb1),
        .cb1_out    (),
        .cb1_oe     (),
        .cb2_in     (1'b1),
        .cb2_out    (),
        .cb2_oe     (),
        .pcr_out    (via1_pcr)
    );

    via6522 via2 (
        .clk        (clk),
        .reset      (reset | ~card_en),
        .cold_reset (cold_reset | ~card_en),
        .ph0_en     (ph0_en),
        .bus_ce     (bus_ce),
        .cs         (via2_cs),
        .we         (we),
        .addr       (addr[3:0]),
        .din        (din),
        .dout       (via2_dout),
        .irq        (via2_irq),
        .pa_in      (via2_pa_in),
        .pa_out     (via2_pa_out),
        .ddra       (),
        .pb_in      (8'hFF),
        .pb_out     (via2_pb_out),
        .ddrb       (),
        .ca1_in     (via2_ca1),
        .ca2_in     (1'b1),
        .ca2_out    (),
        .ca2_oe     (),
        .cb1_in     (1'b1),
        .cb1_out    (),
        .cb1_oe     (),
        .cb2_in     (1'b1),
        .cb2_out    (),
        .cb2_oe     (),
        .pcr_out    ()
    );

    assign irq = card_en & (via1_irq | via2_irq | ssi_direct_irq);

    // CPU data bus output mux (dout_oe=0 leaves Apple II data bus floating)
    always @(*) begin
        dout    = 8'h00;
        dout_oe = 1'b0;
        if (card_en && io_sel && !we) begin
            if (via1_cs && via2_cs) begin
                dout    = via1_dout | via2_dout;
                dout_oe = 1'b1;
            end else if (via1_cs) begin
                dout    = via1_dout;
                dout_oe = 1'b1;
            end else if (via2_cs) begin
                dout    = via2_dout;
                dout_oe = 1'b1;
            end else if (ssi_rd_sel) begin
                dout    = {ssi_rd_d7, float_bus[6:0]};
                dout_oe = 1'b1;
            end
        end
    end

    // PH2 GAL chip-select latches & 4x GI AY-3-8913 PSGs
    wire       ay_a_rst_n = card_en & ~reset & via1_pb_out[2];
    wire       cs_a1_req  = ~via1_pb_out[4];
    wire       cs_a2_req  = ~via1_pb_out[3];
    wire [1:0] func_a     =  via1_pb_out[1:0];

    wire       ay_b_rst_n = card_en & ~reset & via2_pb_out[2];
    wire       cs_b1_req  = ~via2_pb_out[4];
    wire       cs_b2_req  = ~via2_pb_out[3];
    wire [1:0] func_b     =  via2_pb_out[1:0];

    reg q_a1, q_a2;
    reg q_b1, q_b2;
    initial begin
        q_a1 = 1'b0;
        q_a2 = 1'b0;
        q_b1 = 1'b0;
        q_b2 = 1'b0;
    end

    always @(posedge clk) begin
        if (!ay_a_rst_n) begin
            q_a1 <= 1'b0;
            q_a2 <= 1'b0;
        end else if (func_a == 2'b11) begin
            if (eff_mode == MODE_MB) begin
                q_a1 <= 1'b1;
                q_a2 <= 1'b0;
            end else if (eff_mode == MODE_PHASOR && (cs_a1_req | cs_a2_req)) begin
                q_a1 <= 1'b1;
                q_a2 <= cs_a2_req;
            end
        end

        if (!ay_b_rst_n) begin
            q_b1 <= 1'b0;
            q_b2 <= 1'b0;
        end else if (func_b == 2'b11) begin
            if (eff_mode == MODE_MB) begin
                q_b1 <= 1'b1;
                q_b2 <= 1'b0;
            end else if (eff_mode == MODE_PHASOR && (cs_b1_req | cs_b2_req)) begin
                q_b1 <= 1'b1;
                q_b2 <= cs_b2_req;
            end
        end
    end

    wire cs_ay1 = (eff_mode == MODE_MB)     ? 1'b1 :
                  (eff_mode == MODE_PHASOR) ? ((func_a == 2'b11) ? (cs_a1_req | cs_a2_req) : (q_a1 & cs_a1_req)) :
                  1'b0;

    wire cs_ay2 = (eff_mode == MODE_PHASOR) ? ((func_a == 2'b11) ? cs_a2_req : (q_a2 & (cs_a1_req | cs_a2_req))) :
                  1'b0;

    wire cs_ay3 = (eff_mode == MODE_MB)     ? 1'b1 :
                  (eff_mode == MODE_PHASOR) ? ((func_b == 2'b11) ? (cs_b1_req | cs_b2_req) : (q_b1 & cs_b1_req)) :
                  (eff_mode == MODE_ECHO)   ? cs_b1_req :
                  1'b0;

    wire cs_ay4 = (eff_mode == MODE_PHASOR) ? ((func_b == 2'b11) ? cs_b2_req : (q_b2 & (cs_b1_req | cs_b2_req))) :
                  (eff_mode == MODE_ECHO)   ? cs_b2_req :
                  1'b0;

    wire [7:0]  ay1_dout, ay2_dout, ay3_dout, ay4_dout;
    wire        ay1_oe,   ay2_oe,   ay3_oe,   ay4_oe;
    wire [14:0] ay1_snd,  ay2_snd,  ay3_snd,  ay4_snd;

    ay8913 ay1 (
        .clk       (clk),
        .reset_n   (ay_a_rst_n),
        .psg_ce    (psg_ce),
        .cs        (cs_ay1),
        .func      (func_a),
        .da_in     (via1_pa_out),
        .da_out    (ay1_dout),
        .da_oe     (ay1_oe),
        .sound_out (ay1_snd)
    );

    ay8913 ay2 (
        .clk       (clk),
        .reset_n   (ay_a_rst_n),
        .psg_ce    (psg_ce),
        .cs        (cs_ay2),
        .func      (func_a),
        .da_in     (via1_pa_out),
        .da_out    (ay2_dout),
        .da_oe     (ay2_oe),
        .sound_out (ay2_snd)
    );

    ay8913 ay3 (
        .clk       (clk),
        .reset_n   (ay_b_rst_n),
        .psg_ce    (psg_ce),
        .cs        (cs_ay3),
        .func      (func_b),
        .da_in     (via2_pa_out),
        .da_out    (ay3_dout),
        .da_oe     (ay3_oe),
        .sound_out (ay3_snd)
    );

    ay8913 ay4 (
        .clk       (clk),
        .reset_n   (ay_b_rst_n),
        .psg_ce    (psg_ce),
        .cs        (cs_ay4),
        .func      (func_b),
        .da_in     (via2_pa_out),
        .da_out    (ay4_dout),
        .da_oe     (ay4_oe),
        .sound_out (ay4_snd)
    );

    assign via1_pa_in = (ay1_oe & ay2_oe) ? (ay1_dout | ay2_dout) :
                        ay1_oe            ? ay1_dout :
                        ay2_oe            ? ay2_dout :
                        8'hFF;

    assign via2_pa_in = (ay3_oe & ay4_oe) ? (ay3_dout | ay4_dout) :
                        ay3_oe            ? ay3_dout :
                        ay4_oe            ? ay4_dout :
                        8'hFF;

    // Stereo / Echo+ dual-mono mixer, ~10.2 kHz RC LPF, ~20 Hz AC coupler & volume
    reg [15:0] raw_psg_l;
    reg [15:0] raw_psg_r;

    always @(*) begin
        case (eff_mode)
            MODE_MB: begin
                raw_psg_l = {1'b0, ay1_snd};
                raw_psg_r = {1'b0, ay3_snd};
            end
            MODE_PHASOR: begin
                raw_psg_l = {1'b0, ay1_snd} + {1'b0, ay2_snd};
                raw_psg_r = {1'b0, ay3_snd} + {1'b0, ay4_snd};
            end
            MODE_ECHO: begin
                raw_psg_l = {1'b0, ay3_snd} + {1'b0, ay4_snd};
                raw_psg_r = {1'b0, ay3_snd} + {1'b0, ay4_snd};
            end
            default: begin
                raw_psg_l = 16'd0;
                raw_psg_r = 16'd0;
            end
        endcase
    end

    reg signed [24:0] lpf_l;
    reg signed [24:0] lpf_r;
    reg signed [24:0] dc_l;
    reg signed [24:0] dc_r;

    initial begin
        lpf_l = 25'sd0;
        lpf_r = 25'sd0;
        dc_l  = 25'sd0;
        dc_r  = 25'sd0;
    end

    wire signed [24:0] target_l = $signed({1'b0, raw_psg_l, 8'd0});
    wire signed [24:0] target_r = $signed({1'b0, raw_psg_r, 8'd0});

    always @(posedge clk) begin
        if (cold_reset || !card_en) begin
            lpf_l <= 25'sd0;
            lpf_r <= 25'sd0;
            dc_l  <= 25'sd0;
            dc_r  <= 25'sd0;
        end else begin
            if (q3_en) begin
                lpf_l <= lpf_l + ((target_l - lpf_l) >>> 5);
                lpf_r <= lpf_r + ((target_r - lpf_r) >>> 5);
            end
            if (ph0_en) begin
                dc_l <= dc_l + ((lpf_l - dc_l) >>> 13);
                dc_r <= dc_r + ((lpf_r - dc_r) >>> 13);
            end
        end
    end

    wire signed [24:0] ac_diff_l = lpf_l - dc_l;
    wire signed [24:0] ac_diff_r = lpf_r - dc_r;
    wire signed [17:0] ac_raw_l  = {ac_diff_l[24], ac_diff_l[24:8]};
    wire signed [17:0] ac_psg_r  = {ac_diff_r[24], ac_diff_r[24:8]};
    wire signed [17:0] ac_psg_l  = (eff_mode == MODE_ECHO) ? ac_psg_r : ac_raw_l;

    wire               dual_ssi_stereo = ssi1_native_used & ssi2_native_used;
    wire signed [16:0] ssi_mono_sum    = $signed({ssi1_audio[15], ssi1_audio}) +
                                         $signed({ssi2_audio[15], ssi2_audio});
    wire signed [16:0] speech_l        = (eff_mode == MODE_ECHO) ? 17'sd0 :
                                         dual_ssi_stereo         ? $signed({ssi2_audio[15], ssi2_audio}) :
                                                                   ssi_mono_sum;
    wire signed [16:0] speech_r        = (eff_mode == MODE_ECHO) ? 17'sd0 :
                                         dual_ssi_stereo         ? $signed({ssi1_audio[15], ssi1_audio}) :
                                                                   ssi_mono_sum;

    wire signed [18:0] sum_l = $signed({ac_psg_l[17], ac_psg_l}) + $signed({{2{speech_l[16]}}, speech_l});
    wire signed [18:0] sum_r = $signed({ac_psg_r[17], ac_psg_r}) + $signed({{2{speech_r[16]}}, speech_r});

    reg signed [18:0] scaled_l;
    reg signed [18:0] scaled_r;

    always @(*) begin
        case (vol_sel)
            2'd0: begin
                scaled_l = sum_l;
                scaled_r = sum_r;
            end
            2'd1: begin
                scaled_l = (sum_l >>> 1) + (sum_l >>> 2);
                scaled_r = (sum_r >>> 1) + (sum_r >>> 2);
            end
            2'd2: begin
                scaled_l = (sum_l >>> 1);
                scaled_r = (sum_r >>> 1);
            end
            2'd3: begin
                scaled_l = (sum_l >>> 2);
                scaled_r = (sum_r >>> 2);
            end
        endcase
    end

    wire signed [15:0] sat_l = (scaled_l > 19'sd32767)  ? 16'sh7FFF :
                               (scaled_l < -19'sd32768) ? 16'sh8000 : scaled_l[15:0];
    wire signed [15:0] sat_r = (scaled_r > 19'sd32767)  ? 16'sh7FFF :
                               (scaled_r < -19'sd32768) ? 16'sh8000 : scaled_r[15:0];

    assign audio_l = card_en ? sat_l : 16'sd0;
    assign audio_r = card_en ? sat_r : 16'sd0;

    wire _unused_ok = &{1'b0, float_bus[7], via1_pcr[3:0], via1_pb_out[7:5], via2_pb_out[7:5],
                        ac_diff_l[7:0], ac_diff_r[7:0]};

endmodule

module phasor (
    input  wire               clk,
    input  wire               reset,
    input  wire               cold_reset,
    input  wire               ph0_en,
    input  wire               q3_en,
    input  wire               bus_ce,
    input  wire        [1:0]  card_mode,
    input  wire        [1:0]  vol_sel,
    input  wire               io_sel,
    input  wire               dev_sel,
    input  wire               we,
    input  wire        [7:0]  addr,
    input  wire        [7:0]  din,
    input  wire        [7:0]  float_bus,
    output wire        [7:0]  dout,
    output wire               dout_oe,
    output wire               irq,
    output wire signed [15:0] audio_l,
    output wire signed [15:0] audio_r
);

    wire               card_en = (card_mode != 2'd0);
    wire               ssi1_wr_sel;
    wire               ssi2_wr_sel;
    wire        [2:0]  ssi_reg_addr;
    wire        [7:0]  ssi_din;
    wire               sc01_wr_sel;
    wire        [7:0]  sc01_din;
    wire               ssi1_d7;
    wire               ssi2_d7;
    wire               ssi1_ar_n;
    wire               ssi2_ar_n;
    wire               sc01_ar;
    wire               ssi1_native_used;
    wire               ssi2_native_used;
    wire signed [15:0] ssi1_audio;
    wire signed [15:0] ssi2_audio;

    phasor_speech speech_inst (
        .clk              (clk),
        .reset            (reset),
        .cold_reset       (cold_reset | ~card_en),
        .ph0_en           (ph0_en),
        .bus_ce           (bus_ce),
        .ssi1_wr_sel      (ssi1_wr_sel),
        .ssi2_wr_sel      (ssi2_wr_sel),
        .reg_addr         (ssi_reg_addr),
        .din              (ssi_din),
        .sc01_wr_sel      (sc01_wr_sel),
        .sc01_din         (sc01_din),
        .ssi1_d7          (ssi1_d7),
        .ssi2_d7          (ssi2_d7),
        .ssi1_ar_n        (ssi1_ar_n),
        .ssi2_ar_n        (ssi2_ar_n),
        .sc01_ar          (sc01_ar),
        .ssi1_native_used (ssi1_native_used),
        .ssi2_native_used (ssi2_native_used),
        .ssi1_audio       (ssi1_audio),
        .ssi2_audio       (ssi2_audio)
    );

    phasor_card card_inst (
        .clk              (clk),
        .reset            (reset),
        .cold_reset       (cold_reset),
        .ph0_en           (ph0_en),
        .q3_en            (q3_en),
        .bus_ce           (bus_ce),
        .card_mode        (card_mode),
        .vol_sel          (vol_sel),
        .io_sel           (io_sel),
        .dev_sel          (dev_sel),
        .we               (we),
        .addr             (addr),
        .din              (din),
        .float_bus        (float_bus),
        .dout             (dout),
        .dout_oe          (dout_oe),
        .irq              (irq),
        .audio_l          (audio_l),
        .audio_r          (audio_r),
        .ssi1_wr_sel      (ssi1_wr_sel),
        .ssi2_wr_sel      (ssi2_wr_sel),
        .ssi_reg_addr     (ssi_reg_addr),
        .ssi_din          (ssi_din),
        .sc01_wr_sel      (sc01_wr_sel),
        .sc01_din         (sc01_din),
        .ssi1_d7          (ssi1_d7),
        .ssi2_d7          (ssi2_d7),
        .ssi1_ar_n        (ssi1_ar_n),
        .ssi2_ar_n        (ssi2_ar_n),
        .sc01_ar          (sc01_ar),
        .ssi1_native_used (ssi1_native_used),
        .ssi2_native_used (ssi2_native_used),
        .ssi1_audio       (ssi1_audio),
        .ssi2_audio       (ssi2_audio)
    );

endmodule
/* verilator lint_on PINCONNECTEMPTY */
/* verilator lint_on DECLFILENAME */
