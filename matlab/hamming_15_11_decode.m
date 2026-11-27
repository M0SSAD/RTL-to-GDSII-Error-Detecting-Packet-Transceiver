function [rx_data, syndrome, rx_valid, rx_error] = hamming_15_11_decode(rx_word)
    w = uint32(bitand(uint32(rx_word), 32767));

    b0  = bitget(w, 1);
    b1  = bitget(w, 2);
    b2  = bitget(w, 3);
    b3  = bitget(w, 4);
    b4  = bitget(w, 5);
    b5  = bitget(w, 6);
    b6  = bitget(w, 7);
    b7  = bitget(w, 8);
    b8  = bitget(w, 9);
    b9  = bitget(w, 10);
    b10 = bitget(w, 11);
    b11 = bitget(w, 12);
    b12 = bitget(w, 13);
    b13 = bitget(w, 14);
    b14 = bitget(w, 15);

    s3 = mod(b4 + b5 + b6 + b8 + b10 + b11 + b14 + b3, 2);
    s2 = mod(b6 + b7 + b8 + b9 + b11 + b13 + b14 + b2, 2);
    s1 = mod(b5 + b6 + b7 + b8 + b10 + b12 + b13 + b1, 2);
    s0 = mod(b4 + b5 + b6 + b7 + b9  + b11 + b12 + b0, 2);

    syndrome = uint32(s3*8 + s2*4 + s1*2 + s0);
    rx_data  = bitshift(w, -4);
    rx_valid = double(syndrome == 0);
    rx_error = double(syndrome ~= 0);
end
