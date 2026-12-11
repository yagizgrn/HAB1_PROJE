clear;      % (clc and close all are done once in main.m; this way all outputs are kept)

p = params();
rng(1);                                    % Fixed seed: same results on every run (for the presentation)
t = 0 : p.Ts : 0.2 - p.Ts;                  % 200 ms signal (40,000 samples): at low SNR the
                                            % signal gain estimate is more stable

% =========================================================
% 1. NOISELESS CALIBRATION (FIXING GAIN AND DELAY)
% =========================================================
[s, m] = am_mod(t, p);
Pm = mean(m.^2);
eta = (p.mu^2 * Pm) / (1 + p.mu^2 * Pm);    % Theoretical AM power efficiency (~0.1119)

[m_hat_clean, delay, transient] = am_demod(s, p);

m_valid = m(transient - delay + 1 : end - delay);
m_hat_valid = m_hat_clean(transient + 1 : end);

% Fixed gain to be reused at all SNR levels
cal_gain = (m_hat_valid * m_valid') / (m_valid * m_valid');

% =========================================================
% 2. MONTE CARLO SIMULATION AT DIFFERENT CHANNEL SNR VALUES
% =========================================================
% Project target p.snr_am_dB = [10 20 30 40] dB + [-5 0 5 15] dB to observe the threshold effect
snr_list = sort([-5, 0, 5, 15, p.snr_am_dB]);
num_runs = 20;                              % 20 repetitions to reduce noise fluctuations

out_snr_sim = zeros(size(snr_list));
nmse_sim    = zeros(size(snr_list));
supp_sim    = zeros(size(snr_list));        % Signal suppression ratio (g / cal_gain)

fprintf('Starting AM SNR and NMSE simulation (eta = %.4f / %.2f%%)...\n\n', eta, eta*100);
fprintf('Channel SNR (dB) | Output SNR (dB) | Theoretical eta*gamma (dB) |    NMSE    | Signal gain\n');
fprintf('---------------------------------------------------------------------------------------------\n');

for idx = 1:length(snr_list)
    gamma_dB = snr_list(idx);
    nmse_acc = 0;
    sig_acc  = 0;
    noi_acc  = 0;
    supp_acc = 0;

    for k_run = 1:num_runs                  % (the name 'run' would shadow MATLAB's run() command)
        r = awgn_channel(s, gamma_dB, 'AM', p);
        [m_hat, ~, ~] = am_demod(r, p);
        y = m_hat(transient + 1 : end);       % Alignment with the fixed delay

        % (a) NMSE: with the FIXED gain from the noiseless calibration
        %     NMSE = sum((m_hat - m)^2) / sum(m^2)
        m_rec = y / cal_gain;
        nmse_acc = nmse_acc + sum((m_rec - m_valid).^2) / sum(m_valid.^2);

        % (b) Output SNR: the signal component at the output is the projection
        %     of y onto m(t) (g*m); everything else (y - g*m) is noise.
        %     Below threshold the envelope detector suppresses the signal (g decreases)
        %     and the output SNR falls below the eta*gamma line -> threshold effect.
        %     (1/NMSE hides this effect: since the noise power of the Rayleigh
        %     envelope is smaller than in the linear model, it stays above the
        %     theory at low SNR.)
        g = (y * m_valid') / (m_valid * m_valid');
        e = y - g * m_valid;
        sig_acc  = sig_acc + g^2 * mean(m_valid.^2);
        noi_acc  = noi_acc + mean(e.^2);
        supp_acc = supp_acc + g / cal_gain;
    end

    nmse_sim(idx)    = nmse_acc / num_runs;
    out_snr_sim(idx) = 10 * log10(sig_acc / noi_acc);
    supp_sim(idx)    = supp_acc / num_runs;

    % Theoretical output SNR (linear region above threshold): SNR_out = eta * gamma
    % Note: since the LPF cutoff is 1.35 kHz (> W = 1 kHz), ~10*log10(1.35)
    % = 1.3 dB more noise passes to the output; the simulation stays ~1 dB below theory.
    theo_snr_dB = gamma_dB + 10 * log10(eta);

    fprintf('      %2d dB      |     %6.2f dB    |          %6.2f dB         | %10.6f |    %.3f\n', ...
            gamma_dB, out_snr_sim(idx), theo_snr_dB, nmse_sim(idx), supp_sim(idx));
end

% =========================================================
% 3. PERFORMANCE AND THRESHOLD EFFECT PLOTS
% =========================================================
gamma_lin = 10.^(snr_list / 10);
out_snr_theo = 10 * log10(eta * gamma_lin);
nmse_theo    = 1 ./ (eta * gamma_lin);

figure('Position', [100 100 950 450]);

% Left Plot: Output SNR vs Channel SNR (Threshold Effect)
subplot(1, 2, 1);
plot(snr_list, out_snr_theo, 'k--', 'LineWidth', 1.5); hold on;
plot(snr_list, out_snr_sim, 'ro-', 'LineWidth', 1.5, 'MarkerSize', 7);
xline(10, 'b:', 'Threshold Region (~10 dB)', 'LineWidth', 1.2, 'LabelVerticalAlignment', 'bottom');
grid on;
xlabel('Channel SNR, \gamma (dB)');
ylabel('Output SNR (dB)');
title('AM Output SNR vs. Channel SNR (Threshold Effect)');
legend('Theoretical (\eta \cdot \gamma)', 'Simulation (Envelope Detector)', 'Location', 'northwest');

% Right Plot: NMSE vs Channel SNR
subplot(1, 2, 2);
semilogy(snr_list, nmse_theo, 'k--', 'LineWidth', 1.5); hold on;
semilogy(snr_list, nmse_sim, 'bs-', 'LineWidth', 1.5, 'MarkerSize', 7);
grid on;
xlabel('Channel SNR, \gamma (dB)');
ylabel('NMSE');
title('AM Normalized Mean Square Error (NMSE)');
legend('Theoretical 1/(\eta \cdot \gamma)', 'Simulation NMSE', 'Location', 'southwest');
