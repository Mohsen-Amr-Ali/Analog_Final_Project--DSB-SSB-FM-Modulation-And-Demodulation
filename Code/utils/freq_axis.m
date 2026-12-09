function f = freq_axis(n, fs)
% FREQ_AXIS  Frequency vector (Hz) matching the bins of fftshift(fft(x, n)).
%
%   f = freq_axis(n, fs)
%
%   fftshift puts the zero-frequency bin at index floor(n/2) + 1, so the
%   axis has to start at -floor(n/2) bins. The common (-n/2 : n/2-1) form
%   is only correct when n is even; for odd n it is shifted by half a bin
%   (and the resampled signals here do not always have an even length).

    f = ((0 : n-1) - floor(n/2)) * (fs / n);
    f = f(:);   % column, to match the signals
end
