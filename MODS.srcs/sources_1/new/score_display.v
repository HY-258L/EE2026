module score_display (
    input clk,
    input [6:0] x,         // Current X position (0-95)
    input [5:0] y,         // Current Y position (0-63)
    input [7:0] score,     // Number of correct answers (0-99)
    output reg [15:0] oled_data // Output pixel color
);

    // Parameters for digit display
    localparam SCORE_START_X = 40;    // Center position for score
    localparam SCORE_START_Y = 40;    // Position below the face
    localparam DIGIT_WIDTH = 5;       // Width of each digit
    localparam DIGIT_HEIGHT = 5;      // Height of each digit
    
    // Digit patterns (5x5 for each digit 0-9)
    reg [24:0] digits [0:9];  // 25 bits for 5x5 display
    
    // Variables for digit rendering
    reg [6:0] normalized_x;
    reg [5:0] normalized_y;
    reg [3:0] first_digit;    // First digit of score (tens)
    reg [3:0] second_digit;   // Second digit of score (ones)
    reg render_within_range;
    reg [24:0] current_digit_pattern;
    
    // Color definitions
    parameter WHITE = 16'hFFFF;
    parameter BLACK = 16'h0000;
    
    // Initialize digit patterns
    initial begin
        // Pattern for digit 0
        digits[0] = 25'b0111000100010001000111;  // 01110
                                                 // 10001
                                                 // 10001
                                                 // 10001
                                                 // 01110

        // Pattern for digit 1
        digits[1] = 25'b0010001100001000010111;  // 00100
                                                 // 01100
                                                 // 00100
                                                 // 00100
                                                 // 01110

        // Pattern for digit 2
        digits[2] = 25'b0111000010011010001111;  // 01110
                                                 // 00010
                                                 // 01110
                                                 // 10000
                                                 // 11110

        // Pattern for digit 3
        digits[3] = 25'b0111000010011000011110;  // 01110
                                                 // 00010
                                                 // 01110
                                                 // 00010
                                                 // 01110

        // Pattern for digit 4
        digits[4] = 25'b1000110011001111000100;  // 10001
                                                 // 10001
                                                 // 11110
                                                 // 00010
                                                 // 00010

        // Pattern for digit 5
        digits[5] = 25'b1111100001111000011110;  // 11110
                                                 // 10000
                                                 // 11110
                                                 // 00010
                                                 // 11110

        // Pattern for digit 6
        digits[6] = 25'b0111010000111110011110;  // 01110
                                                 // 10000
                                                 // 11110
                                                 // 10010
                                                 // 01110

        // Pattern for digit 7
        digits[7] = 25'b1111000010001000100010;  // 11110
                                                 // 00010
                                                 // 00100
                                                 // 01000
                                                 // 10000

        // Pattern for digit 8
        digits[8] = 25'b0111010010011010010111;  // 01110
                                                 // 10010
                                                 // 01110
                                                 // 10010
                                                 // 01110

        // Pattern for digit 9
        digits[9] = 25'b0111010010011100010111;  // 01110
                                                 // 10010
                                                 // 01110
                                                 // 00010
                                                 // 01110
    end
    
    // Convert score to individual digits
    always @(*) begin
        first_digit = score / 10;     // Get tens digit
        second_digit = score % 10;    // Get ones digit
        
        // Default background (transparent)
        oled_data = 16'h0000;  // Black/transparent
        
        // Check if current pixel is within score display area
        normalized_x = x - SCORE_START_X;
        normalized_y = y - SCORE_START_Y;
        
        // Add "SCORE:" text above the number
        if (y == SCORE_START_Y - 7 && x >= SCORE_START_X - 15 && x <= SCORE_START_X + 15) begin
            case (x - (SCORE_START_X - 15))
                0,1,2,3,4: oled_data = WHITE;  // Draw "SCORE:"
            endcase
        end
        
        // Render the score digits
        if (y >= SCORE_START_Y && y < SCORE_START_Y + DIGIT_HEIGHT) begin
            // First digit (tens)
            if (x >= SCORE_START_X && x < SCORE_START_X + DIGIT_WIDTH) begin
                if (first_digit > 0) begin  // Only show if not zero
                    current_digit_pattern = digits[first_digit];
                    if (current_digit_pattern[24 - (normalized_y * 5 + normalized_x)]) begin
                        oled_data = WHITE;
                    end
                end
            end
            
            // Second digit (ones)
            if (x >= SCORE_START_X + DIGIT_WIDTH + 1 && x < SCORE_START_X + (2 * DIGIT_WIDTH) + 1) begin
                normalized_x = x - (SCORE_START_X + DIGIT_WIDTH + 1);
                current_digit_pattern = digits[second_digit];
                if (current_digit_pattern[24 - (normalized_y * 5 + normalized_x)]) begin
                    oled_data = WHITE;
                end
            end
        end
    end

endmodule