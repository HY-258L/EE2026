`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////////


module flexi_clock 
                    // #(parameter m = 555555555)
                    (input CLOCK, input [31:0] m, output reg clk=0);
    
    reg [31:0] count=0;
    always @ (posedge CLOCK) begin
        count <= (count==m) ? 0: count+1;
        clk <= (count == 0)? ~clk: clk;
    end
    
endmodule