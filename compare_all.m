clear;      % (clc and close all are done once in main.m; this way all outputs are kept)

p = params();
rng(1);                                    % Fixed seed: same results on every run (for the presentation)

% Common duration of 0.5 s for high spectral resolution (100,000 samples)
T_sim = 0.5;
t = 0 : p.Ts : T_sim - p.Ts;
N = length(t);

% =========================================================
% 1. GENERATE SIGNALS OF EQUAL DURATION FOR THE THREE MODULATIONS
% =========================================================
% OOK (Rb = 1 kb/s -> 500 bits)
bits_ook = double(rand(1, round(T_sim * p.Rb)) < 0.5);
[s_ook, ~] = ook_mod(bits_ook, p);

% 4-ASK (Rb = 1 kb/s -> 500 bits = 250 symbols)
bits_4ask = double(rand(1, round(T_sim * p.Rb)) < 0.5);
[s_4ask, ~] = ask4_mod(bits_4ask, p);

% Conventional AM (W = 1 kHz, mu = 0.8)
[s_am, m_am] = am_mod(t, p);

% =========================================================
% 2. PSD COMPUTATION WITH DFT/PERIODOGRAM FROM SCRATCH (my_psd)
% =========================================================
L_dft = 4000;                               % Frequency resolution: fs/L = 50 Hz
[P_ook,  f] = my_psd(s_ook,  p.fs, L_dft);
[P_4ask, ~] = my_psd(s_4ask, p.fs, L_dft);
[P_am,   ~] = my_psd(s_am,   p.fs, L_dft);

% =========================================================
% 3. POWER EFFICIENCY (eta) AND SUMMARY METRICS
% =========================================================
Pm_3tone = mean(m_am.^2);
eta_3tone = (p.mu^2 * Pm_3tone) / (1 + p.mu^2 * Pm_3tone);

% Theoretical maximum for ideal single-tone AM (mu = 1, Pm = 0.5)
eta_single_max = (1^2 * 0.5) / (1 + 1^2 * 0.5);

fprintf('==============================================================\n');
fprintf('       PROJECT FINAL COMPARISON SUMMARY (fc = 20 kHz)         \n');
fprintf('==============================================================\n');
fprintf('1. OOK   : Bandwidth ~ 2.0 kHz (19 - 21 kHz) | Rb = 1 kb/s\n');
fprintf('2. 4-ASK : Bandwidth ~ 1.0 kHz (19.5 - 20.5 kHz) | Rb = 1 kb/s\n');
fprintf('3. AM    : Bandwidth = 2.0 kHz (19 - 21 kHz) | W  = 1 kHz\n');
fprintf('--------------------------------------------------------------\n');
fprintf('AM Power Efficiency (3-Tone Message, mu=0.8)    : %.2f%% (Target: ~11%%)\n', eta_3tone*100);
fprintf('AM Maximum Power Efficiency (Single Tone, mu=1): %.2f%% (Target: ~33%%)\n', eta_single_max*100);
fprintf('==============================================================\n');

% =========================================================
% 4. TIME-DOMAIN WAVEFORMS (FIRST 6 ms)
% =========================================================
N_zoom = round(6e-3 * p.fs);                % 6 ms = 1200 samples

figure('Position', [80 80 950 650]);

subplot(3,1,1);
plot(t(1:N_zoom)*1e3, s_ook(1:N_zoom), 'b', 'LineWidth', 1);
ylabel('Amplitude (V)'); title('Binary ASK (OOK) Waveform (T_b = 1 ms)'); grid on;

subplot(3,1,2);
plot(t(1:N_zoom)*1e3, s_4ask(1:N_zoom), 'g', 'LineWidth', 1);
ylabel('Amplitude (V)'); title('4-ASK Waveform (T_s = 2 ms, 4 Levels)'); grid on;

subplot(3,1,3);
plot(t(1:N_zoom)*1e3, s_am(1:N_zoom), 'r', 'LineWidth', 1);
xlabel('Time (ms)'); ylabel('Amplitude (V)');
title('Conventional AM Waveform (\mu = 0.8, 3-Tone Message)'); grid on;

% =========================================================
% 5. POWER SPECTRAL DENSITY (PSD) COMPARISON (15 - 25 kHz)
% =========================================================
figure('Position', [120 120 950 500]);

plot(f/1e3, 10*log10(P_ook  + 1e-15), 'b', 'LineWidth', 1.3); hold on;
plot(f/1e3, 10*log10(P_4ask + 1e-15), 'g', 'LineWidth', 1.5);
plot(f/1e3, 10*log10(P_am   + 1e-15), 'r', 'LineWidth', 1.5);

xlim([15 25]);
ylim([-90 0]);
grid on;
xlabel('Frequency (kHz)', 'FontSize', 11);
ylabel('Power Spectral Density, PSD (dB/Hz)', 'FontSize', 11);
title('Spectrum (PSD) Comparison of OOK, 4-ASK and Conventional AM', 'FontSize', 12);
legend('Binary ASK (OOK) - Main Lobe ~2 kHz', ...
       '4-ASK - Main Lobe ~1 kHz', ...
       'Conventional AM - Bandwidth 2 kHz (Carrier + Sidebands)', ...
       'Location', 'northeast');
