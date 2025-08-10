`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
//32 BIT testing to send to haoyu's board which will draw and send tx data out
///////////////////////////////////

module my_paint1(
    input clk, // 100 Mhz clock
    input mouse_l, mouse_r,
    input [11:0] x, 
    input [11:0] y,
    input [12:0] pixel_index,
    input [15:0] sw,
    output reg [3:0] an, // anode signals of the 7-segment LED display
    output reg [6:0] seg,// cathode patterns of the 7-segment LED display
    output reg [15:0] oled_data,//colour_chooser 
    
    output TX,
    input rst
//////////////////////////////////////////////////////////////////////////////////////////////// output of oled_memory ///////////// new!!!
//    input enable,  // end-game indicator from game logic control
//    output reg [15:0] data_out,
//    output reg done // all pixel color code transmitted
    );
    
    reg [3:0]size_x=0; //3*1 erasor
    reg [3:0]size_y=0; //1*3 erasor
    reg [3:0]size_cons = 1;
    reg [1:0] pix_select = 0;
    reg erasor_select=0;
    
    reg [12:0]clear=0;
    reg [4:0] color_pointer = 0;
    
    wire [6:0] map_x = pixel_index % 96;  // Calculate x-coordinate (96 width)
    wire [5:0] map_y = pixel_index / 96;
    
    reg [15:0] pen_color = 16'hFFFF;
    reg [15:0] save_color = 16'hFFFF;
    reg [15:0] erasor = 16'b00000_000000_00000;

    reg tool = 1; //switch between pen/erasor
    reg [15:0] oled_memory [0:6143];
    reg [12:0] memory_index;
    
    reg [11:0] mouse_x;
    reg [11:0] mouse_y;
    
    reg [12:0] address = 0; // 0 to 6143
        

    
    //-----------------------------------------------------------------------------
// UART Transmission Signals
        reg [31:0] tx_data;  // 32-bit data: [31:16] index, [15:0] color
        reg tx_dv = 0;
        wire tx_active;
        wire tx_done;
    
        
        
        uart_tx_32 #(
                    .CLKS_PER_BIT(868)  // Adjusted for 115200 baud rate at 100 MHz clock
                ) uart_tx_1 (
            .clk(clk),
            .tx_dv(tx_dv),
            .tx_data(tx_data),
            .tx_active(tx_active),
            .tx_serial(TX),
            .tx_done(tx_done)
        );

    
        // Transmission State Machine
        parameter TX_IDLE = 0, TX_SEND_DATA = 1, TX_WAIT_DONE = 2;
        reg [1:0] tx_state = TX_IDLE;
        reg [15:0] tx_word_index = 0;
    
        always @(posedge clk) begin
            case (tx_state)
                TX_IDLE: begin
                    tx_dv <= 0;
                    if (sw[14]) begin  // Start transmission when sw[14] is on
                        tx_word_index <= 0;
                        tx_state <= TX_SEND_DATA;
                    end
                end
                TX_SEND_DATA: begin
                    if (!tx_active && !tx_dv) begin
                        tx_data <= {tx_word_index[15:0], oled_memory[tx_word_index]};
                        tx_dv <= 1;
                        tx_state <= TX_WAIT_DONE;
                    end
                end
                TX_WAIT_DONE: begin
                    tx_dv <= 0;
                    if (tx_done) begin
                        if (tx_word_index < 6143) begin
                            tx_word_index <= tx_word_index + 1;
                            tx_state <= TX_SEND_DATA;
                        end else begin
                            tx_state <= TX_IDLE; // Transmission complete
                        end
                    end
                end
                default: tx_state <= TX_IDLE;
            endcase
        end
// ---------------------------------------------------------------------------------
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    always @ (posedge clk) begin // keep cursor inside screen, not coordinates
        if (x < 96)
            mouse_x <= x;
        else
            mouse_x <= 95;

        if (y < 64)
            mouse_y <= y;
        else
            mouse_y <= 63;
    end
    
    
    always @ (posedge clk) begin // select block
        if (sw[15]) begin
            // check color wheel
            if ((((mouse_x - 48) * (mouse_x - 48) + (mouse_y - 32) * (mouse_y - 32) < 25 * 25) 
                   && ((mouse_x - 48) * (mouse_x - 48) + (mouse_y - 32) * (mouse_y - 32) > 13 * 13)) 
                   && tool) 
            begin
                    
                // Determine pen color based on mouse position within the color wheel
                if (mouse_x >= 48 && mouse_y <= 32) begin
                    if (mouse_x - 48 > 32 - mouse_y) begin
                        color_pointer <= 1;
                        if (mouse_l) begin
                            pen_color = 16'b11111_000000_00000; // Red
                        end                
                    end else begin 
                        color_pointer <= 2;
                        if (mouse_l) begin
                            pen_color = 16'b00000_111111_00000; // Green
                        end                
                    end
                end
                else
                if (mouse_x < 48 && mouse_y <= 32) begin
                    if (48 - mouse_x > 32 - mouse_y) begin
                        color_pointer <= 3;
                        if (mouse_l) begin
                            pen_color = 16'b00000_000000_11111; // Blue
                        end               
                    end else begin 
                        color_pointer <= 4;
                        if (mouse_l) begin
                            pen_color = 16'b11111_111111_00000; // Yellow
                        end                
                    end
                end
                else
                if (mouse_x < 48 && mouse_y > 32) begin
                    if (48 - mouse_x > mouse_y - 32) begin
                        color_pointer <= 5;
                        if (mouse_l) begin
                            pen_color = 16'b11111_000000_11111; // Magneta
                        end                
                    end else begin 
                        color_pointer <= 6;
                        if (mouse_l) begin
                            pen_color = 16'b00000_111111_11111; // Cyan
                        end                
                    end
                end
                else
                if (mouse_x >= 48 && mouse_y > 32) begin
                    if (mouse_x - 48 > mouse_y - 32) begin
                        color_pointer <= 7;
                        if (mouse_l) begin
                            pen_color = 16'b11111_111111_11111; // White
                        end              
                    end else begin 
                        color_pointer <= 8;
                        if (mouse_l) begin
                            pen_color = 16'b11111_111111_10000; // Orange
                        end               
                    end
                end else begin
                    color_pointer <= 0;
                end
                
            end
            // Check pen icon
            else if ((mouse_x >= 5 && mouse_x <= 18) && 
                     (mouse_y >= 7 && mouse_y <= 27)) 
            begin
//                pen_color = save_color; // Restore the saved color for pen
                color_pointer <= 9;
                if (mouse_l) begin
                    tool <= 1;
                end
            end
            
            // Check if mouse is within the eraser icon box
            else if ((mouse_x >= 5 && mouse_x <= 18) && 
                     (mouse_y >= 35 && mouse_y <= 55)) 
            begin
                color_pointer <= 10;
//                save_color <= pen_color; // Save the current pen color
                if (mouse_l) begin
                    erasor <= 16'h0000;
                    tool <= 0;
                    erasor_select <= 1;
                end
            end
//          size of pen/erasor selector, assign state
            else if ((mouse_x >= 83 && mouse_x <= 87) && 
                     (mouse_y >= 13 && mouse_y <= 17) && mouse_l) 
            begin
                size_cons <= 1;
                pix_select <= 1;
            end
            
            else if ((map_x >= 83 && map_x <= 87) && 
                     (map_y >= 28 && map_y <= 32) && mouse_l) 
            begin
                size_cons <= 2;
                pix_select <= 2;
            end
            
            else if ((mouse_x >= 82 && mouse_x <= 88) && 
                     (mouse_y >= 47 && mouse_y <= 53) && mouse_l) 
            begin
                size_cons <= 5;
                pix_select <= 3;
            end
            
            else begin
               pen_color <= pen_color; // No change to pen_color
               color_pointer <= 0;
               erasor_select <= 0;
            end
        end
    end 
    
    always @ (posedge clk) begin //////////////// display block
        if (sw[15]) begin // cursor
            if ((map_y == mouse_y && (map_x >= mouse_x && map_x <= mouse_x + 3)) ||                     
                (map_y == mouse_y + 1 && (map_x >= mouse_x && map_x <= mouse_x + 2)) ||                     
                (map_y == mouse_y + 2 && (map_x >= mouse_x && map_x <= mouse_x + 1)) ||                     
                (map_y == mouse_y + 3 && (map_x >= mouse_x && map_x <= mouse_x))  ) 
            begin
                oled_data <= 16'hFFFF;
            end
            else if (map_y >= 7 && map_y <= 27 && map_x >= 5 && map_x <= 18) begin
                if  (
                    (map_y == 7 && (map_x >= 13 && map_x <= 14)) ||                     
                    (map_y == 8 && (map_x >= 12 && map_x <= 15)) ||                     
                    (map_y == 9 && (map_x >= 11 && map_x <= 16)) ||                     
                    (map_y == 10 && (map_x >= 10 && map_x <= 17)) ||                     
                    (map_y == 11 && ((map_x >= 12 && map_x <= 17) || map_x == 13)) ||    
                    (map_y == 12 && ((map_x == 9 || map_x == 10) || (map_x >= 13 && map_x <= 16))) || 
                    (map_y == 13 && ((map_x == 9) || (map_x >= 14 && map_x <= 16))) ||  
                    (map_y == 14 && ((map_x == 8 || map_x == 9) || map_x == 15)) ||    
                    (map_y == 15 && ((map_x == 8 || (map_x >= 14 && map_x <= 15)))) ||  
                    (map_y == 16 && ((map_x == 7 || map_x == 8 || map_x == 14))) ||    
                    (map_y == 17 && ((map_x == 7 || (map_x >= 13 && map_x <= 14)))) ||  
                    (map_y == 18 && ((map_x == 6 || map_x == 7 || (map_x >= 12 && map_x <= 13)))) ||  
                    (map_y == 19 && (map_x == 6 || map_x == 12)) ||                    
                    (map_y == 20 && ((map_x >= 6 && map_x <= 8) || (map_x >= 11 && map_x <= 12))) || 
                    (map_y == 21 && ((map_x >= 8 && map_x <= 11) || map_x == 6)) ||     
                    (map_y == 22 && (map_x == 6 || map_x == 10)) ||                     
                    (map_y == 23 && ((map_x >= 6 && map_x <= 7) || (map_x == 9 || map_x == 10))) || 
                    (map_y == 24 && (map_x >= 6 && map_x <= 9)) ||                      
                    (map_y == 25 && (map_x >= 6 && map_x <= 8)) ||                      
                    (map_y == 26 && (map_x >= 6 && map_x <= 7))                         )
                begin //display pen icon
                    if (pen_color != 16'h0000) begin
                        oled_data <= pen_color;  // pen color
                    end
                end 
                else begin
//       show a selection on pen
                    oled_data = (color_pointer == 9) ? 16'hEEEE: 16'h0000;
                    if (tool) begin
                        if ((map_y >= 6 && map_y <= 28 && map_x >= 4 && map_x <= 19) && 
                            !(map_y >= 7 && map_y <= 27 && map_x >= 5 && map_x <= 18)) begin
                            oled_data <= 16'hFFFF;
                        end
                    end
                end
            end
            else if (map_y >= 35 && map_y <= 55 && map_x >= 5 && map_x <= 18) begin
                if 
                    (
                    (map_y == 35 && (map_x >= 11 && map_x <= 14))                                                      ||
                    (map_y == 36 && (map_x >= 10 && map_x <= 16))                                                      ||
                    (map_y == 37 && (map_x >= 10 && map_x <= 17))                                                      ||
                    (map_y == 38 && (map_x >= 10 && map_x <= 18))                                                      ||
                    (map_y == 39 && (map_x >= 9 && map_x <= 18))                                                      ||
                    (map_y == 40 && (map_x >= 9 && map_x <= 18))                                                      ||
                    (map_y == 41 && (map_x >= 9 && map_x <= 18))                                                      ||
                    (map_y == 42 && (map_x >= 8 && map_x <= 17))                                                      ||
                    (map_y == 43 && (map_x >= 8 && map_x <= 17))                                                      ||
                    (map_y == 44 && (map_x >= 8 && map_x <= 16))                                                      ||
                    (map_y == 45 && (map_x >= 8 && map_x <= 16))                                                      ||
                    (map_y == 46 && (map_x >= 7 && map_x <= 15))                                                      ||
                    (map_y == 47 && (map_x >= 7 && map_x <= 15))                                                      ||
                    (map_y == 48 && (map_x >= 7 && map_x <= 15))                                                      ||
                    (map_y == 49 && ((map_x >= 6 && map_x <= 7) || (map_x >= 10 && map_x <= 14)))                      ||
                    (map_y == 50 && ((map_x >= 11 && map_x <= 14) || (map_x == 6)))                                     ||
                    (map_y == 51 && ((map_x >= 13 && map_x <= 14) || (map_x == 6)))                                     ||
                    (map_y == 52 && ((map_x >= 6 && map_x <= 7) || (map_x == 13 || map_x == 14)))                      ||
                    (map_y == 53 && ((map_x >= 7 && map_x <= 10) || (map_x == 12 || map_x == 13)))                      ||
                    (map_y == 54 && (map_x >= 10 && map_x <= 12))            )
                begin //display eraser icon
                   oled_data <= (color_pointer != 10) ? 16'hFFFF: 16'h0000;
                end 
                else begin
// selection on erasor
                    oled_data <= (color_pointer == 10) ? 16'hFFFF: 16'h0000;
                    if (!tool) begin
                        if ((map_y >= 34 && map_y <= 56 && map_x >= 4 && map_x <= 19) &&
                            !(map_y >= 35 && map_y <= 55 && map_x >= 5 && map_x <= 18)) begin
                            oled_data <= 16'hFFFF;
                        end
                    end
                end
            end
            else if ((((map_x - 48) * (map_x - 48) + (map_y - 32) * (map_y - 32) < 25 * 25) 
                        && ((map_x - 48) * (map_x - 48) + (map_y - 32) * (map_y - 32) > 13 * 13))) 
            begin //display color wheel
                if (map_x >= 48 && map_y <= 32) begin
                    if ((map_x - 48 > 32 - map_y)) begin
                        oled_data = (color_pointer == 1) ? 16'hE4AF: 16'b11111_000000_00000; // Red
                    end 
                    else begin
                        oled_data = (color_pointer == 2) ? 16'h7FC0 :16'b00000_111111_00000;// Green segment (45бу to 90бу)
                    end
                end 
                else if (map_x < 48 && map_y <= 32) begin
                    if (48 - map_x > 32 - map_y) begin
                        oled_data = (color_pointer == 3) ? 16'h05FF: 16'b00000_000000_11111; // Blue segment (90бу to 135бу)
                    end 
                    else begin
                        oled_data = (color_pointer == 4) ? 16'hF52C :16'b11111_111111_00000; // Yellow segment (135бу to 180бу)
                    end
                end 
                else if (map_x < 48 && map_y > 32) begin
                    if (48 - map_x > map_y - 32) begin
                        oled_data = (color_pointer == 5) ? 16'hFDB7 :16'b11111_000000_11111; // Magenta segment (180бу to 225бу)
                    end
                    else begin
                        oled_data = (color_pointer == 6) ? 16'hDFFF :16'b00000_111111_11111; // Cyan segment (225бу to 270бу)
                    end
                end 
                else if (map_x >= 48 && map_y > 32) begin
                    if (map_x - 48 > map_y - 32) begin
                        oled_data = (color_pointer == 7) ? 16'hFFFF :16'b11111_111111_11111; // White segment (270бу to 315бу)
                    end
                    else begin
                        oled_data = (color_pointer == 8) ? 16'hFFBB :16'hFC60; // Orange segment (315бу to 360бу)
                    end
                end
                else begin
                    oled_data <= 16'h0000;
                end
            end
//////          display of diff size of pen
            else if (map_y >= 0 && map_y <= 64 && map_x >= 72 && map_x <= 96) begin
                if ((map_x >= 83 && map_x <= 87) && 
                    (map_y >= 13 && map_y <= 17)) 
                begin
                    if ((map_x >= 84 && map_x <= 86) && 
                        (map_y >= 14 && map_y <= 16)) 
                    begin
                       oled_data <= 16'hFFFF;
                    end
                    else begin
                        if ((mouse_x >= 83 && mouse_x <= 87) && 
                            (mouse_y >= 13 && mouse_y <= 17)) 
                        begin
                            oled_data <= 16'b00000_111111_11111;
                        end
                        else if (pix_select == 1) begin
                            oled_data <= 16'b00000_111111_11111;
                        end
                        else begin
                            oled_data <= 16'h0000;
                        end
                    end
                end
                else if ((map_x >= 82 && map_x <= 88) && 
                         (map_y >= 27 && map_y <= 33))
                begin
                    if ((map_x >= 83 && map_x <= 87) && 
                        (map_y >= 28 && map_y <= 32)) 
                    begin
                        oled_data <= 16'hFFFF;
                    end
                    else begin
                        if ((mouse_x >= 82 && mouse_x <= 88) && 
                             (mouse_y >= 27 && mouse_y <= 33)) 
                        begin
                            oled_data <= 16'b00000_111111_11111;
                        end
                        else if (pix_select == 2) begin
                            oled_data <= 16'b00000_111111_11111;
                        end
                        else begin
                            oled_data <= 16'h0000;
                        end
                    end
                end
                else if ((map_x >= 81 && map_x <= 89) && 
                         (map_y >= 46 && map_y <= 54)) 
                begin
                    if ((map_x >= 82 && map_x <= 88) && 
                        (map_y >= 47 && map_y <= 53)) 
                    begin
                        oled_data <= 16'hFFFF;
                    end
                    else begin
                        if ((mouse_x >= 82 && mouse_x <= 88) && 
                             (mouse_y >= 47 && mouse_y <= 53))
                        begin
                            oled_data <= 16'b00000_111111_11111;
                        end
                        else if (pix_select == 3) begin
                            oled_data <= 16'b00000_111111_11111;
                        end
                        else begin
                            oled_data <= 16'hFFFF;
                        end
                    end
                end
                else begin
                    oled_data <= 16'h0000;
                end
            end
            else begin
                oled_data <= 16'h0000;
            end
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
        end else begin //not sw15
            memory_index = (mouse_y * 96) + mouse_x;  // Calculate the memory index based on mouse position
            if (tool) begin //pen icon
                if (map_x >= mouse_x - (map_y - mouse_y) / 2 && map_x < mouse_x - (map_y - mouse_y) / 2 + 3 && 
                    map_y >= mouse_y && map_y < mouse_y + 12) 
                begin
                            if (map_y == mouse_y) begin
                                oled_data <= pen_color;  // Pen tip point (single pixel)
                            end
                            else if (map_y == mouse_y + 1 || map_y == mouse_y + 2) begin
                                oled_data <= pen_color;  // Slightly wider tip (2 pixels wide)
                            end
                            else if (map_y >= mouse_y + 3 && map_y < mouse_y + 7) begin
                                oled_data <= pen_color;  // Slanted pen body (3 pixels wide)
                            end
                            else if (map_y >= mouse_y + 7 && map_y < mouse_y + 9) begin
                                oled_data <= pen_color;  // Narrower bottom section (2 pixels wide)
                            end
                            else if (map_y >= mouse_y + 9 && map_y < mouse_y + 11) begin
                                oled_data <= pen_color;  // Bottom-most section (1 pixel wide)
                            end
                end
                else begin
                    oled_data <= oled_memory[pixel_index];  // Show canvas content if not on cursor area
                end
                
                
            end else begin //eraser icon
                        if (map_x >= mouse_x - (map_y - mouse_y) / 3 && map_x < mouse_x - (map_y - mouse_y) / 3 + 4 &&
                            map_y >= mouse_y && map_y < mouse_y + 12) begin
                            if (map_y == mouse_y) begin
                                oled_data <= 16'b11111_111111_11111; // Eraser body (top line)
                            end
                            else if (map_y == mouse_y + 1 || map_y == mouse_y + 2) begin
                                oled_data <= 16'h0000; // Eraser body (second and third lines)
                            end
                            else if (map_y == mouse_y + 3) begin
                                if (map_x == mouse_x - (map_y - mouse_y) / 3 || map_x == mouse_x - (map_y - mouse_y) / 3 + 3) begin
                                    oled_data <= 16'b11111_111111_11111; 
                                end
                                else begin
                                    oled_data <= 16'h0000; // White eraser tip (middle)
                                end
                            end
                                else if (map_y == mouse_y + 4) begin
                                    oled_data <= 16'b11111_111111_11111; // Eraser base
                                end
                            else begin
                                oled_data <= 16'hEEEE;
                            end
                        end
                else begin
                    oled_data <= oled_memory[pixel_index];  // Show canvas content if not on cursor area
                end
            end
            
            // Update the canvas memory only when the mouse button is pressed
            if (mouse_l) begin
                if (memory_index >= 0 && memory_index < 6144) begin
                    if (tool) begin
                        oled_memory[memory_index + size_x + 96*size_y] <= pen_color;
                        if (size_x <= size_cons) begin
                            size_x <= size_x + 1;
                        end
                        else if (size_y <= size_cons) begin
                            size_y <= size_y + 1;
                            size_x <= 0;
                        end
                        else begin
                            size_y <= 0;
                            size_x <= 0;
                        end
                    end
                    else begin //3*3 square erase
                        oled_memory[memory_index + size_x] <= erasor;
                        if (size_x != size_cons) begin
                            size_x <= size_x + 1;
                        end
                        else if (size_y != size_cons) begin
                            size_y <= size_y + 1;
                            size_x <= 0;
                        end
                        else begin
                            size_y <= 0;
                            size_x <= 0;
                        end
                    end
                end
            end 
            else if (mouse_r || rst) begin //clear screen
                if (memory_index >= 0 && memory_index < 6144) begin
                    oled_memory[memory_index + clear] <= erasor;
                    clear <= clear+1;
                end
            end
        end // not sw15 end
    end
    
endmodule
