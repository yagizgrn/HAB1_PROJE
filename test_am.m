clear;      % (clc and close all are done once in main.m; this way all outputs are kept)

p = params();
rng(1);                                    % Fixed seed: same results on every run (for the presentation)
t = 0 : p.Ts : 0.05 - p.Ts;              % 50 ms time vector (10,000 samples)

% 1. AM Modulation and Power Efficiency Check
[s, m] = am_mod(t, p);
Pm = mean(m.^2);
eta = (p.mu^2 * Pm) / (1 + p.mu^2 * Pm);
fprintf('Message power Pm = %.4f | AM power efficiency eta = %.2f%%\n', Pm, eta*100);

% 2. Noiseless Demodulation
[m_hat, delay, transient, dc_offset] = am_demod(s, p);

% 3. Delay Alignment and Gain Calculation
% Align the signals by skipping the initial transient region
m_valid     = m(transient - delay + 1 : end - delay);
m_hat_valid = m_hat(transient + 1 : end);

gain = (m_hat_valid * m_valid') / (m_valid * m_valid');  % Least-squares gain
m_hat_cal = m_hat_valid / gain;                          % Calibrated output
t_valid = t(transient - delay + 1 : end - delay);

nmse_noiseless = sum((m_hat_cal - m_valid).^2) / sum(m_valid.^2);
fprintf('Measured delay: %d samples (%.1f ms) | Gain: %.4f\n', delay, delay*p.Ts*1e3, gain);

% Explanation of the gain and the offset:
% LPF{ |Ac(1+mu*m)cos(wc t)| } = Ac(1+mu*m) * mean|cos|
%   In continuous time mean|cos| = 2/pi = 0.6366
%   The mean of |cos| sampled with fs = 10*fc is 0.6472 (the 10*fc = fs harmonic
%   of the rectifier aliases to DC). Therefore the measured gain is ~1.7% larger than 2/pi*mu.
mean_abs_cos = mean(abs(cos(2*pi*p.fc*(0:round(p.fs/p.fc)-1)*p.Ts)));
fprintf('Theoretical gain: continuous 2/pi*mu*Ac = %.4f | sampled %.4f*mu*Ac = %.4f\n', ...
        2/pi*p.mu*p.Ac, mean_abs_cos, mean_abs_cos*p.mu*p.Ac);
fprintf('DC offset: measured %.4f | theoretical (sampled) %.4f*Ac = %.4f  (removed by DC removal)\n', ...
        dc_offset, mean_abs_cos, mean_abs_cos*p.Ac);
fprintf('Noiseless NMSE: %.6f\n', nmse_noiseless);

% 4. Visualization
figure;
subplot(2,1,1);
plot(t(1:1000)*1e3, s(1:1000), 'b');
xlabel('Time (ms)'); ylabel('Amplitude (V)');
title('AM Modulated Signal s(t) (First 5 ms)'); grid on;

subplot(2,1,2);
plot(t_valid*1e3, m_valid, 'k', 'LineWidth', 1.5); hold on;
plot(t_valid*1e3, m_hat_cal, 'r--', 'LineWidth', 1.2);
xlabel('Time (ms)'); ylabel('Amplitude (V)');
legend('Transmitted m(t)', 'Recovered m\_hat(t) (Calibrated)');
title('Noiseless AM Message Recovery'); grid on;
