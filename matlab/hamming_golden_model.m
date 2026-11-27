clear; clc;

script_dir = fileparts(mfilename('fullpath'));
repo_root  = fileparts(script_dir);
addpath(script_dir);

rng(42);
test_vectors = unique([0; 2047; hex2dec('7EB'); randi([0, 2047], 100, 1)]);

err0_pass = 0; err0_total = 0;
err1_pass = 0; err1_total = 0;
err2_pass = 0; err2_total = 0;

sim_rows = {};
for idx = 1:length(test_vectors)
    d = uint32(test_vectors(idx));
    [cw, p] = hamming_15_11_encode(d);

    [rx_d, syn, v, e] = hamming_15_11_decode(cw);
    err0_total = err0_total + 1;
    if (rx_d == d && syn == 0 && v == 1 && e == 0)
        err0_pass = err0_pass + 1;
    end
    if idx <= 10
        sim_rows(end+1, :) = {sprintf('Clean_%d', idx), double(d), double(p), double(cw), 0, double(rx_d), double(syn), v, e};
    end

    for b = 0:14
        corrupt = bitxor(cw, bitshift(uint32(1), b));
        [rx_d1, syn1, v1, e1] = hamming_15_11_decode(corrupt);
        err1_total = err1_total + 1;
        if (syn1 ~= 0 && v1 == 0 && e1 == 1)
            err1_pass = err1_pass + 1;
        end
        if idx == 1
            sim_rows(end+1, :) = {sprintf('Err1_bit%d', b), double(d), double(p), double(cw), double(bitshift(uint32(1), b)), double(rx_d1), double(syn1), v1, e1};
        end
    end

    if idx <= 10
        for b1 = 0:13
            for b2 = (b1+1):14
                mask2 = bitor(bitshift(uint32(1), b1), bitshift(uint32(1), b2));
                [~, syn2, v2, e2] = hamming_15_11_decode(bitxor(cw, mask2));
                err2_total = err2_total + 1;
                if (syn2 ~= 0 && v2 == 0 && e2 == 1)
                    err2_pass = err2_pass + 1;
                end
            end
        end
    end
end

fprintf('Error-Free : %d/%d\n', err0_pass, err0_total);
fprintf('1-Bit Err  : %d/%d\n', err1_pass, err1_total);
fprintf('2-Bit Err  : %d/%d\n', err2_pass, err2_total);

sim_table = cell2table(sim_rows, 'VariableNames', ...
    {'case_name', 'data_in', 'parity', 'codeword', 'err_mask', 'rx_data', 'syndrome', 'rx_valid', 'rx_error'});
writetable(sim_table, fullfile(script_dir, 'matlab_sim_results.csv'));

rtl_csv = fullfile(repo_root, 'tb', 'rtl_results.csv');
if ~isfile(rtl_csv)
    fprintf('Missing %s\n', rtl_csv);
    return;
end

rtl_tbl = readtable(rtl_csv, 'TextType', 'string');
match_cnt = 0;
mismatch_cnt = 0;
fid = fopen(fullfile(script_dir, 'comparison_report.txt'), 'w');

for r = 1:height(rtl_tbl)
    tname       = rtl_tbl.test_name(r);
    d_in        = uint32(rtl_tbl.data_in(r));
    rtl_cw      = uint32(rtl_tbl.tx_codeword(r));
    err_m       = uint32(rtl_tbl.err_mask(r));
    rtl_rx_data = uint32(rtl_tbl.rx_data(r));
    rtl_valid   = double(rtl_tbl.rx_valid(r));
    rtl_error   = double(rtl_tbl.rx_error(r));

    [mat_cw, ~] = hamming_15_11_encode(d_in);
    if startsWith(tname, 'Header_')
        mat_rx_data = uint32(0);
        mat_valid   = 0;
        mat_error   = 0;
    else
        [mat_rx_data, ~, mat_valid, mat_error] = hamming_15_11_decode(bitxor(mat_cw, err_m));
    end

    if (mat_cw == rtl_cw) && (mat_rx_data == rtl_rx_data) && (mat_valid == rtl_valid) && (mat_error == rtl_error)
        match_cnt = match_cnt + 1;
        line = sprintf('MATCH    %-24s cw=0x%04X rx=0x%03X v=%d e=%d', tname, rtl_cw, rtl_rx_data, rtl_valid, rtl_error);
    else
        mismatch_cnt = mismatch_cnt + 1;
        line = sprintf('MISMATCH %-24s', tname);
    end
    fprintf('%s\n', line);
    fprintf(fid, '%s\n', line);
end

fprintf('Total: %d MATCH, %d MISMATCH\n', match_cnt, mismatch_cnt);
fprintf(fid, 'Total: %d MATCH, %d MISMATCH\n', match_cnt, mismatch_cnt);
fclose(fid);
