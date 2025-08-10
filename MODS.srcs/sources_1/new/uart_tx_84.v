`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/11/02 14:08:47
// Design Name: 
// Module Name: uart_tx_84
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

module uart_tx_84 
    #(parameter CLKS_PER_BIT = 300)   
    (
        input          clk,
        input          tx_dv,
        input  [83:0]  tx_data,     
        output         tx_active,
        output reg     tx_serial,
        output         tx_done
    );
  
    
    parameter IDLE         = 3'b000;
    parameter TX_START_BIT = 3'b001;
    parameter TX_DATA_BITS = 3'b010;
    parameter TX_STOP_BIT  = 3'b011;
    parameter CLEANUP      = 3'b100;
     
    reg [2:0]    state        = 0;
    reg [15:0]   clk_count    = 0;    
    reg [6:0]    bit_index    = 0;    
    reg [83:0]   tx_data_reg  = 0;    
    reg          tx_done_reg  = 0;
    reg          tx_active_reg = 0;
       
    always @(posedge clk)
    begin
        case (state)
            IDLE :
            begin
                tx_serial     <= 1'b1;     
                tx_done_reg   <= 1'b0;
                clk_count     <= 0;
                bit_index     <= 0;
                 
                if (tx_dv == 1'b1)
                begin
                    tx_active_reg <= 1'b1;
                    tx_data_reg   <= tx_data; 
                    state         <= TX_START_BIT;
                end
                else
                    state <= IDLE;
            end
           
            TX_START_BIT :
            begin
                tx_serial <= 1'b0;  // Start bit
                 
                if (clk_count < CLKS_PER_BIT - 1)
                begin
                    clk_count <= clk_count + 1;
                    state     <= TX_START_BIT;
                end
                else
                begin
                    clk_count <= 0;
                    state     <= TX_DATA_BITS;
                end
            end
           
            TX_DATA_BITS :
            begin
                tx_serial <= tx_data_reg[bit_index];
                 
                if (clk_count < CLKS_PER_BIT - 1)
                begin
                    clk_count <= clk_count + 1;
                    state     <= TX_DATA_BITS;
                end
                else
                begin
                    clk_count <= 0;
                    if (bit_index < 83)  // 84 data bits (0 to 83)
                    begin
                        bit_index <= bit_index + 1;
                        state     <= TX_DATA_BITS;
                    end
                    else
                    begin
                        bit_index <= 0;
                        state     <= TX_STOP_BIT;
                    end
                end
            end
           
            TX_STOP_BIT :
            begin
                tx_serial <= 1'b1;  // Stop bit
                 
                if (clk_count < CLKS_PER_BIT - 1)
                begin
                    clk_count <= clk_count + 1;
                    state     <= TX_STOP_BIT;
                end
                else
                begin
                    tx_done_reg   <= 1'b1;
                    clk_count     <= 0;
                    state         <= CLEANUP;
                    tx_active_reg <= 1'b0;
                end
            end
           
            CLEANUP :
            begin
                tx_done_reg <= 1'b1;
                state       <= IDLE;
            end
           
            default :
                state <= IDLE;
        endcase
    end
 
    assign tx_active = tx_active_reg;
    assign tx_done   = tx_done_reg;

endmodule

