function y = coherent_detect(rx, fs, f_lo, phase_deg, f_cut)
% COHERENT_DETECT  Product (synchronous) detector: mixer + ideal low-pass.
%
%   y = coherent_detect(rx, fs, f_lo, phase_deg, f_cut)
%
%   Inputs:
%     rx        - Received band-pass signal (sampled at fs)
%     fs        - Sampling frequency (Hz)
%     f_lo      - Local-oscillator frequency (Hz). Equal to fc when the
%                 receiver is synchronised; 100.1 kHz for the frequency-error test.
%     phase_deg - Local-oscillator phase error (degrees). 0 when synchronised.
%     f_cut     - Cut-off of the ideal low-pass filter (Hz), = message BW.
%
%   For rx = m(t)cos(2*pi*fc*t):
%     rx * 2cos(2*pi*f_lo*t + phi) = m(t)cos(2*pi*df*t + phi)          <- kept by LPF
%                                  + m(t)cos(2*pi*(fc+f_lo)*t + phi)   <- removed by LPF
%   so y = m(t) exactly when df = 0 and phi = 0. The factor 2 in the local
%   oscillator only cancels the 1/2 from the product-to-sum identity.

    t = (0 : length(rx)-1).' / fs;
    local_osc = 2 * cos(2*pi*f_lo*t + deg2rad(phase_deg));

    mixed = rx(:) .* local_osc;
    y = ideal_filter(mixed, fs, 0, f_cut);
end
