# Signals and Systems – MATLAB Projects

Two MATLAB course assignments from the **Signals and Systems** course (Shahid Beheshti University, Spring 2025, 2nd semester 1403–1404):

| Project | Topic | Main tools |
|---|---|---|
| [frequency-image-denoising](frequency-image-denoising/) | Image denoising in the frequency domain with ideal, Gaussian, and Butterworth low-pass filters, scored with MSE and PSNR | `fft2`, `ifft2`, `fftshift`, `imnoise`, `immse`, `psnr` |
| [eeg-alpha-theta-analysis](eeg-alpha-theta-analysis/) | Early-stage EEG analysis comparing alpha/theta band energy ratios between healthy and Alzheimer's disease (AD) subjects | `fft`, band-energy integration, threshold rule |

Each folder has its MATLAB script, the original report (in Persian, `report-fa.pdf`), and an `images/` folder with figures taken from the report.

---

## 1. Frequency-Domain Image Denoising

![Denoising results – crab image](frequency-image-denoising/images/crab-denoising-results.png)

### What it does

[`frequency_image_denoising.m`](frequency-image-denoising/frequency_image_denoising.m):

1. Loads an image and converts it to grayscale.
2. Adds zero-mean Gaussian noise (`imnoise(img,'gaussian',0,0.01)`).
3. Computes the centered 2D spectrum: `F = fftshift(fft2(noisy))`.
4. Builds low-pass masks from the distance `D(u,v)` to the center of the spectrum, with cutoff `D0 = 50`:
   - **Ideal:** `H = 1` if `D ≤ D0`, otherwise `0`
   - **Gaussian:** `H = exp(-D² / (2·D0²))`
   - **Butterworth (order n = 2):** `H = 1 / (1 + (D/D0)^(2n))`
   - **Combined:** element-wise product of the three masks
5. Multiplies the spectrum by each mask element by element, then reconstructs the image with `real(ifft2(ifftshift(...)))`.
6. Compares each output with the original using **MSE** (`immse`) and **PSNR** (`psnr`), and shows all six images in one figure.

### Results (from the report)

| Image | Noisy | Ideal LPF | Gaussian | Butterworth | Combined |
|---|---|---|---|---|---|
| Crab  | MSE 645.52 | 227.65 | **144.13** | 174.26 | 250.45 |
| Camel | MSE 637.26 | 223.07 | **167.42** | 187.48 | 244.54 |
| Cat   | MSE 614.54 | 236.90 | **170.49** | 195.56 | 269.89 |

The **Gaussian** filter had the lowest MSE on all three images and kept detail best. The Butterworth filter came second, and its order `n` can be tuned. The ideal filter removes a lot of noise but causes ringing at edges because its cutoff is sharp. The combined filter blurs the most.

> [!NOTE]
> The script computes PSNR on `double` images without setting a peak value. MATLAB therefore uses a peak of 1 instead of 255, so the absolute PSNR values in the report are negative (for example, −21.59 dB). The relative ranking still matches the MSE ranking.

| Camel | Cat |
|---|---|
| ![Camel](frequency-image-denoising/images/camel-denoising-results.png) | ![Cat](frequency-image-denoising/images/cat-denoising-results.png) |

Console output for each test image: [crab](frequency-image-denoising/images/crab-metrics.png), [camel](frequency-image-denoising/images/camel-metrics.png), [cat](frequency-image-denoising/images/cat-metrics.png).

### How to run

1. Requires MATLAB with the **Image Processing Toolbox**.
2. Copy any photo into `frequency-image-denoising/` as `input.jpg`, or change `inputImage` at the top of the script. If no file is found, the script uses MATLAB's built-in `cameraman.tif`.
3. Run `frequency_image_denoising`. Paths are resolved relative to the script's own folder, so you can run it from any current folder.

---

## 2. EEG Alpha/Theta Band Energy-Ratio Analysis

![Alpha/theta ratio per healthy subject](eeg-alpha-theta-analysis/images/alpha-theta-ratio-healthy-subjects.png)

