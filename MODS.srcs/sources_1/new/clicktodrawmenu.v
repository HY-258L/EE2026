`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 31.10.2024 22:30:53
// Design Name: 
// Module Name: drawmenu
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


module clicktodrawmenu(
    input clk,
    input intro_end,
    output reg drawstart = 0,
    input lmb,
    input [12:0] pixel_index,
    input [11:0] xpos, ypos,
    output reg [15:0] oled_data,
    
    input btnC
);

wire [7:0] x, y;
reg wait_for_release = 1;
wire clkUspeed_out;

assign x = pixel_index % 96;
assign y = pixel_index / 96;

always @(posedge clk) begin

    if (btnC) begin
        wait_for_release <= 1;
        drawstart<=0;
    end

else if (intro_end == 1)
begin
    if (wait_for_release && lmb == 0)
    begin
        wait_for_release <= 0;
    end
    
    else if (!wait_for_release && lmb == 1)
    begin
        drawstart <= 1;
    end
    /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    else if ((y == ypos && (x >= xpos && x <= xpos + 3)) ||                     
        (y == ypos + 1 && (x >= xpos && x <= xpos + 2)) ||                     
        (y == ypos + 2 && (x >= xpos && x <= xpos + 1)) ||                     
        (y == ypos + 3 && (x >= xpos && x <= xpos))  ) 
    begin
        oled_data <= 16'hFFFF;
    end
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

    // CLICK TO
    else if ( (y == 18 && (x == 33 || x == 34 || x == 37 || (x >= 42 && x <= 44) || x == 47 || x == 48 || x == 51 || x == 54 || (x >= 58 && x <= 62) || x == 65 || x == 66)) ||
              (y == 19 && (x == 32 || x == 35 || x == 37 || x == 43 || x == 46 || x == 49 || x == 51 || x == 53 || x == 60 || x == 64 || x == 67)) ||
              (y == 20 && (x == 32 || x == 37 || x == 43 || x == 46 || x == 51 || x == 52 || x == 60 || x == 64 || x == 67)) ||
              (y == 21 && (x == 32 || x == 35 || x == 37 || x == 43 || x == 46 || x == 49 || x == 51 || x == 53 || x == 60 || x == 64 || x == 67)) ||
              (y == 22 && (x == 33 || x == 34 || (x >= 37 && x <= 40) || (x >= 42 && x <= 44) || x == 47 || x == 48 || x == 51 || x == 54 || x == 60 || x == 65 || x == 66)) )
    begin
        oled_data <= 16'b11111_111111_11111;
    end
    
    else if ( ((y >= 29 && y <= 32) && ((x >= 9 && x <= 20) || (x >= 29 && x <= 40) || (x >= 53 && x <= 60) || (x >= 69 && x <= 72) || (x >= 85 && x <= 88))) ||
              ((y >= 33 && y <= 36) && ((x >= 9 && x <= 12) || (x >= 21 && x <= 24) || (x >= 29 && x <= 32) || (x >= 41 && x <= 44) || (x >= 49 && x <= 52) || (x >= 61 && x <= 64) || (x >= 69 && x <= 72) || (x >= 85 && x <= 88))) ||
              ((y >= 37 && y <= 40) && ((x >= 9 && x <= 12) || (x >= 21 && x <= 24) || (x >= 29 && x <= 40) || (x >= 49 && x <= 64) || (x >= 69 && x <= 72) || (x >= 77 && x <= 80) || (x >= 85 && x <= 88))) ||
              ((y >= 41 && y <= 44) && ((x >= 9 && x <= 12) || (x >= 21 && x <= 24) || (x >= 29 && x <= 32) || (x >= 37 && x <= 40) || (x >= 49 && x <= 52) || (x >= 61 && x <= 64) || (x >= 69 && x <= 76) || (x >= 81 && x <= 88))) ||
              ((y >= 45 && y <= 48) && ((x >= 9 && x <= 20) || (x >= 29 && x <= 32) || (x >= 41 && x <= 44) || (x >= 49 && x <= 52) || (x >= 61 && x <= 64) || (x >= 69 && x <= 72) || (x >= 85 && x <= 88))))
    begin
     oled_data <= 16'b11111_111111_11111;
    end
    
    else
    begin
        oled_data <= 16'b11110_100001_10010; // Light red background
    end
end

end

endmodule
