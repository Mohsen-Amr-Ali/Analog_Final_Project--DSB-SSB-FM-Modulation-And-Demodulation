function save_figure(fig, file_name)
% SAVE_FIGURE  Exports a figure to Figures/<file_name>.png at 300 dpi.
%
%   save_figure(fig, file_name)
%
%   The report reads its images straight from this folder, so re-running
%   the experiments and recompiling the LaTeX is all it takes to refresh
%   every plot in the report (nothing has to be copied by hand).

    out_dir = fullfile(project_root(), 'Figures');
    if ~exist(out_dir, 'dir')
        mkdir(out_dir);
    end

    out_path = fullfile(out_dir, [file_name, '.png']);
    exportgraphics(fig, out_path, 'Resolution', 300);
    fprintf('   [SAVED] Figures/%s.png\n', file_name);
end
