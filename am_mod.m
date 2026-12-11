function [s, m] = am_mod(t, p)
    % =========================================================
    % CONVENTIONAL AM MODULATOR: s(t) = Ac * [1 + mu * m(t)] * cos(2*pi*fc*t)
    % Inputs:
    %   t : Time vector (seconds)
    %   p : params() settings
    % Outputs:
    %   s : Modulated AM signal
    %   m : Normalized 3-tone message signal
    % =========================================================

    % 1. Generate a 3-tone message band-limited to W = 1 kHz (300 Hz, 600 Hz, 1000 Hz)
    %    The 600 Hz tone is a sine: the tone peaks do not coincide, peak is ~2.76
    %    -> Pm = 0.197 and eta = 11.2% (proposal: ~11%)
    msg = @(tt) cos(2*pi*300*tt) + sin(2*pi*600*tt) + cos(2*pi*1000*tt);
    m_raw = msg(t);

    % 2. Normalize the peak value to 1 (so that |m(t)| <= 1)
    %    The peak is found over one full period of the message (10 ms),
    %    independently of the t vector; so the same m(t) is obtained for short t vectors too.
    t_per = 0 : p.Ts : p.T_msg - p.Ts;
    m_peak = max(abs(msg(t_per)));
    m = m_raw / m_peak;

    % 3. Conventional AM modulation (mu = 0.8)
    carrier = cos(2 * pi * p.fc * t);
    s = p.Ac * (1 + p.mu * m) .* carrier;
end
