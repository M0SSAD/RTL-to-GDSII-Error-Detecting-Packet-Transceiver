
module parity_generator ( data_in, parity_bits );
  input [10:0] data_in;
  output [3:0] parity_bits;
  wire   n1, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14, n15, n16
;

  XNOR2_X1 U1 ( .A(data_in[2]), .B(data_in[7]), .ZN(n14) );
  XOR2_X1 U2 ( .A(data_in[2]), .B(data_in[1]), .Z(n9) );
  XNOR2_X1 U3 ( .A(n16), .B(n8), .ZN(n1) );
  XNOR2_X1 U4 ( .A(n1), .B(n7), .ZN(parity_bits[3]) );
  XNOR2_X1 U5 ( .A(n3), .B(n2), .ZN(parity_bits[1]) );
  XNOR2_X1 U6 ( .A(n10), .B(n9), .ZN(n3) );
  XNOR2_X1 U7 ( .A(n16), .B(data_in[3]), .ZN(n2) );
  XNOR2_X1 U8 ( .A(n6), .B(n4), .ZN(parity_bits[0]) );
  XNOR2_X1 U9 ( .A(n5), .B(data_in[8]), .ZN(n4) );
  XNOR2_X1 U10 ( .A(data_in[0]), .B(data_in[7]), .ZN(n5) );
  XNOR2_X1 U11 ( .A(n9), .B(n12), .ZN(n6) );
  XNOR2_X1 U12 ( .A(data_in[0]), .B(data_in[10]), .ZN(n7) );
  XNOR2_X1 U13 ( .A(n14), .B(data_in[1]), .ZN(n8) );
  XOR2_X1 U14 ( .A(data_in[3]), .B(data_in[5]), .Z(n12) );
  XOR2_X1 U15 ( .A(data_in[9]), .B(data_in[8]), .Z(n10) );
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
         n10, n11, n12, n13, n14, n15, n16, n17, n18;
  wire   [10:0] data_input;
  wire   [3:0] input_parity;

  DFFR_X1 state_reg_0_ ( .D(next_state_0_), .CK(clk), .RN(rst_n), .QN(n2) );
  DFFS_X1 state_reg_1_ ( .D(n1), .CK(clk), .SN(rst_n), .QN(state_1_) );
  DFFR_X1 data_input_reg_10_ ( .D(n33), .CK(clk), .RN(rst_n), .Q(
        data_input[10]), .QN(n11) );
  DFFR_X1 data_input_reg_9_ ( .D(n32), .CK(clk), .RN(rst_n), .Q(data_input[9]), 
        .QN(n10) );
  DFFR_X1 data_input_reg_8_ ( .D(n31), .CK(clk), .RN(rst_n), .Q(data_input[8]), 
        .QN(n9) );
  DFFR_X1 data_input_reg_7_ ( .D(n30), .CK(clk), .RN(rst_n), .Q(data_input[7]), 
        .QN(n8) );
  DFFR_X1 data_input_reg_6_ ( .D(n29), .CK(clk), .RN(rst_n), .Q(data_input[6]), 
        .QN(n7) );
  DFFR_X1 data_input_reg_5_ ( .D(n28), .CK(clk), .RN(rst_n), .Q(data_input[5]), 
        .QN(n17) );
  DFFR_X1 data_input_reg_4_ ( .D(n27), .CK(clk), .RN(rst_n), .Q(data_input[4]), 
        .QN(n5) );
  DFFR_X1 data_input_reg_3_ ( .D(n26), .CK(clk), .RN(rst_n), .Q(data_input[3]), 
        .QN(n16) );
  DFFR_X1 data_input_reg_2_ ( .D(n25), .CK(clk), .RN(rst_n), .Q(data_input[2]), 
        .QN(n4) );
  DFFR_X1 data_input_reg_1_ ( .D(n24), .CK(clk), .RN(rst_n), .Q(data_input[1]), 
        .QN(n15) );
  DFFR_X1 data_input_reg_0_ ( .D(n23), .CK(clk), .RN(rst_n), .Q(data_input[0]), 
        .QN(n14) );
  DFFR_X1 input_parity_reg_3_ ( .D(n22), .CK(clk), .RN(rst_n), .Q(
        input_parity[3]), .QN(n6) );
  DFFR_X1 input_parity_reg_2_ ( .D(n21), .CK(clk), .RN(rst_n), .Q(
        input_parity[2]), .QN(n13) );
  DFFR_X1 input_parity_reg_1_ ( .D(n20), .CK(clk), .RN(rst_n), .Q(
        input_parity[1]), .QN(n12) );
  DFFR_X1 input_parity_reg_0_ ( .D(n19), .CK(clk), .RN(rst_n), .Q(
        input_parity[0]), .QN(n3) );
  MUX2_X2 U3 ( .A(input_parity[2]), .B(parity_bits[2]), .S(next_state_0_), .Z(
        n21) );
  MUX2_X1 U4 ( .A(input_parity[3]), .B(parity_bits[3]), .S(next_state_0_), .Z(
        n22) );
  NOR2_X2 U5 ( .A1(n3), .A2(n18), .ZN(tx_link_out[0]) );
  OR2_X2 U6 ( .A1(n2), .A2(state_1_), .ZN(n1) );
  AND2_X2 U7 ( .A1(n2), .A2(tx_start), .ZN(next_state_0_) );
  NAND2_X2 U8 ( .A1(n2), .A2(state_1_), .ZN(n18) );
  MUX2_X1 U9 ( .A(data_input[10]), .B(data_in[10]), .S(next_state_0_), .Z(n33)
         );
  MUX2_X1 U10 ( .A(data_input[9]), .B(data_in[9]), .S(next_state_0_), .Z(n32)
         );
  MUX2_X1 U11 ( .A(data_input[8]), .B(data_in[8]), .S(next_state_0_), .Z(n31)
         );
  MUX2_X1 U12 ( .A(data_input[7]), .B(data_in[7]), .S(next_state_0_), .Z(n30)
         );
  MUX2_X1 U13 ( .A(data_input[6]), .B(data_in[6]), .S(next_state_0_), .Z(n29)
         );
  MUX2_X1 U14 ( .A(data_input[5]), .B(data_in[5]), .S(next_state_0_), .Z(n28)
         );
  MUX2_X1 U15 ( .A(data_input[4]), .B(data_in[4]), .S(next_state_0_), .Z(n27)
         );
  MUX2_X1 U16 ( .A(data_input[3]), .B(data_in[3]), .S(next_state_0_), .Z(n26)
         );
  MUX2_X1 U17 ( .A(data_input[2]), .B(data_in[2]), .S(next_state_0_), .Z(n25)
         );
  MUX2_X1 U18 ( .A(data_input[1]), .B(data_in[1]), .S(next_state_0_), .Z(n24)
         );
  MUX2_X1 U19 ( .A(data_input[0]), .B(data_in[0]), .S(next_state_0_), .Z(n23)
         );
  MUX2_X1 U20 ( .A(input_parity[1]), .B(parity_bits[1]), .S(next_state_0_), 
        .Z(n20) );
  MUX2_X1 U21 ( .A(input_parity[0]), .B(parity_bits[0]), .S(next_state_0_), 
        .Z(n19) );
  NAND2_X1 U22 ( .A1(n1), .A2(n18), .ZN(tx_busy) );
  OAI21_X1 U23 ( .B1(n7), .B2(n18), .A(n1), .ZN(tx_link_out[10]) );
  OAI21_X1 U24 ( .B1(n8), .B2(n18), .A(n1), .ZN(tx_link_out[11]) );
  OAI21_X1 U25 ( .B1(n9), .B2(n18), .A(n1), .ZN(tx_link_out[12]) );
  OAI21_X1 U26 ( .B1(n10), .B2(n18), .A(n1), .ZN(tx_link_out[13]) );
  OAI21_X1 U27 ( .B1(n11), .B2(n18), .A(n1), .ZN(tx_link_out[14]) );
  OAI21_X1 U28 ( .B1(n12), .B2(n18), .A(n1), .ZN(tx_link_out[1]) );
  OAI21_X1 U29 ( .B1(n13), .B2(n18), .A(n1), .ZN(tx_link_out[2]) );
  OAI21_X1 U30 ( .B1(n6), .B2(n18), .A(n1), .ZN(tx_link_out[3]) );
  OAI21_X1 U31 ( .B1(n14), .B2(n18), .A(n1), .ZN(tx_link_out[4]) );
  OAI21_X1 U32 ( .B1(n15), .B2(n18), .A(n1), .ZN(tx_link_out[5]) );
  NOR2_X1 U33 ( .A1(n4), .A2(n18), .ZN(tx_link_out[6]) );
  OAI21_X1 U34 ( .B1(n16), .B2(n18), .A(n1), .ZN(tx_link_out[7]) );
  NOR2_X1 U35 ( .A1(n5), .A2(n18), .ZN(tx_link_out[8]) );
  OAI21_X1 U36 ( .B1(n17), .B2(n18), .A(n1), .ZN(tx_link_out[9]) );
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
  wire   n18, n1, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14, n15,
         n16, n17, n19, n20, n21, n22, n23, n24, n25, n26, n27, n28, n29, n30,
         n31, n32, n33, n34, n35, n36, n37, n38, n39, n40, n41, n42, n43, n44,
         n45, n46, n47, n48, n49, n50, n51, n52, n53, n54;
  wire   [1:0] cs;
  wire   [14:0] data_in;

  DFFR_X1 S_reg_3_ ( .D(input_s[3]), .CK(clk), .RN(rst_n), .QN(n49) );
  DFFR_X1 S_reg_2_ ( .D(input_s[2]), .CK(clk), .RN(rst_n), .QN(n48) );
  DFFR_X1 S_reg_1_ ( .D(input_s[1]), .CK(clk), .RN(rst_n), .QN(n47) );
  DFFR_X1 S_reg_0_ ( .D(input_s[0]), .CK(clk), .RN(rst_n), .QN(n46) );
  DFFR_X1 data_in_reg_14_ ( .D(rx_link_in[14]), .CK(clk), .RN(rst_n), .Q(
        data_in[14]), .QN(n32) );
  DFFR_X1 data_in_reg_13_ ( .D(rx_link_in[13]), .CK(clk), .RN(rst_n), .Q(
        data_in[13]), .QN(n37) );
  DFFR_X1 data_in_reg_12_ ( .D(rx_link_in[12]), .CK(clk), .RN(rst_n), .Q(
        data_in[12]), .QN(n35) );
  DFFR_X1 data_in_reg_11_ ( .D(rx_link_in[11]), .CK(clk), .RN(rst_n), .Q(
        data_in[11]), .QN(n41) );
  DFFR_X1 data_in_reg_9_ ( .D(rx_link_in[9]), .CK(clk), .RN(rst_n), .Q(
        data_in[9]), .QN(n43) );
  DFFR_X1 data_in_reg_8_ ( .D(rx_link_in[8]), .CK(clk), .RN(rst_n), .Q(
        data_in[8]), .QN(n42) );
  DFFR_X1 data_in_reg_7_ ( .D(rx_link_in[7]), .CK(clk), .RN(rst_n), .Q(
        data_in[7]), .QN(n39) );
  DFFR_X1 data_in_reg_6_ ( .D(rx_link_in[6]), .CK(clk), .RN(rst_n), .Q(
        data_in[6]), .QN(n36) );
  DFFR_X1 data_in_reg_5_ ( .D(rx_link_in[5]), .CK(clk), .RN(rst_n), .Q(
        data_in[5]), .QN(n38) );
  DFFR_X1 data_in_reg_4_ ( .D(rx_link_in[4]), .CK(clk), .RN(rst_n), .Q(
        data_in[4]), .QN(n34) );
  DFFR_X1 data_in_reg_3_ ( .D(rx_link_in[3]), .CK(clk), .RN(rst_n), .Q(
        data_in[3]) );
  DFFR_X1 data_in_reg_2_ ( .D(rx_link_in[2]), .CK(clk), .RN(rst_n), .Q(
        data_in[2]) );
  DFFR_X1 data_in_reg_1_ ( .D(rx_link_in[1]), .CK(clk), .RN(rst_n), .Q(
        data_in[1]) );
  DFFR_X1 data_in_reg_0_ ( .D(rx_link_in[0]), .CK(clk), .RN(rst_n), .Q(
        data_in[0]) );
  DFFS_X1 cs_reg_1_ ( .D(n33), .CK(clk), .SN(rst_n), .Q(n15), .QN(cs[1]) );
  DFFS_X1 cs_reg_0_ ( .D(n3), .CK(clk), .SN(rst_n), .Q(n14), .QN(cs[0]) );
  DFFR_X1 data_in_reg_10_ ( .D(rx_link_in[10]), .CK(clk), .RN(rst_n), .Q(
        data_in[10]), .QN(n40) );
  INV_X1 U3 ( .A(n40), .ZN(n1) );
  AND4_X2 U4 ( .A1(data_in[9]), .A2(data_in[11]), .A3(data_in[14]), .A4(
        data_in[4]), .ZN(n2) );
  NAND2_X2 U5 ( .A1(n4), .A2(n31), .ZN(rx_valid) );
  NOR2_X1 U6 ( .A1(cs[0]), .A2(cs[1]), .ZN(n51) );
  AND2_X1 U7 ( .A1(n22), .A2(n37), .ZN(n25) );
  CLKBUF_X1 U8 ( .A(n52), .Z(n5) );
  AND2_X1 U9 ( .A1(n33), .A2(n12), .ZN(n3) );
  AND2_X2 U10 ( .A1(n28), .A2(n51), .ZN(n27) );
  AND2_X2 U11 ( .A1(n52), .A2(data_in[13]), .ZN(n28) );
  AND4_X2 U12 ( .A1(n46), .A2(n47), .A3(n48), .A4(n49), .ZN(n52) );
  NAND4_X2 U13 ( .A1(n27), .A2(n11), .A3(n21), .A4(n2), .ZN(n4) );
  NOR2_X2 U14 ( .A1(data_in[6]), .A2(data_in[8]), .ZN(n21) );
  INV_X1 U15 ( .A(n38), .ZN(n6) );
  INV_X1 U16 ( .A(n43), .ZN(n7) );
  INV_X1 U17 ( .A(n39), .ZN(n8) );
  INV_X1 U18 ( .A(n41), .ZN(n9) );
  INV_X1 U19 ( .A(n32), .ZN(n10) );
  AND4_X1 U20 ( .A1(data_in[12]), .A2(data_in[10]), .A3(data_in[5]), .A4(
        data_in[7]), .ZN(n11) );
  CLKBUF_X1 U21 ( .A(n18), .Z(n12) );
  AND4_X2 U22 ( .A1(data_in[9]), .A2(data_in[11]), .A3(data_in[14]), .A4(
        data_in[4]), .ZN(n30) );
  AND4_X2 U23 ( .A1(data_in[12]), .A2(n1), .A3(n6), .A4(n8), .ZN(n29) );
  NAND2_X1 U24 ( .A1(n5), .A2(n13), .ZN(n31) );
  INV_X1 U25 ( .A(n53), .ZN(n13) );
  BUF_X1 U26 ( .A(n4), .Z(n33) );
  AND2_X1 U27 ( .A1(n17), .A2(n16), .ZN(n26) );
  NOR2_X1 U28 ( .A1(n20), .A2(n19), .ZN(n16) );
  NOR2_X1 U29 ( .A1(data_in[2]), .A2(data_in[3]), .ZN(n45) );
  NOR2_X1 U30 ( .A1(data_in[1]), .A2(n7), .ZN(n17) );
  NAND2_X1 U31 ( .A1(n34), .A2(n38), .ZN(n19) );
  OR2_X2 U32 ( .A1(n14), .A2(n15), .ZN(n53) );
  NAND3_X1 U33 ( .A1(n35), .A2(n39), .A3(n40), .ZN(n20) );
  NAND4_X1 U34 ( .A1(n30), .A2(n28), .A3(n21), .A4(n29), .ZN(n23) );
  NAND3_X1 U35 ( .A1(n23), .A2(n24), .A3(n51), .ZN(n18) );
  NOR2_X1 U36 ( .A1(n10), .A2(n9), .ZN(n22) );
  NAND2_X2 U37 ( .A1(n18), .A2(n44), .ZN(rx_error) );
  NAND4_X1 U38 ( .A1(n26), .A2(n25), .A3(n45), .A4(n50), .ZN(n24) );
  NOR2_X1 U39 ( .A1(n53), .A2(n35), .ZN(rx_data[8]) );
  NOR2_X1 U40 ( .A1(n53), .A2(n32), .ZN(rx_data[10]) );
  NOR2_X1 U41 ( .A1(n53), .A2(n34), .ZN(rx_data[0]) );
  NOR2_X1 U42 ( .A1(n53), .A2(n37), .ZN(rx_data[9]) );
  NOR2_X1 U43 ( .A1(n53), .A2(n41), .ZN(rx_data[7]) );
  NOR2_X1 U44 ( .A1(n53), .A2(n40), .ZN(rx_data[6]) );
  NOR2_X1 U45 ( .A1(n53), .A2(n43), .ZN(rx_data[5]) );
  NOR2_X1 U46 ( .A1(n53), .A2(n39), .ZN(rx_data[3]) );
  NOR2_X1 U47 ( .A1(n53), .A2(n36), .ZN(rx_data[2]) );
  NOR2_X1 U48 ( .A1(n53), .A2(n38), .ZN(rx_data[1]) );
  NOR2_X1 U49 ( .A1(n53), .A2(n42), .ZN(rx_data[4]) );
  NAND2_X1 U50 ( .A1(n13), .A2(n54), .ZN(n44) );
  NOR3_X1 U51 ( .A1(data_in[6]), .A2(data_in[8]), .A3(data_in[0]), .ZN(n50) );
  INV_X1 U52 ( .A(n5), .ZN(n54) );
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
  wire   n26, n27, n28, n29, n30, n31, n32, n33, n34, n35, n36, n37, n38, n39,
         n40, n41, n42, n43, n44, n45, n46, n47, n48, n49, n50;

  tx_top u_tx ( .clk(clk), .rst_n(rst_n), .data_in(tx_data), .tx_start(
        tx_start), .tx_busy(tx_busy), .tx_link_out({n26, n27, n28, n29, n30, 
        n31, n32, n33, n34, n35, n36, n37, n38, n39, tx_link_out[0]}) );
  rx_top u_rx ( .clk(clk), .rst_n(rst_n), .rx_link_in(rx_link_in), .rx_data({
        n40, n41, n42, n43, n44, n45, n46, n47, n48, n49, n50}), .rx_valid(
        rx_valid), .rx_error(rx_error) );
  BUF_X1 U1 ( .A(n32), .Z(tx_link_out[8]) );
  BUF_X1 U2 ( .A(n34), .Z(tx_link_out[6]) );
  BUF_X2 U3 ( .A(n40), .Z(rx_data[10]) );
  BUF_X2 U4 ( .A(n33), .Z(tx_link_out[7]) );
  BUF_X2 U5 ( .A(n39), .Z(tx_link_out[1]) );
  BUF_X2 U6 ( .A(n41), .Z(rx_data[9]) );
  BUF_X2 U7 ( .A(n37), .Z(tx_link_out[3]) );
  BUF_X2 U8 ( .A(n35), .Z(tx_link_out[5]) );
  BUF_X2 U9 ( .A(n38), .Z(tx_link_out[2]) );
  BUF_X2 U10 ( .A(n36), .Z(tx_link_out[4]) );
  BUF_X2 U11 ( .A(n42), .Z(rx_data[8]) );
  BUF_X2 U12 ( .A(n48), .Z(rx_data[2]) );
  BUF_X2 U13 ( .A(n45), .Z(rx_data[5]) );
  BUF_X2 U14 ( .A(n28), .Z(tx_link_out[12]) );
  BUF_X2 U15 ( .A(n31), .Z(tx_link_out[9]) );
  BUF_X2 U16 ( .A(n43), .Z(rx_data[7]) );
  BUF_X2 U17 ( .A(n44), .Z(rx_data[6]) );
  BUF_X2 U18 ( .A(n46), .Z(rx_data[4]) );
  BUF_X2 U19 ( .A(n50), .Z(rx_data[0]) );
  BUF_X2 U20 ( .A(n29), .Z(tx_link_out[11]) );
  BUF_X2 U21 ( .A(n26), .Z(tx_link_out[14]) );
  BUF_X2 U22 ( .A(n30), .Z(tx_link_out[10]) );
  BUF_X2 U23 ( .A(n47), .Z(rx_data[3]) );
  BUF_X2 U24 ( .A(n49), .Z(rx_data[1]) );
  BUF_X2 U25 ( .A(n27), .Z(tx_link_out[13]) );
endmodule

