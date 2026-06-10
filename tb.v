// FOR TESTING RX
// module tb;

// reg clk = 0;
// reg rx = 1;
// wire tick;
// wire [7:0] data;

// rx_module dut(
//     .tick(clk),
//     .rx(rx),
//     .data(data)
// );

// // clock = tick
// always #1 clk = ~clk;

// initial begin
//     $dumpfile("wave.vcd");
//     $dumpvars(0, tb);

//     // IDLE
//     rx = 1;
//     #32;

//     // START bit (0)
//     rx = 0;
//     #32;

//     // data 0xA5 = 10100101 (LSB first = 10100101)
//     rx = 1; #32;
//     rx = 0; #32;
//     rx = 1; #32;
//     rx = 0; #32;
//     rx = 0; #32;
//     rx = 1; #32;
//     rx = 0; #32;
//     rx = 1; #32;

//     // STOP bit
//     rx = 1;
//     #40;

//     #100;
//     $finish;
// end

// endmodule


// module tb;

// reg clk = 0;
// reg start = 0;
// reg [7:0] data = 0;
// wire tx;

// tx_module dut(
//     .tick(clk),
//     .ena(start),
//     .data(data),
//     .tx(tx)
// );

// // clock = tick
// always #1 clk = ~clk;

// initial begin
//     $dumpfile("tx.vcd");
//     $dumpvars(0, tb);

//     // idle
//     data = 8'hA5;
//     start = 0;
//     #10;

//     // send byte
//     start = 1;
//     #2;
//     start = 0;

//     // wait for transmission
//     #500;

//     // second byte
//     data = 8'h3C;
//     start = 1;
//     #2;
//     start = 0;

//     #500;

//     $finish;
// end

// endmodule


module tb;

reg clk = 0;
reg start = 0;
reg [7:0] data = 8'hAB;

wire tick;
wire tx_wire;
reg rx;

wire [7:0] rx_data;

// clock
always #1 clk = ~clk;
assign tick = clk;

// TEST
top_module dut(
    .clk_50MHZ(clk), // need to change clock cycle
    .rx(rx),
    .tx(tx_wire),   //  connecting the tx and rx
    .ena(start),
    .data_in(data),
    .data_out(rx_data)
);


// tx uut_tx(
//     .tick(tick),
//     .ena(start),
//     .data(data),
//     .tx(tx_wire)
// );

// // RX
// rx uut_rx(
//     .tick(tick),
//     .rx(rx),
//     .data(rx_data)
// );

// noise model
always @(posedge clk) begin
    rx <= tx_wire;

    // inject noise randomly
    if ($random % 25 == 0)
        rx <= ~tx_wire;
end

initial begin
    $dumpfile("uart.vcd");
    $dumpvars(0, tb);

    rx = 1;

    #10;
    start = 1;
    #2;
    start = 0;
    #500;
    data = 8'h20;
    #5;
    start = 1;
    #2;
    start = 0;


    #1000;

    $display("RX DATA = %h", rx_data);

    $finish;
end

endmodule