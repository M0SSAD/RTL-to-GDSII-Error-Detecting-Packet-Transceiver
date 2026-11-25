`include "rx_fsm.v"
`include "parity_checker.v"

module rx_top(
    input wire clk,
    input wire rst_n,
    input wire [14: 0] rx_link_in,
    output wire [10:0] rx_data,
    output wire rx_valid,
    output wire rx_error
);

    wire[3: 0] passed_s;
    parity_checker check(.data_in(rx_link_in), .S(passed_s));
    rx_fsm fsm(.clk(clk), .rst_n(rst_n), .rx_data(rx_data),.rx_error(rx_error), .rx_link_in(rx_link_in), .rx_valid(rx_valid), .input_s(passed_s));
endmodule