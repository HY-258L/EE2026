
`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////



module  integration_module(
    input CLOCK, input btnC, btnD, btnU,
    input [15:0] sw,
    inout PS2Clk, PS2Data,
    output [15:0] led,
    output [6:0] seg,
    output [3:0] an,
    output [7:0] JC, JX,
    input [7:0] JA, JB
);
     // Common signals for OLED
  wire frame_begin;
  wire sending_pixels;
  wire sample_pixel;
  wire [12:0] pixel_index;
  wire [15:0] oled_data;    
  
  // keyboard and word handling signals
  wire [83:0] output_word;
  wire [3:0] word_length;
  wire word_submitted;
  wire [15:0] keyboard_data;
  
  // State definitions
  localparam STATE_INITIALISE = 4'b0000;
  localparam STATE_INTRODUCE = 4'b0001;
  localparam STATE_MENU = 4'b0010;
  localparam STATE_DRAWER_INPUT = 4'b0011;
  localparam STATE_DRAWER_CANVAS = 4'b0100;
  localparam STATE_GUESSER_INPUT = 4'b0101;
  localparam STATE_GUESSER_RESULT = 4'b0110;
  localparam STATE_STREAM = 4'b0111; 
  localparam STATE_DRAWER_RESULT = 4'b1000;
  localparam STATE_SCORE = 4'b1001;
  
  // state and game storage 
  reg [3:0] current_state = STATE_INITIALISE;
  reg [83:0] drawer_word = 0;
  reg [3:0] drawer_length = 0;
  wire [83:0] received_word;
  reg [83:0] comparison_word = 0;  // word to compare against
  wire [3:0] guesser_length = comparison_word [83:80];
  reg [3:0] reg_word_length = 0;//input to counter, will take 2 different values from 2 different states 
 
 
  
  // animation and display control
  reg [19:0] animation_counter = 0;
  reg [3:0] message_offset = 0;
  reg direction = 0;
  reg [15:0] reg_oled_data = 0;
  
  // coordinate calculation
  wire [6:0] x;
  wire [5:0] y;
  assign x = pixel_index % 96;
  assign y = pixel_index / 96;
  
  // mouse-related signals
  wire setx, sety, setmax_x, setmax_y;
  wire [11:0] xpos;
  wire [11:0] ypos;
  wire left, middle, right;
  
  wire [15:0] paint_data;
  wire [15:0] face_data;
  wire [15:0] stream_data; 
  wire [15:0]face_data_drawer;
 
    
    // UART signals for word transfer
    wire word_tx_done;
    wire word_tx_active;
    reg word_tx_dv = 0;  
   
    wire word_rx_dv;     
    
   
    
   
    
    wire RX = JA[0];
    wire TX;  
    assign JX[0] = TX;
    
    //FOR ONE BiT SIGNALS
    wire RX_guesser = JA[1];
    reg TX_drawer = 0;
    assign JX[1] = TX_drawer;
    
    wire RX_oled = JA[2];
    wire TX_oled;
    assign JX[2] = TX_oled;
    
        
    //FOR face switch SIGNALS
    wire RX_face = JA[3];
    reg TX_face = 0;
    assign JX[3] = TX_face;
    
    wire RX_happy = JA[4];
    reg TX_happy = 0;
    assign JX[4] = TX_happy;
    
    // Word comparison logic  - BOTH BOARDS
    wire words_match;
    assign words_match = (RX_guesser) ? 
                      (output_word == comparison_word) :      //output word on this line is from the guesser keyboard, comparison word is from the rx
                      (output_word == drawer_word);             // output_word is from drawer keyboard ,and will always equal stored word on drawer
    
    
    // Clock Dividers 
   wire clk6p25m;
   reg [2:0] total_score = 0;
    //`\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\ 
    wire clk1hz;
      
      flexi_clock hertz_clk (
             .CLOCK(CLOCK),
             .m(9999_9999), 
             .clk(clk1hz)
         );    

             reg loop_game = 0;
             reg [1:0] guess_counter = 0;
             reg isolate_keyboard = 0;
             reg ready_for_loop = 0;
             reg [1:0] loop_count = 0;
             reg [31:0] internal_count = 1;
             always @ (posedge CLOCK) begin
                if (ready_for_loop) begin
                    internal_count <= (internal_count==9999_9999) ? 0: internal_count+1;
                    if (loop_count == 3) begin
                       loop_game <= 1;
                       loop_count <= 0;
                    end
                    else if (internal_count == 0) begin
                        loop_count <= loop_count + 1;
                        
                    end
                end
                else begin
                   loop_game <=0;
                end
                
             end
    //`\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
    
    wire [15:0] score_data;
   // instantiate clock dividers
   flexi_clock slow_clk1 (
       .CLOCK(CLOCK),
       .m(7),      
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
           
wire gamestart, drawstart, intro_end;
wire [15:0] pixeldata_S, pixeldata_D, intro_data;
reg wait_for_release = 0;

           mainmenu m1(.clk(CLOCK),
                       .lmb(left),
                       .gamestart(gamestart),
                       .xpos(xpos),
                       .ypos(ypos),
                       .pixel_index(pixel_index),
                       .oled_data(pixeldata_S),
                       .btnC(btnU));
                                                  
      intro_page m2(.clk(CLOCK),
                            .gamestart(gamestart),
                            .intro_end(intro_end),
                            .lmb(left),
                            .pixel_index(pixel_index),
                            .xpos(xpos),
                            .ypos(ypos),
                            .oled_data(intro_data),
                             .btnC(btnU));
                   
          clicktodrawmenu m3(.clk(CLOCK),
                               .intro_end(intro_end),
                               .drawstart(drawstart),
                               .lmb(left),
                               .pixel_index(pixel_index),
                               .xpos(xpos),
                               .ypos(ypos),
                               .oled_data(pixeldata_D),
                                .btnC(btnU));

        score sd(
    .clk             (CLOCK),
    .correct_no      (total_score),
    .pixel_index     (pixel_index),
    .oled_data       (score_data)
);
           // WE HAD TO SEND WORDS MATCHED FROM THE GUESSER TO THE DRAWER< store in reg_words_match, and then use the wire WORDS_MATCH_DRAWER to display
           // correct FACE on the drawer
           reg reg_words_match = 0; 
           wire words_match_drawer = reg_words_match;
           
           reg word_received = 0;
           reg word_submitted_catcher = 0;
           reg p_rst = 1;
          
          face_drawing face_guesser (
               .clk(clk6p25m),          
               .x(x),
               .y(y),
               .word_match(words_match), 
               .oled_data(face_data)
           );
           
           face_drawing face_drawer (
               .clk(clk6p25m),         
               .x(x),
               .y(y),
               .word_match(words_match_drawer), 
               .oled_data(face_data_drawer)
           );
           
            reg timer_start = 0;
            led_pattern(
          .CLOCK              (CLOCK),
          .current_state      (current_state),
          .words_match        (words_match),
          .guess_counter      (guess_counter),
          .timer_start        (timer_start),
          .led_pattern        (led)
           );
       
           // single keyboard module instance
          keyboard_draw_guess kbd_inst (
                   .basys_clk(CLOCK),
                   .mode(RX_guesser),
                   .xpos(xpos),           
                   .ypos(ypos),
                   .left(left),
                   .pixel_index(pixel_index),
                   .oled_data(keyboard_data),
                   .output_word(output_word),
                   .word_length(word_length),
                   .word_submitted(word_submitted),    //WORD SUBMITTED IS A PULSE
   //`\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\   
                   .isolate_keyboard(isolate_keyboard)
                   );
   //`\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\   

        
        wire times_up;
        reg timer_reset = 0;
           turn_timer cd (
        .       clk               (CLOCK),
        .  btnC                   (timer_reset),
        .      sw15               (timer_start),
        .   word_length           (reg_word_length),
        .   an                    (an),
        .   seg                   (seg),
        .  count                  (),
        . times_up (times_up)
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
           
            my_paint1 paintpix( 
             .clk           (CLOCK),
              .sw             (sw),
             .mouse_l          (left),
             .mouse_r          (right),  
             .x          (xpos),
             .y          (ypos),
             .pixel_index      (pixel_index),
             .seg              (seg),
             .oled_data   (paint_data), //colour_choose
              .TX         (TX_oled),
              .rst (p_rst)
              );   

    
    
    
    uart_tx_84 #(
            .CLKS_PER_BIT(400)  
        ) uart_tx84 (
        .clk(CLOCK),
        .tx_dv(word_tx_dv),
        .tx_data(drawer_word),
        .tx_active(word_tx_active),
        .tx_serial(TX),
        .tx_done(word_tx_done)
    );

   
    
    uart_rx_84  #(
           .CLKS_PER_BIT(400)  
       )  uart_rx84 (
        .clk(CLOCK),
        .rx_serial(RX),
        .rx_dv(word_rx_dv),
        .rx_data(received_word)
    );

    
    
    my_paint_receiver paint_receiver (.clk(CLOCK), .RX(RX_oled),  .pixel_index(pixel_index), .oled_data_out(stream_data)); 
    
       //`\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\   //`\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
       
       reg is_drawer = 0;
       reg is_guesser = 0;
       reg [2:0] round_counter = 0;
       
       wire switch_to_drawer = sw[8];
       wire switch_to_guesser = sw[7];
    //`\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\   //`\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
    
 
        always @(posedge CLOCK) begin
                 case (current_state)
                 
                       STATE_INITIALISE: begin
                       TX_drawer <= 0;  // Reset signal
                       isolate_keyboard <= 0;
                       timer_reset<=0;
                           if (gamestart) begin 
                               current_state <= STATE_INTRODUCE;
                           end 
                       end
                       
                       STATE_INTRODUCE: begin
                            if (intro_end) begin
                                current_state <= STATE_MENU;
                            end
                       end
                       
                       STATE_MENU: begin
                           if (drawstart) begin 
                               current_state <= STATE_DRAWER_INPUT;
                               TX_drawer <= 1;  // signal to other board to become guesser
                           end else if (RX_guesser) begin
                               current_state <= STATE_STREAM;
                           end
                       end
                       
                    STATE_DRAWER_INPUT: begin
                        TX_drawer <= 1;
                        ready_for_loop <= 0;
                        
                        word_tx_dv <= 0;  // reset transmission flag
                        p_rst <= 1;
       //`\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\   //`\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
                        isolate_keyboard <= 1;
       //`\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\   //`\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
                           
                        if (word_submitted) begin
                            timer_start <= 1;
                            drawer_word <= output_word;
                            drawer_length <= word_length;
                            
                            word_tx_dv <= 1;  // Trigger word transmission
                            current_state <= STATE_DRAWER_CANVAS;
                        end
                    end
                    
                    STATE_DRAWER_CANVAS: begin
                        is_drawer <= 1;
                        ready_for_loop <= 0;                        //technically unncessary 
                        isolate_keyboard <= 0;
                        reg_word_length <= drawer_length;
                        p_rst <= 0;
                        TX_drawer <= 1;
                        word_tx_dv <= 0;  // Reset after transmission started
                        
                        if (times_up) begin
                            current_state <= STATE_SCORE;
                        end
                        else if (RX_guesser) begin
                            current_state <= STATE_DRAWER_RESULT;
                        end
                    end
                    
                   STATE_GUESSER_INPUT: begin
                          TX_drawer <= 0;
                          isolate_keyboard <= 1;
                          if (word_received) begin
                              comparison_word <= received_word;  // Store received word for comparison
                          end
                          
                        if (times_up) begin
                            current_state <= STATE_SCORE;
                        end 
