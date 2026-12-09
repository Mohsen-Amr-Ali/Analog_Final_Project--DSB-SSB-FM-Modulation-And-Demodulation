% =========================================================================
% ANALOG COMMUNICATIONS (EEC386) - FINAL PROJECT
% Experiment 2: Single Sideband Modulation (SSB-SC & SSB-TC)
% =========================================================================
% Steps follow section 2.3 of the handout. Steps 1-4 are identical to
% Experiment 1, so their figures are not exported again here.
% =========================================================================
clear; clc; close all;
addpath(fullfile(fileparts(mfilename('fullpath')), 'utils'));

PLAY_AUDIO = true;
rng(0);

root = project_root();
if ~exist(fullfile(root, 'Figures'), 'dir'), mkdir(fullfile(root, 'Figures')); end
fid = fopen(fullfile(root, 'Figures', 'exp2_results.txt'), 'w');

%% 1. PARAMETERS
fc        = 100e3;       % carrier frequency (Hz)
fs_rf     = 5 * fc;      % Fs = 5Fc = 500 kHz
msg_bw    = 4e3;         % message bandwidth W (Hz)
snr_list  = [0 10 30];   % SNR values (dB)
butter_n  = 4;           % order of the practical Butterworth filters
t_zoom    = [1.00 1.05]; % 50 ms window used to compare waveforms closely
f_zoom_rf = [fc - 8e3, fc + 8e3];   % spectrum window around the carrier
t_rf_zoom = [1.0000 1.0002];       % 0.2 ms = 20 carrier cycles

%% 2. STEPS 1-3 -- READ, IDEAL LPF AT 4 KHZ (same as Experiment 1)
[msg, fs] = load_message(fullfile(root, 'eric.wav'));
msg_filt  = ideal_filter(msg, fs, 0, msg_bw);

%% 3. STEP 4 -- DSB-SC AT FC = 100 KHZ
msg_rf  = resample(msg_filt, fs_rf, fs);
t_rf    = (0 : length(msg_rf)-1).' / fs_rf;
dsb_sc  = msg_rf .* cos(2*pi*fc*t_rf);

fig = plot_time_freq(dsb_sc, fs_rf, 'DSB-SC Modulated Signal', f_zoom_rf, true, t_rf_zoom);
save_figure(fig, 'exp2_01_dsb_sc');

%% 4. STEP 5 -- KEEP THE LOWER SIDEBAND WITH AN IDEAL BAND-PASS FILTER
% The LSB of m(t)cos(2*pi*fc*t) lives in fc-W <= |f| <= fc, so an ideal
% band-pass over exactly that band removes the USB completely. The result
% is u(t) = 1/2 [m(t)cos(2*pi*fc*t) + m_hat(t)sin(2*pi*fc*t)]  (LSB form),
% where the 1/2 comes from throwing away half of the DSB-SC spectrum.
ssb_ideal = ideal_filter(dsb_sc, fs_rf, fc - msg_bw, fc);

fig = plot_time_freq(ssb_ideal, fs_rf, 'SSB-SC (LSB) -- Ideal Filter', f_zoom_rf, true, t_rf_zoom);
save_figure(fig, 'exp2_02_ssb_ideal');

%% 5. STEP 6 -- COHERENT DETECTION OF THE IDEAL SSB (NO NOISE)
% Mixing with 2cos(2*pi*fc*t) and low-passing gives m(t)/2, so the output
% is multiplied by 2 to undo the sideband filter's 1/2.
rec_ideal = 2 * coherent_detect(ssb_ideal, fs_rf, fc, 0, msg_bw);
rec_ideal = resample(rec_ideal, fs, fs_rf);
log_result(fid, '[Step 6] Ideal SSB, coherent detection: error = %.2f %%\n', ...
           relative_error(rec_ideal, msg_filt));

