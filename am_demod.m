function [m_hat, delay, transient, dc_offset] = am_demod(r, p)
    % =========================================================
    % CONVENTIONAL AM ENVELOPE DETECTOR RECEIVER (BPF + RECTIFIER + LPF + DC)
    % Inputs:
    %   r         : Received signal
    %   p         : params() settings
    % Outputs:
    %   m_hat     : Recovered message signal
    %   delay     : Total group delay of the two filters (number of samples)
    %   transient : Filter start-up transient length (number of samples)
    %   dc_offset : DC level removed from the output (offset due to the carrier)
    % =========================================================

    r = r(:)';
    M = 1200;                      % FIR filter order (even number)
    n = 0:M;
    n_shift = n - M/2;            % Shift to make the filter symmetric

    % Hamming window (from scratch, without any toolbox)
    w = 0.54 - 0.46 * cos(2 * pi * n / M);

    % ---------------------------------------------------------
    % 1. BAND-PASS FILTER (BPF: fc +/- 1.5 kHz)
    % ---------------------------------------------------------
    fbw = p.bpf_bw;               % 1.5 kHz
    h_bb = (2 * fbw / p.fs) * my_sinc(2 * (fbw / p.fs) * n_shift) .* w;
    h_bb = h_bb / sum(h_bb);      % Set the gain of the low-pass prototype to 1
    % Build the BPF by shifting the low-pass filter to fc = 20 kHz
    h_bpf = 2 * h_bb .* cos(2 * pi * p.fc * n_shift / p.fs);

    y_bpf = my_fir(r, h_bpf);     % Hand-written convolution (FIR filtering)

    % ---------------------------------------------------------
    % 2. FULL-WAVE RECTIFIER
    % ---------------------------------------------------------
    y_rect = abs(y_bpf);

    % ---------------------------------------------------------
    % 3. LOW-PASS FILTER (LPF: 1.35 kHz cutoff frequency)
    % ---------------------------------------------------------
    f_lpf = 1.35e3;
    h_lpf = (2 * f_lpf / p.fs) * my_sinc(2 * (f_lpf / p.fs) * n_shift) .* w;
    h_lpf = h_lpf / sum(h_lpf);   % Set the DC gain to 1

    y_lpf = my_fir(y_rect, h_lpf);

    % ---------------------------------------------------------
    % 4. DELAY INFORMATION AND DC REMOVAL
    % ---------------------------------------------------------
    delay = M;                    % BPF (M/2) + LPF (M/2) = M samples of delay
    transient = 2 * M;            % Zero-padding transient region at the start

    % Subtract the mean of the part after the transient region (DC removal)
    % The mean is taken over an INTEGER number of message periods (a multiple
    % of T_msg = 10 ms). Otherwise the mean of m(t) over a partial period is
    % also treated as DC and subtracted, leaving a permanent offset at the
    % output (NMSE floor ~ -31 dB).
    N_per   = round(p.T_msg * p.fs);                   % 1 period = 2000 samples
    L_valid = length(y_lpf) - transient;
    L_dc    = floor(L_valid / N_per) * N_per;
    if L_dc == 0
        L_dc = L_valid;                                % If the signal is shorter than 1 period
    end
    dc_offset = mean(y_lpf(transient + 1 : transient + L_dc));
    m_hat = y_lpf - dc_offset;
end

function y = my_fir(x, h)
    % Hand-written causal FIR filter instead of the built-in conv()/filter():
    %   y[n] = sum_{k=0}^{K-1} h[k] * x[n-k],   n = 0 ... N-1
    % (x[n-k] = 0 for n-k < 0: zero-padding at the start -> transient region)
    % For each k, x is delayed by k samples, multiplied by h[k] and accumulated.
    % The output length equals the input length.
    N = length(x);
    K = length(h);
    y = zeros(1, N);
    for k = 1:K
        y(k:N) = y(k:N) + h(k) * x(1:N-k+1);
    end
end

function y = my_sinc(x)
    % Computes sin(pi*x)/(pi*x) instead of the built-in sinc() function
    y = ones(size(x));
    idx = (x ~= 0);
    y(idx) = sin(pi * x(idx)) ./ (pi * x(idx));
end
