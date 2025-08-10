`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/11/02 14:08:34
// Design Name: 
// Module Name: uart_rx_84
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module uart_rx_84 
    #(parameter CLKS_PER_BIT = 300)
    (
        input          clk,
        input          rx_serial,
        output         rx_dv,
        output [83:0]  rx_data    
    );
      
  
    parameter IDLE         = 3'b000;
    parameter RX_START_BIT = 3'b001;
    parameter RX_DATA_BITS = 3'b010;
    parameter RX_STOP_BIT  = 3'b011;
    parameter CLEANUP      = 3'b100;
     
    reg           rx_data_r    = 1'b1;
    reg           rx_data_s    = 1'b1;
     
    reg [15:0]    clk_count    = 0;
    reg [6:0]     bit_index    = 0;    
    reg [83:0]    rx_data_reg  = 0;    
    reg           rx_dv_reg    = 0;
    reg [2:0]     state        = 0;
     
    // Double-register the incoming data
    always @(posedge clk)
    begin
        rx_data_r <= rx_serial;
        rx_data_s <= rx_data_r;
    end
     
    // RX State Machine
    always @(posedge clk)
    begin
        case (state)
            IDLE :
            begin
                rx_dv_reg    <= 1'b0;
                clk_count    <= 0;
                bit_index    <= 0;
                 
                if (rx_data_s == 1'b0)  // Start bit detected
                    state <= RX_START_BIT;
                else
                    state <= IDLE;
            end
           
            RX_START_BIT :
            begin
                // Wait for half of CLKS_PER_BIT to sample in the middle
                if (clk_count == (CLKS_PER_BIT - 1) / 2)
                begin
                    if (rx_data_s == 1'b0)
                    begin
                        clk_count <= 0;
                        state     <= RX_DATA_BITS;
                    end
                    else
                        state <= IDLE;
                end
                else
                begin
                    clk_count <= clk_count + 1;
                    state     <= RX_START_BIT;
                end
            end
           
            RX_DATA_BITS :
            begin
                if (clk_count < CLKS_PER_BIT - 1)
                begin
                    clk_count <= clk_count + 1;
                    state     <= RX_DATA_BITS;
                end
                else
                begin
                    clk_count                 <= 0;
                    rx_data_reg[bit_index]    <= rx_data_s;
                     
                    if (bit_index < 83)  // 84 data bits (0 to 83)
                    begin
                        bit_index <= bit_index + 1;
                        state     <= RX_DATA_BITS;
                    end
                    else
                    begin
                        bit_index <= 0;
                        state     <= RX_STOP_BIT;
                    end
                end
            end
         
            RX_STOP_BIT :
            begin
                // Wait for the stop bit
                if (clk_count < CLKS_PER_BIT - 1)
                begin
                    clk_count <= clk_count + 1;
                    state     <= RX_STOP_BIT;
                end
                else
                begin
                    rx_dv_reg    <= 1'b1;
                    clk_count    <= 0;
                    state        <= CLEANUP;
                end
            end
         
            CLEANUP :
            begin
                state     <= IDLE;
                rx_dv_reg <= 1'b0;
            end
             
            default :
                state <= IDLE;
        endcase
    end   
     
    assign rx_dv   = rx_dv_reg;
    assign rx_data = rx_data_reg;
     
endmodule
