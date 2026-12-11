function bits_hat = ask4_demod(r, p)
    % =========================================================
    % 4-ASK COHERENT DEMODULATOR (3 MIDPOINT THRESHOLDS)
    % Inputs:
    %   r        : Received signal
    %   p        : params() settings
    % Output:
    %   bits_hat : Recovered bits
    % =========================================================

    r = r(:);
    num_symbols = length(r) / p.N_sps;

    % 1. Split the signal so that each column is 1 symbol (400 samples)
    R = reshape(r, p.N_sps, num_symbols);

    % 2. Coherent correlator (multiply by the reference cosine and sum)
    t_sym = (0 : p.N_sps - 1)' * p.Ts;
    c_ref = cos(2 * pi * p.fc * t_sym);
    y = (2 / p.N_sps) * (c_ref' * R);

    % 3. Three midpoint thresholds (0.5A, 1.5A, 2.5A) and inverse Gray mapping
    A = p.A_4ask;
    th1 = 0.5 * A;
    th2 = 1.5 * A;
    th3 = 2.5 * A;

    % According to the Gray table:
    % b1 (first bit) is 1 only at the 2A and 3A levels (y >= 1.5A)
    % b2 (second bit) is 1 only at the A and 2A levels (0.5A <= y < 2.5A)
    b1_hat = double(y >= th2);
    b2_hat = double((y >= th1) & (y < th3));

    % 4. Convert the bit pairs back into a single row bit sequence
    bit_pairs_hat = [b1_hat; b2_hat];
    bits_hat = bit_pairs_hat(:)';
end
