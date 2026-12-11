clear;      % (clc and close all are done once in main.m; this way all outputs are kept)

p = params();
rng(1);                                    % Fixed seed: same results on every run (for the presentation)

% For RAM-friendly operation, the 10^5 bits are split into 50 blocks x 2000 bits
bits_per_block = 2000;
num_blocks = p.num_bits / bits_per_block;

% =========================================================
% 1. OOK (COHERENT & NONCOHERENT) BER SIMULATION
% =========================================================
ebn0_ook = p.ebn0_ook_dB;                  % [0, 2, 4, 6, 8, 10] dB
ber_ook_coh = zeros(size(ebn0_ook));
ber_ook_non = zeros(size(ebn0_ook));

fprintf('Starting OOK simulation (%d bits per point)...\n', p.num_bits);

for idx = 1:length(ebn0_ook)
    snr_db = ebn0_ook(idx);
    err_coh = 0;
    err_non = 0;

    for blk = 1:num_blocks
        bits = double(rand(1, bits_per_block) < 0.5);   % Equiprobable random bits
        [s, ~] = ook_mod(bits, p);
        r = awgn_channel(s, snr_db, 'ASK', p);

        b_coh = ook_demod(r, p, 'coherent');
        b_non = ook_demod(r, p, 'noncoherent');

        err_coh = err_coh + sum(bits ~= b_coh);
        err_non = err_non + sum(bits ~= b_non);
    end

    ber_ook_coh(idx) = err_coh / p.num_bits;
    ber_ook_non(idx) = err_non / p.num_bits;
    fprintf('  Eb/N0 = %2d dB | Coh BER = %.5f | Noncoh BER = %.5f\n', ...
            snr_db, ber_ook_coh(idx), ber_ook_non(idx));
end

% =========================================================
% 2. 4-ASK (COHERENT) BER SIMULATION
% =========================================================
ebn0_4ask = p.ebn0_4ask_dB;                % [0, 2, ..., 14] dB
ber_4ask = zeros(size(ebn0_4ask));

fprintf('\nStarting 4-ASK simulation (%d bits per point)...\n', p.num_bits);

for idx = 1:length(ebn0_4ask)
    snr_db = ebn0_4ask(idx);
    err_4ask = 0;

    for blk = 1:num_blocks
        bits = double(rand(1, bits_per_block) < 0.5);   % Equiprobable random bits
        [s, ~] = ask4_mod(bits, p);
        r = awgn_channel(s, snr_db, 'ASK', p);

        b_hat = ask4_demod(r, p);
        err_4ask = err_4ask + sum(bits ~= b_hat);
    end

    ber_4ask(idx) = err_4ask / p.num_bits;
    fprintf('  Eb/N0 = %2d dB | 4-ASK BER = %.5f\n', snr_db, ber_4ask(idx));
end

% =========================================================
% 3. THEORETICAL BER CURVES
% =========================================================
ebn0_ook_lin  = 10.^(ebn0_ook / 10);
ebn0_4ask_lin = 10.^(ebn0_4ask / 10);

% OOK Coherent: Pb = Q(sqrt(Eb/N0))
ber_ook_coh_th = my_qfunc(sqrt(ebn0_ook_lin));

% OOK Noncoherent: Pb ~ 0.5 * exp(-Eb / (2*N0))
ber_ook_non_th = 0.5 * exp(-ebn0_ook_lin / 2);

% 4-ASK Coherent (Unipolar 0,A,2A,3A, Gray coded): Pb ~ (3/4)*Q(sqrt((2/7)*Eb/N0))
ber_4ask_th = (3/4) * my_qfunc(sqrt((2/7) * ebn0_4ask_lin));

% =========================================================
% 4. LOGARITHMIC BER vs Eb/N0 PLOT
% =========================================================
figure('Position', [100 100 850 550]);

semilogy(ebn0_ook, ber_ook_coh_th, 'b-', 'LineWidth', 1.5); hold on;
semilogy(ebn0_ook, ber_ook_coh, 'bo', 'MarkerSize', 7, 'LineWidth', 1.5);

semilogy(ebn0_ook, ber_ook_non_th, 'r--', 'LineWidth', 1.5);
semilogy(ebn0_ook, ber_ook_non, 'rs', 'MarkerSize', 7, 'LineWidth', 1.5);

semilogy(ebn0_4ask, ber_4ask_th, 'g-.', 'LineWidth', 1.5);
semilogy(ebn0_4ask, ber_4ask, 'g^', 'MarkerSize', 7, 'LineWidth', 1.5);

grid on;
ylim([1e-5 1]);
xlabel('E_b/N_0 (dB)', 'FontSize', 11);
ylabel('Bit Error Rate (BER)', 'FontSize', 11);
title('BER Performance of OOK (Coherent / Noncoherent) and 4-ASK', 'FontSize', 12);
legend('OOK Coherent (Theoretical)', 'OOK Coherent (Simulation)', ...
       'OOK Noncoherent (Theoretical)', 'OOK Noncoherent (Simulation)', ...
       '4-ASK Coherent (Theoretical)', '4-ASK Coherent (Simulation)', ...
       'Location', 'southwest');

% =========================================================
% HELPER FUNCTION: Q-FUNCTION FROM SCRATCH
% =========================================================
function q = my_qfunc(x)
    q = 0.5 * erfc(x / sqrt(2));
end
