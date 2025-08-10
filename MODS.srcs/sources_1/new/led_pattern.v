module led_pattern(
    input wire CLOCK,
    input wire [3:0] current_state,
    input wire words_match,
    input wire [1:0] guess_counter,
    input wire timer_start,
    output reg [15:0] led_pattern
);

    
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


    reg [24:0] pattern_counter = 0;
    reg [3:0] shift_position = 0;
    reg direction = 0; // 0 for right, 1 for left

   
    reg [15:0] initialize_pattern = 16'b1010_1010_1010_1010;
    reg [15:0] active_pattern = 16'b0000_0000_0000_0000;

    always @(posedge CLOCK) begin
        pattern_counter <= pattern_counter + 1;
        
                    
                    if (pattern_counter == 0) begin
                        case (current_state)
                            STATE_INITIALISE: begin
                                
                                initialize_pattern <= ~initialize_pattern;
                                led_pattern <= initialize_pattern;
                            end

                STATE_INTRODUCE, STATE_MENU: begin
              
                if (shift_position == 0) direction <= 0;
                if (shift_position == 15) direction <= 1;
                
                if (direction == 0)
                    shift_position <= shift_position + 1;
                else
            shift_position <= shift_position - 1;
            
        led_pattern <= (16'b1 << shift_position);
        end

       STATE_DRAWER_CANVAS, STATE_STREAM: begin
            
                active_pattern <= active_pattern + 1;
                led_pattern <= active_pattern;
            end

           STATE_DRAWER_INPUT, STATE_GUESSER_INPUT  : begin
                if (timer_start) begin
                    
                            led_pattern <= 16'b1000_0000_0000_0001 | 
                                         16'b0100_0000_0000_0010 |
                                         16'b0010_0000_0000_0100 |
                                         16'b0001_0000_0000_1000;
                            if (pattern_counter[23]) begin
                                led_pattern <= 16'b0000_1111_1111_0000;
                        end
                    end else begin
                        led_pattern <= 16'b0;
                    end
                end

        STATE_GUESSER_RESULT, STATE_DRAWER_RESULT: begin
            if (words_match) begin
            
                case (pattern_counter[23:22])
                            2'b00: led_pattern <= 16'b0000_0000_0000_0000;
                            2'b01: led_pattern <= 16'b0000_1111_1111_0000;
                            2'b10: led_pattern <= 16'b1111_0000_0000_1111;
                            2'b11: led_pattern <= 16'b1111_1111_1111_1111;
                        endcase
                    end else begin
                        
                        case (guess_counter)
                            2'b00: led_pattern <= 16'b1111_0000_0000_0000;
                                    2'b01: led_pattern <= 16'b1111_1111_0000_0000;
                            2'b10: led_pattern <= 16'b1111_1111_1111_0000;
                            2'b11: led_pattern <= 16'b1111_1111_1111_1111;
                        endcase
                    end
                end

                STATE_SCORE: begin
                   
                    case (pattern_counter[23:22])
                        2'b00: led_pattern <= 16'b1010_1010_1010_1010;
                        2'b01: led_pattern <= 16'b0101_0101_0101_0101;
                        2'b10: led_pattern <= 16'b1100_1100_1100_1100;
                        2'b11: led_pattern <= 16'b0011_0011_0011_0011;
                    endcase
                end

                default: begin
                    led_pattern <= 16'b0;
                end
            endcase
        end
    end

endmodule
