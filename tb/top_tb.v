`timescale 1ns/1ps
`default_nettype wire

module top_tb;
    reg clk;
    reg rst_n;
    reg [10:0] data_in;
    reg tx_start;
    wire tx_busy;
    wire [14:0] tx_link_out;
    reg [14:0] err_mask;
    wire [14:0] rx_link_in = tx_link_out ^ err_mask;
    wire [10:0] rx_data;
    wire rx_valid;
    wire rx_error;

    integer pass_cnt = 0;
    integer fail_cnt = 0;
    integer fd;

    tx_top u_tx (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(data_in),
        .tx_start(tx_start),
        .tx_busy(tx_busy),
        .tx_link_out(tx_link_out)
    );

    rx_top u_rx (
        .clk(clk),
        .rst_n(rst_n),
        .rx_link_in(rx_link_in),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .rx_error(rx_error)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task run_pkt;
        input [10:0] pkt_data;
        input [14:0] hdr_err;
        input [14:0] pld_err;
        input [8*32-1:0] name;
        reg [14:0] tx_pld;
        reg exp_hv, exp_he, exp_pv, exp_pe;
        begin
            @(negedge clk);
            data_in = pkt_data;
            tx_start = 1'b1;
            err_mask = 15'd0;

            @(posedge clk);
            @(negedge clk);
            tx_start = 1'b0;
            err_mask = hdr_err;

            @(posedge clk);
            @(negedge clk);
            err_mask = pld_err;
            #1;
            tx_pld = tx_link_out;
            exp_hv = (hdr_err == 15'd0);
            exp_he = (hdr_err != 15'd0);
            if (rx_valid === exp_hv && rx_error === exp_he) pass_cnt = pass_cnt + 1;
            else begin
                $display("FAIL %0s HDR: v=%b e=%b", name, rx_valid, rx_error);
                fail_cnt = fail_cnt + 1;
            end

            @(posedge clk);
            @(negedge clk);
            err_mask = 15'd0;
            #1;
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

            if (rx_valid === exp_pv && rx_error === exp_pe && (!exp_pv || rx_data === pkt_data)) pass_cnt = pass_cnt + 1;
            else begin
                $display("FAIL %0s PLD: v=%b e=%b d=0x%03h", name, rx_valid, rx_error, rx_data);
                fail_cnt = fail_cnt + 1;
            end

            $fwrite(fd, "%0s,%0d,%0d,%0d,%0d,%0d,%0d\n", name, pkt_data, tx_pld, pld_err, rx_data, rx_valid, rx_error);
            @(posedge clk);
        end
    endtask

    initial begin
        $dumpfile("tb/top_tb.vcd");
        $dumpvars(0, top_tb);

        fd = $fopen("tb/rtl_results.csv", "w");
        $fwrite(fd, "test_name,data_in,tx_codeword,err_mask,rx_data,rx_valid,rx_error\n");

        rst_n = 1'b0;
        tx_start = 1'b0;
        data_in = 11'd0;
        err_mask = 15'd0;
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;
        @(posedge clk);

        run_pkt(11'h000, 15'd0, 15'd0, "Clean_Zero");
        run_pkt(11'h2A5, 15'd0, 15'd0, "Clean_2A5");
        run_pkt(11'h555, 15'd0, 15'd0, "Clean_555");
        run_pkt(11'h7FF, 15'd0, 15'd0, "Clean_7FF");
        run_pkt(11'h7EB, 15'd0, 15'd0, "Payload_Equals_Header");
        run_pkt(11'h3C9, 15'd0, 15'h0001, "Payload_1bit_Parity0");
        run_pkt(11'h3C9, 15'd0, 15'h0010, "Payload_1bit_Data0");
        run_pkt(11'h3C9, 15'd0, 15'h4000, "Payload_1bit_Data10");
        run_pkt(11'h4D2, 15'd0, 15'h0003, "Payload_2bit_Parity");
        run_pkt(11'h4D2, 15'd0, 15'h0050, "Payload_2bit_Data");
        run_pkt(11'h4D2, 15'd0, 15'h2004, "Payload_2bit_Mixed");
        run_pkt(11'h123, 15'h0008, 15'd0, "Header_1bit_Error");

        $fclose(fd);
        $display("TOP TB: PASS=%0d FAIL=%0d", pass_cnt, fail_cnt);
        $finish;
    end
endmodule
