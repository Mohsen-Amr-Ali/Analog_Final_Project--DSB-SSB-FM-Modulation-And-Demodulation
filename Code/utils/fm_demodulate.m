function m_rec = fm_demodulate(u, fs, fc, kf, msg_bw)
% FM_DEMODULATE  Differentiator + envelope detector (handout: [diff, abs, hilbert]).
%
%   m_rec = fm_demodulate(u, fs, fc, kf, msg_bw)
%
%   For u = cos(theta(t)):  du/dt = -theta'(t) sin(theta(t)),
%   with theta'(t) = 2*pi*(fc + kf*m(t)) = 2*pi*f_i(t).
%   The derivative is an AM signal whose envelope is 2*pi*f_i(t), so an
%   envelope detector after the differentiator gives back f_i(t), and
%   m(t) = (f_i(t) - fc) / kf.
%
%   Discrete-time detail: diff() is not a perfect differentiator. For a tone
%   at f it has gain 2*fs*sin(pi*f/fs) instead of 2*pi*f (about 6 % low at
%   100 kHz with fs = 500 kHz, and not linear). Inverting that exact gain
%   with asin gives f_i(t) with no error, which matters for WBFM where f_i
%   swings over tens of kHz.

    du  = [diff(u(:)); 0] * fs;            % differentiator (append 0 to keep the length)
    env = abs(hilbert(du));                % envelope detector

    f_inst = (fs/pi) * asin(min(env / (2*fs), 1));   % exact inverse of the diff() gain
    m_rec  = (f_inst - fc) / kf;

    % The envelope detector's output LPF: anything above the message band
    % (edge transients of hilbert, the 2fc ripple) is not part of m(t).
    m_rec = ideal_filter(m_rec, fs, 0, msg_bw);

    % hilbert() works through the FFT, which treats the signal as periodic:
    % the jump from the last sample back to the first one shows up as a
    % large spike in the envelope for a few ms at both ends. NBFM is very
    % sensitive to it (the useful envelope change is only ~0.4 % of its
    % size), so the first and last 10 ms are muted -- the clip is silent
    % there anyway.
    guard = round(0.01 * fs);
    m_rec([1:guard, end-guard+1:end]) = 0;
end
