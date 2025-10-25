// - Manages 8x8 Game of Life simulation with periodic updates, displays current state on 64 LEDs arranged in 8x8 grid
// - Cycles through 6 colors (red, yellow, green, cyan, blue, magenta) with each new generation
// - 12 MHz clock

module top (
  input  clk,
  output wire _48b,
  output wire LED
);

wire start_next_game_step;
wire next_game_step_calculated;
wire [5:0] game_address;
wire [5:0] display_address;
wire write_en;

wire [7:0] channel_data;
wire [7:0] next_channel_data;

// Multiplex between game and display addresses
wire [5:0] memory_address;
assign memory_address = next_game_step_calculated ? display_address : game_address;

memory #(
  .INIT_FILE("init.txt")
) memory_inst (
  .clk(clk),
  .write_en(write_en),
  .address(memory_address),
  .data_in(next_channel_data),
  .data_out(channel_data)
);

game_control game_control_inst (
  .clk(clk),
  .start(start_next_game_step),
  .channel_data(channel_data),
  .next_channel_data(next_channel_data),
  .memory_updated(next_game_step_calculated),
  .write_en(write_en),
  .memory_address(game_address)
);

reg [23:0] shift_reg = 24'd0;
wire load_sreg;
wire transmit_pixel;
wire shift;
wire ws2812b_out;

wire status;
assign LED = ~status;

display display_inst(
  .clk(clk),
  .done_calculating(next_game_step_calculated),
  .start_calculating(start_next_game_step),
  .load_sreg(load_sreg),
  .transmit_pixel(transmit_pixel),
  .pixel(display_address),
  .status(status)
);

ws2812b LED_matrix (
    .clk            (clk),
    .serial_in      (shift_reg[23]),
    .transmit       (transmit_pixel),
    .ws2812b_out    (ws2812b_out),
    .shift          (shift)
);

// COLOR CYCLING PER PATTERN
reg [2:0] color_state = 0;
reg prev_game_done = 1'b1;

always_ff @(posedge clk) begin
    prev_game_done <= next_game_step_calculated;
    
    // Detect posedge of next_game_step_calculated (new pattern)
    if (next_game_step_calculated && !prev_game_done) begin
        color_state <= color_state + 1;
        if (color_state == 3'd5) begin
            color_state <= 0;
        end
    end
end

function [23:0] get_color;
    input [2:0] state;
    begin
        case (state)
            0: get_color = 24'h00FF00; // Red (GRB: G=00, R=FF, B=00)
            1: get_color = 24'hFFFF00; // Yellow (GRB: G=FF, R=FF, B=00)
            2: get_color = 24'hFF0000; // Green (GRB: G=FF, R=00, B=00)
            3: get_color = 24'hFF00FF; // Cyan (GRB: G=FF, R=00, B=FF)
            4: get_color = 24'h0000FF; // Blue (GRB: G=00, R=00, B=FF)
            5: get_color = 24'h00FFFF; // Magenta (GRB: G=00, R=FF, B=FF)
            default: get_color = 24'h000000;
        endcase
    end
endfunction

// Generate color based on cell state
reg [23:0] pixel_color;
always_comb begin
    if (channel_data != 0) begin
        pixel_color = get_color(color_state); //changing color
    end else begin
        pixel_color = 24'h000000; //black
    end
end

always_ff @(posedge clk) begin
    if (load_sreg) begin
        shift_reg <= pixel_color;
    end else if (shift) begin
        shift_reg <= {shift_reg[22:0], 1'b0};
    end
end

assign _48b = ws2812b_out;

endmodule