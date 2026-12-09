function [u, kf] = fm_modulate(msg, fs, fc, beta, msg_bw)
% FM_MODULATE  Frequency modulation with a chosen modulation index.
%
%   [u, kf] = fm_modulate(msg, fs, fc, beta, msg_bw)
%
%   u(t) = cos( 2*pi*fc*t + 2*pi*kf * integral of m(t) )      (Ac = 1)
%
%   Instead of guessing kf, we pick the modulation index beta and solve for
%   kf from the lecture definition:
%       beta = delta_f_max / W = kf * max|m(t)| / W  ->  kf = beta * W / max|m(t)|
%   so beta << 1 gives NBFM and beta >> 1 gives WBFM by construction.

    msg = msg(:);
    t   = (0 : length(msg)-1).' / fs;
    kf  = beta * msg_bw / max(abs(msg));

    % Running integral of m(t): cumsum adds up samples, dividing by fs
    % turns the sum into an area (rectangle rule, dt = 1/fs).
    msg_integral = cumsum(msg) / fs;

    u = cos(2*pi*fc*t + 2*pi*kf*msg_integral);
end
