% =========================================================================
% ANALOG COMMUNICATIONS (EEC386) - FINAL PROJECT
% Experiment 1: Double Sideband Modulation (DSB-TC & DSB-SC)
% =========================================================================
% Steps follow section 1.3 of the handout. Every figure is exported to
% Figures/, every received signal is written to Audio/, and the numeric
% results are logged to Figures/exp1_results.txt (read by the report).
% =========================================================================
clear; clc; close all;
addpath(fullfile(fileparts(mfilename('fullpath')), 'utils'));

PLAY_AUDIO = true;   % set to false to run silently (figures/files are still saved)
rng(0);              % fixed noise seed -> same figures and numbers every run

root     = project_root();
if ~exist(fullfile(root, 'Figures'), 'dir'), mkdir(fullfile(root, 'Figures')); end
fid = fopen(fullfile(root, 'Figures', 'exp1_results.txt'), 'w');   % results log for the report

%% 1. PARAMETERS
fc        = 100e3;       % carrier frequency (Hz)
fs_rf     = 5 * fc;      % simulation rate after up-sampling, Fs = 5Fc = 500 kHz
msg_bw    = 4e3;         % message bandwidth after the ideal LPF (Hz)
snr_list  = [0 10 30];   % SNR values for the coherent detector (dB)
t_zoom    = [1.00 1.05]; % 50 ms window used to compare waveforms closely
f_zoom_rf = [fc - 8e3, fc + 8e3];   % spectrum window around the carrier
t_rf_zoom = [1.0000 1.0002];       % 0.2 ms = 20 carrier cycles
f_lo_err  = 100.1e3;     % local oscillator with a frequency error (Hz)
phase_err = 20;          % local oscillator phase error (degrees)

%% 2. STEP 1 -- READ THE AUDIO AND FIND ITS SPECTRUM
[msg, fs] = load_message(fullfile(root, 'eric.wav'));

fig = plot_time_freq(msg, fs, 'Original Message m(t)');
save_figure(fig, 'exp1_01_original');

%% 3. STEPS 2 & 3 -- IDEAL LPF AT 4 KHZ (TIME AND FREQUENCY DOMAIN)
msg_filt = ideal_filter(msg, fs, 0, msg_bw);

fig = plot_time_freq(msg_filt, fs, 'Message after the 4 kHz Ideal LPF', [-6e3 6e3]);
save_figure(fig, 'exp1_02_filtered');

% How much did the LPF remove? Energy above 4 kHz is the only thing lost.
lpf_err = relative_error(msg_filt, msg);
energy_kept = 100 * sum(msg_filt.^2) / sum(msg.^2);
log_result(fid, '[Step 3] Ideal LPF: %.2f %% of the energy kept, relative error = %.2f %%\n', ...
        energy_kept, lpf_err);

%% 4. STEP 4 -- SOUND THE FILTERED SIGNAL
play_and_save(msg_filt, fs, 'exp1_filtered_message', PLAY_AUDIO);

%% 5. STEP 5 -- UP-SAMPLE TO FS = 5FC AND MODULATE (DSB-TC & DSB-SC)
% resample() up-samples by 500/48 with a built-in anti-imaging FIR, so the
% 4 kHz message is unchanged -- only the sample grid gets finer.
msg_rf = resample(msg_filt, fs_rf, fs);
t_rf   = (0 : length(msg_rf)-1).' / fs_rf;
carrier = cos(2*pi*fc*t_rf);

% DSB-SC: u(t) = m(t)cos(2*pi*fc*t) -> no carrier impulse in the spectrum
dsb_sc = msg_rf .* carrier;

% DSB-TC: u(t) = [A + m(t)]cos(2*pi*fc*t), with A = 2*max|m(t)|
% -> modulation index mu = max|m| / A = 0.5 (as the handout specifies)
dc_bias = 2 * max(abs(msg_rf));
dsb_tc  = (dc_bias + msg_rf) .* carrier;
% Power efficiency = sideband power / total power = Pm / (A^2 + Pm)
% (the 1/2 from cos^2 cancels out of the ratio)
msg_power  = mean(msg_rf.^2);
efficiency = 100 * msg_power / (dc_bias^2 + msg_power);
log_result(fid, '[Step 5] DC bias A = %.4f  ->  modulation index = %.2f, DSB-TC power efficiency = %.2f %%\n', ...
        dc_bias, max(abs(msg_rf)) / dc_bias, efficiency);

fig = plot_time_freq(dsb_tc, fs_rf, 'DSB-TC Modulated Signal', f_zoom_rf, true, t_rf_zoom);
save_figure(fig, 'exp1_03_dsb_tc');
fig = plot_time_freq(dsb_sc, fs_rf, 'DSB-SC Modulated Signal', f_zoom_rf, true, t_rf_zoom);
save_figure(fig, 'exp1_04_dsb_sc');

%% 6. STEPS 6 & 7 -- ENVELOPE DETECTION (NO NOISE)
% DSB-TC: A + m(t) > 0 always (mu < 1), so the envelope IS A + m(t).
%         Removing A (the job of the DC-blocking capacitor) leaves m(t).
% DSB-SC: the envelope is |m(t)| -> every negative half is flipped up.
env_tc = envelope_detect(dsb_tc) - dc_bias;
env_sc = envelope_detect(dsb_sc);

