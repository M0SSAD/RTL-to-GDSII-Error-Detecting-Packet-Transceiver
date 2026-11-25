module tx_top(clk, rst_n, data_in, tx_start, tx_busy, tx_link_out);

input clk, rst_n;
input [10:0] data_in;
input tx_start;
output tx_busy;
output [14:0] tx_link_out;

wire [3:0] parity_bits;

parity_generator parity_gen(.data_in(data_in), .parity_bits(parity_bits));

tx_fsm tx_controller(.clk(clk), .rst_n(rst_n), .data_in(data_in), .parity_bits(parity_bits), .tx_start(tx_start), .tx_busy(tx_busy), .tx_link_out(tx_link_out));

endmodule