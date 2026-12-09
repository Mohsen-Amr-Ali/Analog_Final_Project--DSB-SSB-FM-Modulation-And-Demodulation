% =========================================================================
% ANALOG COMMUNICATIONS (EEC386) - FINAL PROJECT
% Runs the three experiments in order (figures -> Figures/, audio -> Audio/)
% =========================================================================
% Each experiment starts with "clear", which would also wipe any variable
% defined here, so the folder is looked up again on every line instead of
% being stored once.
% =========================================================================
run(fullfile(fileparts(mfilename('fullpath')), 'exp1_dsb.m'));
run(fullfile(fileparts(mfilename('fullpath')), 'exp2_ssb.m'));
run(fullfile(fileparts(mfilename('fullpath')), 'exp3_fm.m'));
