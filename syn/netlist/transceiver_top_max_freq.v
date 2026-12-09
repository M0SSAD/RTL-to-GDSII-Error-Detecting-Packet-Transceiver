
module parity_generator ( data_in, parity_bits );
  input [10:0] data_in;
  output [3:0] parity_bits;
  wire   n1, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14, n15, n16
;

  XNOR2_X1 U1 ( .A(n16), .B(n7), .ZN(n1) );
  XNOR2_X1 U2 ( .A(n1), .B(n6), .ZN(parity_bits[3]) );
  XNOR2_X2 U3 ( .A(data_in[2]), .B(data_in[7]), .ZN(n14) );
  XNOR2_X1 U4 ( .A(n9), .B(n2), .ZN(parity_bits[1]) );
  XNOR2_X1 U5 ( .A(n10), .B(n16), .ZN(n2) );
  XNOR2_X1 U6 ( .A(n5), .B(n3), .ZN(parity_bits[0]) );
  XNOR2_X1 U7 ( .A(n4), .B(data_in[8]), .ZN(n3) );
  XNOR2_X1 U8 ( .A(data_in[0]), .B(data_in[7]), .ZN(n4) );
  XNOR2_X1 U9 ( .A(n8), .B(n12), .ZN(n5) );
  XNOR2_X1 U10 ( .A(data_in[0]), .B(data_in[10]), .ZN(n6) );
  XNOR2_X1 U11 ( .A(n14), .B(data_in[1]), .ZN(n7) );
  XOR2_X1 U12 ( .A(data_in[1]), .B(data_in[2]), .Z(n8) );
  XOR2_X1 U13 ( .A(data_in[3]), .B(data_in[5]), .Z(n12) );
  XOR2_X1 U14 ( .A(data_in[9]), .B(data_in[8]), .Z(n10) );
  XNOR2_X1 U15 ( .A(n8), .B(data_in[3]), .ZN(n9) );
  XNOR2_X1 U16 ( .A(data_in[4]), .B(data_in[6]), .ZN(n16) );
  XNOR2_X1 U17 ( .A(data_in[4]), .B(data_in[9]), .ZN(n11) );
  XNOR2_X1 U18 ( .A(n11), .B(data_in[10]), .ZN(n13) );
  XOR2_X1 U19 ( .A(n13), .B(n12), .Z(n15) );
  XNOR2_X1 U20 ( .A(n15), .B(n14), .ZN(parity_bits[2]) );
endmodule


