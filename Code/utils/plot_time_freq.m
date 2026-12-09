function fig = plot_time_freq(x, fs, fig_title, f_limit, use_db, t_zoom)
% PLOT_TIME_FREQ  One figure, two tiles: waveform (top) and spectrum (bottom).
%
%   fig = plot_time_freq(x, fs, fig_title, f_limit, use_db, t_zoom)
%
%   Inputs:
%     x         - Signal to plot
%     fs        - Its sampling frequency (Hz)
%     fig_title - Title shown on the figure and used as its window name
%     f_limit   - Optional [f_min f_max] (Hz) to zoom the spectrum
%     use_db    - Optional, true -> spectrum in dB (default false)
%     t_zoom    - Optional [t_start t_end] (s): adds a middle tile that zooms
%                 into a few carrier cycles
%
%   dB is used when one component dwarfs the rest: a transmitted carrier
%   is ~250x taller than the sidebands next to it, so on a linear axis the
%   sidebands (the actual information) would be invisible.
%
%   t_zoom is used for the modulated signals: 8.5 s of a 100 kHz carrier
%   is ~850,000 cycles, so the full view can only show the envelope as a
%   solid band. The zoomed tile shows the individual carrier cycles.

    if nargin < 4, f_limit = []; end
    if nargin < 5, use_db = false; end
    if nargin < 6, t_zoom = []; end
    n_tiles = 2 + ~isempty(t_zoom);

    t = (0 : length(x)-1).' / fs;
    [X, f] = get_spectrum(x, fs);

    fig = figure('Name', fig_title, 'NumberTitle', 'off', 'Position', [100 100 900 300*n_tiles]);
    tl  = tiledlayout(fig, n_tiles, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(tl, fig_title, 'FontWeight', 'bold');

    % --- Time domain ---
    nexttile(tl);
    plot(t, x, 'Color', '#0072BD');
    xlabel('Time (s)'); ylabel('Amplitude');
    title('Time Domain'); grid on;
    xlim([0 t(end)]);

    % --- Zoomed time domain (optional) ---
    if ~isempty(t_zoom)
        nexttile(tl);
        in_window = t >= t_zoom(1) & t <= t_zoom(2);
        plot(t(in_window)*1e3, x(in_window), '.-', 'Color', '#0072BD', 'LineWidth', 1, 'MarkerSize', 8);   % dots = samples (only 5 per cycle at Fs = 5Fc)
        xlabel('Time (ms)'); ylabel('Amplitude');
        title(sprintf('Zoom: %.1f ms to %.1f ms', 1e3*t_zoom(1), 1e3*t_zoom(2))); grid on;
        xlim(1e3*t_zoom);
    end

    % --- Frequency domain ---
    nexttile(tl);
    % kHz on the axis: the audio is at 48 kHz but the modulated signals at
    % 500 kHz, and kHz keeps the tick labels readable in both cases.
    if use_db
        X_db = 20*log10(abs(X) + eps);    % eps avoids log10(0) = -Inf
        plot(f/1e3, X_db, 'Color', '#D95319');
        ylabel('|X(f)| (dB)');
        ylim([max(X_db) - 100, max(X_db) + 5]);   % 100 dB of dynamic range
    else
        plot(f/1e3, abs(X), 'Color', '#D95319');
        ylabel('|X(f)|');
    end
    xlabel('Frequency (kHz)');
    title('Magnitude Spectrum'); grid on;

    if ~isempty(f_limit)
        xlim(f_limit/1e3);
    else
        xlim([f(1) f(end)]/1e3);
    end
end
