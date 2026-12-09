% =========================================================================
% ANALOG COMMUNICATIONS (EEC386) - FINAL PROJECT
% Experiment 3: Frequency Modulation (NBFM & WBFM)
% =========================================================================
% Steps follow section 3.3 of the handout. Both narrowband and wideband FM
% are generated from the same message, so their spectra can be compared
% directly (step 2) against the NBFM/WBFM condition (step 3).
% =========================================================================
clear; clc; close all;
addpath(fullfile(fileparts(mfilename('fullpath')), 'utils'));

PLAY_AUDIO = true;

root = project_root();
if ~exist(fullfile(root, 'Figures'), 'dir'), mkdir(fullfile(root, 'Figures')); end
fid = fopen(fullfile(root, 'Figures', 'exp3_results.txt'), 'w');

%% 1. PARAMETERS
fc      = 100e3;        % carrier frequency (Hz)
fs_rf   = 5 * fc;       % Fs = 5Fc = 500 kHz
msg_bw  = 4e3;          % message bandwidth W (Hz)
betas   = [0.1, 5];     % NBFM: beta << 1  |  WBFM: beta >> 1
names   = {'NBFM', 'WBFM'};
t_zoom  = [1.00 1.05];  % 50 ms window used to compare waveforms closely
t_rf_zoom = [1.0000 1.0002];  % 0.2 ms = 20 carrier cycles

%% 2. STEP 1 -- REPEAT STEPS 1-4 OF EXPERIMENT 1
[msg, fs] = load_message(fullfile(root, 'eric.wav'));
msg_filt  = ideal_filter(msg, fs, 0, msg_bw);
msg_rf    = resample(msg_filt, fs_rf, fs);

%% 3. STEPS 2-4 -- GENERATE, INSPECT AND DEMODULATE NBFM / WBFM
for i = 1:numel(betas)
    beta = betas(i);
    name = names{i};

    % --- Step 2: modulation and spectrum ---
    [u, kf] = fm_modulate(msg_rf, fs_rf, fc, beta, msg_bw);
    delta_f = kf * max(abs(msg_rf));              % peak frequency deviation
    carson  = 2 * (delta_f + msg_bw);             % Carson's rule: 2(beta + 1)W

    % Share of the power inside Carson's band fc +- B_T/2 (the lecture
    % defines the effective bandwidth as the band holding >= 98 % of it).
    [U, f_rf]    = get_spectrum(u, fs_rf);
    in_carson    = abs(abs(f_rf) - fc) <= carson/2;
    carson_power = 100 * sum(abs(U(in_carson)).^2) / sum(abs(U).^2);

    % Peak phase deviation actually reached. beta is the peak phase only
    % for a tone at f = W; phi(t) integrates m(t), so the strong
    % low-frequency content of speech swings it much further. The
    % message's tiny DC level is removed first: it only shifts the carrier
    % by kf*mean(m) (a fraction of a Hz) and would make phi drift forever.
    phi = 2*pi*kf * cumsum(msg_rf - mean(msg_rf)) / fs_rf;

    log_result(fid, '[%s] beta = %.2f -> kf = %.1f Hz per unit amplitude, peak deviation = %.2f kHz\n', ...
               name, beta, kf, delta_f/1e3);
    log_result(fid, '       Carson bandwidth 2(beta + 1)W = %.1f kHz, holding %.4f %% of the power\n', ...
               carson/1e3, carson_power);
    log_result(fid, '       Phase deviation phi(t): peak = %.2f rad, RMS = %.2f rad\n', ...
               max(abs(phi)), sqrt(mean(phi.^2)));

    if beta < 1
        zoom_f = [fc - 10e3, fc + 10e3];
    else
        zoom_f = [fc - 40e3, fc + 40e3];
    end
    fig = plot_time_freq(u, fs_rf, sprintf('%s Signal (\\beta = %g)', name, beta), zoom_f, true, t_rf_zoom);
    save_figure(fig, sprintf('exp3_%02d_%s_spectrum', i, lower(name)));

    % --- Step 4: differentiator + envelope detector (no noise) ---
    rec = fm_demodulate(u, fs_rf, fc, kf, msg_bw);
    rec = resample(rec, fs, fs_rf);
    log_result(fid, '       Demodulation error = %.2f %%\n', relative_error(rec, msg_filt));

    fig = plot_time({msg_filt, rec}, fs, {'Filtered message', 'Demodulated'}, ...
                    sprintf('%s: Differentiator + Envelope Detector Output', name), t_zoom);
    save_figure(fig, sprintf('exp3_%02d_%s_demod', i + 2, lower(name)));
    play_and_save(rec, fs, sprintf('exp3_%s_demodulated', lower(name)), PLAY_AUDIO);
end

fclose(fid);
disp('-> Experiment 3 complete.');
