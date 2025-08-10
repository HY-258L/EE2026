`timescale 1ns / 1ps
// CAN TRANSMIT OUT THE OLED DATA

module my_paint(
    input clk, // 100 Mhz clock
    input mouse_l, mouse_r,
    input [11:0] x, 
    input [11:0] y,
    input [12:0] pixel_index,
    input [15:0] sw,
    output reg [3:0] an, // anode signals of the 7-segment LED display
    output reg [6:0] seg,// cathode patterns of the 7-segment LED display
    output reg [15:0] oled_data ,   //colour_chooser 
  
    output reg [12:0] memory_index,
    
    output TX
    );
    
    reg [15:0] oled_memory [0:6143];
    
    
    //-----------------------------------------------------------------------------
    // Parameters
        parameter N_WORDS = 6144;     // Number of 16-bit words in oled_memory
        
        // Internal Signals
      
        reg [15:0] tx_data;
        reg tx_dv = 0;
        reg [$clog2(N_WORDS)-1:0] tx_word_index = 0;
        wire tx_active;
        wire tx_done;
    
        // UART Transmitter Instance
        uart_tx_16 #(
            .CLKS_PER_BIT(868)        // 115200 baud rate at 100 MHz clock
        ) uart_tx_inst (
            .i_Clock(clk),
            .i_Tx_DV(tx_dv),
            .i_Tx_Data(tx_data),
            .o_Tx_Active(tx_active),
            .o_Tx_Serial(TX),
            .o_Tx_Done(tx_done)
        );
    
        // State Machine for Transmission
        reg [1:0] tx_state = 0;
        parameter TX_IDLE = 0, TX_SEND = 1, TX_WAIT_DONE = 2;
    
        always @(posedge clk) begin
            case (tx_state)
                TX_IDLE: begin
                    tx_dv <= 0;
                    if (sw[14]) begin     // Start transmission when sw[14] is on
                        tx_word_index <= 0;
                        tx_state <= TX_SEND;
                    end
                end
                TX_SEND: begin
                    if (!tx_active && !tx_dv) begin
                        tx_data <= oled_memory[tx_word_index];
                        tx_dv <= 1;
                        tx_state <= TX_WAIT_DONE;
                    end
                end
                TX_WAIT_DONE: begin
                    tx_dv <= 0;
                    if (tx_done) begin
                        if (tx_word_index < N_WORDS - 1) begin
                            tx_word_index <= tx_word_index + 1;
                            tx_state <= TX_SEND;
                        end else begin
                            tx_state <= TX_IDLE; // Transmission complete
                        end
                    end
                end
                default: tx_state <= TX_IDLE;
            endcase
        end
    // ---------------------------------------------------------------------------------
    
    reg [5:0]count;
    
    wire [6:0] map_x = pixel_index % 96;  // Calculate x-coordinate (96 width)
    wire [5:0] map_y = pixel_index / 96;
    
    reg [15:0] pen_color = 16'b11111_000000_00000;
    reg [15:0] save_color = 16'b11111_000000_00000;
    reg [15:0] erasor = 16'b00000_000000_00000;

    reg tool = 1;
  
    reg [11:0] mouse_x;
    reg [11:0] mouse_y;
    
    
    always @ (posedge clk) begin
        if (x < 96)
            mouse_x <= x;
        else
            mouse_x <= 95;

        if (y < 64)
            mouse_y <= y;
        else
            mouse_y <= 63;
    end
    
    
    always @ (posedge clk) begin // choose color
        if (sw[15] && mouse_l) begin
            // check color wheel
            if ((((mouse_x - 48) * (mouse_x - 48) + (mouse_y - 32) * (mouse_y - 32) < 25 * 25) 
                   && ((mouse_x - 48) * (mouse_x - 48) + (mouse_y - 32) * (mouse_y - 32) > 13 * 13)) 
                   && tool) 
            begin
                    
                // Determine pen color based on mouse position within the color wheel
                if (mouse_x >= 48 && mouse_y <= 32) begin
                    if (mouse_x - 48 > 32 - mouse_y) begin
                        pen_color = 16'b11111_000000_00000; // Red
                    end else begin 
                        pen_color = 16'b00000_111111_00000; // Green
                    end
                end
                
                if (mouse_x < 48 && mouse_y <= 32) begin
                    if (48 - mouse_x > 32 - mouse_y) begin
                        pen_color = 16'b00000_000000_11111; // Blue
                    end else begin 
                        pen_color = 16'b11111_111111_00000; // Yellow
                    end
                end
                
                if (mouse_x < 48 && mouse_y > 32) begin
                    if (48 - mouse_x > mouse_y - 32) begin
                        pen_color = 16'b11111_000000_11111; // Magneta
                    end else begin 
                        pen_color = 16'b00000_111111_11111; // Cyan
                    end
                end
                
                if (mouse_x >= 48 && mouse_y > 32) begin
                    if (mouse_x - 48 > mouse_y - 32) begin
                        pen_color = 16'b11111_111111_11111; // White
                    end else begin 
                        pen_color = 16'b11111_111111_10000; // Orange
                    end
                end
                
            end
            // Check pen icon
            else if ((mouse_x >= 10 && mouse_x <= 23) && 
                     (mouse_y >= 10 && mouse_y <= 30)) 
            begin
//                pen_color = save_color; // Restore the saved color for pen
                tool <= 1;
            end
            
            // Check if mouse is within the eraser icon box
            else if ((mouse_x >= 72 && mouse_x <= 85) && 
                     (mouse_y >= 10 && mouse_y <= 30)) 
            begin
//                save_color <= pen_color; // Save the current pen color
                erasor <= 16'h0000; // Set pen color to eraser color
                tool <= 0;
            end
            
            else begin
               pen_color = pen_color; // No change to pen_color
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
            else if (
                (map_y == 11 && (map_x >= 18 && map_x <= 19)) ||                     
                (map_y == 12 && (map_x >= 17 && map_x <= 20)) ||                     
                (map_y == 13 && (map_x >= 16 && map_x <= 21)) ||                     
                (map_y == 14 && (map_x >= 15 && map_x <= 22)) ||                     
                (map_y == 15 && ((map_x >= 17 && map_x <= 22) || map_x == 15)) ||    
                (map_y == 16 && ((map_x == 14 || map_x == 15) || (map_x >= 18 && map_x <= 21))) || 
                (map_y == 17 && ((map_x == 14) || (map_x >= 19 && map_x <= 21))) ||  
                (map_y == 18 && ((map_x == 13 || map_x == 14) || map_x == 20)) ||    
                (map_y == 19 && ((map_x == 13 || (map_x >= 19 && map_x <= 20)))) ||  
                (map_y == 20 && ((map_x == 12 || map_x == 13 || map_x == 19))) ||    
                (map_y == 21 && ((map_x == 12 || (map_x >= 18 && map_x <= 19)))) ||  
                (map_y == 22 && ((map_x == 11 || map_x == 12 || (map_x >= 17 && map_x <= 18)))) ||  
                (map_y == 23 && (map_x == 11 || map_x == 17)) ||                    
                (map_y == 24 && ((map_x >= 11 && map_x <= 13) || (map_x >= 16 && map_x <= 17))) || 
                (map_y == 25 && ((map_x >= 13 && map_x <= 16) || map_x == 11)) ||     
                (map_y == 26 && (map_x == 11 || map_x == 15)) ||                     
                (map_y == 27 && ((map_x >= 11 && map_x <= 12) || (map_x == 14 || map_x == 15))) || 
                (map_y == 28 && (map_x >= 11 && map_x <= 14)) ||                      
                (map_y == 29 && (map_x >= 11 && map_x <= 13)) ||                      
                (map_y == 30 && (map_x >= 11 && map_x <= 12))                         )
            begin //display pen icon
                if (pen_color != 16'h0000) begin
                    oled_data <= pen_color;  // pen color
                end
            end else if (
                (map_y == 11 && (map_x >= 78 && map_x <= 81))                                                      ||
                (map_y == 12 && (map_x >= 77 && map_x <= 83))                                                      ||
                (map_y == 13 && (map_x >= 77 && map_x <= 84))                                                      ||
                (map_y == 14 && (map_x >= 77 && map_x <= 85))                                                      ||
                (map_y == 15 && (map_x >= 76 && map_x <= 85))                                                      ||
                (map_y == 16 && (map_x >= 76 && map_x <= 85))                                                      ||
                (map_y == 17 && (map_x >= 76 && map_x <= 85))                                                      ||
                (map_y == 18 && (map_x >= 75 && map_x <= 84))                                                      ||
                (map_y == 19 && (map_x >= 75 && map_x <= 84))                                                      ||
                (map_y == 20 && (map_x >= 75 && map_x <= 83))                                                      ||
                (map_y == 21 && (map_x >= 75 && map_x <= 83))                                                      ||
                (map_y == 22 && (map_x >= 74 && map_x <= 82))                                                      ||
                (map_y == 23 && (map_x >= 74 && map_x <= 82))                                                      ||
                (map_y == 24 && (map_x >= 74 && map_x <= 82))                                                      ||
                (map_y == 25 && ((map_x >= 73 && map_x <= 74) || (map_x >= 77 && map_x <= 81)))                      ||
                (map_y == 26 && ((map_x >= 78 && map_x <= 81) || (map_x == 73)))                                     ||
                (map_y == 27 && ((map_x >= 80 && map_x <= 81) || (map_x == 73)))                                     ||
                (map_y == 28 && ((map_x >= 73 && map_x <= 74) || (map_x == 80 || map_x == 81)))                      ||
                (map_y == 29 && ((map_x >= 74 && map_x <= 77) || (map_x == 79 || map_x == 80)))                      ||
                (map_y == 30 && (map_x >= 77 && map_x <= 79))            )
            begin //display eraser icon
               oled_data <= 16'hFFFF;
            end else if ((((map_x - 48) * (map_x - 48) + (map_y - 32) * (map_y - 32) < 25 * 25) 
                        && ((map_x - 48) * (map_x - 48) + (map_y - 32) * (map_y - 32) > 13 * 13))) 
            begin //display color wheel
                if (map_x >= 48 && map_y <= 32) begin
                    if (map_x - 48 > 32 - map_y) begin
                        oled_data = 16'b11111_000000_00000; // Red segment (0бу to 45бу)
                    end 
                    else begin
                        oled_data = 16'b00000_111111_00000; // Green segment (45бу to 90бу)
                    end
                end 
                else if (map_x < 48 && map_y <= 32) begin
                    if (48 - map_x > 32 - map_y) begin
                        oled_data = 16'b00000_000000_11111; // Blue segment (90бу to 135бу)
                    end 
                    else begin
                        oled_data = 16'b11111_111111_00000; // Yellow segment (135бу to 180бу)
                    end
                end 
                else if (map_x < 48 && map_y > 32) begin
                    if (48 - map_x > map_y - 32) begin
                        oled_data = 16'b11111_000000_11111; // Magenta segment (180бу to 225бу)
                    end
                    else begin
                        oled_data = 16'b00000_111111_11111; // Cyan segment (225бу to 270бу)
                    end
                end 
                else if (map_x >= 48 && map_y > 32) begin
                    if (map_x - 48 > map_y - 32) begin
                        oled_data = 16'b11111_111111_11111; // White segment (270бу to 315бу)
                    end
                    else begin
                         oled_data = 16'b11111_111111_10000; // Orange segment (315бу to 360бу)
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
//                            else begin
//                                oled_data <= 16'hEEEE;
//                            end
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
                                oled_data <= 16'b11111_111111_11111; // Eraser body (second and third lines)
                            end
                            else if (map_y == mouse_y + 3) begin
                                if (map_x == mouse_x - (map_y - mouse_y) / 3 || map_x == mouse_x - (map_y - mouse_y) / 3 + 3) begin
                                    oled_data <= 16'b11111_111111_11111; 
                                end
                                else begin
                                    oled_data <= 16'b11111_111111_11111; // White eraser tip (middle)
                                end
                            end
                            else if (map_y == mouse_y + 4) begin
                                oled_data <= 16'b11111_111111_11111; // Eraser base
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
                        oled_memory[memory_index] <= pen_color;
                    end
                    else begin //3*3 square erase
//                        oled_memory[memory_index - 1] <= erasor;
                        oled_memory[memory_index + count] <= erasor;
                        count <= count+1;

                    end
                    
                end
            end 
        end // not sw15 end
    end
    
endmodule