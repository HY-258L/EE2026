`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

// Additional Comments:
// test FSM by periodically sending 32 bit LED light up
//////////////////////////////////////////////////////////////////////////////////
module top_module4 (
    input CLOCK,
    inout   PS2Clk, PS2Data,
    output [15:0] led,
    output [7:0] JC,
    output [7:0] JB,
    input [7:0] JA
    );

    wire CLK100MHZ = CLOCK;
    wire RX;
    wire TX;

    // UART loopback for internal testing
    assign RX = TX;      // Connect TX to RX internally
    assign JB[0] = TX;   // Output TX to pin for observation if needed

    // Transmitter Signals
    reg [15:0] tx_data_32 [0:1]; // Array to store 32 bits in two 16-bit registers
    reg [15:0] tx_data;
    reg tx_dv = 0;
    reg tx_word_sel = 0; // 0: tx_data_32[0], 1: tx_data_32[1]
    wire tx_active;
    wire tx_done;

    // Receiver Signals
    reg [15:0] rx_data_32 [0:1]; // Array to store received 32 bits
    reg rx_word_sel = 0;         // 0: rx_data_32[0], 1: rx_data_32[1]
    wire rx_dv;
    wire [15:0] rx_data;

    // LED Display Control
    reg [24:0] led_counter = 0; // Counter for LED switching
    wire [15:0] led_data;

    // Transmission Counter for Periodic Sending
    reg [24:0] tx_counter = 0;

    // Initialize tx_data_32 with some test values
    initial begin
        tx_data_32[0] = 16'hABCD; // Upper 16 bits
        tx_data_32[1] = 16'h1234; // Lower 16 bits
    end

    // State Machine for Transmission
    always @(posedge CLK100MHZ) begin
        tx_counter <= tx_counter + 1;
        if (tx_counter == 0) begin
            if (!tx_active && !tx_dv) begin
                // Send data from tx_data_32 array
                tx_data <= tx_data_32[tx_word_sel];
                tx_word_sel <= ~tx_word_sel; // Toggle between 0 and 1
                tx_dv <= 1; // Trigger transmission
            end
        end else begin
            tx_dv <= 0; // Reset data valid signal
        end
    end

    // Instantiate UART Transmitter
    uart_tx_16 #(
        .CLKS_PER_BIT(868)
    ) uut_tx (
        .i_Clock(CLK100MHZ),
        .i_Tx_DV(tx_dv),
        .i_Tx_Data(tx_data),
        .o_Tx_Active(tx_active),
        .o_Tx_Serial(TX),
        .o_Tx_Done(tx_done)
    );

    // State Machine for Reception
    always @(posedge CLK100MHZ) begin
        if (rx_dv) begin
            rx_data_32[rx_word_sel] <= rx_data; // Store received data
            rx_word_sel <= ~rx_word_sel;       // Toggle between 0 and 1
        end
    end

    // Instantiate UART Receiver
    uart_rx_16 #(
        .CLKS_PER_BIT(868)
    ) uut_rx (
        .i_Clock(CLK100MHZ),
        .i_Rx_Serial(RX),
        .o_Rx_DV(rx_dv),
        .o_Rx_Data(rx_data)
    );

    // LED Display Logic: Switch between rx_data_32[0] and rx_data_32[1]
    always @(posedge CLK100MHZ) begin
        led_counter <= led_counter + 1;
    end

    assign led_data = (led_counter[24]) ? rx_data_32[0] : rx_data_32[1];
    assign led = led_data;

    // Optional: Use LEDs for debugging
    // assign led[15] = tx_active;
    // assign led[14] = tx_dv;
    // assign led[13] = rx_dv;
    // assign led[12] = tx_word_sel;
    // assign led[11] = rx_word_sel;

endmodule