//                          end else if (word_submitted_catcher) begin
      //                  `\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\`\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\      
                     
                                  else if (words_match || guess_counter == 3) begin
                                      current_state <= STATE_GUESSER_RESULT;
                                      TX_drawer <= 1;                           //THIS MAKES THE DRAWER CAMVAS GO TO DRAWER RESULT
                                  end
                                   if (word_submitted && !words_match) begin
                                      guess_counter <=  guess_counter + 1;
                                  end
      //                  `\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\`\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\      
                         
                  end
                                  

                
                     STATE_GUESSER_RESULT: begin
                        timer_start <= 0;
                        TX_drawer <= 1;
                        TX_face <= words_match;  
                        TX_happy <= words_match; 
                        ready_for_loop <= 1;
                        guess_counter <= 0;
//                        total_score <= total_score + words_match;
                        
                        if (times_up) begin
                            current_state <= STATE_SCORE;
                        end
                        else if (loop_game) begin
                            TX_drawer <= 1;
                            if (words_match || RX_happy) begin
                                total_score <= total_score + 1;
                                
                            end
                            
                            word_tx_dv <= 0;
                            p_rst <= 1;
                            isolate_keyboard <= 0;
                            current_state <= STATE_DRAWER_INPUT;

                            
                            drawer_word <= 0;
                            drawer_length <= 0;

                        end
    //                    `\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\`\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
                   end
                   
                   
                   STATE_STREAM: begin
                        is_guesser <= 1;
                        ready_for_loop <= 0;
