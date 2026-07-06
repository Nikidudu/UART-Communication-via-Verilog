`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.07.2026 17:18:16
// Design Name: 
// Module Name: tx_module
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


module tx_module(
    input tick,
    input [7:0] data,
    input ena,
    output reg tx
);


parameter IDLE=0, SEND=1;
reg state = IDLE;
reg [3:0] sample;
reg [9:0] ss_data;
reg [3:0] bit_sent = 0;

always @(posedge tick) begin
    
    case (state)
        IDLE: begin
            tx <= 1; // set tx HIGH
            
            if (ena) begin // detect data
                ss_data <= {1'b1,data,1'b0}; // append start and stop bits, LSB
                state <= SEND; // change state to SEND
                sample <= 0;
                bit_sent <= 0;
            end
        end

        SEND: begin
            sample <= sample + 1;                           // incrament sample
            tx <= ss_data[0];                               // send LSB
            if (bit_sent == 10)
                    state <= IDLE;
            
            if (sample == 15) begin
                sample <= 0; 
                bit_sent <= bit_sent + 1;
                ss_data <= {1'b1, ss_data[9:1]};
            end
        end
        default: begin
            state <= IDLE;
        end

    endcase

end
 

endmodule