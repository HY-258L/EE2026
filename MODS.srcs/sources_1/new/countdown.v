
module countdown( input CLOCK, reset, enable, 
                    output reg [7:0] count = 60,
                    output reg times_up = 0
    );
    parameter count_from = 6'd60;
    reg [31:0] internal_count=1;
    // LOGIC FOR COUNTING DOWN 
    // ASYNC RESET
    
    always @ (posedge CLOCK, posedge reset) begin
    
    internal_count <= (internal_count==9999_9999) ? 0: internal_count+1;
    
        if (reset ) begin               // can also reset to count_from  with or without count == 0
            count <= count_from;   // Synchronous reset
            times_up <= 0;
        end else if (enable && internal_count == 0) begin
            if (count != 0) begin
                times_up <= 0;
                count <= count - 1;
            end
            else begin
                count <= 0;
                times_up <= 1;
            end
        end
    end

    
   
    
endmodule