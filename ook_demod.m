function bits_hat = ook_demod(r, p, det_type)
    % =========================================================
    % BINARY ASK (OOK) DEMODULATOR (COHERENT & NONCOHERENT)
    % Inputs:
    %   r        : Received signal
    %   p        : params() settings
    %   det_type : 'coherent' or 'noncoherent'
    % Output:
    %   bits_hat : Recovered bits (0 and 1)
    % =========================================================

    r = r(:);                             % Make the signal a column vector
    num_bits = length(r) / p.N_spb;

    % Reshape the signal into a matrix where each column is 1 bit (200 samples)
    R = reshape(r, p.N_spb, num_bits);

    % Reference carriers (cos and sin) for a single bit duration
    t_bit = (0 : p.N_spb - 1)' * p.Ts;
    c_ref = cos(2 * pi * p.fc * t_bit);
    s_ref = sin(2 * pi * p.fc * t_bit);

    if strcmpi(det_type, 'coherent')
        % Coherent correlator: multiply by cos and sum over each bit duration
        y = (2 / p.N_spb) * (c_ref' * R);
    elseif strcmpi(det_type, 'noncoherent')
        % Noncoherent I/Q correlation and envelope: sqrt(I^2 + Q^2)
        I = (2 / p.N_spb) * (c_ref' * R);
        Q = (2 / p.N_spb) * (s_ref' * R);
        y = sqrt(I.^2 + Q.^2);
    else
        error('Invalid receiver type! Use ''coherent'' or ''noncoherent''.');
    end

    % Threshold decision: 1 if above A/2, 0 if below
    threshold = p.A_ook / 2;
    bits_hat = double(y > threshold);
end
