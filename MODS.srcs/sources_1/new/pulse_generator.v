
module pulse_generator (
    input clk,         // System clock
    input btnC,        // Active-low button input
    output reg pulse   // Pulse output asserted for one clock cycle
);
    reg btnC_sync_0;   // Synchronize btnC to clk domain (first stage)
    reg btnC_sync;   // Synchronize btnC to clk domain (second stage)
    reg btnC_prev;     // Holds the previous state of btnC_sync_1

    // Synchronize the asynchronous btnC signal to the clk domain
    always @(posedge clk) begin
        btnC_sync_0 <= btnC;
        btnC_sync <= btnC_sync_0;
    end

    // Edge detection logic
    always @(posedge clk) begin
        btnC_prev <= btnC_sync;

        // Detect falling edge (button press for active-low button)
        if (btnC_prev && !btnC_sync) begin
            pulse <= 1'b1;  // Assert pulse for one clock cycle
        end else begin
            pulse <= 1'b0;  // Deassert pulse
        end
    end
endmodule
