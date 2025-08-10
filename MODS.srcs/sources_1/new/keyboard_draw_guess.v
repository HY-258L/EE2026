module keyboard_draw_guess(
    input basys_clk,
    input mode,              
    input [11:0] xpos,       
    input [11:0] ypos,       
    input left,             
    input [12:0] pixel_index,
    output reg [15:0] oled_data,
    output reg [83:0] output_word,
    output reg [3:0] word_length,
    output reg word_submitted,
    input isolate_keyboard
);
    // internal signals
    wire [1:0] pixel_on;    
    reg prev_left_btn = 0;  
    
    // text handling variables
    reg [7:0] textbox_mem [0:9];   
    reg [7:0] next_textbox_mem [0:9]; 
    integer textbox_length = 0;
    wire [3:0] length = textbox_length[3:0];

    // mouse click signlas
    reg [6:0] normalised_x;//adjusted coordinates for accountinh the offsets
    reg [5:0] normalised_y;//adjusted coordinates for accountinh the offsets
    reg [1:0] row;
    reg [3:0] column;
    reg [5:0] index;

    //rendering 
    reg [3:0] char_column;// each pixel position 
    reg [2:0] x_in_box, y_in_box;
    reg [2:0] char_x;
    reg char_pixel;
    reg [7:0] textbox_character;
    
    // calculate x and y from pixel_index
    wire [6:0] x = pixel_index % 96;
    wire [5:0] y = pixel_index / 96;

    // state text
    reg [7:0] drawing_text[0:6];
    reg [7:0] guessing_text[0:6];
    
    
    keyboard_display kd (
        .x(x),
        .y(y),
        .pixel_on(pixel_on)
    );

    // alphabet array
    reg [4:0] alpha [0:25][0:4];
    
    // word submission handling
    reg [83:0] next_output_word;

    initial begin
       // drawing
        drawing_text[0] = 8'd3;  // d
        drawing_text[1] = 8'd17; // r
        drawing_text[2] = 8'd0;  // a
        drawing_text[3] = 8'd22; // w
        drawing_text[4] = 8'd8;  // i
        drawing_text[5] = 8'd13; // n
        drawing_text[6] = 8'd6;  // g
    
        // guessin
        guessing_text[0] = 8'd6;  // g
        guessing_text[1] = 8'd20; // u
        guessing_text[2] = 8'd4;  // e
        guessing_text[3] = 8'd18; // s
        guessing_text[4] = 8'd18; // s
        guessing_text[5] = 8'd8;  // i
        guessing_text[6] = 8'd13; // n
       //  alphabet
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
                      
          

        next_output_word = 84'b0;
    end

    // mosue clicking logic
    always @(posedge basys_clk) begin
        word_submitted <= 1'b0;
        // debouncing the mouse
        if (left && !prev_left_btn && isolate_keyboard) begin
            if (xpos >= 8 && xpos <= 88 && ypos >= 40 && ypos <= 63) begin
                normalised_x = xpos - 8;// because starting 8 away from the edge so normalise back to make it easier to calculate 
                normalised_y = ypos - 40; //started 40 from top 
                row = normalised_y/8;
                column = normalised_x/8;
                index = row * 10 + column;//10 words in a row so formula to get it 
    
                if (index < 26) begin
                    if (textbox_length < 10) begin
                        textbox_mem[textbox_length] <= index;//give the value of the memory to index 
                        textbox_length <= textbox_length + 1;//increase textbox length to prepare for next round 
                    end
                end 
                else if (index == 28 && textbox_length > 0) begin//backspace
                        textbox_mem[textbox_length-1] <= 8'b0;
                        textbox_length <= textbox_length - 1;
                    end 
                    else if (index == 29 && textbox_length != 0) begin
                        output_word[83:80] <= textbox_length[3:0];
                        output_word[79:72] <= textbox_mem[0];
                        output_word[71:64] <= textbox_mem[1];
                        output_word[63:56] <= textbox_mem[2];
                        output_word[55:48] <= textbox_mem[3];
                        output_word[47:40] <= textbox_mem[4];
                        output_word[39:32] <= textbox_mem[5];
                        output_word[31:24] <= textbox_mem[6];
                        output_word[23:16] <= textbox_mem[7];
                        output_word[15:8] <= textbox_mem[8];
                        output_word[7:0] <= textbox_mem[9];
                        
                        word_length <= textbox_length;
                        word_submitted <= 1;
                    
                    // clear textbox after outputting the word 
                    textbox_mem[0] <= 0;
                    textbox_mem[1] <= 0;
                    textbox_mem[2] <= 0;
                    textbox_mem[3] <= 0;
                    textbox_mem[4] <= 0;
                    textbox_mem[5] <= 0;
                    textbox_mem[6] <= 0;
                    textbox_mem[7] <= 0;
                    textbox_mem[8] <= 0;
                    textbox_mem[9] <= 0;
                    textbox_length <= 0;
                end
            end
        end
        prev_left_btn <= left;
    end

    // display logic
        always @(*) begin
            // draw cursor using  coordinates
            if ((y == ypos && (x >= xpos && x <= xpos + 3)) ||                     
                (y == ypos + 1 && (x >= xpos && x <= xpos + 2)) ||                     
                (y == ypos + 2 && (x >= xpos && x <= xpos + 1)) ||                     
                (y == ypos + 3 && x == xpos)) 
            begin
                oled_data = 16'hF800;  // red cursor
        end
        // inside the text area
        else if (y > 12 && y < 24 && x > 7 && x <= 88) begin
            char_column = (x - 8)/8;//which character on the screen we are in 
            x_in_box = x%8;//use this so that i can decide which colour in the alpha i can colour black
            
            if (y >= 15 && y <= 19) begin
                y_in_box = y - 15;//only starting from 15 from the top so reset to 0
                
                if (char_column < textbox_length) begin// if the character i am at is insde the textbox length , then i will render below, if i did textbox[index] it will only update latest one
                    textbox_character = textbox_mem[char_column];//textbox memory at postioitn of the character column is updating the  the textbox character  
                    if (textbox_character < 26 && x_in_box >= 2 && x_in_box <= 6) begin
                        char_x = x_in_box - 2;// inside my 8 by 8 box , theres a 5 by 5 box which i start 2 from so i dont touch the edgges
                        char_pixel = alpha[textbox_character][y_in_box][4 - char_x];// the way i generated the code is opp  from the way the computer renders it so have to invert from left to right 
                        oled_data = char_pixel ? 16'h0000 : 16'hFFFF;//decide if its black or white accrodingly 
                    end 
                    else begin
                        oled_data = 16'hFFFF;
                    end
                end 
                else begin
                    oled_data = 16'hFFFF;
                end
            end 
            else begin
                oled_data = 16'hFFFF;
            end
        end
        // this displays guesser or drawer
            else if (y >= 28 && y < 35 && x > 19 && x <= 76) begin
                char_column = (x - 20)/8;
                x_in_box = (x-20)%8;
                
                if (y >= 29 && y <= 33) begin
                    y_in_box = y - 29;
                
                if (char_column < 7) begin
                    textbox_character = mode ? guessing_text[char_column] : drawing_text[char_column];
                    if (x_in_box >= 2 && x_in_box <= 6) begin
                        char_x = x_in_box - 2;
                        char_pixel = alpha[textbox_character][y_in_box][4 - char_x];
                        oled_data = char_pixel ? 16'h0000 : 16'h7E3F;
                    end 
                    else begin
                        oled_data = 16'h7E3F;
                    end
                    end 
                    else begin
                        oled_data = 16'h7E3F;
                    end
                end 
                else begin
                oled_data = 16'h7E3F;
            end
        end
        // keyboard area
            else if (!(y > 12 && y < 24 && x > 7 && x <= 88)) begin
                case (pixel_on)
                    2'b00: oled_data = 16'hFFFF;  // White
                    2'b01: oled_data = 16'h0000;  // Black
                    2'b10: oled_data = 16'h7E3F;  // Highlight color
                    default: oled_data = 16'hFFFF; // White
            endcase
        end 
        else begin
            oled_data = 16'hFFFF;
        end
    end

endmodule
