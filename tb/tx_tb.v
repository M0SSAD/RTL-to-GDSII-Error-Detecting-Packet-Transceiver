`timescale 1ns/1ps
`default_nettype wire

module tx_tb;
    reg clk;
    reg rst_n;
    reg [10:0] data_in;
    reg tx_start;
    wire tx_busy;
    wire [14:0] tx_link_out;

    localparam [14:0] HEADER_WORD = {11'h7EB, 4'hE};

    integer pass_cnt = 0;
    integer fail_cnt = 0;

    tx_top dut (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(data_in),
        .tx_start(tx_start),
        .tx_busy(tx_busy),
        .tx_link_out(tx_link_out)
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

    task check_pkt;
        input [10:0] pkt_data;
        reg [14:0] exp_payload;
        begin
            exp_payload = {pkt_data, calc_parity(pkt_data)};

            @(negedge clk);
            data_in = pkt_data;
            tx_start = 1'b1;

            @(posedge clk);
            #1;
            if (tx_busy === 1'b1 && tx_link_out === HEADER_WORD) pass_cnt = pass_cnt + 1;
            else begin
                $display("FAIL HDR: data=0x%03h busy=%b out=0x%04h", pkt_data, tx_busy, tx_link_out);
                fail_cnt = fail_cnt + 1;
            end

            @(negedge clk);
            tx_start = 1'b0;

            @(posedge clk);
            #1;
            if (tx_busy === 1'b1 && tx_link_out === exp_payload) pass_cnt = pass_cnt + 1;
            else begin
                $display("FAIL PLD: data=0x%03h busy=%b out=0x%04h exp=0x%04h", pkt_data, tx_busy, tx_link_out, exp_payload);
                fail_cnt = fail_cnt + 1;
            end

            @(posedge clk);
            #1;
            if (tx_busy === 1'b0 && tx_link_out === 15'd0) pass_cnt = pass_cnt + 1;
            else begin
                $display("FAIL IDLE: busy=%b out=0x%04h", tx_busy, tx_link_out);
                fail_cnt = fail_cnt + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("tb/tx_tb.vcd");
        $dumpvars(0, tx_tb);

        rst_n = 1'b0;
        tx_start = 1'b0;
        data_in = 11'd0;
        repeat (2) @(posedge clk);
        #1;
        if (tx_busy === 1'b0 && tx_link_out === 15'd0) pass_cnt = pass_cnt + 1;
        else fail_cnt = fail_cnt + 1;

        @(negedge clk);
        rst_n = 1'b1;
        @(posedge clk);
        #1;
        if (tx_busy === 1'b0 && tx_link_out === 15'd0) pass_cnt = pass_cnt + 1;
        else fail_cnt = fail_cnt + 1;

        check_pkt(11'h5A3);
        check_pkt(11'h2CD);
        check_pkt(11'h000);
        check_pkt(11'h7FF);

        @(negedge clk);
        data_in = 11'h123;
        tx_start = 1'b1;
        @(posedge clk);
        #1;
        if (tx_link_out === HEADER_WORD) pass_cnt = pass_cnt + 1;
        else fail_cnt = fail_cnt + 1;

        @(negedge clk);
        data_in = 11'h456;
        tx_start = 1'b1;
        @(posedge clk);
        #1;
        if (tx_busy === 1'b1 && tx_link_out === {11'h123, calc_parity(11'h123)}) pass_cnt = pass_cnt + 1;
        else fail_cnt = fail_cnt + 1;

        @(posedge clk);
        #1;
        if (tx_busy === 1'b1 && tx_link_out === HEADER_WORD) pass_cnt = pass_cnt + 1;
        else fail_cnt = fail_cnt + 1;

        @(negedge clk);
        tx_start = 1'b0;
        @(posedge clk);
        #1;
        if (tx_busy === 1'b1 && tx_link_out === {11'h456, calc_parity(11'h456)}) pass_cnt = pass_cnt + 1;
        else fail_cnt = fail_cnt + 1;

        @(posedge clk);
        #1;
        if (tx_busy === 1'b0 && tx_link_out === 15'd0) pass_cnt = pass_cnt + 1;
        else fail_cnt = fail_cnt + 1;

        $display("TX TB: PASS=%0d FAIL=%0d", pass_cnt, fail_cnt);
        $finish;
    end
endmodule
