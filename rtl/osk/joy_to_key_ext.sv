//=============================================================================
// joy_to_key_ext.sv - OSD preset selectors for the pinned joy_to_key
//
// joy_to_key is byte-pinned by the Analogue Pocket core to be kept in sync,
// we add an overlay with presets (this file) to customize built-in settings
//=============================================================================

module joy_to_key_ext (
    input  wire        clk,
    input  wire        reset,             // machine reset, not power-up
    input  wire        enable,            // master on/off switch for the feature
    input  wire [2:0]  dpad_sel,          // preset for the direction half
    input  wire [2:0]  fire_sel,          // preset for the button half
    input  wire [15:0] joy,               // live joystick bus, never gated
    input  wire        shift,             // Select held
    // host download bus - receives profiles, never forwards onward
    input  wire        ioctl_download,
    input  wire        ioctl_wr,
    input  wire [24:0] ioctl_addr,
    input  wire [7:0]  ioctl_data,
    input  wire [7:0]  ioctl_index,
    output wire        joy_key_press,
    output wire [6:0]  joy_key_code
);

    // Same file slot the host uses to load a map.
    localparam [7:0] JOYMAP_INDEX = 8'h03;

    // Bytes 0-3 are the directions, 4-9 the buttons, 10-15 the same buttons
    // with Select held; codes are plain Apple II keystrokes.

    //-------------------------------------------------------------------------
    // Preset tables.
    //-------------------------------------------------------------------------

    // dpad_sel: 0 Cursor  1 IJKL  2 IJKM(=donor default)  3 QAOP
    //           4 A/Z + Left/Right (horizontal = cursor keys)  5 Custom Map
    // q: 0=right 1=left 2=down 3=up
    function [7:0] dpad_byte;
        input [2:0] sel;
        input [1:0] q;
        begin
            case (sel)
                3'd0:    dpad_byte = (q == 2'd0) ? 8'h15 : (q == 2'd1) ? 8'h08 :
                              (q == 2'd2) ? 8'h0A : 8'h0B;         // r L d u
                3'd1:    dpad_byte = (q == 2'd0) ? 8'h4C : (q == 2'd1) ? 8'h4A :
                              (q == 2'd2) ? 8'h4B : 8'h49;         // L J K I
                3'd2:    dpad_byte = (q == 2'd0) ? 8'h4B : (q == 2'd1) ? 8'h4A :
                              (q == 2'd2) ? 8'h4D : 8'h49;         // K J M I
                3'd3:    dpad_byte = (q == 2'd0) ? 8'h50 : (q == 2'd1) ? 8'h4F :
                              (q == 2'd2) ? 8'h41 : 8'h51;         // P O A Q
                3'd4:    dpad_byte = (q == 2'd0) ? 8'h15 : (q == 2'd1) ? 8'h08 :
                              (q == 2'd2) ? 8'h5A : 8'h41;         // r L Z A
                default: dpad_byte = 8'h00;                         // 5 = Custom Map
            endcase
        end
    endfunction

    // fire_sel: 0 None  1 Space/Ret/ESC(+R)  2 U/O  3 1-5/Ret  4 Custom Map
    // k: 0..5 = A,B,L,R,X,Y   6..11 = same six with Select held
    function [7:0] fire_byte;
        input [2:0] sel;
        input [3:0] k;
        begin
            case (sel)
                3'd1:    fire_byte = (k == 4'd0) ? 8'h20 : (k == 4'd1) ? 8'h0D :
                              (k == 4'd2) ? 8'h1B : (k == 4'd3) ? 8'h0D : 8'h00;
                                                            // Space,Ret,ESC(L),Ret(R)
                3'd2:    fire_byte = (k == 4'd0) ? 8'h55 : (k == 4'd1) ? 8'h4F :
                                                                   8'h00;   // U,O
                3'd3:    fire_byte = (k == 4'd0) ? 8'h31 : (k == 4'd1) ? 8'h32 :
                              (k == 4'd2) ? 8'h35 : (k == 4'd3) ? 8'h0D :
                              (k == 4'd4) ? 8'h33 : (k == 4'd5) ? 8'h34 :
                              (k == 4'd6) ? 8'h36 : (k == 4'd7) ? 8'h37 :
                              (k == 4'd8) ? 8'h30 : (k == 4'd9) ? 8'h0D :
                              (k == 4'd10) ? 8'h38 : (k == 4'd11) ? 8'h39 : 8'h00;
                              // unshift A B L R X Y = 1 2 5 Ret 3 4
                              // Select+A B L R X Y = 6 7 0 Ret 8 9
                default: fire_byte = 8'h00;                   // 0 None, 4 Custom Map
            endcase

        end
    endfunction

    //-------------------------------------------------------------------------
    // Profile reception: the published copy survives machine reset so a loaded
    // profile outlives warm and cold resets, clearing only at power-up.
    //-------------------------------------------------------------------------
    reg [127:0] prof_raw;
    reg [127:0] prof_pub;      // only complete downloads reach here
    reg [15:0]  dl_seen;       // bytes seen in the current download
    reg         dl_d;          // previous cycle's download flag

    initial begin
        prof_raw    = 128'h0;
        prof_pub    = 128'h0;
        dl_seen     = 16'h0;
        dl_d        = 1'b0;
    end

    wire [3:0] prof_widx = ioctl_addr[3:0];

    always @(posedge clk) begin
        if (reset) begin
            // Abandon a half-received download, but keep the last good profile.
            dl_seen <= 16'h0;
            dl_d    <= 1'b0;
        end else begin
            dl_d <= ioctl_download;
            // Restart byte accounting on a new download, else an incomplete
            // one would be taken for the previous complete profile.
            if (ioctl_download && (!dl_d || ioctl_index != JOYMAP_INDEX))
                dl_seen <= 16'h0;
            if (ioctl_download && (ioctl_index == JOYMAP_INDEX) && ioctl_wr
                && (ioctl_addr < 25'd16)) begin
                // Invalid bytes become "no key" instead of a truncated value.
                prof_raw[prof_widx*8 +: 8] <= (ioctl_data > 8'd127) ? 8'h00 : ioctl_data;
                dl_seen[prof_widx]         <= 1'b1;
            end
            // Publish only when every byte arrived, so an interrupted download
            // cannot blank a working profile.
            if (dl_d && !ioctl_download && (&dl_seen))
                prof_pub <= prof_raw;
        end
    end

    //-------------------------------------------------------------------------
    // Composition: unexpected selector values fold onto a defined row so the
    // map can never come out blank.
    //-------------------------------------------------------------------------
    wire [2:0] dsel = (dpad_sel == 3'd6 || dpad_sel == 3'd7) ? 3'd0 : dpad_sel;
    wire [2:0] fsel = (fire_sel  == 3'd5 || fire_sel  == 3'd6 || fire_sel == 3'd7)
                      ? 3'd0 : fire_sel;

    reg [127:0] comp;
    integer ci;
    always @(*) begin
        for (ci = 0; ci < 16; ci = ci + 1) begin
            if (ci < 4)
                comp[ci*8 +: 8] = (dsel == 3'd5) ? prof_pub[ci*8 +: 8]
                                                 : dpad_byte(dsel, ci[1:0]);
            else
                comp[ci*8 +: 8] = (fsel == 3'd4) ? prof_pub[ci*8 +: 8]
                                                  : fire_byte(fsel, ci[3:0] - 4'd4);
        end
    end

    //-------------------------------------------------------------------------
    // Burst installer, redundancy check, emission gate.
    //-------------------------------------------------------------------------
    reg [3:0]   bcnt;
    reg         installing;
    reg [127:0] installed;     // what the donor table currently holds
    reg         have_installed;

    initial begin
        bcnt          = 4'd0;
        installing    = 1'b1;   // install the power-up map too
        installed     = 128'h0;
        have_installed= 1'b0;
    end

    // A burst runs whenever the wanted map differs from the installed one.
    wire composed = (comp != installed) || !have_installed;

    always @(posedge clk) begin
        if (reset) begin
            // Re-install after reset: the donor kept its old map, but a
            // profile may have been published while the core was in reset.
            installing <= 1'b1;
            bcnt       <= 4'd0;
        end else begin
            if (installing) begin
                bcnt <= bcnt + 4'd1;
                if (bcnt == 4'd15) begin
                    installing <= 1'b0;
                    bcnt        <= 4'd0;
                end
            end else if (composed) begin
                installing <= 1'b1;
            end
            // Changes arriving mid-burst leave the installed copy stale, which
            // re-arms a burst automatically; repeated changes collapse into
            // one follow-up.
        end
    end

    // Track what has actually been written, for the redundancy check.
    always @(posedge clk) begin
        if (installing) begin
            installed[bcnt*8 +: 8] <= comp[bcnt*8 +: 8];
            have_installed         <= 1'b1;
        end
    end

    // Generated map writes reach only the donor below, never the shared
    // download bus.
    wire       d_download = installing;
    wire       d_wr       = installing;
    wire [24:0] d_addr    = {21'b0, bcnt};
    wire [7:0]  d_data    = comp[bcnt*8 +: 8];

    wire       donor_press;
    wire [6:0] donor_code;

    joy_to_key u_donor (
        .clk           (clk),
        .reset         (reset),
        .enable        (enable),
        .joy           (joy),
        .shift         (shift),
        .ioctl_download(d_download),
        .ioctl_wr      (d_wr),
        .ioctl_addr    (d_addr),
        .ioctl_data    (d_data),
        .ioctl_index   (JOYMAP_INDEX),
        .joy_key_press (donor_press),
        .joy_key_code  (donor_code)
    );

    // Keys are suppressed while the map is being rewritten.
    assign joy_key_press = donor_press && !installing;
    assign joy_key_code  = donor_code;

endmodule
