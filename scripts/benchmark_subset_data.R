library(h2o)
library(arrow)
library(dplyr)

source("analysis/ols.R")
source("analysis/lr.R")
source("analysis/ffn.R")
source("analysis/benchmarking.R")
source("analysis/benchmark_analysis.R")


h2o.init(nthreads = -1, max_mem_size='8G')

#Read in reduced dataset
training_data=h2o.importFile('data/NSDUH_2021_2024.parquet')
test_data=h2o.importFile("data/NSDUH_2025.parquet")

#If you haven't tuned hyperparameters, run the commented lines. If you have,
#Read in saved results to save time.
#ffn_grid_results=run_ffn_grid(training_data, 'models/best_ffn_params.rds')
#lr_grid_results=run_lr_grid(training_data, 'gaussian', 'models/best_lr_params.rds')
ffn_grid_results=readRDS('models/best_ffn_params.rds')
lr_grid_results=readRDS('models/best_lr_params.rds')

run_benchmarking('data/NSDUH_2021_2024.parquet',
                 "data/NSDUH_2025.parquet",
                 lr_grid_results = lr_grid_results,
                 ffn_grid_results = ffn_grid_results,
                 benchmark_path='benchmark_results/benchmark_raw.rds',
                 performance_path = 'benchmark_results/performance_raw.rds')

results=readRDS('benchmark_results/benchmark_raw.rds')

bench_full=make_benchmark_results(results)

comp_scaling_plot=make_comp_scaling_plot(bench_full,'plots/computational_scaling.png')
relative_runtime_plot=make_rel_run_plot(bench_full, 'plots/relative_runtime.png')

performance_results=make_performance_results(readRDS('benchmark_results/performance_raw.rds'))
performance_plot=make_performance_plot(performance_results, 'plots/predictive_performance.png')
