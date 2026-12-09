# Analog Communications -- MATLAB Assignment (Final Project)

    Final Project/
    |-- eric.wav              project audio (from the handout)
    |-- Code/                 run_all.m + exp1_dsb.m, exp2_ssb.m, exp3_fm.m
    |   `-- utils/            shared helper functions (one operation each)
    |-- Figures/              every plot (PNG, 300 dpi) + expN_results.txt logs
    |-- Audio/                every received signal as a .wav (for the discussion)
    |-- Report/               main.tex (submission), house_style.tex, main.pdf
    `-- Study_Guide/          study_guide.tex + study_guide.pdf (team only)

## Workflow
1. In MATLAB: run `Code/run_all.m` (set `PLAY_AUDIO = false` at the top of a
   script to run it silently). Figures/, Audio/ and the result logs are rewritten.
2. Recompile `Report/main.tex` (and `Study_Guide/study_guide.tex`). Both read the
   code, the figures and the logs directly from the folders above -- nothing is
   copied into the LaTeX folders.

## Note on the current figures
The figures and logs shipped with this first version were produced by a line-by-line
Python replica of the MATLAB code (MATLAB was not available where it was built).
Running run_all.m once regenerates them with MATLAB under the same file names; the
noise cases will differ slightly (different random generator), everything else
should match to within rounding.

Requires: Signal Processing Toolbox (resample, hilbert, butter, zp2sos, sosfilt, freqz).
