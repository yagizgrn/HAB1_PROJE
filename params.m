function p = params()
    % =========================================================
    % COMMON SYSTEM PARAMETERS
    % =========================================================
    p.fc = 20e3;            % Carrier frequency: 20 kHz
    p.fs = 200e3;           % Sampling frequency: 200 kHz
    p.Ts = 1 / p.fs;        % Sampling period (seconds)

    % =========================================================
    % DIGITAL BRANCH - BINARY ASK (OOK) PARAMETERS
    % =========================================================
    p.Rb = 1e3;             % Bit rate: 1 kb/s
    p.Rs_ook = 1e3;         % OOK symbol rate: 1 kBd
    p.N_spb = p.fs / p.Rb;  % Samples per bit (200 samples)
    p.A_ook = 1;            % OOK amplitude level (Bit 1 -> A, Bit 0 -> 0)

    % =========================================================
    % DIGITAL BRANCH - 4-ASK PARAMETERS
    % =========================================================
    p.Rs_4ask = 500;             % 4-ASK symbol rate: 500 Bd
    p.N_sps = p.fs / p.Rs_4ask;  % Samples per symbol (400 samples)
    p.A_4ask = 1;                % 4-ASK basic amplitude step (0, A, 2A, 3A)

    % =========================================================
    % ANALOG BRANCH - CONVENTIONAL AM PARAMETERS
    % =========================================================
    p.W = 1e3;              % Message bandwidth: 1 kHz
    p.mu = 0.8;             % Modulation index
    p.Ac = 1;               % Carrier amplitude
    p.bpf_bw = 1.5e3;       % Receiver BPF half-bandwidth (fc +/- 1.5 kHz)
    p.T_msg = 10e-3;        % Message period: 1/gcd(300,600,1000 Hz) = 1/100 Hz = 10 ms

    % =========================================================
    % SIMULATION AND SNR PARAMETERS
    % =========================================================
    p.num_bits = 1e5;             % Bits to transmit for each SNR point (100,000)
    p.ebn0_ook_dB = 0:2:10;       % Eb/N0 array for OOK: [0, 2, 4, 6, 8, 10] dB
    p.ebn0_4ask_dB = 0:2:14;      % Eb/N0 array for 4-ASK: [0, 2, ..., 14] dB
    p.snr_am_dB = [10 20 30 40];  % Channel SNR values for AM (dB)

    % =========================================================
    % CONSISTENCY CHECK
    % =========================================================
    % The correlators start the reference cosine at phase 0 in every bit/symbol.
    % This is in phase with the transmitter carrier only if there is an
    % INTEGER number of carrier periods in one bit/symbol duration
    % (fc/Rb = 20, fc/Rs = 40). Check that this condition still holds
    % if the parameters are changed:
    if mod(p.fc / p.Rb, 1) ~= 0 || mod(p.fc / p.Rs_4ask, 1) ~= 0 || ...
       mod(p.N_spb, 1) ~= 0 || mod(p.N_sps, 1) ~= 0
        error('fc/Rb, fc/Rs and fs/Rb, fs/Rs must be integers.');
    end
end
