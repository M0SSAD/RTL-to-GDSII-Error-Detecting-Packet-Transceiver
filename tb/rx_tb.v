`timescale 1ns/1ps
`default_nettype wire

module rx_tb;
    reg clk;
    reg rst_n;
    reg [14:0] rx_link_in;
    wire [10:0] rx_data;
    wire rx_valid;
    wire rx_error;

    localparam [14:0] HEADER_WORD = {11'h7EB, 4'hE};

    integer pass_cnt = 0;
    integer fail_cnt = 0;

    rx_top dut (
        .clk(clk),
        .rst_n(rst_n),
        .rx_link_in(rx_link_in),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .rx_error(rx_error)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    function [3:0] calc_parity;
        input [10:0] d;
        begin
            calc_parity[3] = d[0]^d[1]^d[2]^d[4]^d[6]^d[7]^d[10];
            calc_parity[2] = d[2]^d[3]^d[4]^d[5]^d[7]^d[9]^d[10];
            calc_parity[1] = d[1]^d[2]^d[3]^d[4]^d[6]^d[8]^d[9];
            calc_parity[0] = d[0]^d[1]^d[2]^d[3]^d[5]^d[7]^d[8];
        end
    endfunction

    task send_pkt;
        input [14:0] hdr;
        input [14:0] pld;
        input exp_hv;
        input exp_he;
        input exp_pv;
        input exp_pe;
        input [10:0] exp_d;
        begin
            @(negedge clk);
            rx_link_in = hdr;
            @(posedge clk);

            @(negedge clk);
            rx_link_in = pld;
            #1;
            if (rx_valid === exp_hv && rx_error === exp_he) pass_cnt = pass_cnt + 1;
            else begin
                $display("FAIL HDR: v=%b e=%b (exp %b %b)", rx_valid, rx_error, exp_hv, exp_he);
                fail_cnt = fail_cnt + 1;
            end

            @(posedge clk);
            @(negedge clk);
            rx_link_in = 15'd0;
            #1;
            if (rx_valid === exp_pv && rx_error === exp_pe && rx_data === exp_d) pass_cnt = pass_cnt + 1;
            else begin
                $display("FAIL PLD: v=%b e=%b d=0x%03h (exp %b %b 0x%03h)", rx_valid, rx_error, rx_data, exp_pv, exp_pe, exp_d);
                fail_cnt = fail_cnt + 1;
            end

            @(posedge clk);
            #1;
            if (rx_valid === 1'b0 && rx_error === 1'b0) pass_cnt = pass_cnt + 1;
            else fail_cnt = fail_cnt + 1;
        end
    endtask

    integer b, b1, b2;
    reg [10:0] d_val;
    reg [14:0] cw, bad_cw;

    initial begin
        $dumpfile("tb/rx_tb.vcd");
        $dumpvars(0, rx_tb);

        rst_n = 1'b0;
        rx_link_in = 15'd0;
        repeat (2) @(posedge clk);
        #1;
        if (rx_valid === 1'b0 && rx_error === 1'b0 && rx_data === 11'd0) pass_cnt = pass_cnt + 1;
        else fail_cnt = fail_cnt + 1;

        @(negedge clk);
        rst_n = 1'b1;
        @(posedge clk);

        d_val = 11'h3A5;
        cw = {d_val, calc_parity(d_val)};
        send_pkt(HEADER_WORD, cw, 1'b1, 1'b0, 1'b1, 1'b0, d_val);

        send_pkt({11'h123, calc_parity(11'h123)}, cw, 1'b0, 1'b1, 1'b0, 1'b0, 11'd0);
        send_pkt(HEADER_WORD ^ 15'h0001, cw, 1'b0, 1'b1, 1'b0, 1'b0, 11'd0);

        d_val = 11'h555;
        cw = {d_val, calc_parity(d_val)};
        for (b = 0; b < 15; b = b + 1) begin
            bad_cw = cw ^ (15'd1 << b);
            send_pkt(HEADER_WORD, bad_cw, 1'b1, 1'b0, 1'b0, 1'b1, bad_cw[14:4]);
        end

        d_val = 11'h6B9;
        cw = {d_val, calc_parity(d_val)};
        for (b1 = 0; b1 < 15; b1 = b1 + 3) begin
            for (b2 = b1 + 1; b2 < 15; b2 = b2 + 4) begin
                bad_cw = cw ^ (15'd1 << b1) ^ (15'd1 << b2);
                send_pkt(HEADER_WORD, bad_cw, 1'b1, 1'b0, 1'b0, 1'b1, bad_cw[14:4]);
            end
        end

        $display("RX TB: PASS=%0d FAIL=%0d", pass_cnt, fail_cnt);
        $finish;
    end
endmodule
