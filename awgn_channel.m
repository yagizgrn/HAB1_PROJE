function [r, n, sigma2] = awgn_channel(s, snr_dB, mode, p)
    % =========================================================
    % AWGN CHANNEL: r(t) = s(t) + n(t)
    % Inputs:
    %   s      : Transmitted signal vector
    %   snr_dB : Desired SNR value (in dB)
    %   mode   : 'ASK' (Eb/N0 based) or 'AM' (gamma based)
    %   p      : Settings from the params() function
    % Outputs:
    %   r      : Noisy signal
    %   n      : Added pure noise vector
    %   sigma2 : Theoretical noise variance
    % =========================================================

    % 1. Compute the average power of the signal (P_s or P_R)
    P_s = mean(s.^2);

    % 2. Convert the SNR in dB to a linear ratio
    snr_lin = 10^(snr_dB / 10);

    % 3. Compute the noise power spectral density (N0) according to the mode
    if strcmpi(mode, 'ASK')
        % For ASK: Eb = P_s / Rb  and  Eb/N0 = snr_lin
        Eb = P_s / p.Rb;
        N0 = Eb / snr_lin;
    elseif strcmpi(mode, 'AM')
        % For AM: gamma = P_R / (N0 * W) = snr_lin
        N0 = P_s / (snr_lin * p.W);
    else
        error('Invalid mode! Only ''ASK'' or ''AM'' is allowed.');
    end

    % 4. Noise variance and standard deviation: sigma^2 = N0 * fs / 2
    sigma2 = N0 * p.fs / 2;
    sigma = sqrt(sigma2);

    % 5. Generate Gaussian noise and add it to the signal
    n = sigma * randn(size(s));
    r = s + n;
end
