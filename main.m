
% =========================================================================
% main.m - EHM3131 Communication 1 Project: ASK versus AM
% Comparison of Binary/4-ASK and Conventional AM over a common AWGN channel
%
% This file generates ALL results of the project in order (see README.txt).
% Every script uses a fixed seed with rng(1) internally; therefore the
% same numbers and plots are obtained on every run.
% The figures are also saved as PNG files to the 'figures' folder.
% =========================================================================
clear; clc; close all;

fprintf('MATLAB version: %s\n', version);
fprintf('Project: ASK versus AM (fc = 20 kHz, fs = 200 kHz)\n');
tic;

% --- 1. Noiseless verification and basic tests --------------------------
fprintf('\n=================== 1) test_ook ===================\n');
test_ook;          % Figure 1: OOK signal and signal after AWGN

fprintf('\n=================== 2) test_4ask ==================\n');
test_4ask;         % Figure 2: 4-ASK waveform (4 levels)

fprintf('\n=================== 3) test_am ====================\n');
test_am;           % Figure 3: AM signal and noiseless message recovery

% --- 2. Performance simulations ----------------------------------------
fprintf('\n=================== 4) sim_am_snr =================\n');
sim_am_snr;        % Figure 4: AM output SNR (threshold effect) and NMSE

fprintf('\n=================== 5) compare_all ================\n');
compare_all;       % Figure 5: waveforms, Figure 6: PSD comparison

fprintf('\n=================== 6) sim_ask_ber ================\n');
sim_ask_ber;       % Figure 7: OOK / 4-ASK BER curves

% --- 3. Save the figures -----------------------------------------------
if ~exist('figures', 'dir')
    mkdir('figures');
end
fig_list = findall(0, 'Type', 'figure');
for k_fig = 1:numel(fig_list)
    saveas(fig_list(k_fig), fullfile('figures', sprintf('Figure_%d.png', fig_list(k_fig).Number)));
end

fprintf('\nAll simulations completed (%.1f s). %d figures saved to the ''figures'' folder.\n', ...
        toc, numel(fig_list));
