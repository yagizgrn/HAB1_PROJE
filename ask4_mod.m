function [s, t] = ask4_mod(bits, p)
    % =========================================================
    % 4-ASK MODULATOR (GRAY CODED)
    % Inputs:
    %   bits : Even-length vector of 0s and 1s
    %   p    : params() settings
    % Outputs:
    %   s    : Modulated 4-ASK signal
    %   t    : Time vector (seconds)
    % =========================================================

    bits = bits(:)';
    if mod(length(bits), 2) ~= 0
        error('The total number of bits must be even for 4-ASK.');
    end

    % 1. Split the bits into pairs (row 1: first bit, row 2: second bit)
    bit_pairs = reshape(bits, 2, []);
    b1 = bit_pairs(1, :);
    b2 = bit_pairs(2, :);

    % 2. Determine the amplitude levels with Gray coding (0, A, 2A, 3A)
    levels = zeros(size(b1));
    levels(b1 == 0 & b2 == 0) = 0;
    levels(b1 == 0 & b2 == 1) = 1 * p.A_4ask;
    levels(b1 == 1 & b2 == 1) = 2 * p.A_4ask;
    levels(b1 == 1 & b2 == 0) = 3 * p.A_4ask;

    % 3. Extend each symbol over 400 samples and multiply by the carrier
    baseband = repelem(levels, p.N_sps);
    t = (0 : length(baseband) - 1) * p.Ts;
    carrier = cos(2 * pi * p.fc * t);

    s = baseband .* carrier;
end
