function y = add_noise(x, snr_db)
% ADD_NOISE  Adds white Gaussian noise for a target SNR (in dB).
%
%   y = add_noise(x, snr_db)
%
%   Equivalent to awgn(x, snr_db, 'measured'), written out so that it is
%   clear where the SNR is measured: over the WHOLE simulated band
%   (0 -> fs/2 = 250 kHz), not only over the 8 kHz the signal occupies.

    signal_power = mean(x(:).^2);
    noise_power  = signal_power / 10^(snr_db/10);

    y = x(:) + sqrt(noise_power) * randn(size(x(:)));
end
