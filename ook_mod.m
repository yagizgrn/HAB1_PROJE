function [s, t] = ook_mod(bits, p)
    % =========================================================
    % BINARY ASK (OOK) MODULATOR
    % Inputs:
    %   bits : Bit vector of 0s and 1s
    %   p    : params() settings
    % Outputs:
    %   s    : Modulated OOK signal
    %   t    : Time vector (seconds)
    % =========================================================

    bits = bits(:)';                      % Make the bits a row vector
    amp_levels = bits * p.A_ook;          % Bit 1 -> A, Bit 0 -> 0

    % Repeat each bit level over the bit duration (200 samples)
    baseband = repelem(amp_levels, p.N_spb);

    % Build the time vector and the carrier
    t = (0 : length(baseband) - 1) * p.Ts;
    carrier = cos(2 * pi * p.fc * t);

    % Modulation: Amplitude x Carrier
    s = baseband .* carrier;
end
