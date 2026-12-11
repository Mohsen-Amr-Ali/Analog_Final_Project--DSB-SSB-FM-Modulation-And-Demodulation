function apply_light_theme(fig)
% APPLY_LIGHT_THEME  Forces the light figure theme (MATLAB R2025a+ dark mode).
%
%   In dark mode, MATLAB draws and exports figures with a black background,
%   which looks out of place in a printed report. Older MATLAB versions have
%   no 'Theme' property and are always light, so the check simply skips them.

    if isprop(fig, 'Theme')
        fig.Theme = 'light';
    end
end
