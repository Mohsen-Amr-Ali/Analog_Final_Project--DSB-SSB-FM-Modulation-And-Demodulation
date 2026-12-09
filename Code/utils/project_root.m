function root = project_root()
% PROJECT_ROOT  Absolute path of the "Final Project" folder.
%
%   This file lives in <root>/Code/utils, so the root is two levels up.
%   Using the file's own location (instead of pwd) means the scripts work
%   no matter which folder MATLAB is currently in.

    root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
end
