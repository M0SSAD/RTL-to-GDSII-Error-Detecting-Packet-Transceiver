function [codeword, parity] = hamming_15_11_encode(data_in)
    d = uint32(bitand(uint32(data_in), 2047));

    d0  = bitget(d, 1);
    d1  = bitget(d, 2);
    d2  = bitget(d, 3);
    d3  = bitget(d, 4);
    d4  = bitget(d, 5);
    d5  = bitget(d, 6);
    d6  = bitget(d, 7);
    d7  = bitget(d, 8);
    d8  = bitget(d, 9);
    d9  = bitget(d, 10);
    d10 = bitget(d, 11);

    p3 = mod(d0 + d1 + d2 + d4 + d6 + d7 + d10, 2);
    p2 = mod(d2 + d3 + d4 + d5 + d7 + d9 + d10, 2);
    p1 = mod(d1 + d2 + d3 + d4 + d6 + d8 + d9,  2);
    p0 = mod(d0 + d1 + d2 + d3 + d5 + d7 + d8,  2);

    parity   = uint32(p3*8 + p2*4 + p1*2 + p0);
    codeword = bitor(bitshift(d, 4), parity);
end