//                        loop_game <= 0;
                        if (word_received) begin
                            reg_word_length <= guesser_length;
                            timer_start <= 1;
                            comparison_word <= received_word;  // Store received word for comparison
                        end
                                                
                        if (times_up) begin
                            current_state <= STATE_SCORE;
                        end
                        else if (btnC && word_received) begin // ||timea_up
                            current_state <= STATE_GUESSER_INPUT;
                        end 
                        
                        
                   end
                   
                   STATE_DRAWER_RESULT: begin
                        timer_start <= 0;
                        reg_words_match <= RX_face;
                        ready_for_loop <= 1;
                        guess_counter <= 0;
                        TX_happy <= RX_face;
    //                    `\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\`\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
                     if (times_up) begin
                         current_state <= STATE_SCORE;
                     end
                     else if (loop_game) begin
                        TX_drawer <= 0;
                        
                        current_state <= STATE_STREAM;
                        
                        if (RX_face || RX_happy) begin
                            total_score <= total_score + 1;
                            
                        end
                        comparison_word <= 0;    //what about received word
                        reg_word_length <= 0;
                     end
                end         
                
                STATE_SCORE: begin
                drawer_word <= 0;
                drawer_length <= 0;
                comparison_word <= 0;
                reg_word_length <= 0;
                
                guess_counter <= 0;
                isolate_keyboard <= 0;
                ready_for_loop <= 0;
                timer_start <= 0;
                p_rst <= 0;
                reg_words_match <= 0;
                timer_reset<=1;
