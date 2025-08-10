`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

// modified for 32 bits 
//////////////////////////////////////////////////////////////////////////////////

module my_paint_receiver(
    input clk,                    
    input RX,                
    input [12:0] pixel_index ,
    output reg [15:0] oled_data_out  
    );

   
    parameter N_WORDS = 6144;     

   
    reg [15:0] oled_memory [0:6143]; 
    reg [15:0] received_index = 0;
    reg [15:0] received_color = 0; 

       
    wire rx_dv;
    wire [31:0] rx_data; 
    
   
    
    
    uart_rx_32 #(
            .CLKS_PER_BIT(868)  
        ) uart_rx_1 (
        .clk(clk),
        .rx_serial(RX),
        .rx_dv(rx_dv),
        .rx_data(rx_data)
    );


    
    always @(posedge clk) begin
        if (rx_dv) begin
            received_index = rx_data[31:16];
            received_color = rx_data[15:0];
            if (received_index < 6144) begin
                oled_memory[received_index] <= received_color;
            end
        end
    end


    
    always @(posedge clk) begin
        oled_data_out <= oled_memory[pixel_index];
    end

endmodule
