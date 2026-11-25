module parity_checker(
    input wire [14: 0] data_in,
    output wire [3:0] S
);
    assign S[3] = data_in[4]^data_in[5]^data_in[6]^data_in[8]^data_in[10]^data_in[11]^data_in[14]^data_in[3];
    assign S[2] = data_in[6]^data_in[7]^data_in[8]^data_in[9]^data_in[11]^data_in[13]^data_in[14]^data_in[2];
    assign S[1] = data_in[5]^data_in[6]^data_in[7]^data_in[8]^data_in[10]^data_in[12]^data_in[13]^data_in[1];
    assign S[0] = data_in[4]^data_in[5]^data_in[6]^data_in[7]^data_in[9]^data_in[11]^data_in[12]^data_in[0];
endmodule