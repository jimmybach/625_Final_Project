library(h2o)
library(arrow)
library(dplyr)

source("analysis/ols.R")
source("analysis/lr.R")
source("analysis/ffn.R")
source("analysis/benchmarking.R")
source("analysis/benchmark_analysis.R")

h2o.init(nthreads = -1, max_mem_size='8G')

training_data=h2o.importFile('data/NSDUH_2021_2024_full.parquet')
test_data=h2o.importFile("data/NSDUH_2025_full.parquet")

#ffn_grid_results=run_ffn_grid(training_data, 'models/best_ffn_params_full')
#lr_grid_results=run_lr_grid(training_data, 'gaussian', 'models/best_lr_params_full.rds')

ffn_grid_results=readRDS('models/best_ffn_params_full.rds')
lr_grid_results=readRDS('models/best_lr_params_full.rds')


run_benchmarking('data/NSDUH_2021_2024_full.parquet',
                 "data/NSDUH_2025_full.parquet",
                 lr_grid_results = lr_grid_results,
                 ffn_grid_results = ffn_grid_results,
                 benchmark_path='benchmark_results/benchmark_raw_full.rds',
                 performance_path = 'benchmark_results/performance_raw_full.rds')

results=readRDS('benchmark_results/benchmark_raw_full.rds')
bench_full=make_benchmark_results(results)

scaling_plot=make_comp_scaling_plot(bench_full,
                                    'plots/computational_scaling_full.png', 
                                    design_matrix='full')
relative_runtime_plot=make_rel_run_plot(bench_full, 
                                        'plots/relative_runtime_full.png', 
                                        design_matrix='full')

performance_results=make_performance_results(readRDS('benchmark_results/performance_raw_full.rds'))
pred_performance_plot=make_performance_plot(performance_results, 
                                            'plots/predictive_performance_full.png', 
                                            design_matrix='full')
