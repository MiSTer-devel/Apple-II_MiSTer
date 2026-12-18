//
// Apple II+ toplevel abstract
//
// Copyright (c) 2014 W. Soltys <wsoltys@gmail.com>
//
// This source file is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published
// by the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This source file is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program.  If not, see <http://www.gnu.org/licenses/>.
//

// DEBUG_NO_CARDS (debug builds): maps to the SIM_FAST peripheral stub set
// (Mockingboard x2, mouse x2, superserial, NSC, HDD + Z80 softcard stub) to
// cut logic and compile time; set SIM_FAST_HDD as well to keep the HDD.
`ifdef DEBUG_NO_CARDS
  `define SIM_FAST
`endif

module apple2_top (
    CLK_14M,
    CLK_50M,
    reset_cold,
    reset_warm,
    soft_reset,
    cpu_type,
    CPU_WAIT,
    cpu_stall,
    ss_addr,
    ss_wdata,
    ss_wren,
    ss_rdata,
    machine_ce,
    cpu_frozen,
    ram_we,
    ram_di,
    ram_do,
    ram_addr,
    ram_aux,
    ioctl_addr,
    ioctl_data,
    ioctl_index,
    ioctl_download,
    ioctl_wr,
    ioctl_wait,
    hsync,
    vsync,
    hblank,
    vblank,
    r,
    g,
    b,
    SCREEN_MODE,
    TEXT_COLOR,
    video_switch,
    palette_switch,
    COLOR_PALETTE,
    NTSC_VERTICAL_COMB,
    use_composite,
    comp_bright_st,
    comp_sat_st,
    comp_contrast_st,
    comp_preset,
    comp_hue_adj,
    HSHIFT,
    PALMODE,
    ROMSWITCH,
    PS2_Key,
    virtual_keyboard_active,
    virtual_keyboard_event,
    virtual_keyboard_pressed,
    virtual_keyboard_code,
    virtual_control,
    virtual_open_apple,
    virtual_closed_apple,
    joy,
    joy_an,
    JOY_TO_KEY_EN,
    JOY_TO_KEY_DPAD,
    JOY_TO_KEY_FIRE,
    // WOZ SD block interface (one hps_io channel per drive)
    SD_LBA0,
    SD_RD0,
    SD_WR0,
    SD_ACK0,
    SD_BUFF_DIN0,
    SD_BLK_CNT0,
    SD_LBA1,
    SD_RD1,
    SD_WR1,
    SD_ACK1,
    SD_BUFF_DIN1,
    SD_BLK_CNT1,
    SD_BUFF_ADDR,
    SD_BUFF_DOUT,
    SD_BUFF_WR,
    IMG_MOUNTED0,
    IMG_MOUNTED1,
    IMG_READONLY,
    IMG_SIZE,
    D1_ACTIVE,
    D2_ACTIVE,
    D1_MOTOR_ON,
    D2_MOTOR_ON,
    D1_IO_ACTIVE,
    D2_IO_ACTIVE,
    D1_STEP_ACTIVE,
    D2_STEP_ACTIVE,
    D1_TRACK_ZERO_STEP,
    D2_TRACK_ZERO_STEP,
    D1_WP,
    D2_WP,
    DISK_ACT,
    DISK_READY,
    HDD_SECTOR,
    HDD_READ,
    HDD_WRITE,
    HDD_MOUNTED,
    HDD_PROTECT,
    HDD_RAM_ADDR,
    HDD_RAM_DI,
    HDD_RAM_DO,
    HDD_RAM_WE,
    AUDIO_L,
    AUDIO_R,
    SPK_GAIN,
    TAPE_IN,
    UART_TXD,
    UART_RXD,
    UART_RTS,
    UART_CTS,
    UART_DTR,
    UART_DSR,
    RTC,
    mouse_strobe,
    mouse_x,
    mouse_y,
    mouse_button,
    mouse_4_inslot,
    mouse_5_inslot,
    sndcard_4_mode,
    sndcard_5_mode,
    sndcard_vol,
    saturn_5_inslot,
    softcard_4_inslot
);
    input         CLK_14M;
    input         CLK_50M;
    input         reset_cold;
    input         reset_warm;
    output        soft_reset;
    input         cpu_type;
    input         CPU_WAIT;
    input         cpu_stall; // 1: hold the CPU in place (OSD pause)

    input  [9:0]  ss_addr;
    input  [63:0] ss_wdata;
    input         ss_wren;
    output [63:0] ss_rdata;
    input         machine_ce;
    output        cpu_frozen;

    // main RAM
    output        ram_we;
    output [7:0]  ram_di;
    input [15:0]  ram_do;
    output [17:0] ram_addr;
    output        ram_aux;

    // load replacement rom files
    input  [24:0] ioctl_addr;
    input  [7:0]  ioctl_data;
    input  [7:0]  ioctl_index;
    input         ioctl_download;
    input         ioctl_wr;
    output        ioctl_wait;

    // video output
    output        hsync;
    output        vsync;
    output        hblank;
    output        vblank;
    output [7:0]  r;
    output [7:0]  g;
    output [7:0]  b;
    input  [1:0]  SCREEN_MODE;		// 00: Color, 01: B&W, 10: Green, 11: Amber
    input         TEXT_COLOR;		// 1 = color processing for text lines in mixed modes
    output        video_switch;
    output        palette_switch;
    input  [1:0]  COLOR_PALETTE;	// 00: Original (//e NTSC), 01: //gs, 02: AppleWin, 03: //c PAL
    input         NTSC_VERTICAL_COMB;  // old-style 2-line comb gate: 1=On 0=Off, common to RGB and Color TV
    // Composite video switch (see rtl/video/video_pipeline.sv).
    //   use_composite: "Display Type" (Apple-II_MiSTer status[4:3]) != RGB
    //                  Monitor: selects the composite (NTSC) path over RGB.
    //   comp_preset:   0=Calibrated 1=Eyeballed 2=Punchy 3=Muted (status[2:1]).
    input         use_composite;
    // composite (Color TV) OSD knob states (P2 "Audio & Video" NTSC group):
    // pass-through to video_pipeline; state 0 = zero offset.
    input  [1:0]  comp_bright_st;
    input  [1:0]  comp_sat_st;
    input  [1:0]  comp_contrast_st;
    input  [1:0]  comp_preset;
    input  [4:0]  comp_hue_adj;
    input  [3:0]  HSHIFT;
    input         PALMODE;		// PAL/NTSC selection
    input         ROMSWITCH;

    input  [10:0] PS2_Key;
    input         virtual_keyboard_active;
    input         virtual_keyboard_event;
    input         virtual_keyboard_pressed;
    input  [6:0]  virtual_keyboard_code;
    input         virtual_control;
    input         virtual_open_apple;
    input         virtual_closed_apple;
    input  [15:0] joy;
    input  [15:0] joy_an;
    input         JOY_TO_KEY_EN;
    // Joy2Key OSD preset selectors (see rtl/osk/joy_to_key_ext.sv).
    // dpad -> table bytes 0-3, fire -> table bytes 4-15.
    input  [2:0]    JOY_TO_KEY_DPAD;
    input  [2:0]    JOY_TO_KEY_FIRE;

    // WOZ disk control: SD block interface, one hps_io channel per drive
    output [31:0] SD_LBA0;
    output        SD_RD0;
    output        SD_WR0;
    input         SD_ACK0;
    output [7:0]  SD_BUFF_DIN0;
    output [5:0]  SD_BLK_CNT0;
    output [31:0] SD_LBA1;
    output        SD_RD1;
    output        SD_WR1;
    input         SD_ACK1;
    output [7:0]  SD_BUFF_DIN1;
    output [5:0]  SD_BLK_CNT1;
    input  [13:0] SD_BUFF_ADDR;   // [13:9]=block index, [8:0]=byte (hps_io multi-block)
    input  [7:0]  SD_BUFF_DOUT;
    input         SD_BUFF_WR;
    input         IMG_MOUNTED0;
    input         IMG_MOUNTED1;
    input         IMG_READONLY;
    input  [63:0] IMG_SIZE;

    output        D1_ACTIVE;	// Disk 1 motor on
    output        D2_ACTIVE;	// Disk 2 motor on
    output        D1_MOTOR_ON;
    output        D2_MOTOR_ON;
    output        D1_IO_ACTIVE;
    output        D2_IO_ACTIVE;
    output        D1_STEP_ACTIVE;
    output        D2_STEP_ACTIVE;
    output        D1_TRACK_ZERO_STEP;
    output        D2_TRACK_ZERO_STEP;
    input         D1_WP;
    input         D2_WP;

    output        DISK_ACT;
    input  [1:0]  DISK_READY;	// unused in WOZ mode (no track buffer)

    // WOZ drive sound taps: one-cycle pulses from the flux drives
    // (same 14 MHz domain, no CDC); motor taps mirror the nib-era
    // D*_MOTOR_ON semantics the sound engine was tuned with.
    assign D1_MOTOR_ON        = w_d1_motor;
    assign D2_MOTOR_ON        = w_d2_motor;
    assign D1_IO_ACTIVE       = w_d1_io;
    assign D2_IO_ACTIVE       = w_d2_io;
    assign D1_STEP_ACTIVE     = w_d1_step;
    assign D2_STEP_ACTIVE     = w_d2_step;
    assign D1_TRACK_ZERO_STEP = w_d1_trk0;
    assign D2_TRACK_ZERO_STEP = w_d2_trk0;

    // HDD control
    output [15:0] HDD_SECTOR;
    output        HDD_READ;
    output        HDD_WRITE;
    input         HDD_MOUNTED;
    input         HDD_PROTECT;
    input  [8:0]  HDD_RAM_ADDR;
    input  [7:0]  HDD_RAM_DI;
    output [7:0]  HDD_RAM_DO;
    input         HDD_RAM_WE;

    output signed [15:0] AUDIO_L;
    output signed [15:0] AUDIO_R;
    // Beeper attenuation ladder (OSD "Beeper volume", Apple-II.sv status[85:84]):
    // 0 = x1
    // 1 = x1/2,
    // 2 = x1/4, 3 = Off.
    input  [1:0]  SPK_GAIN;
    input         TAPE_IN;

    output        UART_TXD;
    input         UART_RXD;
    output        UART_RTS;
    input         UART_CTS;
    output        UART_DTR;
    input         UART_DSR;
    input  [64:0] RTC;

    input         mouse_strobe;
    input  [8:0]  mouse_x;
    input  [8:0]  mouse_y;
    input         mouse_button;

    // slot status
    input         mouse_4_inslot;
    input         mouse_5_inslot;
    input  [1:0]  sndcard_4_mode;
    input  [1:0]  sndcard_5_mode;
    input  [1:0]  sndcard_vol;
    input         saturn_5_inslot;
    input         softcard_4_inslot; // Microsoft Z80 Softcard (slot 4)

    wire          CLK_2M;
    reg           CLK_2M_D;
    wire          PHASE_ZERO;
    wire          PHASE_ZERO_R;
    wire          PHASE_ZERO_F;
    wire [7:0]    IO_SELECT;
    wire [7:0]    DEVICE_SELECT;
    wire          IO_STROBE;
    wire [15:0]   ADDR;
    wire [7:0]    D;
    wire [7:0]    PD;
    wire [7:0]    DISK_DO;
    wire [7:0]    HDD_DO;
    wire [7:0]    phasor_4_do;
    wire [7:0]    phasor_5_do;
    wire [7:0]    MOUSE_4_DO;
    wire [7:0]    MOUSE_5_DO;
    wire [7:0]    CLOCK_DO;
    wire [7:0]    SSC_DO;
    wire [7:0]    video_dl;
    wire          cpu_phi0_end;
    wire          SSC_ROM_EN;
    wire          cpu_we;
    wire          phasor_4_irq;
    wire          phasor_4_oe;
    wire          phasor_5_irq;
    wire          phasor_5_oe;
    wire          mouse_4_irq_n;
    wire          mouse_5_irq_n;
    wire          MOUSE_4_OE;
    wire          MOUSE_5_OE;
    wire          CLOCK_OE;
    wire          ssc_irq_n;

    wire          we_ram;
    wire          VIDEO;
    wire          HBL;
    wire          VBL;
    wire          TEXT_MODE;
    wire          EARLY_VIDEO;
    wire          HGR_MODE;
    wire          HGR80_MODE;
    wire          GR2;
    wire          COL80;
    wire          DHIRES_MODE;
    wire          COLOR_LINE;
    wire          COLOR_LINE_CONTROL;
    wire          RUN_FILL_OK;
    wire [7:0]    GAMEPORT;

    wire [7:0]    K;
    wire          read_key;
    wire          akd;
    wire          open_apple;
    wire          closed_apple;

    reg [22:0]    flash_clk;
    reg           power_on_reset;
    reg           reset;

    wire [17:0]   a_ram;

    // ------------------------------------------------------------------
    // Microsoft Z80 Softcard (slot 4)
    //
    // Adapted from the apple2efpga MiST port, itself derived from
    // system.v (a2e128 core) by Jesus Arias.
    //
    // The 6502/65C02 lives inside the apple2 core, so the Z80 cannot be
    // The 6502 is frozen via CPU_WAIT and the Z80 drives the core's CPU
    // bus (Z80_EN), so address decoding, I/O, ROM and the language card
    // work exactly as for the 6502. Video phases pass through
    // untouched.
    // ------------------------------------------------------------------
    wire          z80_mreq_n, z80_rd_n, z80_wr_n, z80_rfsh_n;
    wire [15:0]   z80_A;
    wire [7:0]    z80_DO;
    reg  [3:0]    z80_ham;
    wire [15:0]   z80_addr_x = {z80_ham, z80_A[11:0]};
    wire          z80_mem_we = ~z80_wr_n & ~z80_mreq_n & z80_rfsh_n;
    reg           z80_vid_cen = 1'b0;
    reg  [2:0]    z80_vid_cnt = 3'd0;
    reg           zsel = 1'b0;
    reg  [1:0]    zsel_guard = 2'd0;
    wire [7:0]    z80_DI;

    wire signed [15:0] phasor_4_audio_l;
    wire signed [15:0] phasor_4_audio_r;
    wire signed [15:0] phasor_5_audio_l;
    wire signed [15:0] phasor_5_audio_r;
    wire [63:0]   core_ss_rdata;

    // box-average the $C030 speaker bit at 14.318 MHz into
    // ~48 kHz samples (298 clocks = 20.8 us) so fast toggles average out
    // instead of aliasing from point sampling. Duty maps to 0..512 (half-
    // scale, 4x the old 0..128 level); the framework DC blocker centers it.
    wire        spk_bit;
    reg  [8:0]  spk_cnt = 9'd0;
    reg  [8:0]  spk_sum = 9'd0;
    reg  [9:0]  spk_avg = 10'd0;
    wire [8:0]  spk_sum_now = spk_sum + {8'b0, spk_bit};
    wire [17:0] spk_prod = {spk_sum_now, 9'b0};      // *512, max 152576 < 2^18
    wire [17:0] spk_div  = spk_prod / 18'd298;        // max 512

    reg           joyx;
    reg           joyy;
    wire          pdl_strobe;

    // In the Apple ][, this was a 555 timer
    always @(posedge CLK_14M)
    begin: power_on
        if (ss_wren && (ss_addr == 10'd8))
        begin
            flash_clk      <= ss_wdata[22:0];
            power_on_reset <= ss_wdata[23];
            reset          <= ss_wdata[24];
        end
        else if (machine_ce)
        begin
            reset <= reset_warm | power_on_reset;

            if (reset_cold == 1'b1 || soft_reset == 1'b1)
            begin
                power_on_reset <= 1'b1;
                flash_clk      <= {23{1'b0}};
            end
            else
            begin
                if (flash_clk[22] == 1'b1)
                    power_on_reset <= 1'b0;

                flash_clk <= flash_clk + 23'd1;
            end
        end
    end

    // Paddle buttons
    // GAMEPORT input bits:
    //  7    6    5    4    3   2   1    0
    // pdl3 pdl2 pdl1 pdl0 pb3 pb2 pb1 casette
    assign GAMEPORT = {2'b00, joyy, joyx, 1'b0,
               joy[5] | closed_apple, joy[4] | open_apple, TAPE_IN};

    always @(posedge CLK_14M) begin : P1
    reg signed [31:0] cx = 0, cy = 0;

    CLK_2M_D <= CLK_2M;
    if (CLK_2M_D == 1'b0 && CLK_2M == 1'b1) begin
      if (cx > 0) begin
        cx = cx - 1;
        joyx <= 1'b1;
      end
      else begin
        joyx <= 1'b0;
      end
      if (cy > 0) begin
        cy = cy - 1;
        joyy <= 1'b1;
      end
      else begin
        joyy <= 1'b0;
      end
      if (pdl_strobe == 1'b1) begin
        cx = 2800 + (22 * ($signed(joy_an[15:8])));
        cy = 2800 + (22 * ($signed(joy_an[7:0])));
        // max 5650
        if (cx < 0) begin
          cx = 0;
        end
        else if (cx >= 5590) begin
          cx = 5650;
        end
        if (cy < 0) begin
          cy = 0;
        end
        else if (cy >= 5590) begin
          cy = 5650;
        end
      end
    end
  end

    assign COLOR_LINE_CONTROL = (COLOR_LINE | (TEXT_COLOR & ~TEXT_MODE)) & (~(SCREEN_MODE[1] | SCREEN_MODE[0]));		// Color or B&W mode

    // Simulate power up on cold reset to go to the disk boot routine
    assign ram_we = (reset_cold == 1'b0) ? we_ram : 1'b1;
    assign ram_addr = (reset_cold == 1'b0) ? a_ram : 18'h03F4;		// 1012; $3F4
    assign ram_di = (reset_cold == 1'b0) ? D : 8'b00000000;

    assign PD = (phasor_4_oe == 1'b1) ? phasor_4_do :
                (phasor_5_oe == 1'b1) ? phasor_5_do :
                (MOUSE_4_OE == 1'b1) ? MOUSE_4_DO :
                (MOUSE_5_OE == 1'b1) ? MOUSE_5_DO :
                (CLOCK_OE == 1'b1) ? CLOCK_DO :
                (IO_SELECT[7] == 1'b1 | DEVICE_SELECT[7] == 1'b1) ? HDD_DO :
                (IO_SELECT[2] == 1'b1 | DEVICE_SELECT[2] == 1'b1 | SSC_ROM_EN == 1'b1) ? SSC_DO :
                (IO_SELECT[6] == 1'b1 | DEVICE_SELECT[6] == 1'b1) ? DISK_DO :
                video_dl;

    // 60 Hz IRQ (level_2/level_2b pattern): one short pulse per VBL
    // rising edge, in the 14 MHz domain.  DEAD as of 2026-09-10:
    // irq_60hz_pulse no longer drives IRQ_n - the VBL-locked pulse
    // corrupted video (part of the screen missing; hardware-verified
    // 2026-09-10; see the IRQ_n port comment below).  It was added
    // 2026-09-09 as a stand-in for the machine 60 Hz heartbeat to fix
    // a DOS 3.3 boot hang - a red herring: hardware retest 2026-09-10
    // confirmed DOS 3.3 .woz boots fine without it (the original hang
    // was a disk-transport bug fixed in the woz01->woz04 iterations).
    // Kept for reference; trimmed in synthesis.
    reg  [4:0] irq_60hz_cnt;
    reg        vbl_irq_d;
    wire       irq_60hz_pulse = (irq_60hz_cnt != 5'd0);
    always @(posedge CLK_14M) begin
        vbl_irq_d <= VBL;
        if (VBL && !vbl_irq_d)
            irq_60hz_cnt <= 5'd16;
        else if (irq_60hz_cnt != 5'd0)
            irq_60hz_cnt <= irq_60hz_cnt - 5'd1;
    end

    apple2 core(
        .CLK_14M(CLK_14M),
        .CLK_2M(CLK_2M),
        .PALMODE(PALMODE),
        .ROMSWITCH(ROMSWITCH),
        .CPU_WAIT(CPU_WAIT | zsel),   // freeze the 6502 while the Z80 runs
        .PHASE_ZERO(PHASE_ZERO),
        .PHASE_ZERO_R(PHASE_ZERO_R),
        .PHASE_ZERO_F(PHASE_ZERO_F),
        .FLASH_CLK(flash_clk[22]),
        .reset(reset),
        .cpu(cpu_type),
        .STALL(cpu_stall),
        .ADDR(ADDR),
        .ram_addr(a_ram),
        .D(D),
        .ram_do(ram_do),
        .aux(ram_aux),
        .PD(PD),
        .CPU_WE(cpu_we),
        .IRQ_n(~phasor_4_irq & ~phasor_5_irq & ssc_irq_n & mouse_4_irq_n & mouse_5_irq_n),
        .NMI_n(1'b1),
        .ram_we(we_ram),
        .VIDEO(VIDEO),
        .COLOR_LINE(COLOR_LINE),
        .RUN_FILL_OK(RUN_FILL_OK),
        .TEXT_MODE(TEXT_MODE),
        .EARLY_VIDEO(EARLY_VIDEO),   // flag output unused here
        .HGR_MODE(HGR_MODE),        // regular-HGR select -> real-machine window
        .HGR80_MODE(HGR80_MODE),    // quirk-state HGR select -> [32..591] window
        .GR2(GR2),                  // machine state flag (vga mode selects)
        .COL80(COL80),              // machine state flag (vga mode selects)
        .DHIRES_MODE(DHIRES_MODE),  // machine state flag (vga mode selects)
        .HBL(HBL),
        .VBL(VBL),
        .K(K),
        .READ_KEY(read_key),
        .AKD(akd),
        .AN(),
        .GAMEPORT(GAMEPORT),
        .PDL_STROBE(pdl_strobe),
        .STB(),
        .IO_SELECT(IO_SELECT),
        .DEVICE_SELECT(DEVICE_SELECT),
        .IO_STROBE(IO_STROBE),
        .ioctl_addr(ioctl_addr),
        .ioctl_data(ioctl_data),
        .ioctl_index(ioctl_index),
        .ioctl_download(ioctl_download),
        .ioctl_wr(ioctl_wr),
        .saturn_5_inslot(saturn_5_inslot),
        .speaker(spk_bit),
        .DBG_T65_REGS(),
        .DBG_DI(),
        .DBG_ROM_ADDR(),
        .DBG_ROM_OUT(),
        .ss_addr(ss_addr),
        .ss_wdata(ss_wdata),
        .ss_wren(ss_wren),
        .ss_rdata(core_ss_rdata),
        .machine_ce(machine_ce),
        .cpu_frozen(cpu_frozen),
        .Z80_EN(zsel),
        .Z80_A(z80_addr_x),
        .Z80_DO(z80_DO),
        .Z80_WE(z80_mem_we),
        .CPU_DI(z80_DI),
        .VIDEO_DL_OUT(video_dl),
        .CPU_PHI0_END(cpu_phi0_end)
    );

    assign ss_rdata = (ss_addr == 10'd8) ?
                      {39'd0, reset, power_on_reset, flash_clk} :
                      (ss_addr == 10'd9) ?
                      {36'd0, spk_avg, spk_sum, spk_cnt} : core_ss_rdata;

    video_pipeline vp(
        .CLK_14M(CLK_14M),
        .reset(reset),
        .VIDEO(VIDEO),
        .HBL(HBL),
        .VBL(VBL),
        // machine_ce low during save/load/OSD-pause: hold the composite
        // pipeline (and its subcarrier/comb state) frozen so the frame
        // stays put and resumes at the same color phase (see the
        // machine_ce note in video_pipeline.sv).
        .machine_ce(machine_ce),
        .COLOR_LINE(COLOR_LINE_CONTROL),
        .TEXT_MODE(TEXT_MODE),
        .LO_RES_TEXT(TEXT_COLOR),
        .SCREEN_MODE(SCREEN_MODE),
        .COLOR_PALETTE(COLOR_PALETTE),
        .RUN_FILL_OK(RUN_FILL_OK),
        .NTSC_VERTICAL_COMB(NTSC_VERTICAL_COMB),
        .EARLY_VIDEO(EARLY_VIDEO),  // live 80-col-grid flag -> vga window class + composite hshift
        .HGR_MODE(HGR_MODE),        // regular HGR -> real-machine window + CTV tap 13
        .HGR80_MODE(HGR80_MODE),    // quirk-state HGR -> [32..591] window + CTV tap idx 3
        .GR2(GR2),                  // machine state flag (vga mode selects)
        .COL80(COL80),              // machine state flag (vga mode selects)
        .DHIRES_MODE(DHIRES_MODE),  // machine state flag (vga mode selects)
        // for custom palette loader
        .ioctl_addr(ioctl_addr),
        .ioctl_data(ioctl_data),
        .ioctl_index(ioctl_index),
        .ioctl_download(ioctl_download),
        .ioctl_wr(ioctl_wr),
        .ioctl_wait(ioctl_wait),
        .use_composite(use_composite),
        .comp_bright_st(comp_bright_st),
        .comp_sat_st(comp_sat_st),
        .comp_contrast_st(comp_contrast_st),
        .comp_preset(comp_preset),
        .comp_hue_adj(comp_hue_adj),
        .HSHIFT(HSHIFT),
        .R(r),
        .G(g),
        .B(b),
        .HS(hsync),
        .VS(vsync),
        .HBL_O(hblank),
        .VBL_O(vblank)
    );

`ifdef JOY_TO_KEY
    // Joy-to-key: map the digital joystick to Apple II keystrokes. Sits next
    // to the keyboard (CLK_14M domain) and injects one-shot key presses
    // independently of the OSK virtual path, so PS/2 and the raw joystick are
    // both untouched. The build flag includes the feature and the OSD input
    // controls it at runtime.
    wire        joy_key_press;
    wire [6:0]  joy_key_code;
    joy_to_key_ext joy_to_key(
        .clk(CLK_14M),
        .reset(reset_cold),
        .enable(JOY_TO_KEY_EN),
        .dpad_sel(JOY_TO_KEY_DPAD),
        .fire_sel(JOY_TO_KEY_FIRE),
        .joy(joy),
        // Select is bus bit 7; `joy` is already zeroed by the wrapper while
        // the OSK is up, so shift is naturally 0 then (Select = OSK opacity).
        .shift(joy[7]),
        .ioctl_download(ioctl_download),
        .ioctl_wr(ioctl_wr),
        .ioctl_addr(ioctl_addr),
        .ioctl_data(ioctl_data),
        .ioctl_index(ioctl_index),
        .joy_key_press(joy_key_press),
        .joy_key_code(joy_key_code)
    );
