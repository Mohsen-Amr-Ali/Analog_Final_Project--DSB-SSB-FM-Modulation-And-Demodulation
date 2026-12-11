function [psd_db, f] = get_psd(x, fs)
% GET_PSD  Smooth power spectral density (Welch's method), in dB, centred on 0 Hz.
%
%   [psd_db, f] = get_psd(x, fs)
%
%   A single FFT of the whole signal has millions of bins, and each bin of
%   speech (or noise) jumps up and down randomly, so the plotted spectrum is
%   a dense, spiky band. Welch's method cuts the signal into overlapping
%   windowed segments and averages their spectra: the random jumps average
%   out and what remains is the actual shape (sidebands, carrier, cut-offs).
%
%   Segment length = about fs/8 samples (power of 2), i.e. ~8 Hz resolution,
%   which still resolves the 100 Hz frequency-error shift and the sharp
%   4 kHz cut-off of the ideal filters.

    n_seg = 2^nextpow2(round(fs / 8));
    n_seg = min(n_seg, 2^nextpow2(length(x)) / 4);   % short signals: keep several segments

    [pxx, f] = pwelch(x(:), hann(n_seg), n_seg/2, n_seg, fs, 'centered');
    psd_db = 10*log10(pxx + eps);                     % eps avoids log10(0) = -Inf
end
