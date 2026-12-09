function [X, f] = get_spectrum(x, fs)
% GET_SPECTRUM  Centered spectrum of a sampled signal.
%
%   [X, f] = get_spectrum(x, fs)
%
%   X is scaled by 1/fs so that it approximates the continuous Fourier
%   transform X(f) (same scaling we used in the Signals project), and f is
%   the matching frequency axis in Hz.

    n = length(x);
    X = fftshift(fft(x(:))) / fs;   % shift 0 Hz to the middle of the vector
    f = freq_axis(n, fs);
end