fig = plot_time_freq(rec_ideal, fs, 'SSB Coherent Detection -- Ideal Filters', [-6e3 6e3]);
save_figure(fig, 'exp2_03_coherent_ideal');
play_and_save(rec_ideal, fs, 'exp2_coherent_ideal', PLAY_AUDIO);

%% 6. STEP 7 -- REPEAT STEPS 5 & 6 WITH PRACTICAL 4TH-ORDER BUTTERWORTH FILTERS
% Sideband filter : band-pass over [fc-W, fc].
%                   (butter doubles the order for band-pass designs, so the
%                    4th-order prototype gives an 8th-order band-pass.)
% Detector filter : low-pass at W.
%
% The filters are used as second-order sections (sos) instead of [b, a]:
% a pass band of 4 kHz at Fs = 500 kHz puts all 8 poles extremely close to
% z = 1, and expanding them into one long polynomial loses enough precision
% to make the filter unstable -- the same numerical problem we ran into with
% high-order designs in the DSP project. Cascaded biquads avoid it.
[z, p, k] = butter(butter_n, [fc - msg_bw, fc] / (fs_rf/2), 'bandpass');
sos_bp = zp2sos(z, p, k);
[z, p, k] = butter(butter_n, msg_bw / (fs_rf/2), 'low');
sos_lp = zp2sos(z, p, k);

% Practical SSB: causal filtering, like real hardware ([butter, filter])
ssb_butter = sosfilt(sos_bp, dsb_sc);

% How much of the USB leaked through? (energy in fc < |f| <= fc+W vs LSB)
[X_ssb, f_rf] = get_spectrum(ssb_butter, fs_rf);
usb_energy = sum(abs(X_ssb(abs(f_rf) > fc & abs(f_rf) <= fc + msg_bw)).^2);
lsb_energy = sum(abs(X_ssb(abs(f_rf) >= fc - msg_bw & abs(f_rf) <= fc)).^2);
log_result(fid, '[Step 7] Butterworth SSB: USB leakage = %.2f dB relative to the LSB\n', ...
           10*log10(usb_energy / lsb_energy));

fig = plot_time_freq(ssb_butter, fs_rf, 'SSB-SC (LSB) -- 4th-Order Butterworth Filter', f_zoom_rf, true, t_rf_zoom);
save_figure(fig, 'exp2_04_ssb_butter');

% The filter's actual response next to the ideal one, around the carrier
f_zoom = linspace(fc - 2*msg_bw, fc + 2*msg_bw, 4001).';
h_bp   = freqz(sos_bp, f_zoom, fs_rf);
fig = figure('Name', 'Butterworth Sideband Filter', 'NumberTitle', 'off', 'Position', [100 100 900 380]);
plot(f_zoom/1e3, 20*log10(abs(h_bp)), 'Color', '#0072BD', 'LineWidth', 1.2); hold on;
plot(f_zoom/1e3, 20*log10(max(double(f_zoom >= fc - msg_bw & f_zoom <= fc), 1e-6)), '--', ...
     'Color', '#D95319', 'LineWidth', 1.2);
xline(fc/1e3, ':k', 'f_c'); hold off;
ylim([-60 5]); grid on;
xlabel('Frequency (kHz)'); ylabel('|H(f)| (dB)');
title('Sideband Filter: 4th-Order Butterworth vs Ideal');
legend('Butterworth band-pass', 'Ideal band-pass', 'Location', 'southwest');
save_figure(fig, 'exp2_04b_butter_response');

% Coherent detection with the practical low-pass
mixed      = ssb_butter .* (2*cos(2*pi*fc*t_rf));
rec_butter = 2 * sosfilt(sos_lp, mixed);
rec_butter = resample(rec_butter, fs, fs_rf);

% The waveform error is large because of the filters' non-linear phase,
% so the magnitude-spectrum error is logged as well (what the ear hears).
log_result(fid, '         Butterworth detection: waveform error = %.2f %%, magnitude-spectrum error = %.2f %%\n', ...
           relative_error(rec_butter, msg_filt), spectral_error(rec_butter, msg_filt));
