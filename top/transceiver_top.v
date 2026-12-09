`timescale 1ns/1ps
`default_nettype none

module transceiver_top (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        tx_start,
    input  wire [10:0] tx_data,
    input  wire [14:0] rx_link_in,
    output wire        tx_busy,
    output wire [14:0] tx_link_out,
    output wire [10:0] rx_data,
    output wire        rx_valid,
    output wire        rx_error
);

    tx_top u_tx (
        .clk         (clk),
        .rst_n       (rst_n),
        .data_in     (tx_data),
        .tx_start    (tx_start),
        .tx_busy     (tx_busy),
        .tx_link_out (tx_link_out)
    );

    rx_top u_rx (
        .clk        (clk),
        .rst_n      (rst_n),
        .rx_link_in (rx_link_in),
        .rx_data    (rx_data),
        .rx_valid   (rx_valid),
        .rx_error   (rx_error)
    );

endmodule

`default_nettype wire
