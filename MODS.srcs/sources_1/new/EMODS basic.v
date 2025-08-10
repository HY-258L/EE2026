`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// FOR EMODS BASIC __ TURN ON LED WITH 2boards
// connect JB0 of one board to JA0 of other board and ground them 
// flip switch 15 on the board that has Ja0. this is the receiver. then flip switch 0 on the board that 
// has jb0 connected. this is the transmitter
//////////////////////////////////////////////////////////////////////////////////

module Combined_Top_Student (
    input CLOCK,
    input [15:0] sw,
    input btnC,
    inout PS2Clk, PS2Data,
    output reg [15:0] led,
    output [7:0] JC,
    output reg [7:0] JB,
    input [7:0] JA
);

    // FOR OLED DISPLAY
    wire m = 7; // clock count limit
    wire clk6p25m;
    wire reset = 0;
    wire frame_begin;
    wire sending_pixels;
    wire sample_pixel;
    wire [12:0] pixel_index;   // Adjust width according to PixelCountWidth
    flexi_clock slow_clk (CLOCK, m ,clk6p25m);
    reg [15:0] oled_data;

    // Calculate pixel coordinates
    wire [6:0] pixel_x = pixel_index % 96;
    wire [5:0] pixel_y = pixel_index / 96;

    // Instantiate the Oled_Display module
    Oled_Display oled_display (
        .clk(clk6p25m),                // Connect top-level clk to Oled_Display clk
        .reset(reset),            // Connect top-level reset to Oled_Display reset
        .frame_begin(frame_begin), // Output frame_begin
        .sending_pixels(sending_pixels), // Output sending_pixels
        .sample_pixel(sample_pixel), // Output sample_pixel
        .pixel_index(pixel_index), // Output pixel_index
        .pixel_data(oled_data),   // Input pixel_data
        .cs(JC[0]),                   // Output chip select
        .sdin(JC[1]),               // Output serial data in
        .sclk(JC[3]),               // Output serial clock
        .d_cn(JC[4]),               // Output data/command
        .resn(JC[5]),               // Output reset
        .vccen(JC[6]),             // Output Vcc enable
        .pmoden(JC[7])            // Output PMODE enable
    );

    // Instantiate MouseCtl module unconditionally
    wire xpos, ypos, zpos, left, middle, right, new_event;
    MouseCtl mouse (
        .clk(CLOCK),
        .rst(reset), 
        .value(0),
        .setx(0),
        .sety(0),
        .setmax_x(0),
        .setmax_y(0),
        .ps2_clk(PS2Clk),
        .ps2_data(PS2Data),
        .xpos(xpos),
        .ypos(ypos),
        .zpos(zpos),
        .left(left),
        .middle(middle),
        .right(right),
        .new_event(new_event)
    );

    // Assign outputs based on the mode selected by sw[15]
    always @ (*) begin
        if (sw[15] == 0) begin
            // Mode 1: Act as transmitter
            JB[0] = sw[0];       // Output sw[0] to JB[0]
            led[15] = left;      // Indicate mouse buttons on LEDs
            led[14] = middle;
            led[13] = right;
            led[0] = 1'b0;       // Ensure led[0] is off in this mode
            oled_data = 16'h07E0; // Set OLED to green
        end else begin
            // Mode 2: Act as receiver
            JB[0] = 1'b0;        // Ensure JB[0] is off in this mode
            led[15] = 1'b0;      // Turn off mouse button LEDs
            led[14] = 1'b0;
            led[13] = 1'b0;
            led[0] = JA[0];      // Reflect JA[0] on led[0]

         
        end
    end

endmodule
