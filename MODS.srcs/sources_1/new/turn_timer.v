
module turn_timer(
    input        clk,           // System clock
    input        btnC,          // Reset button
    input  sw15,           // Switches
    input  [3:0]  word_length,  // Add this input for word length

    output [3:0]  an,           // Anode signals for 7-segment display
    output [6:0]  seg ,   // Cathode signals for 7-segment display
    output [7:0] count,        
    output times_up
);

    // Wires and registers
    wire      reset = btnC;
    wire      enable = sw15;
   

    wire reset_pulse;
    wire enable_pulse;

    // Instantiate the pulse generator
    pulse_generator pulse_reset (
        .clk(clk),
        .btnC(btnC),
        .pulse(reset_pulse)
    );
    
    
    pulse_generator pulse_enable (
            .clk(clk),
            .btnC(enable),
            .pulse(enable_pulse)
        );
    
    

    // Instantiate the countdown module
    countdown down_counter (
        .CLOCK(clk),
        .reset(reset_pulse),
        .enable(enable),
        .count(count),
        .times_up(times_up)
    );


    // Instantiate the seven-segment display controller
    seven_seg_display_control disp_controller (
        .clk(clk),
        .displayed_number(count),
        .reset(reset_pulse),
        .sw(1'b0),
        .word_length(word_length), // Add word length input
        .an(an),
        .seg(seg)
    );

endmodule
