`timescale 1ns / 1ps

module mousetooled(
    input clk,
    input [11:0] xpos, ypos,
    input [12:0] pixel_index,
    input mouse_left, mouse_middle, mouse_right,
    output reg [16:0] pixel_data,
    output reg tx_dv
    );

    reg [7:0] x, y;
    reg [16:0] pixel_mem [0:96*64-1];    // Memory to store the state of each pixel (96x64 resolution)
    
    // Initialize the memory to black on startup
    integer i;
    initial begin
        for (i = 0; i < 96*64; i = i + 1) begin
            pixel_mem[i] <= 16'b00000_000000_00000;   // Initialize all pixels to black
        end
    end
    
    always @ (posedge clk)     //100 MHz
    begin
        // Compute the current pixel's coordinates
        x <= pixel_index % 96;
        y <= pixel_index / 96;
        
        // OUTPUT TO OLED SCREEN WITH STORED MEMORY 
        if ((x == xpos) && (y == ypos)) begin
                pixel_data <= 16'b11111_000000_00000;  // Draw a red cursor at the mouse position
            end else begin
            pixel_data <= pixel_mem[pixel_index];  // Otherwise, show the stored pixel state
        end
    
        // If mouse is pressed, update the pixel memory for the corresponding position
        if (mouse_left == 1) begin
            // Mark the pixel where the mouse is (either on xpos or ypos axis)
            if ((xpos == x) && (ypos == y)) begin
                pixel_mem[pixel_index] <= 16'b11111_111111_11111;   // Set pixel to white
            end
        end
        
        if (mouse_middle == 1)
        begin
            for (i = 0; i < 96*64; i = i + 1) 
            begin
                pixel_mem[i] <= 16'b00000_000000_00000;   // Set all pixels to black
            end
        end
        
        if (mouse_right == 1) begin
        // Mark the pixel where the mouse is (either on xpos or ypos axis)
        if ((xpos == x) && (ypos == y))
        begin
            pixel_mem[pixel_index] <= 16'b00000_000000_00000;   // Set pixel to white
        end
        end
    end
endmodule
