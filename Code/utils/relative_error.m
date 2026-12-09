function err_pct = relative_error(y, ref)
% RELATIVE_ERROR  Normalised RMS error between a recovered and a reference signal.
%
%   err_pct = relative_error(y, ref)
%
%   err = ||y - ref|| / ||ref|| * 100 %.
%   0 % means a perfect copy, 100 % means the error is as strong as the
%   message itself. Both vectors are cut to the shorter length first,
%   because resample() can return one extra sample.

    n = min(length(y), length(ref));
    y = y(1:n);   ref = ref(1:n);

    err_pct = 100 * norm(y(:) - ref(:)) / norm(ref(:));
end
