function play_and_save(x, fs, file_name, play_audio)
% PLAY_AND_SAVE  Plays a signal (handout: [sound]) and writes it to Audio/.
%
%   play_and_save(x, fs, file_name, play_audio)
%
%   - x is normalised to a peak of 0.99 first: sound() and audiowrite()
%     clip anything outside [-1, 1], and every case then plays at the same
%     loudness (so a pure gain change, e.g. cos(20 deg), is not audible).
%   - Saving to Audio/ lets the team listen to every case again during the
%     discussion without re-running the whole simulation.
%   - fs must be the AUDIO rate (48 kHz), so every signal is resampled
%     back down before it gets here.
%   - The .wav file is always written, even in quiet mode.

    x = x(:) / max(abs(x)) * 0.99;

    out_dir = fullfile(project_root(), 'Audio');
    if ~exist(out_dir, 'dir')
        mkdir(out_dir);
    end
    audiowrite(fullfile(out_dir, [file_name, '.wav']), x, fs);

    % run_all.m can switch playback off for the whole run (quiet mode)
    % without touching the PLAY_AUDIO setting inside the experiment files.
    if play_audio && ~is_quiet_run()
        fprintf('   [PLAYING] %s ...\n', file_name);
        sound(x, fs);
        pause(length(x)/fs + 0.5);   % wait for it to finish before the next one
    end
end
