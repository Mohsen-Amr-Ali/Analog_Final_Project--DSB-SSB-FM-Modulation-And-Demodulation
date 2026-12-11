% =========================================================================
% ANALOG COMMUNICATIONS (EEC386) - FINAL PROJECT
% Runs the three experiments in order (figures -> Figures/, audio -> Audio/)
% =========================================================================
% QUIET = true : no sound is played and no figure windows open, so the
%                laptop stays free while it runs. Every figure, .wav file
%                and results log is still saved exactly as in a normal run.
% QUIET = false: same as running each experiment by hand (sound + windows).
%
% Everything printed in the Command Window is also kept in
% Figures/run_all_log.txt (each experiment starts with "clc", so the
% earlier output would otherwise scroll away).
% =========================================================================
QUIET = true;

code_dir = fileparts(mfilename('fullpath'));
addpath(fullfile(code_dir, 'utils'));

% These two settings live on the graphics root, so they survive the
% "clear" at the top of every experiment script.
setappdata(groot, 'analog_quiet_run', QUIET);
if QUIET
    set(groot, 'DefaultFigureVisible', 'off');
end

log_file = fullfile(project_root(), 'Figures', 'run_all_log.txt');
if exist(log_file, 'file'), delete(log_file); end
diary(log_file);

try
    run(fullfile(code_dir, 'exp1_dsb.m'));
    run(fullfile(fileparts(mfilename('fullpath')), 'exp2_ssb.m'));
    run(fullfile(fileparts(mfilename('fullpath')), 'exp3_fm.m'));
    run_failed = false;
catch run_error
    run_failed = true;
end

% Always put MATLAB back to normal, even if an experiment failed
diary off;
set(groot, 'DefaultFigureVisible', 'on');
if isappdata(groot, 'analog_quiet_run'), rmappdata(groot, 'analog_quiet_run'); end

if run_failed
    rethrow(run_error);
end
disp('-> All experiments complete. Results logs: Figures/exp1_results.txt ... exp3_results.txt');
