function log_result(fid, fmt, varargin)
% LOG_RESULT  fprintf to the Command Window AND to an open results file.
%
%   log_result(fid, fmt, ...)
%
%   Works exactly like fprintf(fmt, ...). The results file (e.g.
%   Figures/exp1_results.txt) is read directly by the LaTeX report, so the
%   numbers quoted in the report are always the ones from the last run.

    fprintf(fmt, varargin{:});
    fprintf(fid, fmt, varargin{:});
end
