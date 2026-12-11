clear;      % (clc and close all are done once in main.m; this way all outputs are kept)

p = params();
rng(1);                                    % Fixed seed: same results on every run (for the presentation)
bits = double(rand(1, 100) < 0.5);                 % Generate 100 random bits

% 1. OOK Modulation
[s, t] = ook_mod(bits, p);

% 2. Noiseless Test
b_coh = ook_demod(s, p, 'coherent');
b_non = ook_demod(s, p, 'noncoherent');

fprintf('--- NOISELESS TEST ---\n');
fprintf('Coherent error count    : %d / %d\n', sum(bits ~= b_coh), length(bits));
fprintf('Noncoherent error count : %d / %d\n\n', sum(bits ~= b_non), length(bits));

% 3. Noisy Test (Example: Eb/N0 = 6 dB)
r = awgn_channel(s, 6, 'ASK', p);
b_coh_n = ook_demod(r, p, 'coherent');
b_non_n = ook_demod(r, p, 'noncoherent');

fprintf('--- NOISY TEST (Eb/N0 = 6 dB) ---\n');
fprintf('Coherent error count    : %d / %d\n', sum(bits ~= b_coh_n), length(bits));
fprintf('Noncoherent error count : %d / %d\n', sum(bits ~= b_non_n), length(bits));

% 3b. Carrier phase error test (noiseless, theta = 70 degrees)
%     The coherent receiver is attenuated by cos(70) = 0.34 (falls below the A/2 threshold),
%     whereas the noncoherent (I/Q envelope) receiver does not depend on the phase.
theta = 70 * pi / 180;
s_ph = repelem(bits * p.A_ook, p.N_spb) .* cos(2 * pi * p.fc * t + theta);
b_coh_ph = ook_demod(s_ph, p, 'coherent');
b_non_ph = ook_demod(s_ph, p, 'noncoherent');

fprintf('\n--- PHASE ERROR TEST (theta = 70 degrees, noiseless) ---\n');
fprintf('Coherent error count    : %d / %d\n', sum(bits ~= b_coh_ph), length(bits));
fprintf('Noncoherent error count : %d / %d\n', sum(bits ~= b_non_ph), length(bits));

% 4. Visualization (First 10 bits)
N_plot = 10 * p.N_spb;                     % Number of samples for the first 10 bits (2000 samples)
figure;

subplot(2,1,1);
plot(t(1:N_plot)*1e3, s(1:N_plot), 'b', 'LineWidth', 1);
xlim([0.5 2.5]);                           % Zoom: bit 1 -> bit 0 -> bit 1 transitions and carrier periods
xlabel('Time (ms)'); ylabel('Amplitude (V)');
title(['OOK Signal (Bits 1-3: ' num2str(bits(1:3)) ', 0.5-2.5 ms)']);
grid on;

subplot(2,1,2);
plot(t(1:N_plot)*1e3, r(1:N_plot), 'r');
xlabel('Time (ms)'); ylabel('Amplitude (V)');
title('Signal After the AWGN Channel (E_b/N_0 = 6 dB)');
grid on;