`endif

    keyboard keyboard(
        .PS2_Key(PS2_Key),
        .virtual_active(virtual_keyboard_active),
        .virtual_event(virtual_keyboard_event),
        .virtual_pressed(virtual_keyboard_pressed),
        .virtual_code(virtual_keyboard_code),
        .virtual_control(virtual_control),
        .virtual_open_apple(virtual_open_apple),
        .virtual_closed_apple(virtual_closed_apple),
`ifdef JOY_TO_KEY
        .joy_key_code(joy_key_code),
        .joy_key_press(joy_key_press),
`endif
        .CLK_14M(CLK_14M),
        .reset(reset_cold),	// use reset_cold, not reset so we keep the
                              // keyboard state machine running for key up
                              // events during / after reset
        .reads(read_key),
        .K(K),
        .akd(akd),
        .open_apple(open_apple),
        .closed_apple(closed_apple),
        .soft_reset(soft_reset),
        .video_toggle(video_switch),
        .palette_toggle(palette_switch)
    );

    assign DISK_ACT = ~(D1_ACTIVE | D2_ACTIVE);

    // WOZ Disk II slot controller (rtl/woz/disk_ii_woz.sv)
    wire clk_14m_disk = CLK_14M & machine_ce & ~cpu_stall;
    wire w_d1_step, w_d2_step, w_d1_trk0, w_d2_trk0, w_d1_io, w_d2_io;
    wire w_d1_motor, w_d2_motor;
    disk_ii_woz disk(
        .CLK_14M(clk_14m_disk),
        .RESET(reset),
        .DD_RESET(reset_cold),
        .PHASE_ZERO(PHASE_ZERO),
        .IO_SELECT(IO_SELECT[6]),
        .DEVICE_SELECT(DEVICE_SELECT[6]),
        .WE(cpu_we),
        .A(ADDR),
        .D_IN(D),
        .D_OUT(DISK_DO),
        .D1_ACTIVE(D1_ACTIVE),
        .D2_ACTIVE(D2_ACTIVE),
        .D1_STEP(w_d1_step),
        .D2_STEP(w_d2_step),
        .D1_TRACK0(w_d1_trk0),
        .D2_TRACK0(w_d2_trk0),
        .D1_IO(w_d1_io),
        .D2_IO(w_d2_io),
        .D1_MOTOR_ON(w_d1_motor),
        .D2_MOTOR_ON(w_d2_motor),
        .D1_WP(D1_WP),
        .D2_WP(D2_WP),
        .SD_LBA0(SD_LBA0),
        .SD_RD0(SD_RD0),
        .SD_WR0(SD_WR0),
        .SD_ACK0(SD_ACK0),
        .SD_BUFF_DIN0(SD_BUFF_DIN0),
        .SD_BLK_CNT0(SD_BLK_CNT0),
        .SD_LBA1(SD_LBA1),
        .SD_RD1(SD_RD1),
        .SD_WR1(SD_WR1),
        .SD_ACK1(SD_ACK1),
        .SD_BUFF_DIN1(SD_BUFF_DIN1),
        .SD_BLK_CNT1(SD_BLK_CNT1),
        .SD_BUFF_ADDR(SD_BUFF_ADDR),
        .SD_BUFF_DOUT(SD_BUFF_DOUT),
        .SD_BUFF_WR(SD_BUFF_WR),
        .IMG_MOUNTED0(IMG_MOUNTED0),
        .IMG_MOUNTED1(IMG_MOUNTED1),
        .IMG_READONLY(IMG_READONLY),
        .IMG_SIZE(IMG_SIZE)
    );

// HDD presence: the full build and SIM_FAST_HDD keep it; plain SIM_FAST stubs slot 7.
`ifdef SIM_FAST
  `ifdef SIM_FAST_HDD
    `define __HDD_PRESENT
  `endif
`else
  `define __HDD_PRESENT
`endif
`ifdef __HDD_PRESENT
    hdd hdd(
        .CLK_14M(CLK_14M),
        .IO_SELECT(IO_SELECT[7]),
        .DEVICE_SELECT(DEVICE_SELECT[7]),
        .RESET(reset),
        .A(ADDR),
        .RD(~cpu_we),
        .D_IN(D),
        .D_OUT(HDD_DO),
        .sector(HDD_SECTOR),
        .hdd_read(HDD_READ),
        .hdd_write(HDD_WRITE),
        .hdd_mounted(HDD_MOUNTED),
        .hdd_protect(HDD_PROTECT),
        .ram_addr(HDD_RAM_ADDR),
        .ram_di(HDD_RAM_DI),
        .ram_do(HDD_RAM_DO),
        .ram_we(HDD_RAM_WE)
    );
`else
    // SIM_FAST: no HDD - 6502 sees an empty slot 7
    assign HDD_DO     = 8'b0;
    assign HDD_SECTOR = 16'b0;
    assign HDD_READ   = 1'b0;
    assign HDD_WRITE  = 1'b0;
