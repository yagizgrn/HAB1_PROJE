clear;      % (clc and close all are done once in main.m; this way all outputs are kept)

p = params();
rng(1);                                    % Fixed seed: same results on every run (for the presentation)
bits = double(rand(1, 100) < 0.5);            % 100 random bits (50 symbols)

% 1. 4-ASK Modulation
[s, t] = ask4_mod(bits, p);

% 2. Noiseless Verification
bits_hat = ask4_demod(s, p);
fprintf('4-ASK noiseless error count: %d / %d\n', sum(bits ~= bits_hat), length(bits));

% 3. Noisy Test (Eb/N0 = 10 dB)
r = awgn_channel(s, 10, 'ASK', p);
bits_hat_n = ask4_demod(r, p);
fprintf('4-ASK noisy (10 dB) error count: %d / %d\n', sum(bits ~= bits_hat_n), length(bits));

% 4. Waveform: fixed example bit sequence to show all 4 levels
%    Gray mapping: 00 -> 0, 01 -> A, 11 -> 2A, 10 -> 3A
bits_demo = [0 0  0 1  1 1  1 0  1 1  0 1  0 0  1 0];
[s_demo, t_demo] = ask4_mod(bits_demo, p);
fprintf('4-ASK example sequence (8 symbols) noiseless error count: %d / %d\n', ...
        sum(bits_demo ~= ask4_demod(s_demo, p)), length(bits_demo));

% Symbol amplitudes (envelope): Gray table [00 01 10 11] -> [0 1 3 2]*A
gray_tbl = [0 1 3 2] * p.A_4ask;
lev_demo = gray_tbl(2 * bits_demo(1:2:end) + bits_demo(2:2:end) + 1);
env_demo = repelem(lev_demo, p.N_sps);

figure;
plot(t_demo*1e3, s_demo, 'b', 'LineWidth', 0.5); hold on;
plot(t_demo*1e3, env_demo, 'k--', 'LineWidth', 1.8);
xlabel('Time (ms)'); ylabel('Amplitude (V)');
title('4-ASK Waveform (Gray: 00 01 11 10 11 01 00 10 \rightarrow 0, A, 2A, 3A, 2A, A, 0, 3A)');
legend('4-ASK signal s(t)', 'Symbol amplitude (0, A, 2A, 3A)', 'Location', 'southoutside', 'Orientation', 'horizontal');
ylim([-3.5 3.5]); grid on;
