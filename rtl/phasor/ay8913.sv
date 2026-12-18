// General Instrument AY-3-8913 Programmable Sound Generator (PSG)
// Reference: GI AY-3-8910 / AY-3-8912 / AY-3-8913 datasheet (24-pin package,
// no I/O ports; R7=$3F, R14=$0E, R15=$0F readback masks; 16-level GI DAC).

module ay8913 (
    input  wire        clk,
    input  wire        reset_n,   // Active-low /RESET (card reset or VIA ORB[2]=0)
    input  wire        psg_ce,    // 1.023 MHz (ph0_en) or 2.045 MHz (q3_en)
    input  wire        cs,        // Active-high effective chip select from PH2 GAL
    input  wire [1:0]  func,      // {BDIR, BC1}: 00=INACT, 01=READ, 10=WRITE, 11=LATCH
    input  wire [7:0]  da_in,     // 8-bit bus from VIA Port A
    output reg  [7:0]  da_out,    // 8-bit readback data to VIA Port A
    output wire        da_oe,     // 1 when driving da_out onto VIA Port A
    output wire [14:0] sound_out  // Unsigned linear sum of 3 GI DAC channels (0..24573)
);

    reg [7:0]  r0;
    reg [3:0]  r1;
    reg [7:0]  r2;
    reg [3:0]  r3;
    reg [7:0]  r4;
    reg [3:0]  r5;
    reg [4:0]  r6;
    reg [5:0]  r7;
    reg [4:0]  r8;
    reg [4:0]  r9;
    reg [4:0]  r10;
    reg [7:0]  r11;
    reg [7:0]  r12;
    reg [3:0]  r13;

    reg [3:0]  latched_addr;
    reg        addr_valid;
    reg [1:0]  prev_func;
    reg        read_active;
    reg        env_restart_req;

    reg [3:0]  prescale;
    reg [11:0] cnt_a;
    reg [11:0] cnt_b;
    reg [11:0] cnt_c;
    reg        tone_a;
    reg        tone_b;
    reg        tone_c;

    reg [4:0]  cnt_n;
    reg [16:0] lfsr;

    reg [15:0] cnt_e;
    reg [3:0]  env_step;
    reg        env_attack;
    reg        env_holding;

    initial begin
        r0              = 8'h00;
        r1              = 4'h0;
        r2              = 8'h00;
        r3              = 4'h0;
        r4              = 8'h00;
        r5              = 4'h0;
        r6              = 5'h00;
        r7              = 6'h00;
        r8              = 5'h00;
        r9              = 5'h00;
        r10             = 5'h00;
        r11             = 8'h00;
        r12             = 8'h00;
        r13             = 4'h0;
        latched_addr    = 4'h0;
        addr_valid      = 1'b0;
        prev_func       = 2'b00;
        read_active     = 1'b0;
        env_restart_req = 1'b0;
        prescale        = 4'd0;
        cnt_a           = 12'd1;
        cnt_b           = 12'd1;
        cnt_c           = 12'd1;
        tone_a          = 1'b0;
        tone_b          = 1'b0;
        tone_c          = 1'b0;
        cnt_n           = 5'd1;
        lfsr            = 17'h00001;
        cnt_e           = 16'd1;
        env_step        = 4'd15;
        env_attack      = 1'b0;
        env_holding     = 1'b1;
    end

    wire [1:0] eff_func = (reset_n && cs) ? func : 2'b00;

    assign da_oe = reset_n && cs && (func == 2'b01) && addr_valid &&
                   (read_active || (prev_func == 2'b00));

    always @(*) begin
        case (latched_addr)
            4'd0:  da_out = r0;
            4'd1:  da_out = {4'h0, r1};
            4'd2:  da_out = r2;
            4'd3:  da_out = {4'h0, r3};
            4'd4:  da_out = r4;
            4'd5:  da_out = {4'h0, r5};
            4'd6:  da_out = {3'h0, r6};
            4'd7:  da_out = {2'h0, r7};
            4'd8:  da_out = {3'h0, r8};
            4'd9:  da_out = {3'h0, r9};
            4'd10: da_out = {3'h0, r10};
            4'd11: da_out = r11;
            4'd12: da_out = r12;
            4'd13: da_out = {4'h0, r13};
            4'd14: da_out = 8'h0E;
            4'd15: da_out = 8'h0F;
        endcase
    end

    wire [11:0] tp_a = ({r1, r0} == 12'd0) ? 12'd1 : {r1, r0};
    wire [11:0] tp_b = ({r3, r2} == 12'd0) ? 12'd1 : {r3, r2};
    wire [11:0] tp_c = ({r5, r4} == 12'd0) ? 12'd1 : {r5, r4};
    wire [4:0]  np   = (r6 == 5'd0)        ? 5'd1  : r6;
    wire [15:0] ep   = ({r12, r11} == 16'd0) ? 16'd1 : {r12, r11};

    wire write_r13_now = reset_n && (prev_func == 2'b00) && (eff_func == 2'b10) &&
                         addr_valid && (latched_addr == 4'd13);

    always @(posedge clk) begin
        if (!reset_n) begin
            r0              <= 8'h00;
            r1              <= 4'h0;
            r2              <= 8'h00;
            r3              <= 4'h0;
            r4              <= 8'h00;
            r5              <= 4'h0;
            r6              <= 5'h00;
            r7              <= 6'h00;
            r8              <= 5'h00;
            r9              <= 5'h00;
            r10             <= 5'h00;
            r11             <= 8'h00;
            r12             <= 8'h00;
            r13             <= 4'h0;
            latched_addr    <= 4'h0;
            addr_valid      <= 1'b0;
            prev_func       <= 2'b00;
            read_active     <= 1'b0;
            env_restart_req <= 1'b0;
            prescale        <= 4'd0;
            cnt_a           <= 12'd1;
            cnt_b           <= 12'd1;
            cnt_c           <= 12'd1;
            tone_a          <= 1'b0;
            tone_b          <= 1'b0;
            tone_c          <= 1'b0;
            cnt_n           <= 5'd1;
            lfsr            <= 17'h00001;
            cnt_e           <= 16'd1;
            env_step        <= 4'd15;
            env_attack      <= 1'b0;
            env_holding     <= 1'b1;
        end else begin
            // {BDIR, BC1} bus actions execute only on transition from INACTIVE (2'b00).
            if (eff_func == 2'b01) begin
                if (prev_func == 2'b00)
                    read_active <= 1'b1;
            end else begin
                read_active <= 1'b0;
            end

            if (prev_func == 2'b00) begin
                if (eff_func == 2'b11) begin
                    if (da_in[7:4] == 4'b0000) begin
                        latched_addr <= da_in[3:0];
                        addr_valid   <= 1'b1;
                    end else begin
                        addr_valid   <= 1'b0;
                    end
                end else if (eff_func == 2'b10 && addr_valid) begin
                    case (latched_addr)
                        4'd0:  r0  <= da_in;
                        4'd1:  r1  <= da_in[3:0];
                        4'd2:  r2  <= da_in;
                        4'd3:  r3  <= da_in[3:0];
                        4'd4:  r4  <= da_in;
                        4'd5:  r5  <= da_in[3:0];
                        4'd6:  r6  <= da_in[4:0];
                        4'd7:  r7  <= da_in[5:0];
                        4'd8:  r8  <= da_in[4:0];
                        4'd9:  r9  <= da_in[4:0];
                        4'd10: r10 <= da_in[4:0];
                        4'd11: r11 <= da_in;
                        4'd12: r12 <= da_in;
                        4'd13: begin
                            r13             <= da_in[3:0];
                            env_restart_req <= 1'b1;
                        end
                        default: ;
                    endcase
                end
            end

            prev_func <= eff_func;

            if (write_r13_now) begin
                cnt_e           <= 16'd1;
                env_step        <= 4'd0;
                env_holding     <= 1'b0;
                env_attack      <= da_in[2];
                env_restart_req <= 1'b0;
            end else if (env_restart_req) begin
                cnt_e           <= 16'd1;
                env_step        <= 4'd0;
                env_holding     <= 1'b0;
                env_attack      <= r13[2];
                env_restart_req <= 1'b0;
            end else if (psg_ce) begin
                prescale <= prescale + 4'd1;

                // Tone generators step every 8 psg_ce clocks (full period = 16 * TP).
                if (prescale[2:0] == 3'd7) begin
                    if (cnt_a >= tp_a) begin
                        cnt_a  <= 12'd1;
                        tone_a <= ~tone_a;
                    end else begin
                        cnt_a <= cnt_a + 12'd1;
                    end

                    if (cnt_b >= tp_b) begin
                        cnt_b  <= 12'd1;
                        tone_b <= ~tone_b;
                    end else begin
                        cnt_b <= cnt_b + 12'd1;
                    end

                    if (cnt_c >= tp_c) begin
                        cnt_c  <= 12'd1;
                        tone_c <= ~tone_c;
                    end else begin
                        cnt_c <= cnt_c + 12'd1;
                    end
                end

                // Noise & 16-step envelope step every 16 psg_ce clocks.
                if (prescale == 4'd15) begin
                    if (cnt_n >= np) begin
                        cnt_n <= 5'd1;
                        lfsr  <= {(lfsr[0] ^ lfsr[3]), lfsr[16:1]};
                    end else begin
                        cnt_n <= cnt_n + 5'd1;
                    end

                    if (cnt_e >= ep) begin
                        cnt_e <= 16'd1;
                        if (!env_holding) begin
                            if (env_step != 4'd15) begin
                                env_step <= env_step + 4'd1;
                            end else begin
                                if (!r13[3]) begin
                                    env_holding <= 1'b1;
                                    env_attack  <= 1'b0;
                                    env_step    <= 4'd15;
                                end else if (r13[0]) begin
                                    env_holding <= 1'b1;
                                    if (r13[1])
                                        env_attack <= ~env_attack;
                                end else begin
                                    env_step <= 4'd0;
                                    if (r13[1])
                                        env_attack <= ~env_attack;
                                end
                            end
                        end
                    end else begin
                        cnt_e <= cnt_e + 16'd1;
                    end
                end
            end
        end
    end

    wire       noise_out = lfsr[0];
    wire [3:0] env_vol   = env_attack ? env_step : ~env_step;

    wire       gate_a = (tone_a | r7[0]) & (noise_out | r7[3]);
    wire       gate_b = (tone_b | r7[1]) & (noise_out | r7[4]);
    wire       gate_c = (tone_c | r7[2]) & (noise_out | r7[5]);

    wire [3:0] vol_a = gate_a ? (r8[4]  ? env_vol : r8[3:0])  : 4'd0;
    wire [3:0] vol_b = gate_b ? (r9[4]  ? env_vol : r9[3:0])  : 4'd0;
    wire [3:0] vol_c = gate_c ? (r10[4] ? env_vol : r10[3:0]) : 4'd0;

    // 16-level GI AY-3-891x logarithmic DAC curve (0..8191 per channel)
    function [12:0] gi_dac13(input [3:0] v);
        begin
            case (v)
                4'd0:  gi_dac13 = 13'd0;
                4'd1:  gi_dac13 = 13'd113;
                4'd2:  gi_dac13 = 13'd168;
                4'd3:  gi_dac13 = 13'd238;
                4'd4:  gi_dac13 = 13'd347;
                4'd5:  gi_dac13 = 13'd507;
                4'd6:  gi_dac13 = 13'd694;
                4'd7:  gi_dac13 = 13'd1121;
                4'd8:  gi_dac13 = 13'd1385;
                4'd9:  gi_dac13 = 13'd2168;
                4'd10: gi_dac13 = 13'd2889;
                4'd11: gi_dac13 = 13'd3685;
                4'd12: gi_dac13 = 13'd4672;
                4'd13: gi_dac13 = 13'd5629;
                4'd14: gi_dac13 = 13'd6947;
                4'd15: gi_dac13 = 13'd8191;
            endcase
        end
    endfunction

    wire [12:0] dac_a = gi_dac13(vol_a);
    wire [12:0] dac_b = gi_dac13(vol_b);
    wire [12:0] dac_c = gi_dac13(vol_c);

    assign sound_out = {2'b00, dac_a} + {2'b00, dac_b} + {2'b00, dac_c};

endmodule
