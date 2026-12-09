function y = ideal_filter(x, fs, f_low, f_high)
% IDEAL_FILTER  Brick-wall filter applied directly in the frequency domain.
%
%   y = ideal_filter(x, fs, f_low, f_high)
%
%   Keeps every component whose |f| lies in [f_low, f_high] and zeroes the
%   rest, on both the positive and the negative frequency side (so the
%   output stays real).
%     - Low-pass  : f_low = 0
%     - Band-pass : 0 < f_low < f_high   (used to keep a single sideband)
%
%   This is the "ideal filter" the handout asks for: H(f) is exactly 1 in
%   the band and exactly 0 outside it, which is impossible in hardware but
%   trivial on a finite FFT.

    n = length(x);
    f = freq_axis(n, fs);

    X = fftshift(fft(x(:)));
    pass_band = (abs(f) >= f_low) & (abs(f) <= f_high);
    X(~pass_band) = 0;

    % 'symmetric' tells ifft that the spectrum is conjugate-symmetric, so it
    % returns an exactly real signal instead of one with ~1e-17 imaginary dust.
    y = ifft(ifftshift(X), 'symmetric');
end
