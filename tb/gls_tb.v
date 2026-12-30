`timescale 1ns/1ps
`default_nettype wire

module gls_tb;
`ifdef CLK_PERIOD
    parameter real CLK_PERIOD = `CLK_PERIOD;
`else
    parameter real CLK_PERIOD = 1.45;
`endif
    localparam real T_IN  = 0.20 * CLK_PERIOD;
    localparam real T_CHK = 0.80 * CLK_PERIOD;
    localparam real T_RST = 0.76 * CLK_PERIOD;

    reg         clk;
    reg         rst_n;
    reg         tx_start;
    reg  [10:0] tx_data;
    reg  [14:0] rx_link_in;
    wire        tx_busy;
    wire [14:0] tx_link_out;
    wire [10:0] rx_data;
    wire        rx_valid;
    wire        rx_error;

    integer pass_cnt = 0;
    integer fail_cnt = 0;
    integer fd;

    transceiver_top u_dut (
        .clk         (clk),
        .rst_n       (rst_n),
        .tx_start    (tx_start),
        .tx_data     (tx_data),
        .rx_link_in  (rx_link_in),
        .tx_busy     (tx_busy),
        .tx_link_out (tx_link_out),
        .rx_data     (rx_data),
        .rx_valid    (rx_valid),
        .rx_error    (rx_error)
    );

`ifdef SDF_FILE
    initial begin
        $sdf_annotate(`SDF_FILE, u_dut, , , "MAXIMUM");
    end
`endif

    initial clk = 1'b0;
    always #(CLK_PERIOD/2.0) clk = ~clk;

    task run_pkt;
        input [10:0]    pkt_data;
        input [14:0]    hdr_err;
        input [14:0]    pld_err;
        input [8*32-1:0] name;
        reg   [14:0]    tx_hdr;
        reg   [14:0]    tx_pld;
        reg             exp_hv, exp_he, exp_pv, exp_pe;
        begin
            // Cycle 0: Drive tx_start and payload data at 0.20 * CLK_PERIOD after posedge
            #(T_IN);
            tx_data    = pkt_data;
            tx_start   = 1'b1;
            rx_link_in = 15'd0;

            // Cycle 1: TX samples data_in, outputs HDR on tx_link_out; capture at T_CHK
            @(posedge clk);
            #(T_IN);
            tx_start = 1'b0;
            #(T_CHK - T_IN);
            tx_hdr   = tx_link_out;

            // Cycle 2: Drive HDR (with optional error) on rx_link_in at T_IN; capture TX PAYLOAD at T_CHK
            @(posedge clk);
            #(T_IN);
            rx_link_in = tx_hdr ^ hdr_err;
            #(T_CHK - T_IN);
            tx_pld     = tx_link_out;

            // Cycle 3: RX captures HDR at posedge; drive PAYLOAD at T_IN; check HDR outputs at T_CHK
            @(posedge clk);
            #(T_IN);
            rx_link_in = tx_pld ^ pld_err;
            #(T_CHK - T_IN);
            exp_hv     = (hdr_err == 15'd0);
            exp_he     = (hdr_err != 15'd0);
            if (rx_valid === exp_hv && rx_error === exp_he) begin
                pass_cnt = pass_cnt + 1;
            end else begin
                $display("FAIL %0s HDR: v=%b (exp %b) e=%b (exp %b) @ %0t",
                         name, rx_valid, exp_hv, rx_error, exp_he, $time);
                fail_cnt = fail_cnt + 1;
            end

            // Cycle 4: RX evaluates PAYLOAD at posedge; check PLD outputs at T_CHK
            @(posedge clk);
            #(T_IN);
            rx_link_in = 15'd0;
            #(T_CHK - T_IN);
            if (hdr_err != 15'd0) begin
                exp_pv = 1'b0;
                exp_pe = 1'b0;
            end else if (pld_err == 15'd0) begin
                exp_pv = 1'b1;
                exp_pe = 1'b0;
            end else begin
                exp_pv = 1'b0;
                exp_pe = 1'b1;
            end

            if (rx_valid === exp_pv && rx_error === exp_pe && (!exp_pv || rx_data === pkt_data)) begin
                pass_cnt = pass_cnt + 1;
            end else begin
                $display("FAIL %0s PLD: v=%b (exp %b) e=%b (exp %b) d=0x%03h (exp 0x%03h) @ %0t",
                         name, rx_valid, exp_pv, rx_error, exp_pe, rx_data, pkt_data, $time);
                fail_cnt = fail_cnt + 1;
            end

            $fwrite(fd, "%0s,%0d,%0d,%0d,%0d,%0d,%0d\n",
                    name, pkt_data, tx_pld, pld_err, rx_data, rx_valid, rx_error);
            @(posedge clk);
        end
    endtask

    initial begin
        $dumpfile("tb/gls_tb.vcd");
        $dumpvars(0, gls_tb);

        fd = $fopen("tb/gls_results.csv", "w");
        $fwrite(fd, "test_name,data_in,tx_codeword,err_mask,rx_data,rx_valid,rx_error\n");

        rst_n      = 1'b0;
        tx_start   = 1'b0;
        tx_data    = 11'd0;
        rx_link_in = 15'd0;
        repeat (3) @(posedge clk);
        #(T_RST);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        // Clean packet cases
        run_pkt(11'h000, 15'd0,    15'd0,    "Clean_Zero");
        run_pkt(11'h2A5, 15'd0,    15'd0,    "Clean_2A5");
        run_pkt(11'h555, 15'd0,    15'd0,    "Clean_555");
        run_pkt(11'h7FF, 15'd0,    15'd0,    "Clean_7FF");

        // Payload equals header without false triggering
        run_pkt(11'h7EB, 15'd0,    15'd0,    "Payload_Equals_Header");

        // 1-bit payload errors
        run_pkt(11'h3C9, 15'd0,    15'h0001, "Payload_1bit_Parity0");
        run_pkt(11'h3C9, 15'd0,    15'h0010, "Payload_1bit_Data0");
        run_pkt(11'h3C9, 15'd0,    15'h4000, "Payload_1bit_Data10");

        // 2-bit payload errors
        run_pkt(11'h4D2, 15'd0,    15'h0003, "Payload_2bit_Parity");
        run_pkt(11'h4D2, 15'd0,    15'h0050, "Payload_2bit_Data");
        run_pkt(11'h4D2, 15'd0,    15'h2004, "Payload_2bit_Mixed");

        // 1-bit and 2-bit header errors
        run_pkt(11'h123, 15'h0008, 15'd0,    "Header_1bit_Error");
        run_pkt(11'h123, 15'h0018, 15'd0,    "Header_2bit_Error");
        run_pkt(11'h6B4, 15'h0005, 15'd0,    "Header_2bit_Parity");

        $fclose(fd);
        $display("GLS TB: PASS=%0d FAIL=%0d", pass_cnt, fail_cnt);
        if (fail_cnt != 0) $fatal(1, "GLS TB FAILED");
        $finish;
    end
endmodule
