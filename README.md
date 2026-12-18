# Predicting psychological distress with NSDUH data

This project compares the predictive performance and training time of three approaches for predicting Kessler-6 (K6) psychological distress scores from demographic, substance-use, and BMI variables:

- Ordinary least squares (OLS), using R's `lm.fit()`.
- Regularized Gaussian regression, using H2O's IRLSM solver.
- A feedforward neural network (FFN), using H2O Deep Learning.

Models are trained on pooled 2021–2024 National Survey on Drug Use and Health (NSDUH) data and evaluated on the 2025 survey. The analysis compares all 23 candidate predictors with a reduced set selected by backward elimination. After removing rows with missing values, the report describes 178,345 training and 39,945 test observations. See the [final report](625_Final.pdf) for methods, limitations, and complete results.

## Results

At the largest training sample size, the full-predictor FFN achieved a test RMSE of 5.763 and R² of 0.210; full-predictor OLS achieved an RMSE of 5.808 and R² of 0.197. The reduced-predictor FFN achieved the lowest MAE (4.584). The report found that FFN training took over 10 times as long as OLS across the evaluated sample sizes. These are aggregate results; substantial variation in individual distress scores remained unexplained.

## Repository contents

- `625_Final.Rmd` and `625_Final.pdf` — report source and rendered report.
- `data/` — processed full and reduced training and test datasets in Parquet format.
- `scripts/` — data preparation, model fitting, selection, benchmarking, and plotting code.
- `models/` — saved H2O selection model and tuned hyperparameters.
- `benchmark_results/` — saved runtime and predictive-performance results.
- `plots/` — generated diagnostics and comparison figures.

## Requirements

R 4.6.1 and H2O 3.46.0.12 were used for the analysis. Install Java for H2O and the R packages used by the scripts:

```r
install.packages(c("tidyverse", "arrow", "h2o", "bench", "patchwork", "car", "rmarkdown", "ggh4x"))
```

Rendering the PDF report also requires a LaTeX installation with XeLaTeX. The benchmarks initialize H2O with all available CPU threads and an 8 GB maximum heap; adjust `h2o.init()` calls if needed. Full grid searches and benchmarks can take substantial time.

## Running the analysis

Run commands from the repository root, for example by opening `625_Final_Project.Rproj` in RStudio. Existing processed datasets, tuned parameters, results, and figures can be inspected without rerunning the analysis. Rerunning scripts overwrites their output files.

1. **Optional: rebuild the full datasets.** Obtain the raw 2021–2024 and 2025 NSDUH R data files and update the two input paths in `scripts/Data_Processing.R`. The script expects objects named `NSDUH_2021_2024` and `NSDUH_2025` in those files. Run `source("scripts/Data_Processing.R")` to select variables, remove missing rows, harmonize BMI, and write the full Parquet files.
2. **Optional: repeat predictor selection.** Run `library(dplyr)` followed by `source("scripts/selection_script.R")` to create the reduced datasets and save the selected H2O model.
3. **Run benchmarks.** In both `scripts/benchmark_subset_data.R` and `scripts/benchmark_full_data.R`, change the five `source("analysis/...` paths to `source("scripts/...` to match this repository. Then run either script with `source("scripts/benchmark_subset_data.R")` or `source("scripts/benchmark_full_data.R")`. The scripts load saved hyperparameters by default; their commented grid-search calls can be enabled to retune them. They write results to `benchmark_results/` and comparison plots to `plots/`.
4. **Render the report**, if desired, with `rmarkdown::render("625_Final.Rmd")`.

Benchmarking evaluates nested training subsets at sizes from 1,000 to 178,345, with five timed iterations per model and sample size. Test performance is measured with RMSE, MAE, and out-of-sample R². The scripts use a fixed seed, but runtime depends on the machine and environment.

## Authors and license

Jimmy Bach and Payson Johanson. Code is available under the [MIT License](LICENSE).
