`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////////


module face_drawing  (
    input clk,             
    input [6:0] x,         
    input [5:0] y,         
    input word_match,     
    output reg [15:0] oled_data 
);

    // animation control 
    reg [19:0] animation_counter = 0;
    reg [3:0] message_offset = 0;
    reg direction = 0;

   
    parameter x_centre = 48;
    parameter y_centre = 24;
    parameter r = 15;
    
    parameter color_skin = 16'hFDD0;
    parameter black = 16'h0000;
    parameter white = 16'hffff;
    parameter color_glasses = 16'hA140;
    parameter color_hair = 16'h0000;
    parameter color_glass_bridge = 16'hA140;
    
    reg [11:0] distance_squared;//for circel calculations 
    
    
    wire smile = word_match;    
    wire frown = !word_match;  

    
    reg [4:0] message_success [0:14];  // congratulations
    reg [4:0] message_unlucky [0:6];   // unlucky 
    reg [4:0] alpha [0:25][0:4];

    
    localparam MESSAGE_SUCCESS_STARTS_X = 2;   //starting x position for success
    localparam MESSAGE_SUCCESS_STARTS_Y = 48; // starting y position for success
    localparam MESSAGE_UNLUCKY_STARTS_X = 26; //   starting x position for failure
    localparam MESSAGE_UNLUCKY_STARTS_Y = 48;//    starting y position for failur
    
   
    reg [6:0] normalized_x;
    reg [6:0] normalized_y;
    reg [6:0] render_char_index;// turns the char into an index 
   reg [3:0] render_x_in_char;// decide if to draw inside the box 
    reg render_within_message_range;
    reg [6:0] char_index_to_draw;
    reg char_pixel;

    
    always @(posedge clk) begin
            if (animation_counter == 20'd400000) begin
                animation_counter <= 0;
                
               
                if (direction == 0) begin //  message offset, used to change the colour to aachieve the rainbow effect
                    if (message_offset == 0) begin
                        direction <= 1;
                    end
                    else begin
                        message_offset <= message_offset - 1;
                    end
                end
                else begin  // direction == 1
                if (message_offset == 8) begin
                    direction <= 0;
                end
                else begin
                    message_offset <= message_offset + 1;
                end
            end
        end 
        else begin
            animation_counter <= animation_counter + 1;
        end
    end

   initial begin
            // congratulations
            message_success[0]  = 5'd2;  // c
            message_success[1]  = 5'd14; // o
            message_success[2]  = 5'd13; // n
            message_success[3]  = 5'd6;  // g
            message_success[4]  = 5'd17; // r
            message_success[5]  = 5'd0;  // a
            message_success[6]  = 5'd19; // t
            message_success[7]  = 5'd20; // u
            message_success[8]  = 5'd11; // l
            message_success[9]  = 5'd0;  // a
            message_success[10] = 5'd19; // t
            message_success[11] = 5'd8;  // i
            message_success[12] = 5'd14; // o
            message_success[13] = 5'd13; // n
            message_success[14] = 5'd18; // s
            
            
            message_unlucky[0] = 5'd20; // u
            message_unlucky[1] = 5'd13; // n
            message_unlucky[2] = 5'd11; // l
            message_unlucky[3] = 5'd20; // u
            message_unlucky[4] = 5'd2;  // c
            message_unlucky[5] = 5'd10; // k
            message_unlucky[6] = 5'd24; // y
            
            // alphabet code
             // a(0)
               alpha[0][0] = 5'b00100;
               alpha[0][1] = 5'b01010;
               alpha[0][2] = 5'b11111;
               alpha[0][3] = 5'b10001;
               alpha[0][4] = 5'b10001;
       
               // b(1)
               alpha[1][0] = 5'b11110;
               alpha[1][1] = 5'b10001;
               alpha[1][2] = 5'b11110;
               alpha[1][3] = 5'b10001;
               alpha[1][4] = 5'b11110;
       
               // c(2)
               alpha[2][0] = 5'b01110;
               alpha[2][1] = 5'b10001;
               alpha[2][2] = 5'b10000;
               alpha[2][3] = 5'b10001;
               alpha[2][4] = 5'b01110;
       
               // d(3)
               alpha[3][0] = 5'b11100;
               alpha[3][1] = 5'b10010;
               alpha[3][2] = 5'b10001;
               alpha[3][3] = 5'b10010;
               alpha[3][4] = 5'b11100;
       
               // e(4)
               alpha[4][0] = 5'b11111;
               alpha[4][1] = 5'b10000;
               alpha[4][2] = 5'b11110;
               alpha[4][3] = 5'b10000;
               alpha[4][4] = 5'b11111;
       
               // f(5)
               alpha[5][0] = 5'b11111;
               alpha[5][1] = 5'b10000;
               alpha[5][2] = 5'b11110;
               alpha[5][3] = 5'b10000;
               alpha[5][4] = 5'b10000;
       
               // g(6)
               alpha[6][0] = 5'b01111;
               alpha[6][1] = 5'b10000;
               alpha[6][2] = 5'b10011;
               alpha[6][3] = 5'b10001;
               alpha[6][4] = 5'b01111;
       
               // 'h(7)
               alpha[7][0] = 5'b10001;
               alpha[7][1] = 5'b10001;
               alpha[7][2] = 5'b11111;
               alpha[7][3] = 5'b10001;
               alpha[7][4] = 5'b10001;
       
               // i(8)
               alpha[8][0] = 5'b11111;
               alpha[8][1] = 5'b00100;
               alpha[8][2] = 5'b00100;
               alpha[8][3] = 5'b00100;
               alpha[8][4] = 5'b11111;
       
               // j(9)
               alpha[9][0] = 5'b11111;
               alpha[9][1] = 5'b00010;
               alpha[9][2] = 5'b00010;
               alpha[9][3] = 5'b10010;
               alpha[9][4] = 5'b01100;
       
               // k(10)
               alpha[10][0] = 5'b10001;
               alpha[10][1] = 5'b10010;
               alpha[10][2] = 5'b11100;
               alpha[10][3] = 5'b10010;
               alpha[10][4] = 5'b10001;
       
               // l(11)
               alpha[11][0] = 5'b10000;
               alpha[11][1] = 5'b10000;
               alpha[11][2] = 5'b10000;
               alpha[11][3] = 5'b10000;
               alpha[11][4] = 5'b11111;
       
               // m(12)
               alpha[12][0] = 5'b10001;
               alpha[12][1] = 5'b11011;
               alpha[12][2] = 5'b10101;
               alpha[12][3] = 5'b10001;
               alpha[12][4] = 5'b10001;
       
               // n(13)
               alpha[13][0] = 5'b10001;
               alpha[13][1] = 5'b11001;
               alpha[13][2] = 5'b10101;
               alpha[13][3] = 5'b10011;
               alpha[13][4] = 5'b10001;
       
               // o(14)
               alpha[14][0] = 5'b01110;
               alpha[14][1] = 5'b10001;
               alpha[14][2] = 5'b10001;
               alpha[14][3] = 5'b10001;
               alpha[14][4] = 5'b01110;
       
               // p(15)
               alpha[15][0] = 5'b11110;
               alpha[15][1] = 5'b10001;
               alpha[15][2] = 5'b11110;
               alpha[15][3] = 5'b10000;
               alpha[15][4] = 5'b10000;
       
               // q(16)
               alpha[16][0] = 5'b01110;
               alpha[16][1] = 5'b10001;
               alpha[16][2] = 5'b10001;
               alpha[16][3] = 5'b10011;
               alpha[16][4] = 5'b01111;
       
               // r(17)
               alpha[17][0] = 5'b11110;
               alpha[17][1] = 5'b10001;
               alpha[17][2] = 5'b11110;
               alpha[17][3] = 5'b10010;
               alpha[17][4] = 5'b10001;
       
               // s(18)
               alpha[18][0] = 5'b01111;
               alpha[18][1] = 5'b10000;
               alpha[18][2] = 5'b01110;
               alpha[18][3] = 5'b00001;
               alpha[18][4] = 5'b11110;
       
               // t(19)
               alpha[19][0] = 5'b11111;
               alpha[19][1] = 5'b00100;
               alpha[19][2] = 5'b00100;
               alpha[19][3] = 5'b00100;
               alpha[19][4] = 5'b00100;
       
               // u(20)
               alpha[20][0] = 5'b10001;
               alpha[20][1] = 5'b10001;
               alpha[20][2] = 5'b10001;
               alpha[20][3] = 5'b10001;
               alpha[20][4] = 5'b01110;
       
               // v(21)
               alpha[21][0] = 5'b10001;
               alpha[21][1] = 5'b10001;
               alpha[21][2] = 5'b10001;
               alpha[21][3] = 5'b01010;
               alpha[21][4] = 5'b00100;
       
               // w(22)
               alpha[22][0] = 5'b10001;
               alpha[22][1] = 5'b10001;
               alpha[22][2] = 5'b10101;
               alpha[22][3] = 5'b11011;
               alpha[22][4] = 5'b10001;
       
               // x(23)
               alpha[23][0] = 5'b10001;
               alpha[23][1] = 5'b01010;
               alpha[23][2] = 5'b00100;
               alpha[23][3] = 5'b01010;
               alpha[23][4] = 5'b10001;
       
               // y(24)
               alpha[24][0] = 5'b10001;
               alpha[24][1] = 5'b01010;
               alpha[24][2] = 5'b00100;
               alpha[24][3] = 5'b00100;
               alpha[24][4] = 5'b00100;
       
               // z(25)
               alpha[25][0] = 5'b11111;
               alpha[25][1] = 5'b00010;
               alpha[25][2] = 5'b00100;
               alpha[25][3] = 5'b01000;
               alpha[25][4] = 5'b11111;
                
    
                
        end
    
    always @(*) begin
    
       if (smile) begin
  
        oled_data = 16'h3000;  // dark red background
    
        
       
                if (x >= 5 && x <= 35 && y <= 45) begin
                    if (x >= (10 + (y/3)) && x <= (30 - (y/3))) begin
                        oled_data = 16'hF800;  // bright red for left triangle  beam
                    end
                end
            
               
                if (x >= 60 && x <= 90 && y <= 45) begin
                    if (x >= (65 + (y/3)) && x <= (85 - (y/3))) begin
                        oled_data = 16'hF800;  // bright red for right triangle beam
            end
        end
        
       
        if (y > 45) begin
            oled_data = 16'h8800;  //  stage
        end
    end
            else if (frown) begin
                // darker background
                oled_data = 16'h2104;  
                
                // making sad background 
               if (((x + y + message_offset) % 8) == 0) begin
                    if (((x + y + message_offset) % 16) < 8) begin
                        oled_data = 16'h4208;  // light blue rain
                end
            end
            
           
          if (((x + y + message_offset + 4) % 12) == 0) begin//rain drops 
                if (((x + y + message_offset) % 24) < 12) begin
                    oled_data = 16'h4208;  
                end
            end
        end
        else begin
            oled_data = 16'h0;  // black background 
        end
        
        render_within_message_range <= 1'b0;
        
        
        distance_squared = ((x - x_centre) * (x - x_centre)) + 
                         ((y - y_centre) * (y - y_centre));// calculates the distance squared to determine if youre still inside the circle
        
        
        if (distance_squared <= r * r) begin
            oled_data = color_skin;//drawing the face shape 
        end
        
        //draw  left side of the ponytail 
        if (x >= x_centre-r-1 && x <= x_centre-r+3 &&
            y >= y_centre-r && y <= y_centre+5) begin
            oled_data = black;
        end
        
        // draw right side of ponytail 
        if (x >= x_centre+r-3 && x <= x_centre+r+1 &&
            y >= y_centre-r && y <= y_centre+5) begin
            oled_data = black;
        end
        
        // make the hair strand
        if (y <= y_centre-r+7 && 
            y >= y_centre-r-2 &&
            x >= x_centre-r && 
            x <= x_centre+r) begin
            if (distance_squared <= (r+3) * (r+3)) begin
                oled_data = black;
            end
        end
        
        // add the front of the hair that touches inside the circle 
        if (y >= y_centre-r && y <= y_centre-r+8) begin
            if (x >= x_centre-8 && x <= x_centre+2) begin
                if ((x - (x_centre-8)) <= (y - (y_centre-r))) begin
                    oled_data = black;
                end
            end
        end
        
        
        // smiling face 
        if (smile) begin
        
         
            render_within_message_range <= 1'b0;
            if (x >= MESSAGE_SUCCESS_STARTS_X && y >= MESSAGE_SUCCESS_STARTS_Y) begin
                normalized_x = x - MESSAGE_SUCCESS_STARTS_X;
                normalized_y = y - MESSAGE_SUCCESS_STARTS_Y;
                render_char_index = normalized_x / 6;
                render_x_in_char = normalized_x % 6;
                
                if (render_char_index < 15 && normalized_y < 6) begin
                    render_within_message_range <= 1'b1;
                    char_index_to_draw = message_success[render_char_index];
                end
            end
            
            // face drawing
            if (y == y_centre + 7) begin
                if (x >= x_centre-5 && x <= x_centre+5) begin
                    oled_data = black;
                end
            end
            if (y == y_centre + 6) begin
                if (x == x_centre-6 || x == x_centre+6) begin
                    oled_data = black;
                end
            end
        end
      
        else if (frown) begin
        
            render_within_message_range <= 1'b0;
            if (x >= MESSAGE_UNLUCKY_STARTS_X && y >= MESSAGE_UNLUCKY_STARTS_Y) begin
                normalized_x = x - MESSAGE_UNLUCKY_STARTS_X;
                normalized_y = y - MESSAGE_UNLUCKY_STARTS_Y;
                render_char_index = normalized_x / 6;
                render_x_in_char = normalized_x % 6;
                
                if (render_char_index < 7 && normalized_y < 6) begin
                    render_within_message_range <= 1'b1;
                    char_index_to_draw = message_unlucky[render_char_index];
                end
            end
        
            if (y == y_centre + 7) begin
                if (x >= x_centre-5 && x <= x_centre+5) begin
                    oled_data = black;
                end
            end
            if (y == y_centre + 8) begin
                if (x == x_centre-6 || x == x_centre+6) begin
                    oled_data = black;
                end
            end
        end
        // neutral expression
        else begin
            if (y == y_centre + 6) begin
                if (x >= x_centre-4 && x <= x_centre+4) begin
                    oled_data = black;
                end
            end
        end
        
    
    
        // left eye
        if ((y == y_centre) && (x >= x_centre-8 && x <= x_centre-6)) begin
            oled_data = black;
        end
        // right eye
        if ((y == y_centre) && (x >= x_centre+6 && x <= x_centre+8)) begin
            oled_data = black;
        end
        
        // face outline
        if (distance_squared >= (r-1) * (r-1) &&
            distance_squared <= r * r) begin
            oled_data = black;
        end
        
   
        // left lens
        if (x >= x_centre-10 && x <= x_centre-4 &&
            y >= y_centre-3 && y <= y_centre+3) begin
            if (x == x_centre-10 || x == x_centre-4 ||
                y == y_centre-3 || y == y_centre+3) begin
                oled_data = color_glasses;
            end
        end
        
        // right lens
        if (x >= x_centre+4 && x <= x_centre+10 &&
            y >= y_centre-3 && y <= y_centre+3) begin
            if (x == x_centre+4 || x == x_centre+10 ||
                y == y_centre-3 || y == y_centre+3) begin
                oled_data = color_glasses;
            end
        end
        
        // glasses bridge
        if (y == y_centre &&
            x >= x_centre-4 && x <= x_centre+4) begin
            oled_data = color_glasses;
        end
        
        // draw the relevant character (either from congratulaziton or unlucky)
        if (render_within_message_range && render_x_in_char < 5) begin
            char_pixel = alpha[char_index_to_draw][normalized_y][4 - render_x_in_char];
            
            if (char_pixel == 1'b1) begin
                if (smile) begin
                   case ((render_char_index + message_offset) % 6)
                        0: oled_data = 16'hF800;  //  red
                        1: oled_data = 16'hFC00;  // orange
                        2: oled_data = 16'hFFE0;  //  yellow
                        3: oled_data = 16'h07E0;  //  green
                        4: oled_data = 16'h001F;  //  blue
                        5: oled_data = 16'hF81F;  //  purple
                        default: oled_data = white;  // white
                    endcase
                end else begin
                    oled_data = 16'hF800;
                end
            end else begin
                oled_data = black; // white pixel inside the box
            end
        
        end
        
        
    end
endmodule
