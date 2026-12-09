function [msg, fs] = load_message(wav_path)
% LOAD_MESSAGE  Reads the project audio file and returns it as a mono column.
%
%   [msg, fs] = load_message(wav_path)
%
%   Inputs:
%     wav_path - Full path of the .wav file (the handout's eric.wav, Fs = 48 kHz)
%
%   Outputs:
%     msg      - The message m(t) as a column vector (mono)
%     fs       - The sampling frequency read from the file header (Hz)

    if ~isfile(wav_path)
        error('load_message:fileNotFound', 'Audio file not found: %s', wav_path);
    end

    [raw_audio, fs] = audioread(wav_path);

    % If the file happens to be stereo, average the two channels into one.
    % mean(..., 2) works on rows, so a mono file passes through unchanged.
    msg = mean(raw_audio, 2);

    fprintf('-> Loaded "%s": %d samples, Fs = %g kHz, duration = %.2f s\n', ...
            wav_path, length(msg), fs/1e3, length(msg)/fs);
end
