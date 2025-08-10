`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// FOR TESTING 16 bit led switch transmision
// WORKS __ 16 leds light up when transmitted with pb CENTER

//////////////////////////////////////////////////////////////////////////////////

module top_module2 (
    input CLOCK,
    input [15:0] sw,    // Changed to 9 bits
    input btnC,
    inout   PS2Clk, PS2Data,
    output [15:0] led,  // Changed to 9 bits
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
    wire [15:0] tx_data;  // Changed to 9 bits
    
    // UART RX Signals
    wire rx_dv;
    wire [15:0] rx_data;  // Changed to 9 bits

    // Assign the data to send from switches
    assign tx_data = sw;  // Use switches to input the 9-bit data
    
    // Instantiate UART Transmitter
    uart_tx_16 #(
        .CLKS_PER_BIT(868) // Adjust for your clock and baud rate
    ) uut_tx (
        .i_Clock(CLK100MHZ),
        .i_Tx_DV(btnC),
        .i_Tx_Data(tx_data),
        .o_Tx_Active(tx_active),
        .o_Tx_Serial(TX),
        .o_Tx_Done(tx_done)
    );

    // Instantiate UART Receiver
    uart_rx_16 #(
        .CLKS_PER_BIT(868) // Adjust for your clock and baud rate
    ) uut_rx (
        .i_Clock(CLK100MHZ),
        .i_Rx_Serial(RX),
        .o_Rx_DV(rx_dv),
        .o_Rx_Data(rx_data)
    );

    // Display received data on LEDs
    assign led[15:0] = rx_data;
  
    
endmodule
