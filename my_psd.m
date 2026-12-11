function [Pxx, f] = my_psd(x, fs, L)
    % =========================================================
    % DFT AND PERIODOGRAM (PSD) CALCULATOR FROM SCRATCH
    % Inputs:
    %   x  : Signal vector to be analyzed
    %   fs : Sampling frequency (Hz)
    %   L  : Length of each DFT block (number of samples, e.g. 2000)
    % Outputs:
    %   Pxx : One-sided Power Spectral Density (V^2/Hz)
    %   f   : Frequency axis (Hz)
    % =========================================================

    % 1. Make sure the signal is a column vector
    x = x(:);
    N = length(x);

    % If the signal is shorter than L, set the block size to the signal length
    if N < L
        L = N;
    end

    % 2. Split the signal into equal blocks of length L
    num_blocks = floor(N / L);
    X_blocks = reshape(x(1 : num_blocks * L), L, num_blocks);

    % 3. Build the DFT matrix (positive frequencies only: 0 -> fs/2)
    k = (0 : floor(L/2))';    % Frequency indices (column vector)
    n = 0 : (L - 1);          % Time indices (row vector)
    W = exp(-1j * 2 * pi * (k * n) / L);

    % 4. Compute the DFT of all blocks at once with a matrix product
    X_dft = W * X_blocks;

    % 5. Periodogram: |X|^2 / (L * fs) and average over the blocks
    P_blocks = (abs(X_dft).^2) / (L * fs);
    Pxx = mean(P_blocks, 2);

    % 6. Multiply by 2 except DC and Nyquist for the one-sided spectrum
    if mod(L, 2) == 0
        Pxx(2:end-1) = 2 * Pxx(2:end-1);
    else
        Pxx(2:end) = 2 * Pxx(2:end);
    end

    % 7. Build the frequency axis in Hz
    f = k * (fs / L);
end
