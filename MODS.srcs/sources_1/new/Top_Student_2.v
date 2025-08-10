`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// TOP STUDENT FOR THE RECEIVER BOARD
// 
//////////////////////////////////////////////////////////////////////////////////
module Top_Student_2 (
    input CLOCK,
    input [15:0] sw, input btnC,
    inout   PS2Clk, PS2Data,
    output [15:0] led,
    output [7:0] JC,  input [7:0] JA
);

    //FOR OLED DISPLAY
    wire m  = 7; // clock count limit
    wire clk6p25m;
    wire reset = 0;
    wire frame_begin;
    wire sending_pixels;
    wire sample_pixel;
    wire [12:0] pixel_index;   // Adjust width according to PixelCountWidth
    flexi_clock slow_clk (CLOCK, m ,clk6p25m);
    reg [15:0] oled_data = 16'h07E0;     //16'h001E blue
    
    // Calculate pixel coordinates
    wire [6:0] pixel_x = pixel_index % 96;
    wire [5:0] pixel_y = pixel_index / 96;
    
//    always @ (*) begin
//        oled_data = sw[4]? 16'h07E0: 16'hE800;
//    end 
    
    
    // Instantiate the Oled_Display module
    Oled_Display oled_display (
        .clk(clk6p25m),                // Connect top-level clk to Oled_Display clk
        .reset(reset),            // Connect top-level reset to Oled_Display reset   --- CONNECT TO GROUND>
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
   
    
    assign led[0] = JA[0];
    
    always @ (posedge CLOCK) begin
    
        if (JA[0]) begin
            
            //assign color in the ranges
            if (pixel_x >= 5 && pixel_x <= 20 && pixel_y >= 5 && pixel_y <= 20) begin
                oled_data <= 16'h07E0;
            end
            else begin
                 oled_data <= 16'h07FF;
            end
            
        end else begin
            oled_data <= 16'h07FF;
        end
        
    end
    


endmodule