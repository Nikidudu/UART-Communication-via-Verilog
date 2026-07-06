`timescale 1ns / 1ps

module top_module(
    input clk,
    input rst,
    input rx,
    output tx,
    output [7:0] led,
    output ready_check,
    output idle,
    output rec,
    output stop,
    output tick
);
    wire tick_wire;
    assign data = 7'b01000001;
    wire ena;
    wire [7:0] data;
    assign led = data;
    assign tick = tick_wire;
    assign ready_check = ena;
    
    baud_rate br(
        .clk(clk), 
        .rst(rst), 
        .tick(tick_wire)
        );

    rx_module rxu(
        .tick(tick_wire), 
        .rx(rx),    // input data via rx
//        .data(data),
        .ready(ena),
        .idle(idle),
        .rec(rec),
        .stop(stop)
        );

    tx_module txu(
        .tick(tick_wire), 
        .ena(ena),
        .data(data),     // input data
        .tx(tx)
        );

endmodule

