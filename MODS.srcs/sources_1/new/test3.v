`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
//SEEMS TO WORK WHEN PRESS PBC alternates between the first and last halves of the tx data
//////////////////////////////////////////////////////////////////////////////////
module top_module3 (
    input CLOCK,
    input btnC,
    inout   PS2Clk, PS2Data,
    output [15:0] led,
    output [7:0] JC,
    output [7:0] JB,
    input [7:0] JA
    );
    
    wire CLK100MHZ = CLOCK;
    wire RX = JA[0];
    wire TX = JB[0];
    
    // Debounce the button
    wire send_pulse;
    debounce db0 (
        .clk(CLK100MHZ),
        .pb_in(btnC),
        .pb_out(send_pulse)
    );

    // Transmitter Signals
    reg [31:0] tx_data_32 = 32'hABCD1234; // 32-bit data to send
    reg [15:0] tx_data;                   // 16-bit data chunk to send
    reg tx_dv = 0;
    reg tx_word_sel = 0;                  // 0: Upper 16 bits, 1: Lower 16 bits
    wire tx_active;
    wire tx_done;

    // Receiver Signals
    reg [31:0] rx_data_32 = 0;            // 32-bit received data
    reg rx_word_sel = 0;                  // 0: Upper 16 bits, 1: Lower 16 bits
    wire rx_dv;
    wire [15:0] rx_data;

    
    wire [15:0] led_data;

    // State Machine for Transmission
    always @(posedge CLK100MHZ) begin
        if (send_pulse) begin
            if (!tx_active && !tx_dv) begin
                // Determine which 16-bit chunk to send
                if (tx_word_sel == 0) begin
                    tx_data <= tx_data_32[31:16]; // Upper 16 bits
                    tx_word_sel <= 1;
                end else begin
                    tx_data <= tx_data_32[15:0];  // Lower 16 bits
                    tx_word_sel <= 0;
                end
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
            if (rx_word_sel == 0) begin
                rx_data_32[31:16] <= rx_data; // Store upper 16 bits
                rx_word_sel <= 1;
            end else begin
                rx_data_32[15:0] <= rx_data;  // Store lower 16 bits
                rx_word_sel <= 0;
            end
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

    // LED Display Control
    reg [24:0] led_counter = 0; // Counter for LED switching

    // LED Display Logic: Switch between upper and lower 16 bits
    always @(posedge CLK100MHZ) begin
        led_counter <= led_counter + 1;
    end

    assign led_data = (led_counter[24]) ? rx_data_32[31:16] : rx_data_32[15:0];
    assign led = led_data;

endmodule