module tx_fsm ( clk, rst_n, data_in, parity_bits, tx_start, tx_busy, 
        tx_link_out );
  input [10:0] data_in;
  input [3:0] parity_bits;
  output [14:0] tx_link_out;
  input clk, rst_n, tx_start;
  output tx_busy;
  wire   state_1_, next_state_0_, n1, n2, n19, n20, n21, n22, n23, n24, n25,
         n26, n27, n28, n29, n30, n31, n32, n33, n3, n4, n5, n6, n7, n8, n9,
         n10, n11, n12, n13, n14, n15, n16, n17, n18, n34, n35, n36, n37, n38,
         n39, n40, n41, n42, n43, n44, n45, n46;
  wire   [5:2] data_input;
  wire   [1:0] input_parity;

  DFFR_X1 state_reg_0_ ( .D(next_state_0_), .CK(clk), .RN(rst_n), .QN(n2) );
  DFFS_X1 state_reg_1_ ( .D(n1), .CK(clk), .SN(rst_n), .QN(state_1_) );
  DFFR_X1 data_input_reg_10_ ( .D(n33), .CK(clk), .RN(rst_n), .Q(n13) );
  DFFR_X1 data_input_reg_9_ ( .D(n32), .CK(clk), .RN(rst_n), .Q(n11) );
  DFFR_X1 data_input_reg_8_ ( .D(n31), .CK(clk), .RN(rst_n), .Q(n9) );
  DFFR_X1 data_input_reg_7_ ( .D(n30), .CK(clk), .RN(rst_n), .Q(n7) );
  DFFR_X1 data_input_reg_6_ ( .D(n29), .CK(clk), .RN(rst_n), .Q(n5) );
  DFFR_X1 data_input_reg_5_ ( .D(n28), .CK(clk), .RN(rst_n), .Q(data_input[5]), 
        .QN(n46) );
  DFFR_X1 data_input_reg_4_ ( .D(n27), .CK(clk), .RN(rst_n), .Q(data_input[4]), 
        .QN(n45) );
  DFFR_X1 data_input_reg_3_ ( .D(n26), .CK(clk), .RN(rst_n), .Q(n39) );
  DFFR_X1 data_input_reg_2_ ( .D(n25), .CK(clk), .RN(rst_n), .Q(data_input[2]), 
        .QN(n44) );
  DFFR_X1 data_input_reg_1_ ( .D(n24), .CK(clk), .RN(rst_n), .Q(n37) );
  DFFR_X1 data_input_reg_0_ ( .D(n23), .CK(clk), .RN(rst_n), .Q(n35) );
  DFFR_X1 input_parity_reg_3_ ( .D(n22), .CK(clk), .RN(rst_n), .Q(n18) );
  DFFR_X1 input_parity_reg_2_ ( .D(n21), .CK(clk), .RN(rst_n), .Q(n16) );
  DFFR_X1 input_parity_reg_0_ ( .D(n19), .CK(clk), .RN(rst_n), .Q(
        input_parity[0]), .QN(n43) );
  DFFR_X1 input_parity_reg_1_ ( .D(n20), .CK(clk), .RN(rst_n), .Q(
        input_parity[1]) );
  NAND2_X1 U3 ( .A1(n1), .A2(n40), .ZN(tx_link_out[9]) );
  MUX2_X1 U4 ( .A(n18), .B(parity_bits[3]), .S(next_state_0_), .Z(n22) );
  NAND2_X1 U5 ( .A1(n1), .A2(n3), .ZN(tx_busy) );
  NAND2_X1 U6 ( .A1(n1), .A2(n8), .ZN(tx_link_out[12]) );
  NAND2_X1 U7 ( .A1(n1), .A2(n6), .ZN(tx_link_out[11]) );
  NAND2_X1 U8 ( .A1(n1), .A2(n17), .ZN(tx_link_out[3]) );
  NAND2_X1 U9 ( .A1(n1), .A2(n4), .ZN(tx_link_out[10]) );
  NAND2_X1 U10 ( .A1(n1), .A2(n15), .ZN(tx_link_out[2]) );
  NAND2_X1 U11 ( .A1(n1), .A2(n38), .ZN(tx_link_out[7]) );
  NAND2_X1 U12 ( .A1(n1), .A2(n10), .ZN(tx_link_out[13]) );
  NAND2_X1 U13 ( .A1(n1), .A2(n12), .ZN(tx_link_out[14]) );
  NAND2_X1 U14 ( .A1(n1), .A2(n14), .ZN(tx_link_out[1]) );
  NAND2_X1 U15 ( .A1(n1), .A2(n34), .ZN(tx_link_out[4]) );
  NAND2_X1 U16 ( .A1(n1), .A2(n36), .ZN(tx_link_out[5]) );
  NAND2_X1 U17 ( .A1(n41), .A2(n5), .ZN(n4) );
  NAND2_X1 U18 ( .A1(n41), .A2(n39), .ZN(n38) );
  NAND2_X1 U19 ( .A1(n41), .A2(n7), .ZN(n6) );
  NAND2_X1 U20 ( .A1(n41), .A2(n9), .ZN(n8) );
  NAND2_X1 U21 ( .A1(n41), .A2(n18), .ZN(n17) );
  NAND2_X1 U22 ( .A1(n41), .A2(n37), .ZN(n36) );
  NAND2_X1 U23 ( .A1(n41), .A2(n35), .ZN(n34) );
  NAND2_X1 U24 ( .A1(n41), .A2(input_parity[1]), .ZN(n14) );
  NAND2_X1 U25 ( .A1(n41), .A2(n16), .ZN(n15) );
  NAND2_X1 U26 ( .A1(n41), .A2(n11), .ZN(n10) );
  NAND2_X1 U27 ( .A1(n41), .A2(n13), .ZN(n12) );
  INV_X2 U28 ( .A(n42), .ZN(n41) );
  BUF_X1 U29 ( .A(n42), .Z(n3) );
  OR2_X1 U30 ( .A1(n42), .A2(n46), .ZN(n40) );
  NAND2_X1 U31 ( .A1(state_1_), .A2(n2), .ZN(n42) );
  NOR2_X2 U32 ( .A1(n3), .A2(n43), .ZN(tx_link_out[0]) );
  NOR2_X2 U33 ( .A1(n3), .A2(n44), .ZN(tx_link_out[6]) );
  NOR2_X2 U34 ( .A1(n3), .A2(n45), .ZN(tx_link_out[8]) );
  OR2_X2 U35 ( .A1(n2), .A2(state_1_), .ZN(n1) );
  AND2_X2 U36 ( .A1(n2), .A2(tx_start), .ZN(next_state_0_) );
  MUX2_X1 U37 ( .A(n13), .B(data_in[10]), .S(next_state_0_), .Z(n33) );
  MUX2_X1 U38 ( .A(n11), .B(data_in[9]), .S(next_state_0_), .Z(n32) );
  MUX2_X1 U39 ( .A(n9), .B(data_in[8]), .S(next_state_0_), .Z(n31) );
  MUX2_X1 U40 ( .A(n7), .B(data_in[7]), .S(next_state_0_), .Z(n30) );
  MUX2_X1 U41 ( .A(n5), .B(data_in[6]), .S(next_state_0_), .Z(n29) );
  MUX2_X1 U42 ( .A(data_input[5]), .B(data_in[5]), .S(next_state_0_), .Z(n28)
         );
  MUX2_X1 U43 ( .A(data_input[4]), .B(data_in[4]), .S(next_state_0_), .Z(n27)
         );
  MUX2_X1 U44 ( .A(n39), .B(data_in[3]), .S(next_state_0_), .Z(n26) );
  MUX2_X1 U45 ( .A(data_input[2]), .B(data_in[2]), .S(next_state_0_), .Z(n25)
         );
  MUX2_X1 U46 ( .A(n37), .B(data_in[1]), .S(next_state_0_), .Z(n24) );
  MUX2_X1 U47 ( .A(n35), .B(data_in[0]), .S(next_state_0_), .Z(n23) );
  MUX2_X1 U48 ( .A(n16), .B(parity_bits[2]), .S(next_state_0_), .Z(n21) );
  MUX2_X1 U49 ( .A(input_parity[1]), .B(parity_bits[1]), .S(next_state_0_), 
        .Z(n20) );
  MUX2_X1 U50 ( .A(input_parity[0]), .B(parity_bits[0]), .S(next_state_0_), 
        .Z(n19) );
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
         n17, n18, n19, n20;

  XNOR2_X1 U1 ( .A(data_in[3]), .B(data_in[14]), .ZN(n1) );
  XNOR2_X1 U2 ( .A(data_in[0]), .B(data_in[12]), .ZN(n2) );
  XNOR2_X1 U3 ( .A(n2), .B(n4), .ZN(n3) );
  XNOR2_X1 U4 ( .A(n6), .B(n1), .ZN(n5) );
  INV_X1 U5 ( .A(n19), .ZN(n6) );
  INV_X1 U6 ( .A(n15), .ZN(n4) );
  XNOR2_X1 U7 ( .A(n20), .B(n3), .ZN(S[0]) );
  XNOR2_X1 U8 ( .A(n20), .B(n5), .ZN(S[3]) );
  XOR2_X1 U9 ( .A(data_in[5]), .B(data_in[6]), .Z(n8) );
  XNOR2_X1 U10 ( .A(n8), .B(data_in[11]), .ZN(n7) );
  XNOR2_X1 U11 ( .A(n7), .B(data_in[4]), .ZN(n20) );
  XOR2_X1 U12 ( .A(data_in[7]), .B(data_in[9]), .Z(n15) );
  XOR2_X1 U13 ( .A(data_in[10]), .B(data_in[8]), .Z(n19) );
  XNOR2_X1 U14 ( .A(n8), .B(n19), .ZN(n12) );
  XOR2_X1 U15 ( .A(data_in[1]), .B(data_in[13]), .Z(n10) );
  XNOR2_X1 U16 ( .A(data_in[7]), .B(data_in[12]), .ZN(n9) );
  XNOR2_X1 U17 ( .A(n10), .B(n9), .ZN(n11) );
  XNOR2_X1 U18 ( .A(n12), .B(n11), .ZN(S[1]) );
  XOR2_X1 U19 ( .A(data_in[2]), .B(data_in[14]), .Z(n14) );
  XNOR2_X1 U20 ( .A(data_in[8]), .B(data_in[13]), .ZN(n13) );
  XNOR2_X1 U21 ( .A(n14), .B(n13), .ZN(n16) );
  XOR2_X1 U22 ( .A(n16), .B(n15), .Z(n18) );
  XNOR2_X1 U23 ( .A(data_in[6]), .B(data_in[11]), .ZN(n17) );
  XNOR2_X1 U24 ( .A(n18), .B(n17), .ZN(S[2]) );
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
         n45, n46, n47, n48;
  wire   [1:0] cs;
  wire   [14:0] data_in;

  DFFR_X1 S_reg_3_ ( .D(input_s[3]), .CK(clk), .RN(rst_n), .QN(n39) );
  DFFR_X1 S_reg_2_ ( .D(input_s[2]), .CK(clk), .RN(rst_n), .QN(n38) );
  DFFR_X1 S_reg_1_ ( .D(input_s[1]), .CK(clk), .RN(rst_n), .QN(n37) );
  DFFR_X1 S_reg_0_ ( .D(input_s[0]), .CK(clk), .RN(rst_n), .QN(n36) );
  DFFR_X1 data_in_reg_12_ ( .D(rx_link_in[12]), .CK(clk), .RN(rst_n), .Q(
        data_in[12]), .QN(n29) );
  DFFR_X1 data_in_reg_8_ ( .D(rx_link_in[8]), .CK(clk), .RN(rst_n), .Q(
        data_in[8]), .QN(n28) );
  DFFR_X1 data_in_reg_6_ ( .D(rx_link_in[6]), .CK(clk), .RN(rst_n), .Q(
        data_in[6]), .QN(n25) );
  DFFR_X1 data_in_reg_4_ ( .D(rx_link_in[4]), .CK(clk), .RN(rst_n), .Q(
        data_in[4]), .QN(n26) );
  DFFS_X1 cs_reg_1_ ( .D(n2), .CK(clk), .SN(rst_n), .QN(cs[1]) );
  DFFS_X1 cs_reg_0_ ( .D(n22), .CK(clk), .SN(rst_n), .QN(cs[0]) );
  DFFS_X1 data_in_reg_10_ ( .D(n20), .CK(clk), .SN(rst_n), .Q(n15), .QN(
        data_in[10]) );
  DFFS_X1 data_in_reg_5_ ( .D(n19), .CK(clk), .SN(rst_n), .Q(n42), .QN(
        data_in[5]) );
  DFFS_X1 data_in_reg_9_ ( .D(n10), .CK(clk), .SN(rst_n), .Q(n11), .QN(
        data_in[9]) );
  DFFS_X1 data_in_reg_7_ ( .D(n21), .CK(clk), .SN(rst_n), .Q(n43), .QN(
        data_in[7]) );
  DFFS_X1 data_in_reg_14_ ( .D(n17), .CK(clk), .SN(rst_n), .Q(n14), .QN(
        data_in[14]) );
  DFFS_X1 data_in_reg_13_ ( .D(n9), .CK(clk), .SN(rst_n), .Q(n27), .QN(
        data_in[13]) );
  DFFS_X1 data_in_reg_11_ ( .D(n16), .CK(clk), .SN(rst_n), .Q(n7), .QN(
        data_in[11]) );
  DFFR_X1 data_in_reg_3_ ( .D(rx_link_in[3]), .CK(clk), .RN(rst_n), .QN(n5) );
  DFFR_X1 data_in_reg_2_ ( .D(rx_link_in[2]), .CK(clk), .RN(rst_n), .QN(n6) );
  DFFR_X1 data_in_reg_1_ ( .D(rx_link_in[1]), .CK(clk), .RN(rst_n), .QN(n13)
         );
  DFFR_X1 data_in_reg_0_ ( .D(rx_link_in[0]), .CK(clk), .RN(rst_n), .Q(
        data_in[0]) );
  AND4_X1 U3 ( .A1(n27), .A2(n7), .A3(n14), .A4(n15), .ZN(n34) );
  AND4_X1 U4 ( .A1(n5), .A2(n6), .A3(n43), .A4(n13), .ZN(n35) );
  AND4_X1 U5 ( .A1(n3), .A2(data_in[12]), .A3(data_in[4]), .A4(n8), .ZN(n1) );
  AND4_X1 U6 ( .A1(data_in[14]), .A2(data_in[11]), .A3(data_in[7]), .A4(
        data_in[10]), .ZN(n3) );
  AND4_X2 U7 ( .A1(n36), .A2(n37), .A3(n38), .A4(n39), .ZN(n46) );
  AND3_X2 U8 ( .A1(n40), .A2(n46), .A3(data_in[13]), .ZN(n24) );
  NAND2_X1 U9 ( .A1(n46), .A2(n4), .ZN(n23) );
  AND2_X1 U10 ( .A1(data_in[9]), .A2(data_in[5]), .ZN(n8) );
  INV_X1 U11 ( .A(n47), .ZN(n4) );
  NAND2_X2 U12 ( .A1(n18), .A2(n30), .ZN(rx_error) );
  NAND3_X1 U13 ( .A1(n44), .A2(n31), .A3(n45), .ZN(n18) );
  INV_X1 U14 ( .A(rx_link_in[13]), .ZN(n9) );
  INV_X1 U15 ( .A(rx_link_in[9]), .ZN(n10) );
  AND2_X1 U16 ( .A1(n12), .A2(n11), .ZN(n32) );
  NOR2_X1 U17 ( .A1(n33), .A2(data_in[5]), .ZN(n12) );
  INV_X1 U18 ( .A(rx_link_in[11]), .ZN(n16) );
  INV_X1 U19 ( .A(rx_link_in[14]), .ZN(n17) );
  INV_X1 U20 ( .A(rx_link_in[5]), .ZN(n19) );
  INV_X1 U21 ( .A(rx_link_in[10]), .ZN(n20) );
  INV_X1 U22 ( .A(rx_link_in[7]), .ZN(n21) );
  AND2_X1 U23 ( .A1(n18), .A2(n2), .ZN(n22) );
  NAND4_X1 U24 ( .A1(n35), .A2(n34), .A3(n32), .A4(n41), .ZN(n31) );
  NAND2_X2 U25 ( .A1(n2), .A2(n23), .ZN(rx_valid) );
  NAND2_X1 U26 ( .A1(n1), .A2(n24), .ZN(n44) );
  NAND3_X1 U27 ( .A1(n1), .A2(n24), .A3(n45), .ZN(n2) );
  NAND2_X1 U28 ( .A1(n26), .A2(n29), .ZN(n33) );
  NOR2_X1 U29 ( .A1(n47), .A2(n11), .ZN(rx_data[5]) );
  NOR2_X1 U30 ( .A1(n47), .A2(n43), .ZN(rx_data[3]) );
  NOR2_X1 U31 ( .A1(n47), .A2(n42), .ZN(rx_data[1]) );
  NAND2_X2 U32 ( .A1(cs[0]), .A2(cs[1]), .ZN(n47) );
  NOR2_X1 U33 ( .A1(n47), .A2(n27), .ZN(rx_data[9]) );
  NOR2_X1 U34 ( .A1(n47), .A2(n29), .ZN(rx_data[8]) );
  NOR2_X1 U35 ( .A1(n47), .A2(n7), .ZN(rx_data[7]) );
  NOR2_X1 U36 ( .A1(n47), .A2(n15), .ZN(rx_data[6]) );
  NOR2_X1 U37 ( .A1(n47), .A2(n14), .ZN(rx_data[10]) );
  NOR2_X1 U38 ( .A1(n47), .A2(n25), .ZN(rx_data[2]) );
  NOR2_X1 U39 ( .A1(n47), .A2(n26), .ZN(rx_data[0]) );
  NOR2_X1 U40 ( .A1(n47), .A2(n28), .ZN(rx_data[4]) );
  NAND2_X1 U41 ( .A1(n4), .A2(n48), .ZN(n30) );
  NOR2_X1 U42 ( .A1(cs[0]), .A2(cs[1]), .ZN(n45) );
  NOR2_X1 U43 ( .A1(data_in[6]), .A2(data_in[8]), .ZN(n40) );
  NOR3_X1 U44 ( .A1(data_in[6]), .A2(data_in[8]), .A3(data_in[0]), .ZN(n41) );
  INV_X1 U45 ( .A(n46), .ZN(n48) );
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

  tx_top u_tx ( .clk(clk), .rst_n(rst_n), .data_in(tx_data), .tx_start(
        tx_start), .tx_busy(tx_busy), .tx_link_out(tx_link_out) );
  rx_top u_rx ( .clk(clk), .rst_n(rst_n), .rx_link_in(rx_link_in), .rx_data({
        n12, n13, n14, n15, n16, n17, n18, n19, n20, n21, n22}), .rx_valid(
        rx_valid), .rx_error(rx_error) );
  BUF_X1 U1 ( .A(n14), .Z(rx_data[8]) );
  BUF_X1 U2 ( .A(n17), .Z(rx_data[5]) );
  BUF_X1 U3 ( .A(n16), .Z(rx_data[6]) );
  BUF_X1 U4 ( .A(n18), .Z(rx_data[4]) );
  BUF_X1 U5 ( .A(n12), .Z(rx_data[10]) );
  BUF_X1 U6 ( .A(n13), .Z(rx_data[9]) );
  BUF_X1 U7 ( .A(n20), .Z(rx_data[2]) );
  BUF_X1 U8 ( .A(n21), .Z(rx_data[1]) );
  BUF_X1 U9 ( .A(n15), .Z(rx_data[7]) );
  BUF_X1 U10 ( .A(n19), .Z(rx_data[3]) );
  BUF_X1 U11 ( .A(n22), .Z(rx_data[0]) );
endmodule

