// Rockwell R6522 Versatile Interface Adapter (VIA)
// Reference: Rockwell R6522 datasheet (single-clock CLK_14M with 1.023 MHz
// ph0_en timer/shift enable and bus_ce CPU bus commit enable).

module via6522 (
    input  wire       clk,
    input  wire       reset,
    input  wire       cold_reset,
    input  wire       ph0_en,
    input  wire       bus_ce,
    input  wire       cs,
    input  wire       we,
    input  wire [3:0] addr,
    input  wire [7:0] din,
    output reg  [7:0] dout,
    output wire       irq,

    input  wire [7:0] pa_in,
    output wire [7:0] pa_out,
    output reg  [7:0] ddra,

    input  wire [7:0] pb_in,
    output wire [7:0] pb_out,
    output reg  [7:0] ddrb,

    input  wire       ca1_in,
    input  wire       ca2_in,
    output wire       ca2_out,
    output wire       ca2_oe,
    input  wire       cb1_in,
    output wire       cb1_out,
    output wire       cb1_oe,
    input  wire       cb2_in,
    output wire       cb2_out,
    output wire       cb2_oe,
    output wire [7:0] pcr_out
);

    reg [7:0]  ora;
    reg [7:0]  orb;
    reg [7:0]  ira_latch;
    reg [7:0]  irb_latch;

    reg [15:0] t1c;
    reg [7:0]  t1l_l;
    reg [7:0]  t1l_h;
    reg        t1_armed;
    reg        t1_reload_cycle;
    reg        t1_fired_cycle;
    reg        t1_pb7;

    reg [15:0] t2c;
    reg [7:0]  t2l_l;
    reg        t2_armed;
    reg        t2_fired_cycle;
    reg        t2_sr_reload;
    reg        pb6_prev;

    reg [7:0]  sr;
    reg [3:0]  sr_cnt;
    reg        sr_active;
    reg        sr_cb1;
    reg        sr_cb2;

    reg [7:0]  acr;
    reg [7:0]  pcr;
    reg [6:0]  ifr;
    reg [6:0]  ier;

    reg        ca1_prev;
    reg        ca2_prev;
    reg        cb1_prev;
    reg        cb2_prev;
    reg        ca2_hs_low;
    reg        ca2_pulse_low;
    reg        cb2_hs_low;
    reg        cb2_pulse_low;

    initial begin
        ora             = 8'h00;
        orb             = 8'h00;
        ddra            = 8'h00;
        ddrb            = 8'h00;
        ira_latch       = 8'hFF;
        irb_latch       = 8'hFF;
        t1c             = 16'hFFFF;
        t1l_l           = 8'hFF;
        t1l_h           = 8'hFF;
        t1_armed        = 1'b0;
        t1_reload_cycle = 1'b0;
        t1_fired_cycle  = 1'b0;
        t1_pb7          = 1'b1;
        t2c             = 16'hFFFF;
        t2l_l           = 8'hFF;
        t2_armed        = 1'b0;
        t2_fired_cycle  = 1'b0;
        t2_sr_reload    = 1'b0;
        pb6_prev        = 1'b1;
        sr              = 8'h00;
        sr_cnt          = 4'd0;
        sr_active       = 1'b0;
        sr_cb1          = 1'b1;
        sr_cb2          = 1'b1;
        acr             = 8'h00;
        pcr             = 8'h00;
        ifr             = 7'h00;
        ier             = 7'h00;
        ca1_prev        = 1'b1;
        ca2_prev        = 1'b1;
        cb1_prev        = 1'b1;
        cb2_prev        = 1'b1;
        ca2_hs_low      = 1'b0;
        ca2_pulse_low   = 1'b0;
        cb2_hs_low      = 1'b0;
        cb2_pulse_low   = 1'b0;
    end

    // NMOS R6522 passive pull-ups return 1 on undriven input pins.
    wire [7:0] pa_pins = (ora & ddra) | (~ddra & pa_in);
    wire [7:0] pb_raw  = (orb & ddrb) | (~ddrb & pb_in);
    wire [7:0] pb_pins = acr[7] ? {t1_pb7, pb_raw[6:0]} : pb_raw;

    assign pa_out = pa_pins;
    assign pb_out = pb_pins;

    wire [7:0] ira_read_val = (acr[0] && ifr[1]) ? ira_latch : pa_pins;
    wire [7:0] irb_in_src   = (acr[1] && ifr[4]) ? irb_latch : pb_raw;
    wire [7:0] irb_mix      = (orb & ddrb) | (irb_in_src & ~ddrb);
    wire [7:0] irb_read_val = acr[7] ? {t1_pb7, irb_mix[6:0]} : irb_mix;

    wire ifr_irq = |(ifr & ier);
    assign irq     = ifr_irq;
    assign pcr_out = pcr;

    assign ca2_oe  = pcr[3];
    assign ca2_out = (pcr[3:1] == 3'b100) ? ~ca2_hs_low :
                     (pcr[3:1] == 3'b101) ? ~ca2_pulse_low :
                     (pcr[3:1] == 3'b110) ? 1'b0 : 1'b1;

    wire sr_en         = (acr[4:2] != 3'b000);
    wire sr_out_mode   = acr[4];
    wire sr_ext_clk    = (acr[3:2] == 2'b11);
    wire sr_uses_t2    = (acr[4:2] == 3'b001) || (acr[4:2] == 3'b100) || (acr[4:2] == 3'b101);
    wire sr_uses_phi2  = (acr[4:2] == 3'b010) || (acr[4:2] == 3'b110);

    assign cb1_oe  = sr_en && !sr_ext_clk;
    assign cb1_out = sr_cb1;

    assign cb2_oe  = sr_en ? sr_out_mode : pcr[7];
    assign cb2_out = (sr_en && sr_out_mode) ? sr_cb2 :
                     (pcr[7:5] == 3'b100)   ? ~cb2_hs_low :
                     (pcr[7:5] == 3'b101)   ? ~cb2_pulse_low :
                     (pcr[7:5] == 3'b110)   ? 1'b0 : 1'b1;

    always @(*) begin
        case (addr)
            4'h0: dout = irb_read_val;
            4'h1: dout = ira_read_val;
            4'h2: dout = ddrb;
            4'h3: dout = ddra;
            4'h4: dout = t1c[7:0];
            4'h5: dout = t1c[15:8];
            4'h6: dout = t1l_l;
            4'h7: dout = t1l_h;
            4'h8: dout = t2c[7:0];
            4'h9: dout = t2c[15:8];
            4'hA: dout = sr;
            4'hB: dout = acr;
            4'hC: dout = pcr;
            4'hD: dout = {ifr_irq, ifr};
            4'hE: dout = {1'b1, ier};
            4'hF: dout = ira_read_val;
        endcase
    end

    wire bus_rd = bus_ce && cs && !we;
    wire bus_wr = bus_ce && cs &&  we;

    wire eff_cb1_pin = cb1_oe ? sr_cb1 : cb1_in;
    wire eff_cb2_pin = cb2_oe ? cb2_out : cb2_in;

    wire ca1_edge = pcr[0] ? (!ca1_prev && ca1_in) : (ca1_prev && !ca1_in);
    wire ca2_edge = (!pcr[3]) && (pcr[2] ? (!ca2_prev && ca2_in) : (ca2_prev && !ca2_in));
    wire cb1_edge = sr_en ? (!cb1_prev && eff_cb1_pin)
                          : (pcr[4] ? (!cb1_prev && cb1_in) : (cb1_prev && !cb1_in));
    wire cb2_edge = (!cb2_oe) && (pcr[6] ? (!cb2_prev && cb2_in) : (cb2_prev && !cb2_in));

    wire ca2_indep = (pcr[3:1] == 3'b001) || (pcr[3:1] == 3'b011);
    wire cb2_indep = (pcr[7:5] == 3'b001) || (pcr[7:5] == 3'b011);

    wire [7:0] next_t1l_l = (bus_wr && (addr == 4'h4 || addr == 4'h6)) ? din : t1l_l;
    wire [7:0] next_t1l_h = (bus_wr && (addr == 4'h5 || addr == 4'h7)) ? din : t1l_h;
    wire       eff_acr6   = (bus_wr && (addr == 4'hB)) ? din[6] : acr[6];
    wire       eff_acr5   = (bus_wr && (addr == 4'hB)) ? din[5] : acr[5];

    wire pb6_fall = pb6_prev && !pb_pins[6];
    wire t2_tick  = ph0_en && (eff_acr5 ? pb6_fall : 1'b1);

    always @(posedge clk) begin
        ca1_prev <= ca1_in;
        ca2_prev <= ca2_in;
        cb1_prev <= eff_cb1_pin;
        cb2_prev <= eff_cb2_pin;

        if (cold_reset) begin
            ora             <= 8'h00;
            orb             <= 8'h00;
            ddra            <= 8'h00;
            ddrb            <= 8'h00;
            ira_latch       <= 8'hFF;
            irb_latch       <= 8'hFF;
            t1c             <= 16'hFFFF;
            t1l_l           <= 8'hFF;
            t1l_h           <= 8'hFF;
            t1_armed        <= 1'b0;
            t1_reload_cycle <= 1'b0;
            t1_fired_cycle  <= 1'b0;
            t1_pb7          <= 1'b1;
            t2c             <= 16'hFFFF;
            t2l_l           <= 8'hFF;
            t2_armed        <= 1'b0;
            t2_fired_cycle  <= 1'b0;
            t2_sr_reload    <= 1'b0;
            pb6_prev        <= 1'b1;
            sr              <= 8'h00;
            sr_cnt          <= 4'd0;
            sr_active       <= 1'b0;
            sr_cb1          <= 1'b1;
            sr_cb2          <= 1'b1;
            acr             <= 8'h00;
            pcr             <= 8'h00;
            ifr             <= 7'h00;
            ier             <= 7'h00;
            ca1_prev        <= ca1_in;
            ca2_prev        <= ca2_in;
            cb1_prev        <= cb1_in;
            cb2_prev        <= cb2_in;
            ca2_hs_low      <= 1'b0;
            ca2_pulse_low   <= 1'b0;
            cb2_hs_low      <= 1'b0;
            cb2_pulse_low   <= 1'b0;
        end else if (reset) begin
            // /RES clears port/control/IRQ registers and disarms timers while
            // retaining T1L/T2L_L and keeping T1C/T2C free-running on PHI2.
            ora             <= 8'h00;
            orb             <= 8'h00;
            ddra            <= 8'h00;
            ddrb            <= 8'h00;
            t1_armed        <= 1'b0;
            t1_reload_cycle <= 1'b0;
            t1_fired_cycle  <= 1'b0;
            t1_pb7          <= 1'b1;
            t2_armed        <= 1'b0;
            t2_fired_cycle  <= 1'b0;
            t2_sr_reload    <= 1'b0;
            sr_cnt          <= 4'd0;
            sr_active       <= 1'b0;
            sr_cb1          <= 1'b1;
            sr_cb2          <= 1'b1;
            acr             <= 8'h00;
            pcr             <= 8'h00;
            ifr             <= 7'h00;
            ier             <= 7'h00;
            ca2_hs_low      <= 1'b0;
            ca2_pulse_low   <= 1'b0;
            cb2_hs_low      <= 1'b0;
            cb2_pulse_low   <= 1'b0;
            if (ph0_en) begin
                t1c <= t1c - 16'd1;
                t2c <= t2c - 16'd1;
                pb6_prev <= pb_pins[6];
            end
        end else begin
            // Port input latches freeze while CA1/CB1 IFR bit is set.
            if (!ifr[1]) ira_latch <= pa_pins;
            if (!ifr[4]) irb_latch <= pb_raw;

            if (ph0_en) begin
                pb6_prev <= pb_pins[6];
                ca2_pulse_low <= 1'b0;
                cb2_pulse_low <= 1'b0;
            end

            // Control line edge interrupts
            if (ca1_edge) begin
                ifr[1]     <= 1'b1;
                ca2_hs_low <= 1'b0;
                if (!ifr[1]) ira_latch <= pa_pins;
            end
            if (ca2_edge) begin
                ifr[0] <= 1'b1;
            end
            if (!sr_en && cb1_edge) begin
                ifr[4]     <= 1'b1;
                cb2_hs_low <= 1'b0;
                if (!ifr[4]) irb_latch <= pb_raw;
            end
            if (!sr_en && cb2_edge) begin
                ifr[3] <= 1'b1;
            end

            // CPU read side-effects
            if (bus_rd) begin
                case (addr)
                    4'h0: begin
                        if (sr_en || !cb1_edge) ifr[4] <= 1'b0;
                        if (!cb2_indep && (sr_en || !cb2_edge)) ifr[3] <= 1'b0;
                    end
                    4'h1: begin
                        if (!ca1_edge) ifr[1] <= 1'b0;
                        if (!ca2_indep && !ca2_edge) ifr[0] <= 1'b0;
                        if (pcr[3:1] == 3'b100) ca2_hs_low    <= 1'b1;
                        if (pcr[3:1] == 3'b101) ca2_pulse_low <= 1'b1;
                    end
                    4'h4: begin
                        if (!t1_fired_cycle) ifr[6] <= 1'b0;
                    end
                    4'h8: begin
                        if (!t2_fired_cycle) ifr[5] <= 1'b0;
                    end
                    4'hA: begin
                        ifr[2] <= 1'b0;
                        if (sr_en) begin
                            sr_active <= 1'b1;
                            sr_cnt    <= 4'd0;
                            sr_cb1    <= 1'b1;
                        end
                    end
                    default: ;
                endcase
            end

            // CPU write side-effects
            if (bus_wr) begin
                case (addr)
                    4'h0: begin
                        orb <= din;
                        if (sr_en || !cb1_edge) ifr[4] <= 1'b0;
                        if (!cb2_indep && (sr_en || !cb2_edge)) ifr[3] <= 1'b0;
                        if (pcr[7:5] == 3'b100) cb2_hs_low    <= 1'b1;
                        if (pcr[7:5] == 3'b101) cb2_pulse_low <= 1'b1;
                    end
                    4'h1: begin
                        ora <= din;
                        if (!ca1_edge) ifr[1] <= 1'b0;
                        if (!ca2_indep && !ca2_edge) ifr[0] <= 1'b0;
                        if (pcr[3:1] == 3'b100) ca2_hs_low    <= 1'b1;
                        if (pcr[3:1] == 3'b101) ca2_pulse_low <= 1'b1;
                    end
                    4'h2: ddrb  <= din;
                    4'h3: ddra  <= din;
                    4'h4: t1l_l <= din;
                    4'h5: begin
                        t1l_h           <= din;
                        t1c             <= {din, t1l_l};
                        t1_armed        <= 1'b1;
                        t1_reload_cycle <= 1'b0;
                        t1_fired_cycle  <= 1'b0;
                        t1_pb7          <= 1'b0;
                        if (!t1_fired_cycle) ifr[6] <= 1'b0;
                    end
                    4'h6: t1l_l <= din;
                    4'h7: begin
                        t1l_h <= din;
                        if (!t1_fired_cycle) ifr[6] <= 1'b0;
                    end
                    4'h8: t2l_l <= din;
                    4'h9: begin
                        t2c            <= {din, t2l_l};
                        t2_armed       <= 1'b1;
                        t2_fired_cycle <= 1'b0;
                        t2_sr_reload   <= 1'b0;
                        if (!t2_fired_cycle) ifr[5] <= 1'b0;
                    end
                    4'hA: begin
                        sr     <= din;
                        ifr[2] <= 1'b0;
                        if (sr_en) begin
                            sr_active <= 1'b1;
                            sr_cnt    <= 4'd0;
                            sr_cb1    <= 1'b1;
                            sr_cb2    <= din[7];
                        end
                    end
                    4'hB: begin
                        acr <= din;
                        if (!din[6] && t1_fired_cycle)
                            t1_armed <= 1'b0;
                        if (din[4:2] == 3'b000) begin
                            sr_active <= 1'b0;
                            sr_cnt    <= 4'd0;
                        end
                    end
                    4'hC: pcr <= din;
                    4'hD: begin
                        if (din[0] && !ca2_edge)            ifr[0] <= 1'b0;
                        if (din[1] && !ca1_edge)            ifr[1] <= 1'b0;
                        if (din[2])                         ifr[2] <= 1'b0;
                        if (din[3] && (sr_en || !cb2_edge)) ifr[3] <= 1'b0;
                        if (din[4] && (sr_en || !cb1_edge)) ifr[4] <= 1'b0;
                        if (din[5] && !t2_fired_cycle)      ifr[5] <= 1'b0;
                        if (din[6] && !t1_fired_cycle)      ifr[6] <= 1'b0;
                    end
                    4'hE: begin
                        if (din[7])
                            ier <= ier | din[6:0];
                        else
                            ier <= ier & ~din[6:0];
                    end
                    4'hF: ora <= din;
                endcase
            end

            // Timer 1 (N + 2 PHI0 period, 1-cycle $FFFF underflow/IFR phase)
            if (ph0_en && !(bus_wr && addr == 4'h5)) begin
                if (t1_reload_cycle) begin
                    t1c             <= {next_t1l_h, next_t1l_l};
                    t1_reload_cycle <= 1'b0;
                    t1_fired_cycle  <= 1'b0;
                end else if (t1c == 16'h0000) begin
                    t1c             <= 16'hFFFF;
                    t1_reload_cycle <= 1'b1;
                    if (t1_armed) begin
                        ifr[6]         <= 1'b1;
                        t1_fired_cycle <= 1'b1;
                        t1_pb7         <= ~t1_pb7;
                        if (!eff_acr6)
                            t1_armed <= 1'b0;
                    end else begin
                        t1_fired_cycle <= 1'b0;
                    end
                end else begin
                    t1c            <= t1c - 16'd1;
                    t1_fired_cycle <= 1'b0;
                end
            end

            // Timer 2 (one-shot / PB6 pulse-count + 16-bit free-running wrap)
            if (t2_tick && !(bus_wr && addr == 4'h9)) begin
                if (sr_uses_t2) begin
                    if (t2_sr_reload) begin
                        t2c[7:0]     <= (bus_wr && addr == 4'h8) ? din : t2l_l;
                        t2_sr_reload <= 1'b0;
                    end else if (t2c[7:0] == 8'h00) begin
                        t2c[7:0]     <= 8'hFF;
                        t2c[15:8]    <= t2c[15:8] - 8'd1;
                        t2_sr_reload <= 1'b1;
                        if (t2c[15:8] == 8'h00 && t2_armed) begin
                            ifr[5]         <= 1'b1;
                            t2_fired_cycle <= 1'b1;
                            t2_armed       <= 1'b0;
                        end else begin
                            t2_fired_cycle <= 1'b0;
                        end
                    end else begin
                        t2c[7:0]       <= t2c[7:0] - 8'd1;
                        t2_fired_cycle <= 1'b0;
                    end
                end else begin
                    t2_sr_reload <= 1'b0;
                    if (t2c == 16'h0000) begin
                        t2c <= 16'hFFFF;
                        if (t2_armed) begin
                            ifr[5]         <= 1'b1;
                            t2_fired_cycle <= 1'b1;
                            t2_armed       <= 1'b0;
                        end else begin
                            t2_fired_cycle <= 1'b0;
                        end
                    end else begin
                        t2c            <= t2c - 16'd1;
                        t2_fired_cycle <= 1'b0;
                    end
                end
            end else if (ph0_en && !(bus_wr && addr == 4'h9)) begin
                t2_fired_cycle <= 1'b0;
            end

            // Shift register (ACR[4:2])
            if (sr_en && (sr_active || acr[4:2] == 3'b100)) begin
                if (sr_ext_clk) begin
                    if (sr_out_mode && (cb1_prev && !cb1_in)) begin
                        sr_cb2 <= sr[7];
                        sr     <= {sr[6:0], sr[7]};
                        if (sr_cnt == 4'd7) begin
                            sr_cnt    <= 4'd0;
                            sr_active <= 1'b0;
                            ifr[2]    <= 1'b1;
                        end else begin
                            sr_cnt <= sr_cnt + 4'd1;
                        end
                    end else if (!sr_out_mode && (!cb1_prev && cb1_in)) begin
                        sr <= {sr[6:0], cb2_in};
                        if (sr_cnt == 4'd7) begin
                            sr_cnt    <= 4'd0;
                            sr_active <= 1'b0;
                            ifr[2]    <= 1'b1;
                        end else begin
                            sr_cnt <= sr_cnt + 4'd1;
                        end
                    end
                end else if (ph0_en) begin
                    if ((sr_uses_phi2) || (sr_uses_t2 && t2_sr_reload)) begin
                        sr_cb1 <= ~sr_cb1;
                        if (sr_cb1) begin
                            if (sr_out_mode) begin
                                sr_cb2 <= sr[7];
                                sr     <= {sr[6:0], sr[7]};
                            end
                        end else begin
                            if (!sr_out_mode) begin
                                sr <= {sr[6:0], cb2_in};
                            end
                            if (acr[4:2] != 3'b100) begin
                                if (sr_cnt == 4'd7) begin
                                    sr_cnt    <= 4'd0;
                                    sr_active <= 1'b0;
                                    ifr[2]    <= 1'b1;
                                end else begin
                                    sr_cnt <= sr_cnt + 4'd1;
                                end
                            end
                        end
                    end
                end
            end
        end
    end

endmodule