### What it does

[`eeg_alpha_theta_analysis.m`](eeg-alpha-theta-analysis/eeg_alpha_theta_analysis.m) is a simple first-pass screening method:

1. **Threshold from healthy subjects (`normal.mat`).** The file holds 15 subjects. Each subject's `epoch` array is `4 channels × 600 trials × ~120 samples`, sampled at `fs = 250 Hz`. For each channel, the script averages the trials, computes the one-sided FFT power spectrum, and sums the energy in the
   - **alpha band:** 8–13 Hz
   - **theta band:** 4–8 Hz

   Energies are averaged over channels and then over subjects:

   `threshold = mean(alpha energy) / mean(theta energy) ≈ 1.159`
2. **Single-subject ratio.** The same alpha/theta energy ratio is computed for one subject from `AD.mat` or `normal.mat`.
3. **Decision.** If the ratio is below the threshold, the subject is flagged as a *possible Alzheimer's case*. Otherwise the subject is classified as *healthy*. Alzheimer's disease is known to shift EEG power toward slower rhythms, so the alpha/theta ratio drops.

### Results (from the report)

| Test subject | Alpha/theta ratio | Decision (threshold 1.159) |
|---|---|---|
| Healthy #13 | 1.3038 | No AD ✔ |
| Healthy #6  | 2.2230 | No AD ✔ |
| AD #7       | 0.7126 | Possible AD ✔ |
| AD #11      | 0.9156 | Possible AD ✔ |

Screenshots: [dataset structure](eeg-alpha-theta-analysis/images/normal-dataset-structure.png) · [threshold](eeg-alpha-theta-analysis/images/threshold-result.png) · [healthy #13](eeg-alpha-theta-analysis/images/test-healthy-subject-13.png) · [healthy #6](eeg-alpha-theta-analysis/images/test-healthy-subject-06.png) · [AD #7](eeg-alpha-theta-analysis/images/test-ad-subject-07.png) · [AD #11](eeg-alpha-theta-analysis/images/test-ad-subject-11.png)

> [!WARNING]
> This is a course exercise, not a diagnostic tool. The per-subject plot above comes from the report and was made with an earlier development version of the script, so its values do not exactly match the final script. It shows a wide spread among healthy subjects, and several of them fall below the threshold. A single band-ratio feature is not reliable. Better results would need multi-channel and time-domain features, more samples, and machine-learning classifiers.

### How to run

1. Place the course datasets `normal.mat` and `AD.mat` in `eeg-alpha-theta-analysis/`. They are **not included** in this repository because of their size, and they are ignored by `.gitignore`.
2. To choose a subject, edit `i = 11;` and `data = AD(i).epoch;` (or `normal(i).epoch`) in section 2.
3. Run `eeg_alpha_theta_analysis`. The datasets are loaded from the script's own folder, so you can run it from any current folder.

---

## Repository Structure

```text
Signals-and-Systems-MATLAB-Projects/
├── .gitignore
├── README.md
├── frequency-image-denoising/
│   ├── frequency_image_denoising.m        # 2D FFT low-pass denoising + MSE/PSNR
│   ├── report-fa.pdf                      # Original report (Persian)
│   └── images/
│       ├── crab-denoising-results.png
│       ├── crab-metrics.png
│       ├── camel-denoising-results.png
│       ├── camel-metrics.png
│       ├── cat-denoising-results.png
│       └── cat-metrics.png
└── eeg-alpha-theta-analysis/
    ├── eeg_alpha_theta_analysis.m         # Alpha/theta energy ratio + threshold
    ├── report-fa.pdf                      # Original report (Persian)
    └── images/
        ├── alpha-theta-ratio-healthy-subjects.png
        ├── normal-dataset-structure.png
        ├── threshold-result.png
        ├── test-healthy-subject-13.png
        ├── test-healthy-subject-06.png
        ├── test-ad-subject-07.png
        └── test-ad-subject-11.png
```

## Author

**Arghavan Memari**, Signals and Systems course (Instructor: Dr. Pourgholi)
