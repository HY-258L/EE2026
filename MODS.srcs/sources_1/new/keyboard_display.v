`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.10.2024 16:58:42
// Design Name: 
// Module Name: keyboard_display
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////






//keyboard display that i submitted before working on the new code for mouse input


module keyboard_display (
    input wire [6:0] x,         // x-coordinate (0 to 95)
    input wire [5:0] y,         // y-coordinate (0 to 63)
    output reg [1:0] pixel_on   // Output pixel: 2'b01 for black (edge or character pixel), 2'b00 for white
);

    // alpha definition (30 characters, each with 5 rows of 5 bits)
    reg [4:0] alpha [0:29][0:4];

    // Internal variables
    reg [1:0] row;              
    reg [3:0] column;           
    reg [5:0] index;            // Character index (0 to 29)
    reg [2:0] x_in_box, y_in_box; // outer box 8 bits defined 
    reg [2:0] char_x, char_y;   // within this box of 8 bits , only 5 is used for words 
    reg char_pixel;
    reg [6:0] normalised_x;
    reg [5:0] normalised_y;

    initial begin
        // Initialize alpha data for 'A' to 'Z' (indices 0 to 25)
        // 'A' (char_index = 0)
        alpha[0][0] = 5'b00100;
        alpha[0][1] = 5'b01010;
        alpha[0][2] = 5'b11111;
        alpha[0][3] = 5'b10001;
        alpha[0][4] = 5'b10001;

        // 'B' (char_index = 1)
        alpha[1][0] = 5'b11110;
        alpha[1][1] = 5'b10001;
        alpha[1][2] = 5'b11110;
        alpha[1][3] = 5'b10001;
        alpha[1][4] = 5'b11110;

        // 'C' (char_index = 2)
        alpha[2][0] = 5'b01110;
        alpha[2][1] = 5'b10001;
        alpha[2][2] = 5'b10000;
        alpha[2][3] = 5'b10001;
        alpha[2][4] = 5'b01110;

        // 'D' (char_index = 3)
        alpha[3][0] = 5'b11100;
        alpha[3][1] = 5'b10010;
        alpha[3][2] = 5'b10001;
        alpha[3][3] = 5'b10010;
        alpha[3][4] = 5'b11100;

        // 'E' (char_index = 4)
        alpha[4][0] = 5'b11111;
        alpha[4][1] = 5'b10000;
        alpha[4][2] = 5'b11110;
        alpha[4][3] = 5'b10000;
        alpha[4][4] = 5'b11111;

        // 'F' (char_index = 5)
        alpha[5][0] = 5'b11111;
        alpha[5][1] = 5'b10000;
        alpha[5][2] = 5'b11110;
        alpha[5][3] = 5'b10000;
        alpha[5][4] = 5'b10000;

        // 'G' (char_index = 6)
        alpha[6][0] = 5'b01111;
        alpha[6][1] = 5'b10000;
        alpha[6][2] = 5'b10011;
        alpha[6][3] = 5'b10001;
        alpha[6][4] = 5'b01111;

        // 'H' (char_index = 7)
        alpha[7][0] = 5'b10001;
        alpha[7][1] = 5'b10001;
        alpha[7][2] = 5'b11111;
        alpha[7][3] = 5'b10001;
        alpha[7][4] = 5'b10001;

        // 'I' (char_index = 8)
        alpha[8][0] = 5'b11111;
        alpha[8][1] = 5'b00100;
        alpha[8][2] = 5'b00100;
        alpha[8][3] = 5'b00100;
        alpha[8][4] = 5'b11111;

        // 'J' (char_index = 9)
        alpha[9][0] = 5'b11111;
        alpha[9][1] = 5'b00010;
        alpha[9][2] = 5'b00010;
        alpha[9][3] = 5'b10010;
        alpha[9][4] = 5'b01100;

        // 'K' (char_index = 10)
        alpha[10][0] = 5'b10001;
        alpha[10][1] = 5'b10010;
        alpha[10][2] = 5'b11100;
        alpha[10][3] = 5'b10010;
        alpha[10][4] = 5'b10001;

        // 'L' (char_index = 11)
        alpha[11][0] = 5'b10000;
        alpha[11][1] = 5'b10000;
        alpha[11][2] = 5'b10000;
        alpha[11][3] = 5'b10000;
        alpha[11][4] = 5'b11111;

        // 'M' (char_index = 12)
        alpha[12][0] = 5'b10001;
        alpha[12][1] = 5'b11011;
        alpha[12][2] = 5'b10101;
        alpha[12][3] = 5'b10001;
        alpha[12][4] = 5'b10001;

        // 'N' (char_index = 13)
        alpha[13][0] = 5'b10001;
        alpha[13][1] = 5'b11001;
        alpha[13][2] = 5'b10101;
        alpha[13][3] = 5'b10011;
        alpha[13][4] = 5'b10001;

        // 'O' (char_index = 14)
        alpha[14][0] = 5'b01110;
        alpha[14][1] = 5'b10001;
        alpha[14][2] = 5'b10001;
        alpha[14][3] = 5'b10001;
        alpha[14][4] = 5'b01110;

        // 'P' (char_index = 15)
        alpha[15][0] = 5'b11110;
        alpha[15][1] = 5'b10001;
        alpha[15][2] = 5'b11110;
        alpha[15][3] = 5'b10000;
        alpha[15][4] = 5'b10000;

        // 'Q' (char_index = 16)
        alpha[16][0] = 5'b01110;
        alpha[16][1] = 5'b10001;
        alpha[16][2] = 5'b10001;
        alpha[16][3] = 5'b10011;
        alpha[16][4] = 5'b01111;

        // 'R' (char_index = 17)
        alpha[17][0] = 5'b11110;
        alpha[17][1] = 5'b10001;
        alpha[17][2] = 5'b11110;
        alpha[17][3] = 5'b10010;
        alpha[17][4] = 5'b10001;

        // 'S' (char_index = 18)
        alpha[18][0] = 5'b01111;
        alpha[18][1] = 5'b10000;
        alpha[18][2] = 5'b01110;
        alpha[18][3] = 5'b00001;
        alpha[18][4] = 5'b11110;

        // 'T' (char_index = 19)
        alpha[19][0] = 5'b11111;
        alpha[19][1] = 5'b00100;
        alpha[19][2] = 5'b00100;
        alpha[19][3] = 5'b00100;
        alpha[19][4] = 5'b00100;

        // 'U' (char_index = 20)
        alpha[20][0] = 5'b10001;
        alpha[20][1] = 5'b10001;
        alpha[20][2] = 5'b10001;
        alpha[20][3] = 5'b10001;
        alpha[20][4] = 5'b01110;

        // 'V' (char_index = 21)
        alpha[21][0] = 5'b10001;
        alpha[21][1] = 5'b10001;
        alpha[21][2] = 5'b10001;
        alpha[21][3] = 5'b01010;
        alpha[21][4] = 5'b00100;

        // 'W' (char_index = 22)
        alpha[22][0] = 5'b10001;
        alpha[22][1] = 5'b10001;
        alpha[22][2] = 5'b10101;
        alpha[22][3] = 5'b11011;
        alpha[22][4] = 5'b10001;

        // 'X' (char_index = 23)
        alpha[23][0] = 5'b10001;
        alpha[23][1] = 5'b01010;
        alpha[23][2] = 5'b00100;
        alpha[23][3] = 5'b01010;
        alpha[23][4] = 5'b10001;

        // 'Y' (char_index = 24)
        alpha[24][0] = 5'b10001;
        alpha[24][1] = 5'b01010;
        alpha[24][2] = 5'b00100;
        alpha[24][3] = 5'b00100;
        alpha[24][4] = 5'b00100;

        // 'Z' (char_index = 25)
        alpha[25][0] = 5'b11111;
        alpha[25][1] = 5'b00010;
        alpha[25][2] = 5'b00100;
        alpha[25][3] = 5'b01000;
        alpha[25][4] = 5'b11111;

        // Placeholder for indices 26 and 27
        alpha[26][0] = 5'b00000;
        alpha[26][1] = 5'b00000;
        alpha[26][2] = 5'b00000;
        alpha[26][3] = 5'b00000;
        alpha[26][4] = 5'b00000;

        alpha[27][0] = 5'b00000;
        alpha[27][1] = 5'b00000;
        alpha[27][2] = 5'b00000;
        alpha[27][3] = 5'b00000;
        alpha[27][4] = 5'b00000;

        // Left Arrow (index 28)
        alpha[28][0] = 5'b00100;
        alpha[28][1] = 5'b01000;
        alpha[28][2] = 5'b11111;
        alpha[28][3] = 5'b01000;
        alpha[28][4] = 5'b00100;

        // Right Arrow (index 29)
        alpha[29][0] = 5'b00100;
        alpha[29][1] = 5'b00010;
        alpha[29][2] = 5'b11111;
        alpha[29][3] = 5'b00010;
        alpha[29][4] = 5'b00100;
    end

    always @(*) begin
        pixel_on = 2'b10; // default background colour 
         
        // excluding the textbox_mem area so that the other module can use it - dont wanna delete cause formed this first 
        if (!(y > 12 && y < 24 && x > 7 && x <= 88)) begin
    
            if (y < 40) begin
                if ((x > 7 && x <= 88 && y == 12) || 
                    (x > 7 && x <= 88 && y == 24) || 
                    (x == 8 && y > 12 && y < 24) || 
                    (x == 88 && y > 12 && y < 24)) begin
                    pixel_on = 2'b01; // Draw edges in black
                end else if ((x > 7 && x <= 88) && (y > 12 && y < 24)) begin
                    pixel_on = 2'b00; // white pixel
                end
            end else if (x < 8 || x > 88) begin
                pixel_on = 2'b10; // white pixel
            end else if ((x[2:0] == 3'b000) || (y[2:0] == 3'b000)) begin
                pixel_on = 2'b01; // Draw grid lines when x or y remainder is 0 to make a 8 by 8 grid 
            end else begin
                // Inside a box (not on grid lines)
    
                // Compute temporary x and y values
                normalised_x = x - 8;  // normalising the values back to 0 cause i left an offset of 8 
                normalised_y = y - 40; // and offset of 40 
    
                // Calculate row and column
                row = normalised_y/8;    
                column = normalised_x/8; 
                index = row * 10 + column;
    
                if (index < 30) begin
                    // Position within the box
                    x_in_box = normalised_x%8;  
                    y_in_box = normalised_y%8; 
    
                    // Character area is from x_in_box = 2 to 6, y_in_box = 2 to 6, only draw in these bits 
                    if (x_in_box >= 3'd2 && x_in_box <= 3'd6 && y_in_box >= 3'd2 && y_in_box <= 3'd6) begin
                        // Coordinates within the character bitmap
                        char_x = x_in_box - 3'd2; // 0 to 4
                        char_y = y_in_box - 3'd2; // 0 to 4
    
                        // Get the pixel value from the alpha
                        char_pixel = alpha[index][char_y][4 - char_x];
    
                        if (char_pixel == 1'b1) begin
                            pixel_on = 2'b01; // Black pixel for character
                        end else begin
                            pixel_on = 2'b00; // white pixel inside the box
                        end
                    end else begin
                        pixel_on = 2'b00; // white pixel inside the box
                    end
                end else begin
                    pixel_on = 2'b00; // white pixel for indices >= 30
                end
            end 
        end 
    end

endmodule

