`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

//  TEST ON ONE BOARD< transfer whole screen every few seconds
//////////////////////////////////////////////////////////////////////////////////


module top_module5(
            input CLOCK,
            input [15:0] sw,
            inout PS2Clk, PS2Data,
            output [15:0] led,
            output [6:0] seg,
            output [7:0] JC, JB,
            input [7:0] JA  
    );
    
    // Clock Dividers (Retained only necessary ones)
        wire clk6p25m;
    
        wire reset = 0; // Constant reset
    
        // Instantiate clock dividers
        flexi_clock slow_clk1 (
            .CLOCK(CLOCK),
            .m(7),      // Assuming 'sixteen' was 7 for clk6p25m
            .clk(clk6p25m)
        );
    
       
        // OLED Display Signals
        wire frame_begin;
        wire sending_pixels;
        wire sample_pixel;
        wire [12:0] pixel_index;   // Pixel index for OLED
        wire [15:0] oled_data;     // Pixel data for OLED
    
         wire [15:0] display_pixel_data;
        // Instantiate the OLED_Display module
        Oled_Display oled_display (
            .clk(clk6p25m),                // Divided clock
            .reset(reset),                  // Constant reset
            .frame_begin(frame_begin),      // Control signal
            .sending_pixels(sending_pixels),// Control signal
            .sample_pixel(sample_pixel),    // Control signal
            .pixel_index(pixel_index),      // Pixel index
            .pixel_data(display_pixel_data),         // Pixel data input
            .cs(JC[0]),                     // Chip select
            .sdin(JC[1]),                   // Serial data in
            .sclk(JC[3]),                   // Serial clock
            .d_cn(JC[4]),                   // Data/Command
            .resn(JC[5]),                   // Reset
            .vccen(JC[6]),                  // Vcc enable
            .pmoden(JC[7])                   // PMODE enable
        );
    
        // Mouse Controller Signals
        wire [11:0] xpos;
        wire [11:0] ypos;
        wire left, right;
    
        // Instantiate the MouseCtl module
        MouseCtl mouse (
            .clk(CLOCK),
            .left(left),
            .middle(),            // Unused output
            .right(right),
            .setmax_x(8'd96),
            .setmax_y(8'd48),
            .xpos(xpos),
            .ypos(ypos),
            .ps2_clk(PS2Clk),
            .ps2_data(PS2Data)
        );
    
        // Painting Module Signals
        // `led` is removed as it's not used in active logic
        wire RX = JA[0];
        wire TX = JB[0];
        
        wire RX1 = JA[1];
        wire TX1 = JB[1];
        
        // Transmitter Signals
       wire [15:0] tx_data;
        
        wire tx_active, tx_active1;
        wire tx_done, tx_done1;
        wire tx_dv;
        // Receiver Signals
        
        wire rx_dv, rx_dv1;
        wire [15:0] rx_data;
        wire [12:0] memory_index, rx_memory_index;
        // Instantiate the my_paint module
        my_paint paintpix (
            .clk(CLOCK),            //TRY CHANGING THE SPEED OF THE DRAWING MODULE? 
            .sw(sw),
            .mouse_l(left),
            .mouse_r(right),  
            .x(xpos),
            .y(ypos),
            .pixel_index(pixel_index),
            .seg(seg),
            
            .memory_index(memory_index),
            .oled_data(tx_data), // Colour chooser
            .TX(TX)
        );   
        
        
        
        my_paint_receiver paint_receiver (.clk(CLOCK), .RX(RX),  .pixel_index(pixel_index), .oled_data(display_pixel_data)); 
    
endmodule