`endif

    wire snd_cold_rst = reset_cold | soft_reset;
    reg  q3_d;
    initial q3_d = 1'b0;
    always @(posedge CLK_14M) begin
        if (machine_ce)
            q3_d <= CLK_2M;
    end

    wire snd_ph0_en    = machine_ce & ~cpu_stall & cpu_phi0_end;
    wire snd_q3_en     = machine_ce & ~cpu_stall & (~q3_d & CLK_2M);
    wire z80_bus_valid = ~z80_mreq_n & z80_rfsh_n;
    wire snd_bus_qual  = ~zsel | z80_bus_valid;
    wire snd_bus_ce    = snd_ph0_en & (zsel ? z80_bus_valid : ~CPU_WAIT);

`ifdef SIM_FAST
    wire _sim_fast_snd_unused = &{1'b0, sndcard_4_mode, sndcard_5_mode, sndcard_vol, snd_q3_en, snd_bus_qual, snd_bus_ce};
    assign phasor_4_do      = 8'b0;
    assign phasor_4_oe      = 1'b0;
    assign phasor_4_irq     = 1'b0;
    assign phasor_4_audio_l = 16'sd0;
    assign phasor_4_audio_r = 16'sd0;
    assign phasor_5_do      = 8'b0;
    assign phasor_5_oe      = 1'b0;
    assign phasor_5_irq     = 1'b0;
    assign phasor_5_audio_l = 16'sd0;
    assign phasor_5_audio_r = 16'sd0;
`else
    wire slot4_speech_capable = (sndcard_4_mode == 2'd1) || (sndcard_4_mode == 2'd2);
    wire slot5_speech_capable = (sndcard_5_mode == 2'd1) || (sndcard_5_mode == 2'd2);
    wire speech_en            = slot4_speech_capable || slot5_speech_capable;
    wire speech_on_slot5      = !slot4_speech_capable && slot5_speech_capable;

    reg [1:0] prev_snd4_mode;
    reg [1:0] prev_snd5_mode;
    reg       prev_sp_slot5;
    initial begin
        prev_snd4_mode = 2'd0;
        prev_snd5_mode = 2'd0;
        prev_sp_slot5  = 1'b0;
    end
    always @(posedge CLK_14M) begin
        prev_snd4_mode <= sndcard_4_mode;
        prev_snd5_mode <= sndcard_5_mode;
        prev_sp_slot5  <= speech_on_slot5;
    end

    wire snd4_mode_rst = (sndcard_4_mode != prev_snd4_mode);
    wire snd5_mode_rst = (sndcard_5_mode != prev_snd5_mode);
    wire speech_rebind = (speech_on_slot5 != prev_sp_slot5) |
                         (speech_on_slot5 ? snd5_mode_rst : snd4_mode_rst);

    wire               s4_ssi1_wr_sel, s4_ssi2_wr_sel, s4_sc01_wr_sel;
    wire        [2:0]  s4_ssi_reg_addr;
    wire        [7:0]  s4_ssi_din, s4_sc01_din;
    wire               s5_ssi1_wr_sel, s5_ssi2_wr_sel, s5_sc01_wr_sel;
    wire        [2:0]  s5_ssi_reg_addr;
    wire        [7:0]  s5_ssi_din, s5_sc01_din;

    wire               sp_ssi1_d7, sp_ssi2_d7;
    wire               sp_ssi1_ar_n, sp_ssi2_ar_n, sp_sc01_ar;
    wire               sp_ssi1_native_used, sp_ssi2_native_used;
    wire signed [15:0] sp_ssi1_audio, sp_ssi2_audio;

    wire s4_sp_own = slot4_speech_capable;
    wire s5_sp_own = speech_on_slot5;

    phasor_speech shared_speech(
        .clk              (CLK_14M),
        .reset            (reset),
        .cold_reset       (snd_cold_rst | ~speech_en | speech_rebind),
        .ph0_en           (snd_ph0_en),
        .bus_ce           (snd_bus_ce),
        .ssi1_wr_sel      (speech_on_slot5 ? s5_ssi1_wr_sel  : s4_ssi1_wr_sel),
        .ssi2_wr_sel      (speech_on_slot5 ? s5_ssi2_wr_sel  : s4_ssi2_wr_sel),
        .reg_addr         (speech_on_slot5 ? s5_ssi_reg_addr : s4_ssi_reg_addr),
        .din              (speech_on_slot5 ? s5_ssi_din      : s4_ssi_din),
        .sc01_wr_sel      (speech_on_slot5 ? s5_sc01_wr_sel  : s4_sc01_wr_sel),
        .sc01_din         (speech_on_slot5 ? s5_sc01_din     : s4_sc01_din),
        .ssi1_d7          (sp_ssi1_d7),
        .ssi2_d7          (sp_ssi2_d7),
        .ssi1_ar_n        (sp_ssi1_ar_n),
        .ssi2_ar_n        (sp_ssi2_ar_n),
        .sc01_ar          (sp_sc01_ar),
        .ssi1_native_used (sp_ssi1_native_used),
        .ssi2_native_used (sp_ssi2_native_used),
        .ssi1_audio       (sp_ssi1_audio),
        .ssi2_audio       (sp_ssi2_audio)
    );

    phasor_card phasor_4(
        .clk              (CLK_14M),
        .reset            (reset),
        .cold_reset       (snd_cold_rst | snd4_mode_rst),
        .ph0_en           (snd_ph0_en),
        .q3_en            (snd_q3_en),
        .bus_ce           (snd_bus_ce),
        .card_mode        (sndcard_4_mode),
        .vol_sel          (sndcard_vol),
        .io_sel           (IO_SELECT[4] & snd_bus_qual),
        .dev_sel          (DEVICE_SELECT[4] & snd_bus_qual),
        .we               (cpu_we),
        .addr             (ADDR[7:0]),
        .din              (D),
        .float_bus        (video_dl),
        .dout             (phasor_4_do),
        .dout_oe          (phasor_4_oe),
        .irq              (phasor_4_irq),
        .audio_l          (phasor_4_audio_l),
        .audio_r          (phasor_4_audio_r),
        .ssi1_wr_sel      (s4_ssi1_wr_sel),
        .ssi2_wr_sel      (s4_ssi2_wr_sel),
        .ssi_reg_addr     (s4_ssi_reg_addr),
        .ssi_din          (s4_ssi_din),
        .sc01_wr_sel      (s4_sc01_wr_sel),
        .sc01_din         (s4_sc01_din),
        .ssi1_d7          (s4_sp_own ? sp_ssi1_d7          : 1'b0),
        .ssi2_d7          (s4_sp_own ? sp_ssi2_d7          : 1'b0),
        .ssi1_ar_n        (s4_sp_own ? sp_ssi1_ar_n        : 1'b1),
        .ssi2_ar_n        (s4_sp_own ? sp_ssi2_ar_n        : 1'b1),
        .sc01_ar          (s4_sp_own ? sp_sc01_ar          : 1'b1),
        .ssi1_native_used (s4_sp_own ? sp_ssi1_native_used : 1'b0),
        .ssi2_native_used (s4_sp_own ? sp_ssi2_native_used : 1'b0),
        .ssi1_audio       (s4_sp_own ? sp_ssi1_audio       : 16'sd0),
        .ssi2_audio       (s4_sp_own ? sp_ssi2_audio       : 16'sd0)
    );

    phasor_card phasor_5(
        .clk              (CLK_14M),
        .reset            (reset),
        .cold_reset       (snd_cold_rst | snd5_mode_rst),
        .ph0_en           (snd_ph0_en),
        .q3_en            (snd_q3_en),
        .bus_ce           (snd_bus_ce),
        .card_mode        (sndcard_5_mode),
        .vol_sel          (sndcard_vol),
        .io_sel           (IO_SELECT[5] & snd_bus_qual),
        .dev_sel          (DEVICE_SELECT[5] & snd_bus_qual),
        .we               (cpu_we),
        .addr             (ADDR[7:0]),
        .din              (D),
        .float_bus        (video_dl),
        .dout             (phasor_5_do),
        .dout_oe          (phasor_5_oe),
        .irq              (phasor_5_irq),
        .audio_l          (phasor_5_audio_l),
        .audio_r          (phasor_5_audio_r),
        .ssi1_wr_sel      (s5_ssi1_wr_sel),
        .ssi2_wr_sel      (s5_ssi2_wr_sel),
        .ssi_reg_addr     (s5_ssi_reg_addr),
        .ssi_din          (s5_ssi_din),
        .sc01_wr_sel      (s5_sc01_wr_sel),
        .sc01_din         (s5_sc01_din),
        .ssi1_d7          (s5_sp_own ? sp_ssi1_d7          : 1'b0),
        .ssi2_d7          (s5_sp_own ? sp_ssi2_d7          : 1'b0),
        .ssi1_ar_n        (s5_sp_own ? sp_ssi1_ar_n        : 1'b1),
        .ssi2_ar_n        (s5_sp_own ? sp_ssi2_ar_n        : 1'b1),
        .sc01_ar          (s5_sp_own ? sp_sc01_ar          : 1'b1),
        .ssi1_native_used (s5_sp_own ? sp_ssi1_native_used : 1'b0),
        .ssi2_native_used (s5_sp_own ? sp_ssi2_native_used : 1'b0),
        .ssi1_audio       (s5_sp_own ? sp_ssi1_audio       : 16'sd0),
        .ssi2_audio       (s5_sp_own ? sp_ssi2_audio       : 16'sd0)
    );
`endif

`ifdef SIM_FAST
    // SIM_FAST: no Superserial in slot 2
    assign SSC_DO     = 8'b0;
    assign SSC_ROM_EN = 1'b0;
    assign ssc_irq_n  = 1'b1;
    assign UART_TXD   = 1'b0;
    assign UART_RTS   = 1'b0;
    assign UART_DTR   = 1'b0;
`else
    superserial ssc(
        .CLK_50M(CLK_50M),
        .CLK_14M(CLK_14M),
        .CLK_2M(CLK_2M),
        .PH_2(PHASE_ZERO),
        .IO_SELECT_N(~IO_SELECT[2]),
        .DEVICE_SELECT_N(~DEVICE_SELECT[2]),
        .IO_STROBE_N(~IO_STROBE),
        .ADDRESS(ADDR),
        .RW_N(~cpu_we),
        .RESET(reset),
        .DATA_IN(D),
        .DATA_OUT(SSC_DO),
        .ROM_EN(SSC_ROM_EN),
        .UART_CTS(UART_CTS),
        .UART_RTS(UART_RTS),
        .UART_RXD(UART_RXD),
        .UART_TXD(UART_TXD),
        .UART_DTR(UART_DTR),
        .UART_DSR(UART_DSR),
        .IRQ_N(ssc_irq_n)
    );
`endif

`ifdef SIM_FAST
    // SIM_FAST / DEBUG_NO_CARDS: no mouse in slot 4
    assign MOUSE_4_DO    = 8'b0;
    assign MOUSE_4_OE    = 1'b0;
    assign mouse_4_irq_n = 1'b1;
`else
    applemouse mouse_4(
        .CLK_14M(CLK_14M),
        .CLK_2M(CLK_2M),
        .PHASE_ZERO(PHASE_ZERO),
        .IO_SELECT(IO_SELECT[4] & mouse_4_inslot),
        .IO_STROBE(IO_STROBE),
        .DEVICE_SELECT(DEVICE_SELECT[4] & mouse_4_inslot),
        .RESET(reset),
        .A(ADDR),
        .RNW(~cpu_we),
        .D_IN(D),
        .D_OUT(MOUSE_4_DO),
        .OE(MOUSE_4_OE),
        .IRQ_N(mouse_4_irq_n),
        .STROBE(mouse_strobe),
        .X(mouse_x),
        .Y(mouse_y),
        .SCALE(2'b00),
        .BUTTON(mouse_button)
    );
`endif

`ifdef SIM_FAST
    // SIM_FAST / DEBUG_NO_CARDS: no mouse in slot 5
    assign MOUSE_5_DO    = 8'b0;
    assign MOUSE_5_OE    = 1'b0;
    assign mouse_5_irq_n = 1'b1;
`else
    applemouse mouse_5(
        .CLK_14M(CLK_14M),
        .CLK_2M(CLK_2M),
        .PHASE_ZERO(PHASE_ZERO),
        .IO_SELECT(IO_SELECT[5] & mouse_5_inslot),
        .IO_STROBE(IO_STROBE),
        .DEVICE_SELECT(DEVICE_SELECT[5] & mouse_5_inslot),
        .RESET(reset),
        .A(ADDR),
        .RNW(~cpu_we),
        .D_IN(D),
        .D_OUT(MOUSE_5_DO),
        .OE(MOUSE_5_OE),
        .IRQ_N(mouse_5_irq_n),
        .STROBE(mouse_strobe),
        .X(mouse_x),
        .Y(mouse_y),
        .SCALE(2'b00),
        .BUTTON(mouse_button)
    );
`endif

`ifdef SIM_FAST
    // SIM_FAST: no NSC in the slot ROM space
    assign CLOCK_DO = 8'b0;
    assign CLOCK_OE = 1'b0;
`else
    // No Slot Clock (NSC): DS1216E-style software time interface hiding
    // under each slot's ROM page at offsets $00-$07 (replaces the old
    // clock_card; see NSC_PORT_NOTES.md). nsc_ticker supplies BCD time/date
    // (HPS RTC reload + free-running calendar); no_slot_clock (BSD port of
    // jtflanagan/AppleTini's module) implements the 64-write unlock /
    // 64-bit readout protocol on the bus.
    wire        nsc_time_en;
    wire [63:0] nsc_time_bcd;

    nsc_ticker nsc_tkr(
        .clk(CLK_14M),
        .rst(reset),
        .rtc(RTC),
        .time_bcd(nsc_time_bcd),
        .time_en(nsc_time_en)
    );

    // Reachable from any slot 1-6 wide window ($C1xx-$C7xx; $C3xx only when
    // C3ROM is set) or the $C8xx-$CFFF slot-ROM window (IO_STROBE decode).
    // The stock driver probes slots 3,1,2,4-7 then internal, so with the
    // default C3ROM=0 it finds the NSC at $C1xx. The module itself restricts
    // to offsets $00-$07.
    wire nsc_slot_sel = IO_SELECT[6] |
                        (IO_SELECT[5] & (sndcard_5_mode == 2'd0)) |
                        (IO_SELECT[4] & (sndcard_4_mode == 2'd0)) |
                        IO_SELECT[3] | IO_SELECT[2] | IO_SELECT[1] |
                        IO_STROBE;

    no_slot_clock nsc(
        .clk(CLK_14M),
        .rst(reset),
        .strobe(PHASE_ZERO_R),
        .addr(ADDR),
        .rw(~cpu_we),
        .slot_sel(nsc_slot_sel),
        .input_time({20'b0, nsc_time_bcd}),
        .input_time_en(nsc_time_en),
        .wr_data(CLOCK_DO),
        .wr_data_en(CLOCK_OE)
    );
`endif

    always @(posedge CLK_14M) begin
        if (ss_wren && (ss_addr == 10'd9)) begin
            spk_cnt <= ss_wdata[8:0];
            spk_sum <= ss_wdata[17:9];
            spk_avg <= ss_wdata[27:18];
        end else if (machine_ce) begin
            if (spk_cnt == 9'd297) begin
                spk_cnt <= 9'd0;
                spk_sum <= 9'd0;
                spk_avg <= spk_div[9:0];
            end else begin
                spk_cnt <= spk_cnt + 9'd1;
                if (spk_bit) spk_sum <= spk_sum + 9'd1;
            end
        end
    end
    // ------------------------------------------------------------------
    // Microsoft Z80 Softcard (slot 4)
    // ------------------------------------------------------------------

    // CPU select flip-flop. system.v toggles on any write to $C4xx:
    //   if ((~cclke)&(ca[15:8]==8'hC4)&we) zsel<=~zsel
    // There, 'ca' is combinational so the condition clears itself as soon as
    // the newly active CPU drives the bus. Here both ADDR and z80_A are
    // registered, so the stale address of the CPU just parked could retrigger
    // the toggle. The guard counter blanks detection for two CPU cycles,
    // giving the incoming CPU time to update its address bus.
    `ifdef DEBUG_NO_CARDS
    // Debug build (see the DEBUG_NO_CARDS note after the T80s instance): the
    // softcard is not built; hold the bus hand-off off so the 6502 keeps the
    // bus, and tie the Z80 bus nets idle.
    always @(posedge CLK_14M or posedge reset) begin
        if (reset) begin
            zsel <= 1'b0;
            zsel_guard <= 2'd0;
        end else begin
            zsel <= 1'b0;
            zsel_guard <= 2'd0;
        end
    end
    assign z80_mreq_n = 1'b1;
    assign z80_rd_n   = 1'b1;
    assign z80_wr_n   = 1'b1;
    assign z80_rfsh_n = 1'b1;
    assign z80_A      = 16'h0000;
    assign z80_DO     = 8'h00;
    `else
    always @(posedge CLK_14M or posedge reset) begin
        if (reset) begin
            zsel <= 1'b0;
            zsel_guard <= 2'd0;
        end else if (!softcard_4_inslot) begin
            zsel <= 1'b0;
            zsel_guard <= 2'd0;
        end else if (machine_ce && PHASE_ZERO_F) begin
            if (zsel_guard != 2'd0)
                zsel_guard <= zsel_guard - 2'd1;
            // Any write to $C4xx (the Z80's $E4xx) hands the bus to the other
            // CPU. ADDR/cpu_we come from whichever CPU drives the core bus.
            else if (ADDR[15:8] == 8'hC4 && cpu_we) begin
                zsel <= ~zsel;
                zsel_guard <= 2'd2;
            end
        end
    end

    // Softcard address translation: the card wires the Z80 address bus to the
    // Apple bus with the top nibble incremented, so CP/M gets contiguous RAM
    // from $0000 and the Apple I/O page lands where the Z80 will not run code.
    //   Z80 $0000-$AFFF -> Apple $1000-$BFFF   (main RAM)
    //   Z80 $B000-$DFFF -> Apple $D000-$FFFF   (language card RAM)
    //   Z80 $E000-$EFFF -> Apple $C000-$CFFF   (I/O and slot ROM)
    //   Z80 $F000-$FFFF -> Apple $0000-$0FFF   (zero page and stack)
    always @* begin
        case (z80_A[15:12])
            4'hB:    z80_ham = 4'hD;
            4'hC:    z80_ham = 4'hE;
            4'hD:    z80_ham = 4'hF;
            4'hE:    z80_ham = 4'hC;
            4'hF:    z80_ham = 4'h0;
            default: z80_ham = z80_A[15:12] + 4'd1;
        endcase
    end

    // The Softcard Z80 ran at 2MHz, twice the Apple bus rate. PHASE_ZERO_F
    // alone gives 1MHz, so add a second clock enable in the middle of the
    // video phase, where the RAM is busy with video and not with the Z80.
    // Internal Z80 operations then run at 2MHz while memory accesses stay at
    // 1MHz -- correct, since there is one CPU RAM slot per bus cycle.
    always @(posedge CLK_14M) begin
        z80_vid_cen <= 1'b0;
        if (PHASE_ZERO_F)
            z80_vid_cnt <= 3'd0;
        else if (!PHASE_ZERO) begin
            if (z80_vid_cnt != 3'd7)
                z80_vid_cnt <= z80_vid_cnt + 3'd1;
            if (z80_vid_cnt == 3'd3)
                z80_vid_cen <= 1'b1;
        end
    end

    // Stall the extra enable on real memory accesses. On a read the RAM data is
    // not there yet; on a write ram_we is gated by PHASE_ZERO=1, so advancing
    // now would drop WR_n before the RAM commits and lose the write.
    wire z80_wait_n = ~(zsel & z80_vid_cen & ~z80_mreq_n & z80_rfsh_n);

    // The core latches CPU read data (CPU_DL) on the PHASE_ZERO_F edge itself,
    // so step the Z80 one clock later -- the same edge the 6502 uses (CPU_EN).
    reg z80_cpu_cen = 1'b0;
    always @(posedge CLK_14M) z80_cpu_cen <= PHASE_ZERO_F;

    // ponytail: Z80 state is not in save states; allow_ss is blocked instead.
    wire z80_cen = (z80_cpu_cen | z80_vid_cen) & zsel & machine_ce & ~cpu_stall;

    T80s #(.Mode(0), .T2Write(1), .IOWait(0)) softcard(
        .RESET_n(~reset),
        .CLK(CLK_14M),
        .CEN(z80_cen),
        .WAIT_n(z80_wait_n),
        .INT_n(1'b1),
        .NMI_n(1'b1),
        .BUSRQ_n(1'b1),
        .M1_n(),
        .MREQ_n(z80_mreq_n),
        .IORQ_n(),
        .RD_n(z80_rd_n),
        .WR_n(z80_wr_n),
        .RFSH_n(z80_rfsh_n),
        .HALT_n(),
        .BUSAK_n(),
        .A(z80_A),
        .DI(z80_DI),
        .DO(z80_DO)
    );
    `endif

    // DEBUG_NO_CARDS (Verilog define; enable via set_global_assignment
    // VERILOG_MACRO - see debug_compile.bat): debug-build stub set; no
    // effect on release builds.

    // spk_avg is an unsigned duty average (0..512), AC-coupled (~20 Hz) into
    // signed 16-bit PCM so an idle high speaker bit retains full card headroom.
    wire [9:0] spk_att = (SPK_GAIN == 2'd3) ? 10'd0
                       : (SPK_GAIN == 2'd2) ? {2'b00, spk_avg[9:2]}
                       : (SPK_GAIN == 2'd1) ? {1'b0,  spk_avg[9:1]}
                       : spk_avg;
    reg signed [24:0] spk_dc;
    initial spk_dc = 25'sd0;
    wire signed [24:0] spk_target = $signed({2'b00, spk_att, 13'd0});
    always @(posedge CLK_14M) begin
        if (snd_cold_rst)
            spk_dc <= 25'sd0;
        else if (snd_ph0_en)
            spk_dc <= spk_dc + ((spk_target - spk_dc) >>> 13);
    end
    wire signed [24:0] spk_ac_diff = spk_target - spk_dc;
    wire signed [16:0] spk_ac      = spk_ac_diff[24:8];

    wire signed [17:0] audio_sum_l = $signed({{2{phasor_4_audio_l[15]}}, phasor_4_audio_l}) +
                                     $signed({{2{phasor_5_audio_l[15]}}, phasor_5_audio_l}) +
                                     $signed({spk_ac[16], spk_ac});
    wire signed [17:0] audio_sum_r = $signed({{2{phasor_4_audio_r[15]}}, phasor_4_audio_r}) +
                                     $signed({{2{phasor_5_audio_r[15]}}, phasor_5_audio_r}) +
                                     $signed({spk_ac[16], spk_ac});
    assign AUDIO_L = (audio_sum_l > 18'sd32767)  ? 16'sh7FFF :
                     (audio_sum_l < -18'sd32768) ? 16'sh8000 : audio_sum_l[15:0];
    assign AUDIO_R = (audio_sum_r > 18'sd32767)  ? 16'sh7FFF :
                     (audio_sum_r < -18'sd32768) ? 16'sh8000 : audio_sum_r[15:0];

endmodule
