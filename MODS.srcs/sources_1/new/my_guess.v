`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// display the received oled data 
// 
//////////////////////////////////////////////////////////////////////////////////

module my_guess(
    input clk,
    input left,
    input rx_dv,          // Data Valid signal from UART receiver
    input [15:0] rx_data, 
    input [12:0] pixel_index, memory_index,
    output reg [15:0] oled_data
   
    );
    
    reg [15:0] oled_memory [0:6143];
    reg [15:0] cur_rx_data;
    // Initialize the memory to black on startup
    integer i;
    initial begin
        for (i = 0; i < 96*64; i = i + 1) begin
            oled_memory[i] <= 16'b00000_000000_00000;   // Initialize all pixels to black
        end
    end
    
    
    reg [15:0] current_rx_data;
    reg [12:0] current_memory_index;
    always @(posedge clk) begin
        if (rx_dv) begin
            current_rx_data <= rx_data;
            current_memory_index <= memory_index;
            oled_memory[memory_index] <= rx_data;
        end
        oled_data <= oled_memory[pixel_index];
    end
//    always @ (posedge clk) begin
    
        
////        if (rx_dv) begin
//        oled_memory[memory_index] <= cur_rx_data;
        
////        end
        
//        oled_data <= oled_memory[pixel_index];
        
//    end
endmodule


//Behavior when error of not clicking but still drawing:
//oled_memory is updated on every clock cycle, regardless of whether new data is received.
//memory_index is changing (as it's connected directly to my_paint), and rx_data retains its last value when rx_dv is low.

//always @ (posedge clk) begin

    //        oled_memory[memory_index] <= rx_data;
        

    //        oled_data <= oled_memory[pixel_index];
//end
