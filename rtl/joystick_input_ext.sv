//
// joystick_input_ext.sv - selectable gamepad response curves for the Apple ][
// joystick, added on top of the donor handler.
/////////////////////////////////////////////////////////////////////////
//
// Apple ][ joystick input handler for MiSTer FPGA
// Copyright (c) 2026 Newsdee
//
// Based on the work of
// Copyright (c) 2016 Sorgelig
//
// This source file is free software: you can redistribute it and/or modify
// it under the terms of the Lesser GNU General Public License as published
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
//
/////////////////////////////////////////////////////////////////////////

module joystick_input_ext #(
	parameter integer RELATIVE_UPDATE_CYCLES = 143182
) (
	input  wire        clk,
	input  wire        reset,
	input  wire [15:0] joystick_digital,
	input  wire [15:0] joystick_analog,
	input  wire  [7:0] paddle,
	input  wire        swap_axes,
	input  wire        paddle_as_x,
	input  wire        paddle_as_y,
	input  wire  [2:0] x_center,
	input  wire  [2:0] mode,          // response curve: absolute or a relative variant
	output wire [15:0] joy_an,
	output wire  [7:0] joy
);

localparam integer RELATIVE_UPDATE_BITS = $clog2(RELATIVE_UPDATE_CYCLES);

wire [7:0] paddle_value = {~paddle[7], paddle[6:0]};
wire [15:0] axes = swap_axes ? joystick_analog :
	{joystick_analog[7:0], joystick_analog[15:8]};

