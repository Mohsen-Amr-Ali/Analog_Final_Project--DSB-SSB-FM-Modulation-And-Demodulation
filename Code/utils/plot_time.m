function fig = plot_time(signals, fs, labels, fig_title, t_zoom)
% PLOT_TIME  Overlays waveforms: full length on top, a zoomed window below.
%
%   fig = plot_time(signals, fs, labels, fig_title, t_zoom)
%
%   signals - cell array of vectors (all sampled at fs)
%   labels  - cell array of legend entries, same length as signals
%   t_zoom  - [t_start t_end] (s) of the zoomed window
%
%   The full view shows the overall shape (e.g. a rectified envelope); the
%   zoom shows individual cycles, where a good recovery sits exactly on top
%   of the original and an error (beating, scaling, phase) is obvious.

    colors = {'#0072BD', '#D95319', '#77AC30'};
    styles = {'-', '--', ':'};

    fig = figure('Name', fig_title, 'NumberTitle', 'off', 'Position', [100 100 900 600]);
    tl  = tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(tl, fig_title, 'FontWeight', 'bold');

    for tile = 1:2
        nexttile(tl); hold on;
        for i = 1:numel(signals)
            t = (0 : length(signals{i})-1).' / fs;
            plot(t, signals{i}, styles{i}, 'Color', colors{i}, 'LineWidth', 0.5 + 0.5*(tile == 2));
        end
        hold off; grid on; box on;
        xlabel('Time (s)'); ylabel('Amplitude');

        if tile == 1
            title('Full Signal');
            xlim([0 length(signals{1})/fs]);
            legend(labels, 'Location', 'northeast');
        else
            title(sprintf('Zoom: %.2f s to %.2f s', t_zoom(1), t_zoom(2)));
            xlim(t_zoom);
        end
    end
end
