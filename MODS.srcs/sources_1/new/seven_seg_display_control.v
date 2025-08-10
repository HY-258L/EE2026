
module seven_seg_display_control (
    input        clk,                    // 100 MHz clock
    input  [15:0] displayed_number,      // countdown value
    input        reset,
    input  [15:0] sw,
    input  [3:0]  word_length,           // word length to display
    output reg [3:0] an,                 // anode control
    output reg [6:0] seg                  // segment control
);
    reg  [19:0] refresh_counter;          // 20-bit counter for creating refresh rate
    wire [1:0]  LED_activating_counter;
    reg  [3:0]  LED_BCD;

    // Divide displayed_number into separate digits for timer
    wire [3:0] tens, ones;
    assign tens  = displayed_number / 10;
    assign ones  = displayed_number % 10;

    // Refresh counter for display multiplexing
    always @(posedge clk or posedge reset) begin
        if (reset)
            refresh_counter <= 20'd0;
        else
            refresh_counter <= refresh_counter + 1;
    end

    assign LED_activating_counter = refresh_counter[19:18];

    // Anode control and digit selection
    always @(*) begin
        case (LED_activating_counter)
            2'b00: begin
                an      = 4'b1110;       // Activate rightmost digit
                LED_BCD = ones;          // Display ones digit of timer
            end
            2'b01: begin
                an      = 4'b1101;       // Activate second rightmost digit
                LED_BCD = tens;          // Display tens digit of timer
            end
            2'b10: begin
                an      = 4'b1011;       // Activate second leftmost digit
                LED_BCD = 4'hF;          // Turn off - not used
            end
            2'b11: begin
                an      = 4'b0111;       // Activate leftmost digit
                LED_BCD = word_length;    // Display word length
            end
            default: begin
                an      = 4'b1111;       // All digits off (optional)
                LED_BCD = 4'hF;          // Default to blank
            end
        endcase
    end

    // Segment pattern logic
    always @(*) begin
        case (LED_BCD)
            4'h0: seg = 7'b1000000; // "0"
            4'h1: seg = 7'b1111001; // "1"
            4'h2: seg = 7'b0100100; // "2"
            4'h3: seg = 7'b0110000; // "3"
            4'h4: seg = 7'b0011001; // "4"
            4'h5: seg = 7'b0010010; // "5"
            4'h6: seg = 7'b0000010; // "6"
            4'h7: seg = 7'b1111000; // "7"
            4'h8: seg = 7'b0000000; // "8"
            4'h9: seg = 7'b0010000; // "9"
            4'hF: seg = 7'b1111111; // blank
            default: seg = 7'b1111111; // blank
        endcase
    end    
endmodule