// Paddle path shaping (absolute only; the relative ladder reads `axes` directly): deadzone removes center jitter,
// and saturating gain brings the ~70% diagonal of a circular-gate thumbstick to full scale for PDL-thresholding games.
localparam signed [7:0] ANALOG_DEADZONE = 8'sd4;
localparam signed [5:0] ANALOG_GAIN_NUM = 6'sd22; // gain = NUM/16 (1.375x)
function automatic signed [8:0] analog_shape;
	input signed [7:0] v;
	reg signed [7:0]  dz;
	reg signed [15:0] scaled;
	begin
		if (v > ANALOG_DEADZONE)       dz = v - ANALOG_DEADZONE;
		else if (v < -ANALOG_DEADZONE) dz = v + ANALOG_DEADZONE;
		else                           dz = 8'sd0;
		scaled = (dz * ANALOG_GAIN_NUM) >>> 4;
		if (scaled > 16'sd127)         analog_shape = 9'sd127;
		else if (scaled < -16'sd128)   analog_shape = -9'sd128;
		else                           analog_shape = scaled[8:0];
	end
endfunction
wire signed [8:0] axis_x_shaped = analog_shape($signed(axes[15:8]));
wire signed [8:0] axis_y_shaped = analog_shape($signed(axes[7:0]));

wire [15:0] absolute_untrimmed = {
	paddle_as_x ? paddle_value : axis_x_shaped[7:0],
	paddle_as_y ? paddle_value : axis_y_shaped[7:0]
};

reg signed [7:0] x_center_offset;
always @(*) begin
	case(x_center)
		3'd1: x_center_offset = -8'sd16;
		3'd2: x_center_offset = -8'sd32;
		3'd3: x_center_offset = -8'sd48;
		3'd4: x_center_offset = -8'sd64;
		3'd5: x_center_offset = -8'sd72;
		3'd6: x_center_offset =  8'sd32;
		3'd7: x_center_offset =  8'sd48;
		default: x_center_offset = 8'sd0;
	endcase
end

wire signed [8:0] absolute_x_adjusted =
	$signed({absolute_untrimmed[15], absolute_untrimmed[15:8]}) + x_center_offset;
wire [7:0] absolute_x = absolute_x_adjusted > 9'sd127 ? 8'h7F :
	absolute_x_adjusted < -9'sd128 ? 8'h80 : absolute_x_adjusted[7:0];
// Absolute mode = held D-pad direction sets analog axis to its extreme (signed)
// Relative mode = folds D-pad into joy_an via the accumulated delta
wire [7:0] absolute_axes_x =
	joystick_digital[0] && !joystick_digital[1] ? 8'h7F :
	joystick_digital[1] && !joystick_digital[0] ? 8'h81 : absolute_x;
// Machine Y = -raw Y (normal mapping)
wire signed [8:0] absolute_y_machine =
	swap_axes ? $signed({absolute_untrimmed[7], absolute_untrimmed[7:0]}) :
	-$signed({absolute_untrimmed[7], absolute_untrimmed[7:0]});
wire [7:0] absolute_axes_y =
	joystick_digital[2] && !joystick_digital[3] ? 8'h7F :
	joystick_digital[3] && !joystick_digital[2] ? 8'h81 :
	absolute_y_machine > 9'sd127 ? 8'h7F :
	absolute_y_machine < -9'sd128 ? 8'h80 : absolute_y_machine[7:0];
wire [15:0] absolute_axes = {absolute_axes_x, absolute_axes_y};

// Response modes scale the accumulator input only, never the output clamp.
// Ramp affects the d-pad only, so an analog stick behaves like plain Relative.

localparam [2:0] MODE_ABSOLUTE = 3'd0;
/* verilator lint_off UNUSEDPARAM */
localparam [2:0] MODE_RELATIVE = 3'd1;   // plain relative: unity gain, no spring
/* verilator lint_on UNUSEDPARAM */
localparam [2:0] MODE_FAST     = 3'd2;
localparam [2:0] MODE_SPRING   = 3'd3;
localparam [2:0] MODE_RAMP     = 3'd4;

// Ramp gain stages, measured in update ticks (short / medium / long hold).
localparam [6:0] RAMP_STAGE1 = 7'd20;
localparam [6:0] RAMP_STAGE2 = 7'd50;

// Signed; the spring return sign-extends it explicitly.
localparam signed [7:0] SPRING_RATE = 8'sd3;

wire relative_active = (mode != MODE_ABSOLUTE);

// Explicit widths are required here; implicit nets would silently clip the
// deltas to a single step.
reg signed [4:0] base_x_delta;
reg signed [4:0] base_y_analog_delta;

reg [RELATIVE_UPDATE_BITS-1:0] relative_update_counter = 0;
reg signed [8:0] relative_x = 0;
reg signed [8:0] relative_y = 0;
reg              relative_active_d = 1'b0;
reg       [2:0]  mode_d = MODE_ABSOLUTE;

// X-center offset for the relative path, re-derived in raw axis units because
// the ladder reads the unshaped axis.
reg signed [7:0] x_rel_offset;
always @(*) begin
	case(x_center)
		3'd1: x_rel_offset = -8'sd16;
		3'd2: x_rel_offset = -8'sd27;
		3'd3: x_rel_offset = -8'sd39;
		3'd4: x_rel_offset = -8'sd51;
		3'd5: x_rel_offset = -8'sd56;
		3'd6: x_rel_offset =  8'sd27;
		3'd7: x_rel_offset =  8'sd39;
		default: x_rel_offset = 8'sd0;
	endcase
end
// Keep this signed and width-matched to the ladder's comparisons; the numeric
// range is unchanged.
wire signed [9:0] axes_x_off10 =
	{{2{axes[15]}}, axes[15:8]} + {{2{x_rel_offset[7]}}, x_rel_offset};
wire signed [7:0] axes_x_rel =
	axes_x_off10 >  10'sd127 ?  8'sd127 :
	axes_x_off10 < -10'sd128 ? -$signed(8'd128) : axes_x_off10[7:0];

// Donor ladder, renamed.
always @(*) begin
	base_x_delta = 5'sd0;
	base_y_analog_delta = 5'sd0;

	if(joystick_digital[0] && !joystick_digital[1])
		base_x_delta = 5'sd3;
	else if(joystick_digital[1] && !joystick_digital[0])
		base_x_delta = -5'sd3;
	else if(axes_x_rel > 8'sd112)
		base_x_delta = 5'sd6;
	else if(axes_x_rel > 8'sd96)
		base_x_delta = 5'sd5;
	else if(axes_x_rel > 8'sd80)
		base_x_delta = 5'sd4;
	else if(axes_x_rel > 8'sd64)
		base_x_delta = 5'sd3;
	else if(axes_x_rel > 8'sd40)
		base_x_delta = 5'sd2;
	else if(axes_x_rel > 8'sd16)
		base_x_delta = 5'sd1;
	else if(axes_x_rel < -8'sd112)
		base_x_delta = -5'sd6;
	else if(axes_x_rel < -8'sd96)
		base_x_delta = -5'sd5;
	else if(axes_x_rel < -8'sd80)
		base_x_delta = -5'sd4;
	else if(axes_x_rel < -8'sd64)
		base_x_delta = -5'sd3;
	else if(axes_x_rel < -8'sd40)
		base_x_delta = -5'sd2;
	else if(axes_x_rel < -8'sd16)
		base_x_delta = -5'sd1;

	// Analog ladder in the raw sign of axes[7:0]; the D-pad is handled
	// outside the ladder (it is a physical direction, not a raw axis).
	if($signed(axes[7:0]) > 8'sd112)
		base_y_analog_delta = 5'sd6;
	else if($signed(axes[7:0]) > 8'sd96)
		base_y_analog_delta = 5'sd5;
	else if($signed(axes[7:0]) > 8'sd80)
		base_y_analog_delta = 5'sd4;
	else if($signed(axes[7:0]) > 8'sd64)
		base_y_analog_delta = 5'sd3;
	else if($signed(axes[7:0]) > 8'sd40)
		base_y_analog_delta = 5'sd2;
	else if($signed(axes[7:0]) > 8'sd16)
		base_y_analog_delta = 5'sd1;
	else if($signed(axes[7:0]) < -8'sd112)
		base_y_analog_delta = -5'sd6;
	else if($signed(axes[7:0]) < -8'sd96)
		base_y_analog_delta = -5'sd5;
	else if($signed(axes[7:0]) < -8'sd80)
		base_y_analog_delta = -5'sd4;
	else if($signed(axes[7:0]) < -8'sd64)
		base_y_analog_delta = -5'sd3;
	else if($signed(axes[7:0]) < -8'sd40)
		base_y_analog_delta = -5'sd2;
	else if($signed(axes[7:0]) < -8'sd16)
		base_y_analog_delta = -5'sd1;
end

// The D-pad is a physical direction, not a raw axis
wire signed [4:0] base_y_delta =
	joystick_digital[2] && !joystick_digital[3] ? 5'sd3 :
	joystick_digital[3] && !joystick_digital[2] ? -5'sd3 :
	swap_axes ? base_y_analog_delta : -base_y_analog_delta;

// Ramp: track how long each axis's d-pad direction has been held.
wire x_is_dpad = (joystick_digital[0] && !joystick_digital[1]) ||
                 (joystick_digital[1] && !joystick_digital[0]);
wire y_is_dpad = (joystick_digital[2] && !joystick_digital[3]) ||
                 (joystick_digital[3] && !joystick_digital[2]);
wire           x_dir =  joystick_digital[0] && !joystick_digital[1];
wire           y_dir =  joystick_digital[2] && !joystick_digital[3];

wire x_hold_now = relative_active && (mode == MODE_RAMP) && x_is_dpad;
wire y_hold_now = relative_active && (mode == MODE_RAMP) && y_is_dpad;

reg [6:0] ramp_x_steps = 7'd0;
reg [6:0] ramp_y_steps = 7'd0;
reg       ramp_x_dir   = 1'b0;
reg       ramp_y_dir   = 1'b0;

// Same direction as the held throw keeps climbing; a reversal restarts.
wire x_continue = x_hold_now && (ramp_x_steps != 7'd0) && (x_dir == ramp_x_dir);
wire y_continue = y_hold_now && (ramp_y_steps != 7'd0) && (y_dir == ramp_y_dir);
wire x_restart  = x_hold_now && ((ramp_x_steps == 7'd0) || (x_dir != ramp_x_dir));
wire y_restart  = y_hold_now && ((ramp_y_steps == 7'd0) || (y_dir != ramp_y_dir));

// Signed container wide enough for the top gain stage; a narrower signed
// field would wrap and invert the paddle. Ramp tops out at x3 by request.
function signed [3:0] ramp_mult;
	input [6:0] steps;
	begin
		if (steps <= RAMP_STAGE1)      ramp_mult = 4'sd1;
		else if (steps <= RAMP_STAGE2) ramp_mult = 4'sd2;
		else                           ramp_mult = 4'sd3;
	end
endfunction

// Counted on the current press so stage edges land exactly; clamped so the
// count cannot wrap mid-throw.
wire [6:0] x_press = x_continue ? ((ramp_x_steps == 7'h7F) ? 7'h7F : ramp_x_steps + 7'd1) : 7'd1;
wire [6:0] y_press = y_continue ? ((ramp_y_steps == 7'h7F) ? 7'h7F : ramp_y_steps + 7'd1) : 7'd1;

// Per-axis gain: a signed container wide enough for the top stage. Ramp
// scales the d-pad only.
wire signed [3:0] x_mult = (mode == MODE_RAMP) ? (x_is_dpad ? ramp_mult(x_press) : 4'sd1)
                     : (mode == MODE_FAST)    ? 4'sd2
                     :                          4'sd1;
wire signed [3:0] y_mult = (mode == MODE_RAMP) ? (y_is_dpad ? ramp_mult(y_press) : 4'sd1)
                     : (mode == MODE_FAST)    ? 4'sd2
                     :                          4'sd1;
// Both operands are signed so a negative delta scales with its sign; a mixed
// signed/unsigned product would truncate.
wire signed [7:0] x_delta = base_x_delta * x_mult;
wire signed [7:0] y_delta = base_y_delta * y_mult;

// Spring neutral comes from the ladder's own deadband, not a new threshold.
wire x_neutral = (x_delta == 8'sd0);
wire y_neutral = (y_delta == 8'sd0);

// Spring return: step the accumulator toward zero, landing exactly on zero.
function signed [8:0] spring_step;
	input signed [8:0] acc;
	input signed [7:0] rate;
	reg signed [9:0] down, up, rext;
	begin
		rext = {{2{rate[7]}}, rate};   // explicit sign extension
		down = {acc[8], acc} - rext;   // toward zero from positive
		up   = {acc[8], acc} + rext;   // toward zero from negative
		if (acc > 0)      spring_step = (down <= 10'sd0) ? 9'sd0 : down[8:0];
		else if (acc < 0) spring_step = (up   >= 10'sd0) ? 9'sd0 : up[8:0];
		else              spring_step = 9'sd0;
	end
endfunction

// Donor accumulator, widened to absorb the doubled delta.
wire signed [9:0] relative_x_next =
	{relative_x[8], relative_x} + {{2{x_delta[7]}}, x_delta};
wire signed [9:0] relative_y_next =
	{relative_y[8], relative_y} + {{2{y_delta[7]}}, y_delta};

// donor verbatim
wire signed [8:0] relative_x_output = relative_x[8] ?
	(relative_x + 9'sd1) >>> 1 : relative_x >>> 1;
wire signed [8:0] relative_y_output = relative_y[8] ?
	(relative_y + 9'sd1) >>> 1 : relative_y >>> 1;

always @(posedge clk) begin
	relative_active_d <= relative_active;
	mode_d            <= mode;

	if (reset || (relative_active && !relative_active_d)) begin
		// Entering Relative from Absolute: centre, as the donor does.
		relative_update_counter <= 0;
		relative_x <= 0;
		relative_y <= 0;
	end else if (mode != mode_d) begin
		// Switching between Relative variants keeps the held position; only the
		// tick phase and ramp counters restart.
		ramp_x_steps <= 0;
		ramp_y_steps <= 0;
		relative_update_counter <= 0;
	end else if (relative_active) begin
		if (relative_update_counter == RELATIVE_UPDATE_CYCLES - 1) begin
			relative_update_counter <= 0;
			// A neutral Spring axis returns toward centre; all other cases integrate.
			relative_x <= (mode == MODE_SPRING && x_neutral) ?
					spring_step(relative_x, SPRING_RATE) :
				relative_x_next > 10'sd254 ? 9'sh0FE :
				relative_x_next < -10'sd256 ? 9'sh100 : relative_x_next[8:0];
			relative_y <= (mode == MODE_SPRING && y_neutral) ?
					spring_step(relative_y, SPRING_RATE) :
				relative_y_next > 10'sd254 ? 9'sh0FE :
				relative_y_next < -10'sd256 ? 9'sh100 : relative_y_next[8:0];

			// Ramp duration advances once per update tick, per axis.
			if(x_restart) begin
				ramp_x_steps <= 7'd1;
				ramp_x_dir   <= x_dir;
			end else if(x_continue) begin
				if(ramp_x_steps != 7'h7F) ramp_x_steps <= ramp_x_steps + 7'd1;
			end else begin
				ramp_x_steps <= 7'd0;          // release or not a d-pad hold
			end

			if(y_restart) begin
				ramp_y_steps <= 7'd1;
				ramp_y_dir   <= y_dir;
			end else if(y_continue) begin
				if(ramp_y_steps != 7'h7F) ramp_y_steps <= ramp_y_steps + 7'd1;
			end else begin
				ramp_y_steps <= 7'd0;
			end
		end else begin
			relative_update_counter <= relative_update_counter + 1'd1;
		end
	end else begin
		relative_update_counter <= 0;
		ramp_x_steps <= 0;
		ramp_y_steps <= 0;
	end
end

// donor verbatim
assign joy_an = relative_active ?
	{relative_x_output[7:0], relative_y_output[7:0]} : absolute_axes;
assign joy = joystick_digital[7:0] &
	{2'b11, 2'b11, {2{~|axes[7:0]}}, {2{~|axes[15:8]}}};

endmodule
