`timescale 1ns / 1ps
////////////////////
// WORKS FOR 8 LEDS  (7-0) reception
// CORRECT DONT CHANGE
//////////////////////////////////////////////////////////////////////////////////
module top_module (
    input CLOCK,
    input [7:0] sw,    // Changed to 8 bits
    input btnC,
    inout   PS2Clk, PS2Data,
    output [10:0] led,  // Keep 11 bits for extra indicators
    output [7:0] JC,
    output [7:0] JB,
    input [7:0] JA
    );
    
    wire CLK100MHZ = CLOCK;
    wire RX = JA[0];
    wire TX = JB[0];
    wire btn = btnC;
    
    // Debounce the button
    wire send_pulse;
    debounce db0 (
        .clk(CLK100MHZ),
        .pb_in(btn),
        .pb_out(send_pulse)
    );

    // UART TX Signals
    wire tx_active;
    wire tx_done;
    wire [7:0] tx_data;  // Changed to 8 bits
    
    // UART RX Signals
    wire rx_dv;
    wire [7:0] rx_data;  // Changed to 8 bits

    // Assign the data to send from switches
    assign tx_data = sw;  // Use switches to input the 8-bit data
    
    // Instantiate UART Transmitter
    uart_tx #(
        .CLKS_PER_BIT(868) // Adjust for your clock and baud rate
    ) uut_tx (
        .i_Clock(CLK100MHZ),
        .i_Tx_DV(btnC),           //if using send_pulse, then the Transmit starts high, and reverse situation occurs
        .i_Tx_Data(tx_data),
        .o_Tx_Active(tx_active),
        .o_Tx_Serial(TX),
        .o_Tx_Done(tx_done)
    );

    // Instantiate UART Receiver
    uart_rx #(
        .CLKS_PER_BIT(868) // Adjust for your clock and baud rate
    ) uut_rx (
        .i_Clock(CLK100MHZ),
        .i_Rx_Serial(RX),
        .o_Rx_DV(rx_dv),
        .o_Rx_Data(rx_data)
    );

    // Display received data on LEDs
    assign led[7:0] = rx_data;  // Display 8-bit received data
    assign led[8] = tx_active;  // Display TX active status
    assign led[9] = tx_done;    // Display TX done status
    assign led[10] = 1'b0;      // Unused, set to 0
    
endmodule

