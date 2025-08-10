`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

// 
//////////////////////////////////////////////////////////////////////////////////


module compilation_module(
    input CLOCK, input btnC, btnD, btnU,
    input [15:0] sw,
    inout PS2Clk, PS2Data,
    output reg [15:0] led,
    output [6:0] seg,
    output [7:0] JC,
    input [7:0] JA, JB
);
  
    // Common signals for OLED
    wire frame_begin;
    wire sending_pixels;
    wire sample_pixel;
    wire [12:0] pixel_index;
    wire [15:0] oled_data;    //MAIN DRIVER
    
    // Keyboard and word handling signals
    wire [79:0] output_word;
    wire [3:0] word_length;
    wire word_submitted;
    wire [15:0] keyboard_data;
    
    // State definitions
    localparam STATE_DRAWER_INPUT = 2'b00;
    localparam STATE_DRAWER_CANVAS = 2'b01;
    localparam STATE_GUESSER_INPUT = 2'b10;
    localparam STATE_GUESSER_RESULT = 2'b11;
    
    // State and game storage (consolidated)
    reg [1:0] current_state = STATE_DRAWER_INPUT;
    reg [79:0] stored_word = 0;
    reg [3:0] stored_length = 0;
    reg drawer_submitted = 0;
    wire words_match=output_word == stored_word && word_length == stored_length
;
    
    // Animation and display control
    reg [19:0] animation_counter = 0;
    reg [3:0] message_offset = 0;
    reg direction = 0;
    reg [15:0] reg_oled_data;
    
    // Coordinate calculation
    wire [6:0] x;
    wire [5:0] y;
    assign x = pixel_index % 96;
    assign y = pixel_index / 96;
    
    // Mouse-related signals
    wire setx, sety, setmax_x, setmax_y;
    wire [11:0] xpos;
    wire [11:0] ypos;
    wire left, middle, right;
    wire RX = JA[0];
    wire TX = JB[0];
    wire [15:0] paint_data;
    wire [15:0] face_data;
   
       // Clock Dividers (Retained only necessary ones)
               wire clk6p25m;
           
               // Instantiate clock dividers
               flexi_clock slow_clk1 (
                   .CLOCK(CLOCK),
                   .m(7),      // Assuming 'sixteen' was 7 for clk6p25m
                   .clk(clk6p25m)
               );
   
       // OLED Display instantiation
       Oled_Display oled_display_inst (
           .clk(clk6p25m),
           .reset(0),
           .frame_begin(frame_begin),
           .sending_pixels(sending_pixels),
           .sample_pixel(sample_pixel),
           .pixel_index(pixel_index),
           .pixel_data(oled_data),
           .cs(JC[0]),
           .sdin(JC[1]),
           .sclk(JC[3]),
           .d_cn(JC[4]),
           .resn(JC[5]),
           .vccen(JC[6]),
           .pmoden(JC[7])
       );
   
       // Face drawing instance
     face_drawing face_inst (
           .x(x),
           .y(y),
           .offset_y(message_offset),
           .word_match(words_match), 
           .oled_data(face_data)
       );
   
       // Single keyboard module instance
      keyboard_draw_guess kbd_inst (
               .basys_clk(CLOCK),
               .mode(sw[1]),
               .xpos(xpos),           // Pass mouse signals from control_logic
               .ypos(ypos),
               .left(left),
               .pixel_index(pixel_index),
               .oled_data(keyboard_data),
               .output_word(output_word),
               .word_length(word_length),
               .word_submitted(word_submitted)
           );
       
   
       
       MouseCtl mouse(
                   .clk(CLOCK),
                   .left(left),
                   .middle(middle),
                   .right(right),
                   .setmax_x(8'd20),
                   .setmax_y(8'd20),
                   .xpos(xpos),
                   .ypos(ypos),
                   .ps2_clk(PS2Clk),
                   .ps2_data(PS2Data)
                   );
       
        my_paint paintpix( 
         .clk           (CLOCK),
          .sw             (sw),
         .mouse_l          (left),
         .mouse_r          (right),  
         .x          (xpos),
         .y          (ypos),
         .pixel_index      (pixel_index),
         .seg              (seg),
         .oled_data   (paint_data), //colour_choose
          .TX         (TX)
          );   

  
    
  
    // State transition logic
    always @(posedge CLOCK) begin
        case (current_state)
            STATE_DRAWER_INPUT: begin
                if (word_submitted) begin
                    stored_word <= output_word;
                    stored_length <= word_length;
                    drawer_submitted <= 1;
                    current_state <= STATE_DRAWER_CANVAS;
                end
            end
            
            STATE_DRAWER_CANVAS: begin
                if (sw[1]) begin  // Switch to guesser mode
                    current_state <= STATE_GUESSER_INPUT;
                end
            end
            
            STATE_GUESSER_INPUT: begin
                if (word_submitted) begin
                    current_state <= STATE_GUESSER_RESULT;
                end
            end
            
            STATE_GUESSER_RESULT: begin
                if (!sw[1]) begin  // Switch back to drawer mode
                    current_state <= STATE_DRAWER_INPUT;
                    drawer_submitted <= 0;  // Reset for new round
                    stored_word <= 0;
                    stored_length <= 0;
                end
            end
        endcase
        
        // Reset condition
        if (btnU || btnD) begin
            current_state <= STATE_DRAWER_INPUT;
            drawer_submitted <= 0;
            stored_word <= 0;
            stored_length <= 0;
        end
    end

    // Display control logic
    always @(posedge clk6p25m) begin
        if (sample_pixel) begin
            case (current_state)
                STATE_DRAWER_INPUT: begin
                    reg_oled_data <= keyboard_data;
                end
                
                STATE_DRAWER_CANVAS: begin
                    reg_oled_data <= paint_data;
                end
                
                STATE_GUESSER_INPUT: begin
                    reg_oled_data <= keyboard_data;
                end
                
                STATE_GUESSER_RESULT: begin
                    reg_oled_data <= face_data;
                end
            endcase
        end
    end

    // LED output logic
    always @(posedge CLOCK) begin
        led[0] <= (current_state == STATE_DRAWER_CANVAS);  // Drawer has submitted
        led[1] <= (current_state == STATE_GUESSER_RESULT); // Guesser has submitted
        led[2] <= (current_state == STATE_GUESSER_RESULT && output_word == stored_word);
        led[3] <= (current_state == STATE_GUESSER_RESULT && word_length == stored_length);
        led[7:5] <= stored_length;
        led[11:8] <= word_length;
        led[15] <= (current_state == STATE_GUESSER_RESULT && 
                   output_word == stored_word && 
                   word_length == stored_length);
    end

    assign oled_data = reg_oled_data;

endmodule

