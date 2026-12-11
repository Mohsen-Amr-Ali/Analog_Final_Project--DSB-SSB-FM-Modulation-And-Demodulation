function quiet = is_quiet_run()
% IS_QUIET_RUN  True when run_all.m was started in quiet mode.
%
%   The flag is stored on the graphics root (groot) instead of in a normal
%   variable, because every experiment script starts with "clear", which
%   would wipe a variable set by run_all.m. Data stored with setappdata on
%   groot survives "clear" and lasts until MATLAB closes or run_all.m
%   removes it.

    quiet = isappdata(groot, 'analog_quiet_run') && getappdata(groot, 'analog_quiet_run');
end
