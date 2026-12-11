# Analog Communications -- MATLAB Assignment (Final Project)

    Final Project/
    |-- eric.wav              project audio (from the handout)
    |-- Code/                 run_all.m + exp1_dsb.m, exp2_ssb.m, exp3_fm.m
    |   `-- utils/            shared helper functions (one operation each)
    |-- Figures/              every plot (PNG, 300 dpi) + expN_results.txt logs
    |-- Audio/                every received signal as a .wav (for the discussion)
    |-- Report/               "Analog Final Project Report.tex" (+ .pdf), house_style.tex
    `-- Study_Guide/          study_guide.tex + study_guide.pdf (team only)

## Workflow
1. In MATLAB: run `Code/run_all.m`. With `QUIET = true` (the default) it plays no
   sound and opens no figure windows; Figures/, Audio/ and the result logs are rewritten.
2. Recompile `Report/Analog Final Project Report.tex` (and `Study_Guide/study_guide.tex`). Both read the
   code, the figures and the logs directly from the folders above -- nothing is
   copied into the LaTeX folders.

## Results
The figures, audio and logs in this repository come from a MATLAB run of
run_all.m (quiet mode). The full Command Window output of that run is in
Figures/run_all_log.txt.

Requires: Signal Processing Toolbox (resample, hilbert, butter, zp2sos, sosfilt, freqz).
