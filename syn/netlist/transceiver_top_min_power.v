
module parity_generator ( data_in, parity_bits );
  input [10:0] data_in;
  output [3:0] parity_bits;
  wire   n1, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14, n15;

  INV_X1 U1 ( .A(data_in[2]), .ZN(n2) );
  XNOR2_X1 U2 ( .A(n4), .B(n1), .ZN(n13) );
  XNOR2_X1 U3 ( .A(data_in[0]), .B(data_in[7]), .ZN(n1) );
  XNOR2_X1 U4 ( .A(n2), .B(data_in[1]), .ZN(n4) );
  XOR2_X1 U5 ( .A(data_in[3]), .B(data_in[5]), .Z(n9) );
  XNOR2_X1 U6 ( .A(n13), .B(n9), .ZN(n3) );
  XNOR2_X1 U7 ( .A(n3), .B(data_in[8]), .ZN(parity_bits[0]) );
  XOR2_X1 U8 ( .A(data_in[9]), .B(data_in[8]), .Z(n6) );
  XNOR2_X1 U9 ( .A(n4), .B(data_in[3]), .ZN(n5) );
  XNOR2_X1 U10 ( .A(n6), .B(n5), .ZN(n7) );
  XNOR2_X1 U11 ( .A(data_in[4]), .B(data_in[6]), .ZN(n15) );
  XNOR2_X1 U12 ( .A(n7), .B(n15), .ZN(parity_bits[1]) );
  XNOR2_X1 U13 ( .A(data_in[4]), .B(data_in[9]), .ZN(n8) );
  XNOR2_X1 U14 ( .A(n8), .B(data_in[10]), .ZN(n10) );
  XOR2_X1 U15 ( .A(n10), .B(n9), .Z(n12) );
  XNOR2_X1 U16 ( .A(data_in[2]), .B(data_in[7]), .ZN(n11) );
  XNOR2_X1 U17 ( .A(n12), .B(n11), .ZN(parity_bits[2]) );
  XOR2_X1 U18 ( .A(n13), .B(data_in[10]), .Z(n14) );
  XNOR2_X1 U19 ( .A(n15), .B(n14), .ZN(parity_bits[3]) );
endmodule


module SNPS_CLOCK_GATE_HIGH_tx_fsm ( CLK, EN, ENCLK, TE );
  input CLK, EN, TE;
  output ENCLK;


  CLKGATETST_X1 latch ( .CK(CLK), .E(EN), .SE(TE), .GCK(ENCLK) );
endmodule


