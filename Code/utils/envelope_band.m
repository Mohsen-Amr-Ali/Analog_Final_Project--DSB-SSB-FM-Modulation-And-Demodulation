function [t_band, lower, upper] = envelope_band(x, fs, n_columns)
% ENVELOPE_BAND  Min/max of a long signal per screen column, for clean plotting.
%
%   [t_band, lower, upper] = envelope_band(x, fs, n_columns)
%
%   8.5 s of a 100 kHz carrier is ~850,000 cycles in 4.3 million samples.
%   Plotting every sample draws thousands of lines on top of each other in
%   every pixel column, which is what made the full-length plots look like
%   a solid, noisy block. Splitting the signal into n_columns chunks and
%   keeping only each chunk's minimum and maximum gives exactly the outline
%   the eye sees anyway (the envelope), with ~2,000 points instead of
%   millions -- clean to look at and much faster to draw and export.

    x = x(:);
    chunk = max(1, floor(length(x) / n_columns));
    n_used = chunk * floor(length(x) / chunk);

    blocks = reshape(x(1:n_used), chunk, []);
    lower  = min(blocks, [], 1).';
    upper  = max(blocks, [], 1).';
    t_band = ((0 : size(blocks, 2)-1).' * chunk + chunk/2) / fs;   % centre of each chunk
end