% Back to 48 kHz before listening / comparing (handout note in step 7)
env_tc = resample(env_tc, fs, fs_rf);
env_sc = resample(env_sc, fs, fs_rf);

log_result(fid, '[Step 7] Envelope detector error: DSB-TC = %.2f %%, DSB-SC = %.2f %%\n', ...
        relative_error(env_tc, msg_filt), relative_error(env_sc, msg_filt));

fig = plot_time({msg_filt, env_tc}, fs, {'Filtered message', 'Envelope (DC removed)'}, ...
                'DSB-TC: Envelope Detector Output', t_zoom);
save_figure(fig, 'exp1_05_env_tc');
fig = plot_time({msg_filt, env_sc}, fs, {'Filtered message', 'Envelope |m(t)|'}, ...
                'DSB-SC: Envelope Detector Output', t_zoom);
save_figure(fig, 'exp1_06_env_sc');

play_and_save(env_tc, fs, 'exp1_envelope_dsb_tc', PLAY_AUDIO);
play_and_save(env_sc, fs, 'exp1_envelope_dsb_sc', PLAY_AUDIO);

%% 7. STEP 8 -- COHERENT DETECTION OF DSB-SC WITH SNR = 0, 10, 30 dB
log_result(fid, '[Step 8] Coherent detection under AWGN (SNR measured over 0 -> %g kHz):\n', fs_rf/2e3);
for i = 1:numel(snr_list)
    snr_db = snr_list(i);

    rx = add_noise(dsb_sc, snr_db);
    rec = coherent_detect(rx, fs_rf, fc, 0, msg_bw);
    rec = resample(rec, fs, fs_rf);

    % Output SNR = message power / power of whatever is left over.
    % It is far above the channel SNR because the LPF throws away all the
    % noise outside the 4 kHz message band (the noise was spread over 250 kHz).
    n = min(length(rec), length(msg_filt));
    snr_out = 10*log10(sum(msg_filt(1:n).^2) / sum((rec(1:n) - msg_filt(1:n)).^2));
    log_result(fid, '   SNR = %2d dB -> error = %6.2f %%, output SNR = %5.2f dB\n', ...
            snr_db, relative_error(rec, msg_filt), snr_out);

    fig = plot_time_freq(rec, fs, sprintf('DSB-SC Coherent Detection, SNR = %d dB', snr_db), [-6e3 6e3]);
    save_figure(fig, sprintf('exp1_%02d_coherent_snr%d', 6 + i, snr_db));
    play_and_save(rec, fs, sprintf('exp1_coherent_snr%d', snr_db), PLAY_AUDIO);
end

%% 8. STEP 9 -- FREQUENCY ERROR (LO AT 100.1 KHZ)
% Output = m(t)cos(2*pi*100*t): the message is multiplied by a slow
% 100 Hz cosine, so its loudness swells and dies 200 times a second
% (beating). Error expected ~ sqrt(1.5) = 122 % for a full-length signal.
rec_f = coherent_detect(dsb_sc, fs_rf, f_lo_err, 0, msg_bw);
rec_f = resample(rec_f, fs, fs_rf);
log_result(fid, '[Step 9] Frequency error (%.1f kHz): error = %.2f %%\n', ...
        f_lo_err/1e3, relative_error(rec_f, msg_filt));

fig = plot_time({msg_filt, rec_f}, fs, {'Filtered message', 'Received'}, ...
                'Coherent Detection with Frequency Error (100.1 kHz)', t_zoom);
save_figure(fig, 'exp1_10_freq_error');
fig = plot_time_freq(rec_f, fs, 'Coherent Detection with Frequency Error (100.1 kHz)', [-6e3 6e3]);
save_figure(fig, 'exp1_10b_freq_error_spectrum');
play_and_save(rec_f, fs, 'exp1_coherent_freq_error', PLAY_AUDIO);

%% 9. STEP 10 -- PHASE ERROR OF 20 DEGREES
% Output = m(t)cos(20 deg) = 0.94 m(t): same shape, only attenuated.
% Theory: error = 1 - cos(20 deg) = 6.03 %.
rec_p = coherent_detect(dsb_sc, fs_rf, fc, phase_err, msg_bw);
rec_p = resample(rec_p, fs, fs_rf);
log_result(fid, '[Step 10] Phase error (%d deg): error = %.2f %% (theory %.2f %%)\n', ...
        phase_err, relative_error(rec_p, msg_filt), 100*(1 - cosd(phase_err)));

fig = plot_time({msg_filt, rec_p}, fs, {'Filtered message', 'Received'}, ...
                'Coherent Detection with 20^{\circ} Phase Error', t_zoom);
save_figure(fig, 'exp1_11_phase_error');
play_and_save(rec_p, fs, 'exp1_coherent_phase_error', PLAY_AUDIO);

fclose(fid);
disp('-> Experiment 1 complete.');
