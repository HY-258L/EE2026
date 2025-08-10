`timescale 1ns / 1ps

//  periodically light up leds based on 64 bit number
//////////////////////////////////////////////////////////////////////////////////
module top_module4_modified (
    input CLOCK, input [15:0] sw, input btnC,
    inout   PS2Clk, PS2Data,
    output [15:0] led,
    output [7:0] JC,
    output [7:0] JB,
    input [7:0] JA
    );

    parameter N_WORDS = 4; // Number of 16-bit words (for 64 bits, N_WORDS = 4)
    
    wire CLK100MHZ = CLOCK;
    wire RX;
    wire TX;

    // UART loopback for internal testing
    assign RX = TX;      // Connect TX to RX internally
    assign JB[0] = TX;   // Output TX to pin for observation if needed

    // Transmitter Signals
    reg [15:0] tx_data_array [0:N_WORDS-1]; // Array to store N_WORDS of 16-bit data
    reg [15:0] tx_data;
    reg tx_dv = 0;
    reg [3:0] tx_word_index = 0; // Index for tx_data_array
    wire tx_active;
    wire tx_done;

    // Receiver Signals
    reg [15:0] rx_data_array [0:N_WORDS-1]; // Array to store received data
    reg [3:0] rx_word_index = 0;            // Index for rx_data_array
    wire rx_dv;
    wire [15:0] rx_data;

    // LED Display Control
    reg [24:0] led_counter = 0; // Counter for LED switching
    wire [15:0] led_data;

    // Transmission Counter for Periodic Sending
    reg [24:0] tx_counter = 0;

    // Initialize tx_data_array with some test values
    integer i;
    initial begin
        // You can assign values to tx_data_array elements here
        tx_data_array[0] = 16'hABCD;
        tx_data_array[1] = 16'h1234;
        tx_data_array[2] = 16'h5678;
        tx_data_array[3] = 16'h9ABC;
        // For N_WORDS > 4, initialize additional elements accordingly
    end

    // State Machine for Transmission
    reg [1:0] tx_state = 0;
    parameter IDLE = 0, SEND = 1, DONE = 2;

    always @(posedge CLK100MHZ) begin
        tx_counter <= tx_counter + 1;
        case (tx_state)
            IDLE: begin // IDLE
                tx_dv <= 0;
                if (tx_counter == 0 && !tx_active && !tx_dv) begin
                    tx_word_index <= 0;
                    tx_state <= 1;
                end
            end
            SEND: begin // SEND_DATA
                if (!tx_active && !tx_dv) begin
                    tx_data <= tx_data_array[tx_word_index];
                    tx_dv <= 1; // Trigger transmission
                    tx_state <= 2;    //GO TO THE LAST STATE -- DONE
                end
            end
            DONE: begin // WAIT_DONE
                tx_dv <= 0; // Ensure tx_dv is asserted for one clock cycle
                if (tx_done) begin
                    if (tx_word_index < N_WORDS - 1) begin
                        tx_word_index <= tx_word_index + 1;
                        tx_state <= 1; // Send next word
                    end else begin
                        tx_state <= 0; // All words sent, return to IDLE
                    end
                end
            end
            default: tx_state <= 0;
        endcase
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
            rx_data_array[rx_word_index] <= rx_data; // Store received data
            if (rx_word_index < N_WORDS - 1) begin
                rx_word_index <= rx_word_index + 1;
            end else begin
                rx_word_index <= 0; // Reset index after receiving all words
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

    // LED Display Logic: Cycle through rx_data_array elements
    reg [3:0] led_word_index = 0; // Index for rx_data_array display
    always @(posedge CLK100MHZ) begin
        led_counter <= led_counter + 1;
        if (led_counter == 0) begin
            if (led_word_index < N_WORDS - 1) begin
                led_word_index <= led_word_index + 1;
            end else begin
                led_word_index <= 0;
            end
        end
    end

    assign led_data = rx_data_array[led_word_index];
    assign led = led_data;

    // Optional: Use LEDs for debugging
    // assign led[15] = tx_active;
    // assign led[14] = tx_dv;
    // assign led[13] = rx_dv;
    // assign led[12:8] = tx_word_index;
    // assign led[7:4] = rx_word_index;

endmodule

