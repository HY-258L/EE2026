`timescale 1ns / 1ps



module debounce (
    input clk,
    input pb_in,
    output reg pb_out
    );
    
    reg [15:0] counter = 0;
    reg pb_sync_0, pb_sync_1;
    
    always @(posedge clk) begin
        // Synchronize the button input to the clock
        pb_sync_0 <= pb_in;
        pb_sync_1 <= pb_sync_0;
    end
    
    always @(posedge clk) begin
        if (pb_sync_1 == 1'b0) begin
            if (counter < 16'hFFFF)
                counter <= counter + 1;
            else
                pb_out <= 1'b1;
        end else begin
            counter <= 0;
            pb_out <= 1'b0;
        end
    end
endmodule
