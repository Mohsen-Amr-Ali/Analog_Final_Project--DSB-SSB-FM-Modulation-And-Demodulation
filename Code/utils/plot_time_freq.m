function fig = plot_time_freq(x, fs, fig_title, f_limit, use_db, t_zoom)
% PLOT_TIME_FREQ  Waveform (top), optional carrier zoom (middle), spectrum (bottom).
%
%   fig = plot_time_freq(x, fs, fig_title, f_limit, use_db, t_zoom)
%
%   Inputs:
%     x         - Signal to plot
%     fs        - Its sampling frequency (Hz)
%     fig_title - Title shown on the figure and used as its window name
%     f_limit   - Optional [f_min f_max] (Hz) to zoom the spectrum
%     use_db    - Kept for compatibility: the spectrum is always a PSD in dB
%     t_zoom    - Optional [t_start t_end] (s): adds a middle tile that zooms
%                 into a few carrier cycles
%
%   - Full-length view: drawn as a min/max band (envelope_band), so a signal
%     with millions of samples shows its outline instead of a solid block.
%   - Spectrum: Welch PSD in dB (get_psd). dB keeps both a carrier ~250x
%     taller than its sidebands and the sidebands themselves visible, and
%     the averaging removes the dense spikes of a raw FFT.

    if nargin < 4, f_limit = []; end
    if nargin < 6, t_zoom = []; end
    n_tiles = 2 + ~isempty(t_zoom);
    blue = [0 0.447 0.741];

    t = (0 : length(x)-1).' / fs;

    fig = figure('Name', fig_title, 'NumberTitle', 'off', 'Position', [100 100 900 280*n_tiles]);
    apply_light_theme(fig);
    tl  = tiledlayout(fig, n_tiles, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(tl, fig_title, 'FontWeight', 'bold');

    % --- Full-length time domain (outline) ---
    nexttile(tl);
    [t_band, lower, upper] = envelope_band(x, fs, 2000);
    fill([t_band; flipud(t_band)], [upper; flipud(lower)], blue, ...
         'FaceAlpha', 0.35, 'EdgeColor', 'none'); hold on;
    plot(t_band, upper, 'Color', blue, 'LineWidth', 0.8);
    plot(t_band, lower, 'Color', blue, 'LineWidth', 0.8); hold off;
    xlabel('Time (s)'); ylabel('Amplitude');
    title('Time Domain (full length, outline)'); grid on; box on;
    xlim([0 t(end)]);
    ylim(1.15 * max(abs(x)) * [-1 1]);           % symmetric: 0 sits in the middle

    % --- Zoomed time domain (optional) ---
    if ~isempty(t_zoom)
        nexttile(tl);
        in_window = t >= t_zoom(1) & t <= t_zoom(2);
        % dots = the actual samples (only 5 per carrier cycle at Fs = 5Fc)
        plot(1e3*(t(in_window) - t_zoom(1)), x(in_window), '.-', ...
             'Color', blue, 'LineWidth', 0.8, 'MarkerSize', 7);
        xlabel(sprintf('Time after t = %.1f s (ms)', t_zoom(1))); ylabel('Amplitude');
        title('Zoom: individual carrier cycles'); grid on;
        xlim(1e3*(t_zoom - t_zoom(1)));
        ylim(1.15 * max(abs(x)) * [-1 1]);
    end

    % --- Spectrum (Welch PSD in dB) ---
    nexttile(tl);
    [psd_db, f] = get_psd(x, fs);
    if ~isempty(f_limit)
        in_view = f >= f_limit(1) & f <= f_limit(2);
    else
        in_view = true(size(f));
    end
    plot(f/1e3, psd_db, 'Color', [0.85 0.325 0.098], 'LineWidth', 0.9);
    xlabel('Frequency (kHz)'); ylabel('PSD (dB/Hz)');
    title('Power Spectral Density (Welch)'); grid on;
    if ~isempty(f_limit)
        xlim(f_limit/1e3);
    else
        xlim([f(1) f(end)]/1e3);
    end
    top = max(psd_db(in_view));
    ylim([top - 90, top + 5]);                  % 90 dB of dynamic range
end
