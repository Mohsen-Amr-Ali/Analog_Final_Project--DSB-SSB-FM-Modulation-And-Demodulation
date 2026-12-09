function env = envelope_detect(x)
% ENVELOPE_DETECT  Ideal envelope detector, as given in the handout.
%
%   env = envelope_detect(x)
%
%   hilbert(x) returns the analytic signal x + j*x_hat. Its magnitude is
%   the envelope of x, which is exactly what a diode + RC envelope detector
%   tries to follow in hardware (without the ripple and the RC trade-off).

    env = abs(hilbert(x(:)));
end
