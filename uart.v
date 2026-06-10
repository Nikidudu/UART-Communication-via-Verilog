module top_module(
    input clk_50MHZ,
    input rst,
    input rx,
    output tx,
    input ena,
    input [7:0] data_in,
    output [7:0] data_out
);
    wire tick_wire;

    baud_rate br(
        .clk_50MHZ(clk_50MHZ), 
        .rst(rst), 
        .tick(tick_wire)
        );

    rx_module rxu(
        .tick(tick_wire), 
        .rx(rx),    // input data via rx
        .data(data_out)
        );

    tx_module txu(
        .tick(tick_wire), 
        .ena(ena),
        .data(data_in),     // input data
        .tx(tx)
        );

endmodule

module  baud_rate(
    input clk_50MHZ,
    input rst,
    output tick // oversampled by 16
);

reg [15:0] count = 0; // storing count
parameter TICK_RATE = 1; // 50000000 / (9600 * 16); // sample at 16xbaud rate

always @(posedge clk_50MHZ) begin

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


module rx_module(
    input tick,
    input rx,
    output reg [7:0] data 
);

parameter IDLE=0,RECEVING=1,STOP=2;

reg [7:0] sr = 0; // this is the stored data (shift register)
reg [1:0] state = IDLE;  //start initally with IDLE
reg [3:0] sample = 0; // bitrate sample
reg [3:0] data_count = 0;




always @(posedge tick) begin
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
                data_count <= data_count + 1;
            end
            if (sample == 15) begin // reset counter once going to the next bit
                sample <= 0;
            end
            if ((sample == 15) && (data_count == 8))  begin
                state <= STOP;
            end

        end 

        STOP: begin
            if ((sample == 8) && rx) begin //check that the stop bit is valid
                
                data <= sr; // output data   
                
            end else if (sample == 15) begin
                state <= IDLE;   // change state to IDLE
                sample <= 0; // reset sample
            end else begin
                sample <= sample + 1; // increment sample
            end
        end
        default: state <= IDLE;  // default state into IDLE
    endcase
end
        


endmodule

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
                bit_sent <= 1;
            end
        end

        SEND: begin
            sample <= sample + 1;                           // incrament sample
            tx <= ss_data[0];                               // send LSB
            if (sample == 15) begin                         // once hits last sample, change to next bit
                bit_sent <= bit_sent + 1;                   // keep track of bits sent
                ss_data <= {1'b1,ss_data[9:1]};              // change to next bit
                sample <= 0;
            end

            if (bit_sent == 10 && sample == 15) begin         // if all bits sent
                state <= IDLE;
            end
        end
        default: begin
            state <= IDLE;
        end

    endcase

end
 

endmodule