module tx_fsm ( clk, rst_n, data_in, parity_bits, tx_start, tx_busy, 
        tx_link_out );
  input [10:0] data_in;
  input [3:0] parity_bits;
  output [14:0] tx_link_out;
  input clk, rst_n, tx_start;
  output tx_busy;
  wire   state_1_, next_state_0_, net101, n13, n27, n1, n2, n3, n4, n5, n6, n7,
         n8, n9, n10, n11, n12, n14, n15;
  wire   [10:0] data_input;
  wire   [3:0] input_parity;

  DFFS_X1 state_reg_1_ ( .D(n1), .CK(clk), .SN(rst_n), .QN(state_1_) );
  DFFR_X1 data_input_reg_0_ ( .D(data_in[0]), .CK(net101), .RN(rst_n), .Q(
        data_input[0]) );
  DFFR_X1 data_input_reg_5_ ( .D(data_in[5]), .CK(net101), .RN(rst_n), .Q(
        data_input[5]) );
  DFFR_X1 data_input_reg_6_ ( .D(data_in[6]), .CK(net101), .RN(rst_n), .Q(
        data_input[6]) );
  DFFR_X1 data_input_reg_1_ ( .D(data_in[1]), .CK(net101), .RN(rst_n), .Q(
        data_input[1]) );
  DFFR_X1 data_input_reg_2_ ( .D(data_in[2]), .CK(net101), .RN(rst_n), .Q(
        data_input[2]) );
  DFFR_X1 data_input_reg_4_ ( .D(data_in[4]), .CK(net101), .RN(rst_n), .Q(
        data_input[4]) );
  DFFR_X1 data_input_reg_9_ ( .D(data_in[9]), .CK(net101), .RN(rst_n), .Q(
        data_input[9]) );
  DFFR_X1 data_input_reg_3_ ( .D(data_in[3]), .CK(net101), .RN(rst_n), .Q(
        data_input[3]) );
  DFFR_X1 data_input_reg_10_ ( .D(data_in[10]), .CK(net101), .RN(rst_n), .Q(
        data_input[10]) );
  DFFR_X1 data_input_reg_8_ ( .D(data_in[8]), .CK(net101), .RN(rst_n), .Q(
        data_input[8]) );
  DFFR_X1 data_input_reg_7_ ( .D(data_in[7]), .CK(net101), .RN(rst_n), .Q(
        data_input[7]) );
  DFFR_X1 input_parity_reg_2_ ( .D(parity_bits[2]), .CK(net101), .RN(rst_n), 
        .Q(input_parity[2]) );
  DFFR_X1 input_parity_reg_1_ ( .D(parity_bits[1]), .CK(net101), .RN(rst_n), 
        .Q(input_parity[1]) );
  DFFR_X1 input_parity_reg_0_ ( .D(parity_bits[0]), .CK(net101), .RN(rst_n), 
        .Q(input_parity[0]) );
  DFFR_X1 input_parity_reg_3_ ( .D(parity_bits[3]), .CK(net101), .RN(rst_n), 
        .Q(input_parity[3]) );
  DFFR_X1 state_reg_0_ ( .D(next_state_0_), .CK(clk), .RN(rst_n), .QN(n13) );
  OR2_X2 U3 ( .A1(n14), .A2(n27), .ZN(tx_busy) );
  INV_X1 U4 ( .A(n27), .ZN(n1) );
  AND2_X4 U5 ( .A1(state_1_), .A2(n13), .ZN(n14) );
  AND2_X1 U6 ( .A1(n14), .A2(data_input[2]), .ZN(tx_link_out[6]) );
  INV_X2 U7 ( .A(n8), .ZN(tx_link_out[1]) );
  INV_X2 U8 ( .A(n7), .ZN(tx_link_out[2]) );
  INV_X2 U9 ( .A(n6), .ZN(tx_link_out[3]) );
  INV_X2 U10 ( .A(n5), .ZN(tx_link_out[4]) );
  INV_X2 U11 ( .A(n4), .ZN(tx_link_out[5]) );
  INV_X2 U12 ( .A(n3), .ZN(tx_link_out[7]) );
  INV_X2 U13 ( .A(n2), .ZN(tx_link_out[9]) );
  INV_X2 U14 ( .A(n15), .ZN(tx_link_out[10]) );
  INV_X2 U15 ( .A(n12), .ZN(tx_link_out[11]) );
  INV_X2 U16 ( .A(n11), .ZN(tx_link_out[12]) );
  INV_X2 U17 ( .A(n10), .ZN(tx_link_out[13]) );
  INV_X2 U18 ( .A(n9), .ZN(tx_link_out[14]) );
  AND2_X1 U19 ( .A1(n14), .A2(data_input[4]), .ZN(tx_link_out[8]) );
  AND2_X1 U20 ( .A1(n14), .A2(input_parity[0]), .ZN(tx_link_out[0]) );
  NOR2_X4 U21 ( .A1(n13), .A2(state_1_), .ZN(n27) );
  AND2_X1 U22 ( .A1(n13), .A2(tx_start), .ZN(next_state_0_) );
  AOI21_X1 U23 ( .B1(n14), .B2(data_input[5]), .A(n27), .ZN(n2) );
  AOI21_X1 U24 ( .B1(n14), .B2(data_input[3]), .A(n27), .ZN(n3) );
  AOI21_X1 U25 ( .B1(n14), .B2(data_input[1]), .A(n27), .ZN(n4) );
  AOI21_X1 U26 ( .B1(n14), .B2(data_input[0]), .A(n27), .ZN(n5) );
  AOI21_X1 U27 ( .B1(n14), .B2(input_parity[3]), .A(n27), .ZN(n6) );
  AOI21_X1 U28 ( .B1(n14), .B2(input_parity[2]), .A(n27), .ZN(n7) );
  AOI21_X1 U29 ( .B1(n14), .B2(input_parity[1]), .A(n27), .ZN(n8) );
  AOI21_X1 U30 ( .B1(n14), .B2(data_input[10]), .A(n27), .ZN(n9) );
  AOI21_X1 U31 ( .B1(n14), .B2(data_input[9]), .A(n27), .ZN(n10) );
  AOI21_X1 U32 ( .B1(n14), .B2(data_input[8]), .A(n27), .ZN(n11) );
  AOI21_X1 U33 ( .B1(n14), .B2(data_input[7]), .A(n27), .ZN(n12) );
  AOI21_X1 U34 ( .B1(n14), .B2(data_input[6]), .A(n27), .ZN(n15) );
  SNPS_CLOCK_GATE_HIGH_tx_fsm clk_gate_data_input_reg ( .CLK(clk), .EN(
        next_state_0_), .ENCLK(net101), .TE(1'b0) );
endmodule


module tx_top ( clk, rst_n, data_in, tx_start, tx_busy, tx_link_out );
  input [10:0] data_in;
  output [14:0] tx_link_out;
  input clk, rst_n, tx_start;
  output tx_busy;

  wire   [3:0] parity_bits;

  parity_generator parity_gen ( .data_in(data_in), .parity_bits(parity_bits)
         );
  tx_fsm tx_controller ( .clk(clk), .rst_n(rst_n), .data_in(data_in), 
        .parity_bits(parity_bits), .tx_start(tx_start), .tx_busy(tx_busy), 
        .tx_link_out(tx_link_out) );
endmodule


module parity_checker ( data_in, S );
  input [14:0] data_in;
  output [3:0] S;
  wire   n1, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14, n15, n16,
         n17, n18, n19;

  XNOR2_X2 U1 ( .A(n1), .B(data_in[5]), .ZN(n5) );
  INV_X2 U2 ( .A(data_in[6]), .ZN(n1) );
  XOR2_X1 U3 ( .A(data_in[0]), .B(data_in[12]), .Z(n4) );
  XNOR2_X1 U4 ( .A(n5), .B(data_in[11]), .ZN(n2) );
  XNOR2_X1 U5 ( .A(n2), .B(data_in[4]), .ZN(n17) );
  XOR2_X1 U6 ( .A(data_in[7]), .B(data_in[9]), .Z(n12) );
  XNOR2_X1 U7 ( .A(n17), .B(n12), .ZN(n3) );
  XNOR2_X1 U8 ( .A(n4), .B(n3), .ZN(S[0]) );
  XOR2_X1 U9 ( .A(data_in[10]), .B(data_in[8]), .Z(n16) );
  XNOR2_X1 U10 ( .A(n5), .B(n16), .ZN(n9) );
  XOR2_X1 U11 ( .A(data_in[1]), .B(data_in[13]), .Z(n7) );
  XNOR2_X1 U12 ( .A(data_in[7]), .B(data_in[12]), .ZN(n6) );
  XNOR2_X1 U13 ( .A(n7), .B(n6), .ZN(n8) );
  XNOR2_X1 U14 ( .A(n9), .B(n8), .ZN(S[1]) );
  XOR2_X1 U15 ( .A(data_in[2]), .B(data_in[14]), .Z(n11) );
  XNOR2_X1 U16 ( .A(data_in[8]), .B(data_in[13]), .ZN(n10) );
  XNOR2_X1 U17 ( .A(n11), .B(n10), .ZN(n13) );
  XOR2_X1 U18 ( .A(n13), .B(n12), .Z(n15) );
  XNOR2_X1 U19 ( .A(data_in[6]), .B(data_in[11]), .ZN(n14) );
  XNOR2_X1 U20 ( .A(n15), .B(n14), .ZN(S[2]) );
  XOR2_X1 U21 ( .A(data_in[3]), .B(data_in[14]), .Z(n19) );
  XNOR2_X1 U22 ( .A(n17), .B(n16), .ZN(n18) );
  XNOR2_X1 U23 ( .A(n19), .B(n18), .ZN(S[3]) );
endmodule


module rx_fsm ( clk, rst_n, rx_link_in, input_s, rx_data, rx_valid, rx_error
 );
  input [14:0] rx_link_in;
  input [3:0] input_s;
  output [10:0] rx_data;
  input clk, rst_n;
  output rx_valid, rx_error;
  wire   n2, n18, n1, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14, n15,
         n16, n17, n19, n20, n21, n22, n23, n24, n25, n26, n27, n28, n29, n30,
         n31, n32, n33, n34, n35, n36, n37, n38, n39, n40, n41, n42, n43, n44,
         n45, n46, n47, n48, n49, n50, n51, n52;
  wire   [1:0] cs;
  wire   [13:0] data_in;

  DFFR_X1 data_in_reg_14_ ( .D(rx_link_in[14]), .CK(clk), .RN(rst_n), .Q(n28), 
        .QN(n42) );
  DFFR_X1 data_in_reg_13_ ( .D(rx_link_in[13]), .CK(clk), .RN(rst_n), .Q(
        data_in[13]), .QN(n25) );
  DFFR_X1 data_in_reg_12_ ( .D(rx_link_in[12]), .CK(clk), .RN(rst_n), .QN(n36)
         );
  DFFR_X1 data_in_reg_8_ ( .D(rx_link_in[8]), .CK(clk), .RN(rst_n), .Q(
        data_in[8]), .QN(n27) );
  DFFR_X1 data_in_reg_7_ ( .D(rx_link_in[7]), .CK(clk), .RN(rst_n), .Q(
        data_in[7]), .QN(n38) );
  DFFR_X1 data_in_reg_6_ ( .D(rx_link_in[6]), .CK(clk), .RN(rst_n), .Q(
        data_in[6]), .QN(n26) );
  DFFR_X1 data_in_reg_5_ ( .D(rx_link_in[5]), .CK(clk), .RN(rst_n), .Q(
        data_in[5]), .QN(n37) );
  DFFS_X1 cs_reg_1_ ( .D(n17), .CK(clk), .SN(rst_n), .QN(cs[1]) );
  DFFS_X1 data_in_reg_10_ ( .D(n5), .CK(clk), .SN(rst_n), .Q(n13), .QN(
        data_in[10]) );
  DFFS_X1 cs_reg_0_ ( .D(n4), .CK(clk), .SN(rst_n), .QN(cs[0]) );
  DFFS_X1 data_in_reg_4_ ( .D(n3), .CK(clk), .SN(rst_n), .Q(n1), .QN(
        data_in[4]) );
  DFFR_X1 data_in_reg_3_ ( .D(rx_link_in[3]), .CK(clk), .RN(rst_n), .Q(
        data_in[3]) );
  DFFR_X1 data_in_reg_2_ ( .D(rx_link_in[2]), .CK(clk), .RN(rst_n), .Q(
        data_in[2]) );
  DFFR_X1 data_in_reg_1_ ( .D(rx_link_in[1]), .CK(clk), .RN(rst_n), .QN(n6) );
  DFFR_X1 data_in_reg_0_ ( .D(rx_link_in[0]), .CK(clk), .RN(rst_n), .Q(
        data_in[0]) );
  DFFR_X1 data_in_reg_9_ ( .D(rx_link_in[9]), .CK(clk), .RN(rst_n), .Q(n35), 
        .QN(n40) );
  DFFR_X1 data_in_reg_11_ ( .D(rx_link_in[11]), .CK(clk), .RN(rst_n), .Q(n34), 
        .QN(n41) );
  DFFR_X1 S_reg_1_ ( .D(input_s[1]), .CK(clk), .RN(rst_n), .QN(n44) );
  DFFR_X1 S_reg_2_ ( .D(input_s[2]), .CK(clk), .RN(rst_n), .QN(n45) );
  DFFR_X1 S_reg_0_ ( .D(input_s[0]), .CK(clk), .RN(rst_n), .QN(n43) );
  DFFR_X1 S_reg_3_ ( .D(input_s[3]), .CK(clk), .RN(rst_n), .QN(n46) );
  OR2_X1 U3 ( .A1(n52), .A2(n51), .ZN(n19) );
  AND4_X2 U4 ( .A1(n43), .A2(n44), .A3(n45), .A4(n46), .ZN(n50) );
  NAND2_X1 U5 ( .A1(cs[0]), .A2(cs[1]), .ZN(n51) );
  NAND3_X1 U6 ( .A1(n50), .A2(data_in[13]), .A3(n34), .ZN(n23) );
  NOR2_X1 U7 ( .A1(data_in[6]), .A2(data_in[8]), .ZN(n47) );
  NOR2_X1 U8 ( .A1(n23), .A2(n22), .ZN(n30) );
  INV_X1 U9 ( .A(rx_link_in[4]), .ZN(n3) );
  AND2_X1 U10 ( .A1(n17), .A2(n18), .ZN(n4) );
  NAND3_X1 U11 ( .A1(n28), .A2(n35), .A3(data_in[4]), .ZN(n22) );
  NOR2_X1 U12 ( .A1(n16), .A2(n24), .ZN(n10) );
  INV_X1 U13 ( .A(n22), .ZN(n11) );
  AND3_X1 U14 ( .A1(n29), .A2(n13), .A3(n14), .ZN(n9) );
  INV_X1 U15 ( .A(n51), .ZN(n20) );
  AND2_X1 U16 ( .A1(n49), .A2(n47), .ZN(n21) );
  NOR3_X1 U17 ( .A1(data_in[6]), .A2(data_in[8]), .A3(data_in[0]), .ZN(n48) );
  AND2_X1 U18 ( .A1(n42), .A2(n37), .ZN(n14) );
  INV_X1 U19 ( .A(rx_link_in[10]), .ZN(n5) );
  NOR2_X1 U20 ( .A1(data_in[3]), .A2(data_in[2]), .ZN(n15) );
  NAND2_X1 U21 ( .A1(n36), .A2(n6), .ZN(n16) );
  AND4_X2 U22 ( .A1(data_in[5]), .A2(data_in[10]), .A3(n33), .A4(n39), .ZN(n31) );
  NAND2_X2 U23 ( .A1(n18), .A2(n32), .ZN(rx_error) );
  NAND3_X1 U24 ( .A1(n8), .A2(n7), .A3(n49), .ZN(n18) );
  INV_X1 U25 ( .A(n23), .ZN(n12) );
  NAND4_X1 U26 ( .A1(n10), .A2(n9), .A3(n48), .A4(n15), .ZN(n7) );
  NAND4_X1 U27 ( .A1(n12), .A2(n11), .A3(n31), .A4(n47), .ZN(n8) );
  CLKBUF_X1 U28 ( .A(n2), .Z(n17) );
  NAND2_X2 U29 ( .A1(n2), .A2(n19), .ZN(rx_valid) );
  NAND3_X1 U30 ( .A1(n30), .A2(n21), .A3(n31), .ZN(n2) );
  NAND3_X1 U31 ( .A1(n25), .A2(n40), .A3(n41), .ZN(n24) );
  NAND2_X1 U32 ( .A1(n20), .A2(n52), .ZN(n32) );
  NOR2_X1 U33 ( .A1(data_in[4]), .A2(data_in[7]), .ZN(n29) );
  INV_X1 U34 ( .A(n36), .ZN(n33) );
  INV_X1 U35 ( .A(n38), .ZN(n39) );
  NOR2_X1 U36 ( .A1(cs[0]), .A2(cs[1]), .ZN(n49) );
  NOR2_X1 U37 ( .A1(n51), .A2(n1), .ZN(rx_data[0]) );
  NOR2_X1 U38 ( .A1(n51), .A2(n42), .ZN(rx_data[10]) );
  NOR2_X1 U39 ( .A1(n51), .A2(n37), .ZN(rx_data[1]) );
  NOR2_X1 U40 ( .A1(n51), .A2(n26), .ZN(rx_data[2]) );
  NOR2_X1 U41 ( .A1(n51), .A2(n38), .ZN(rx_data[3]) );
  NOR2_X1 U42 ( .A1(n51), .A2(n27), .ZN(rx_data[4]) );
  NOR2_X1 U43 ( .A1(n51), .A2(n40), .ZN(rx_data[5]) );
  NOR2_X1 U44 ( .A1(n51), .A2(n13), .ZN(rx_data[6]) );
  NOR2_X1 U45 ( .A1(n51), .A2(n41), .ZN(rx_data[7]) );
  NOR2_X1 U46 ( .A1(n51), .A2(n36), .ZN(rx_data[8]) );
  NOR2_X1 U47 ( .A1(n51), .A2(n25), .ZN(rx_data[9]) );
  INV_X1 U48 ( .A(n50), .ZN(n52) );
endmodule


module rx_top ( clk, rst_n, rx_link_in, rx_data, rx_valid, rx_error );
  input [14:0] rx_link_in;
  output [10:0] rx_data;
  input clk, rst_n;
  output rx_valid, rx_error;

  wire   [3:0] passed_s;

  parity_checker check ( .data_in(rx_link_in), .S(passed_s) );
  rx_fsm fsm ( .clk(clk), .rst_n(rst_n), .rx_link_in(rx_link_in), .input_s(
        passed_s), .rx_data(rx_data), .rx_valid(rx_valid), .rx_error(rx_error)
         );
endmodule


module transceiver_top ( clk, rst_n, tx_start, tx_data, rx_link_in, tx_busy, 
        tx_link_out, rx_data, rx_valid, rx_error );
  input [10:0] tx_data;
  input [14:0] rx_link_in;
  output [14:0] tx_link_out;
  output [10:0] rx_data;
  input clk, rst_n, tx_start;
  output tx_busy, rx_valid, rx_error;
  wire   n12, n13, n14, n15, n16, n17, n18, n19, n20, n21, n22;

  CLKBUF_X1 U1 ( .A(n22), .Z(rx_data[0]) );
  CLKBUF_X1 U2 ( .A(n21), .Z(rx_data[1]) );
  CLKBUF_X1 U3 ( .A(n20), .Z(rx_data[2]) );
  CLKBUF_X1 U4 ( .A(n19), .Z(rx_data[3]) );
  CLKBUF_X1 U5 ( .A(n18), .Z(rx_data[4]) );
  CLKBUF_X1 U6 ( .A(n17), .Z(rx_data[5]) );
  CLKBUF_X1 U7 ( .A(n16), .Z(rx_data[6]) );
  CLKBUF_X1 U8 ( .A(n15), .Z(rx_data[7]) );
  CLKBUF_X1 U9 ( .A(n14), .Z(rx_data[8]) );
  CLKBUF_X1 U10 ( .A(n13), .Z(rx_data[9]) );
  CLKBUF_X1 U11 ( .A(n12), .Z(rx_data[10]) );
  tx_top u_tx ( .clk(clk), .rst_n(rst_n), .data_in(tx_data), .tx_start(
        tx_start), .tx_busy(tx_busy), .tx_link_out(tx_link_out) );
  rx_top u_rx ( .clk(clk), .rst_n(rst_n), .rx_link_in(rx_link_in), .rx_data({
        n12, n13, n14, n15, n16, n17, n18, n19, n20, n21, n22}), .rx_valid(
        rx_valid), .rx_error(rx_error) );
endmodule

