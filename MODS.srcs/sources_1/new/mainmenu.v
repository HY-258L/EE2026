`timescale 1ns / 1ps

module mainmenu(
    input clk,
    input lmb,
    output reg gamestart = 0,
    input [12:0] pixel_index,
    input [11:0] xpos, ypos,
    output reg [15:0] oled_data,
    
    input btnC
);

reg [7:0] x, y;
reg [3:0] gamenameblink = 4'b0000;
reg draw_state, n_state, guess_state = 0;
wire clkUspeed_out;

flexi_clock clkUspeed(.CLOCK(clk),
                  .m(32'd4999999),
                  .clk(clkUspeed_out));
                  
always @ (posedge clkUspeed_out)
begin
gamenameblink <= gamenameblink + 1;

end

always @(posedge clk) begin
    x <= pixel_index % 96;
    y <= pixel_index / 96;
    
    case(gamenameblink)
        4'b0010: begin
                 draw_state <= 0;
                 n_state <= 1;
                 guess_state <= 1;
                 end
        4'b0011: begin
                 draw_state <= 1;
                 n_state <= 0;
                 guess_state <= 1;
                 end
        4'b0100: begin           
                 draw_state <= 1;
                 n_state <= 1;   
                 guess_state <= 0;
                 end
        4'b0110: begin           
                 draw_state <= 0;
                 n_state <= 0;   
                 guess_state <= 0;
                 end       
        4'b1000: begin           
                 draw_state <= 0;
                 n_state <= 0;   
                 guess_state <= 0;
                 end     
        4'b1011: begin                      
                 draw_state <= 0;           
                 n_state <= 0;              
                 guess_state <= 0;          
                 end                                   
        default: begin
                 draw_state <= 1;
                 n_state <= 1;
                 guess_state <= 1;
                 end            
        endcase    
        /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    if (btnC && gamestart == 1) begin
        gamestart <= 0;
    end
      /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    if (gamestart == 0) begin
        if ((y == ypos && (x >= xpos && x <= xpos + 3)) ||                     
                (y == ypos + 1 && (x >= xpos && x <= xpos + 2)) ||                     
                (y == ypos + 2 && (x >= xpos && x <= xpos + 1)) ||                     
                (y == ypos + 3 && (x >= xpos && x <= xpos))  )
            begin
            oled_data <= 16'b11111_111111_11111;
            end
        else if ((xpos >= 20 && xpos <= 75) && (ypos >= 40 && ypos <= 55) && (lmb == 1))
        begin
        gamestart <= 1;
        end
    
        // START Word
        else if ((x >= 35 && x <= 39 && y >= 45 && y <= 51 && // S
           ((x == 39 && (y == 41 || y == 48 || y == 49 || y == 50 || y == 51)) ||
           (x == 35 && (y == 45 || y == 46 || y == 47 || y == 48)) ||
           ((y == 45 || y == 48 || y == 51) && x > 35 && x < 39))) ||  
            (x >= 41 && x <= 45 && y >= 45 && y <= 51 && // T
             ((y == 45) || (x == 43 && y >= 45 && y <= 51))) ||
            (x >= 47 && x <= 51 && y >= 45 && y <= 51 && // A
             ((x == 47 || x == 51) && y != 45) || (y == 48 && x > 47 && x < 51) || (y == 45 && x > 47 && x < 51)) ||
            (x >= 53 && x <= 57 && y >= 45 && y <= 51 && // R
             ((x == 53) || (y == 45 && x < 57) || (y == 48 && x < 57) || (x == 57 && (y == 46 || y == 47 || y == 49 || y == 51)))) ||
            (x >= 59 && x <= 63 && y >= 45 && y <= 51 && // T
             ((y == 45) || (x == 61 && y >= 45 && y <= 51))))
            begin
                oled_data <= 16'b11111_111111_11111; // White color for the text "START"
            end
        // START Box
        else if (((x >= 20 && x <= 75) && (y == 40 || y == 55)) || // Top and bottom borders
                 ((y >= 40 && y <= 55) && (x == 20 || x == 75)))  // Left and right borders
            begin
                oled_data <= 16'b11111_111111_11111; // White color for the box border
            end
        // DRAW
        else if ((y == 15 && ((x >= 21 && x <= 23) || (x >= 26 && x <= 28) || x == 32 || x == 33 || x == 36 || x == 40) ||
                 (y == 16 && (x == 21 || x == 24 || x == 26 || x == 29 || x == 31 || x == 34 || x == 36 || x == 40)) ||
                 (y == 17 && (x == 21 || x == 24 || (x >= 26 && x <= 28) || (x >= 31 && x <= 34) || x == 36 || x == 40)) ||
                 (y == 18 && (x == 21 || x == 24 || x == 26 || x == 28 || x == 31 || x == 34 || x == 36 || x == 37 || x == 39 || x == 40)) ||
                 (y == 19 && ((x >= 21 && x <= 23) || x == 26 || x == 29 || x == 31 || x == 34 || x == 36 || x == 40))))
            begin
                if (draw_state == 1)
                begin
                    oled_data <= 16'b11111_100000_00000;
                end
            end
        // &
        else if ((y == 15 && (x == 48 || x == 49)) ||
                 (y == 16 && (x == 47 || x == 49)) ||
                 (y == 17 && (x == 47 || x == 48 || x == 50)) ||
                 (y == 18 && (x == 46 || x == 49)) ||
                 (y == 19 && (x >= 47 && x <= 50)))
            begin
            if (n_state == 1)
                begin
                oled_data <= 16'b11111_11111_11111;
                end
            end
        // GUESS
        else if ((y == 15 && (x == 55 || x == 56 || x == 59 || x == 62 || (x >= 64 && x <= 67) || (x >= 70 && x <= 72) || (x >= 75 && x <= 77))) ||
                 (y == 16 && (x == 54 || x == 59 || x == 62 || x == 64 || x == 69 || x == 74)) ||
                 (y == 17 && (x == 54 || x == 56 || x == 57 || x == 59 || x == 62 || (x >= 64 && x <= 66) || x == 70 || x == 71 || x == 75 || x == 76)) ||
                 (y == 18 && (x == 54 || x == 57 || x == 59 || x == 62 || x == 64 || x == 72 || x == 77)) ||
                 (y == 19 && (x == 55 || x == 56 || x == 60 || x == 61 || (x >= 64 && x <= 67) || (x >= 69 && x <= 71) || (x >= 74 && x <= 76)) ))
            begin
            if (guess_state == 1)
                begin
                oled_data <= 16'b00000_111111_00000;
                end
            end 
        
        else if (y >= 47)
        begin
            oled_data <= 16'b00001_000010_00011;
        end
        
        else if (y <= 46)
        begin
            oled_data <= 16'b00111_010001_01110;
        end   
    end
end

endmodule
