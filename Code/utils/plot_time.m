function fig = plot_time(signals, fs, labels, fig_title, t_zoom)
% PLOT_TIME  Compares a received signal with the original message.
%
%   fig = plot_time(signals, fs, labels, fig_title, t_zoom)
%
%   signals - {original, received}, both sampled at fs
%   labels  - legend entries for the two signals
%   t_zoom  - [t_start t_end] (s) of the zoomed window
%
%   Three tiles, each answering one question:
%     1. Full length -- the original as a shaded band and the received
%        signal's outline as lines: does the overall shape match?
%     2. Zoom -- original thick and light, received thin and dark on top:
%        does it follow cycle by cycle?
%     3. Error = received - original, on the SAME vertical scale as the
%        message: a perfect fit is a flat line at 0, and any mismatch
%        (rectification, beating, scaling) shows up directly.

    ref = signals{1}(:);   y = signals{2}(:);
    n = min(length(ref), length(y));
    ref = ref(1:n);        y = y(1:n);
    t = (0 : n-1).' / fs;

    blue   = [0 0.447 0.741];
    orange = [0.85 0.325 0.098];
    y_lim  = 1.15 * max(abs([ref; y])) * [-1 1];   % one symmetric scale for all tiles
    err_pct = 100 * norm(y - ref) / norm(ref);

    fig = figure('Name', fig_title, 'NumberTitle', 'off', 'Position', [100 100 900 820]);
    apply_light_theme(fig);
    tl  = tiledlayout(fig, 3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(tl, fig_title, 'FontWeight', 'bold');

    % --- 1. Full length ---
    nexttile(tl);
    [tb, lo_r, up_r] = envelope_band(ref, fs, 2000);
    [~,  lo_y, up_y] = envelope_band(y,   fs, 2000);
    h1 = fill([tb; flipud(tb)], [up_r; flipud(lo_r)], blue, 'FaceAlpha', 0.40, 'EdgeColor', 'none'); hold on;
    h2 = plot(tb, up_y, 'Color', orange, 'LineWidth', 0.6);
    plot(tb, lo_y, 'Color', orange, 'LineWidth', 0.6); hold off;
    grid on; box on; xlim([0 t(end)]); ylim(y_lim);
    xlabel('Time (s)'); ylabel('Amplitude');
    title('Full Signal (shaded: original, lines: received outline)');
    legend([h1 h2], labels, 'Location', 'northeast');

    % --- 2. Zoom ---
    nexttile(tl);
    in_window = t >= t_zoom(1) & t <= t_zoom(2);
    plot(t(in_window), ref(in_window), 'Color', [0.62 0.78 0.92], 'LineWidth', 3); hold on;   % light, thick: the original
    plot(t(in_window), y(in_window), 'Color', orange, 'LineWidth', 1); hold off;
    grid on; box on; xlim(t_zoom); ylim(y_lim);
    xlabel('Time (s)'); ylabel('Amplitude');
    title(sprintf('Zoom: %.2f s to %.2f s', t_zoom(1), t_zoom(2)));
    legend(labels, 'Location', 'northeast');

    % --- 3. Error ---
    nexttile(tl);
    [tb, lo_e, up_e] = envelope_band(y - ref, fs, 2000);
    fill([tb; flipud(tb)], [up_e; flipud(lo_e)], [0.3 0.3 0.3], 'FaceAlpha', 0.45, 'EdgeColor', [0.3 0.3 0.3]);
    grid on; box on; xlim([0 t(end)]); ylim(y_lim);
    xlabel('Time (s)'); ylabel('Amplitude');
    title(sprintf('Error = received - original (same scale), RMS error = %.2f %%', err_pct));
end
