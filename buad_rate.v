`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.07.2026 17:16:51
// Design Name: 
// Module Name: buad_rate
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


module  baud_rate(
    input clk,
    input rst,
    output tick // oversampled by 16
);

reg [15:0] count = 0; // storing count
parameter TICK_RATE = 651; // 100_000_000 / (9600 * 16); // sample at 16xbaud rate

always @(posedge clk) begin

    if (rst) begin
        count <= 0;
    end

    else if (count == TICK_RATE) begin
        count <= 0;
    end

    else begin
        count <= count + 1;
    end

    
end

assign tick = (count == 0); 

endmodule
