function err_pct = spectral_error(y, ref)
% SPECTRAL_ERROR  Relative error between the MAGNITUDE spectra of two signals.
%
%   err_pct = spectral_error(y, ref)
%
%   err = || |Y(f)| - |REF(f)| || / || |REF(f)| || * 100 %
%
%   Unlike relative_error, this ignores phase. A causal Butterworth filter
%   shifts every frequency by a different phase (non-linear phase), so the
%   waveform no longer lines up with the original even when the same
%   frequencies are present with almost the same strength. The ear is
%   largely insensitive to that kind of phase change, so this number is
%   closer to "how different does it sound".

    n = min(length(y), length(ref));
    Y = abs(fft(y(1:n)));
    R = abs(fft(ref(1:n)));

    err_pct = 100 * norm(Y - R) / norm(R);
end