//                        word_received <= 0;
//                        word_submitted_catcher <= 0;
                TX_drawer <= 0;
                TX_face <= 0;
                    if (btnU) begin
                    total_score <= 0;
                        current_state <= STATE_INITIALISE;
                   end
                end
                
            endcase
  
        end

    
    // display control logic -- removed using the 6.25 clock and if(samplePixel) 
        always @(posedge CLOCK) begin

                case (current_state)
                    STATE_INITIALISE: begin
                    reg_oled_data <= pixeldata_S;
                end
                
                STATE_INTRODUCE: begin
                    reg_oled_data <= intro_data;
                end
                
                STATE_MENU: begin
                    reg_oled_data <= pixeldata_D;
                end
                    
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
                    
                    STATE_STREAM: begin
                        reg_oled_data <= stream_data;
                    end
                    
                    STATE_DRAWER_RESULT: begin
                        reg_oled_data <= face_data_drawer;
                    end
                    
                    STATE_SCORE: begin
                        reg_oled_data <= score_data;
                    end
                endcase
        
        end
    
    
    
    
    always @(posedge CLOCK) begin
        if (word_rx_dv) begin
            word_received <= 1;
        end else if (current_state == STATE_GUESSER_RESULT || current_state == STATE_DRAWER_RESULT
         || current_state == STATE_INITIALISE || current_state == STATE_SCORE) begin
            word_received <= 0;
        end
            
        if (word_submitted) begin
            word_submitted_catcher <= 1;
        end
    end
    
     assign oled_data = reg_oled_data;

endmodule
