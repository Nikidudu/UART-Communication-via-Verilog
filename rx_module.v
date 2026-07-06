`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.07.2026 17:17:45
// Design Name: 
// Module Name: rx_module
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


module rx_module(
    input tick,
    input rx,
    output reg [7:0] data,
    output reg ready,
    output idle,
    output rec,
    output stop
);

parameter IDLE=0,RECEVING=1,STOP=2;

reg [7:0] sr = 0; // this is the stored data (shift register)
reg [1:0] state = IDLE;  //start initally with IDLE
reg [3:0] sample = 0; // bitrate sample
reg [3:0] data_count = 0;

assign idle = (state == IDLE);
assign rec = (state == RECEVING);
assign stop = (state == STOP);


always @(posedge tick) begin
    ready <= 0;
    case (state)
        IDLE:  begin
            if (~rx || (sample != 0)) begin  // detects start bit
                sample <= sample + 1;
            end
            if ((sample == 8) && rx) begin      // if not a vallid start bit, reset the sample
                sample <= 0;
                state <= IDLE;      // could be unnecessary but justincase
            end
            if ((sample == 15)) begin     // start receiving data sample reaches 15
                state <= RECEVING;
                sample <= 0;  // reset sample
                sr <= 0; //reset data
                data_count <= 0; // reset data_count
            end
        end

        RECEVING: begin
            sample <= sample + 1;
            if (sample == 8) begin  // take the middle of the bit sampling
                sr <= {rx, sr[7:1]};
                
            end
            if (sample == 15) begin // reset counter once going to the next bit
                sample <= 0;
                data_count <= data_count + 1;
            end
            if ((sample == 15) && (data_count == 7))  begin
                state <= STOP;
            end

        end 

        STOP: begin
            sample <= sample + 1; // increment sample
            if ((sample == 8) && rx) begin //check that the stop bit is valid
                
                data <= sr; // output data
                ready <= 1;
            end else if (sample == 15) begin
                state <= IDLE;   // change state to IDLE
                sample <= 0; // reset sample
            end
            
        end
        default: state <= IDLE;  // default state into IDLE
    endcase
end
        


endmodule