log_result(fid, '         (ideal-filter detection for comparison: magnitude-spectrum error = %.2f %%)\n', ...
           spectral_error(rec_ideal, msg_filt));

fig = plot_time_freq(rec_butter, fs, 'SSB Coherent Detection -- Butterworth Filters', [-6e3 6e3]);
save_figure(fig, 'exp2_05_coherent_butter');
fig = plot_time({msg_filt, rec_butter}, fs, {'Filtered message', 'Received (Butterworth)'}, ...
                'SSB Coherent Detection -- Butterworth vs Original', t_zoom);
save_figure(fig, 'exp2_05b_butter_vs_original');
play_and_save(rec_butter, fs, 'exp2_coherent_butter', PLAY_AUDIO);

%% 7. STEP 8 -- IDEAL-FILTER SSB WITH NOISE (SNR = 0, 10, 30 dB)
log_result(fid, '[Step 8] Ideal SSB under AWGN:\n');
for i = 1:numel(snr_list)
    snr_db = snr_list(i);

    rx  = add_noise(ssb_ideal, snr_db);
    rec = 2 * coherent_detect(rx, fs_rf, fc, 0, msg_bw);
    rec = resample(rec, fs, fs_rf);

    n = min(length(rec), length(msg_filt));
    snr_out = 10*log10(sum(msg_filt(1:n).^2) / sum((rec(1:n) - msg_filt(1:n)).^2));
    log_result(fid, '   SNR = %2d dB -> error = %6.2f %%, output SNR = %5.2f dB\n', ...
               snr_db, relative_error(rec, msg_filt), snr_out);

    fig = plot_time_freq(rec, fs, sprintf('SSB Coherent Detection, SNR = %d dB', snr_db), [-6e3 6e3]);
    save_figure(fig, sprintf('exp2_%02d_coherent_snr%d', 5 + i, snr_db));
    play_and_save(rec, fs, sprintf('exp2_coherent_snr%d', snr_db), PLAY_AUDIO);
end

%% 8. STEP 9 -- SSB-TC + ENVELOPE DETECTOR (IDEAL FILTER, NO NOISE)
% u(t) = A cos(2*pi*fc*t) + SSB(t), with A = 2*max|m(t)|.
% Envelope = sqrt( (A + m/2)^2 + (m_hat/2)^2 )  ~  A + m(t)/2   when A >> |m|.
% The m_hat term never fully disappears, so SSB-TC + ED is only approximate.
dc_bias = 2 * max(abs(msg_rf));
ssb_tc  = dc_bias * cos(2*pi*fc*t_rf) + ssb_ideal;

fig = plot_time_freq(ssb_tc, fs_rf, 'SSB-TC (LSB) Modulated Signal', f_zoom_rf, true, t_rf_zoom);
save_figure(fig, 'exp2_09_ssb_tc');

env = envelope_detect(ssb_tc);
rec_tc = 2 * (env - dc_bias);                % remove the carrier level, undo the 1/2
rec_tc = ideal_filter(rec_tc, fs_rf, 0, msg_bw);   % ED output smoothing (keep only W)
rec_tc = resample(rec_tc, fs, fs_rf);
log_result(fid, '[Step 9] SSB-TC + envelope detector: error = %.2f %%\n', ...
           relative_error(rec_tc, msg_filt));

fig = plot_time({msg_filt, rec_tc}, fs, {'Filtered message', 'Envelope detector output'}, ...
                'SSB-TC: Envelope Detector Output', t_zoom);
save_figure(fig, 'exp2_10_ssb_tc_envelope');
play_and_save(rec_tc, fs, 'exp2_ssb_tc_envelope', PLAY_AUDIO);

fclose(fid);
disp('-> Experiment 2 complete.');
