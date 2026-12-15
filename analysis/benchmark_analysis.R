library(dplyr)
library(tidyr)
library(ggplot2)

results <- readRDS("benchmark_results/benchmark_raw.rds")

performance_results <- readRDS(
  "benchmark_results/performance_raw.rds"
) |>
  bind_rows()

benchmark_results <- bind_rows(
  lapply(names(results), function(n) {
    
    tibble::as_tibble(results[[n]]) |>
      transmute(
        model = c("OLS", "IRLSM", "FFN"),
        sample_size = as.numeric(n),
        time = lapply(time, as.numeric)
      ) |>
      unnest(time)
    
  })
)

benchmark_summary <- benchmark_results |>
  group_by(model, sample_size) |>
  summarise(
    mean_time = mean(time),
    median_time = median(time),
    sd_time = sd(time),
    n_runs = n(),
    .groups = "drop"
  )

ggplot(benchmark_summary,
       aes(x = sample_size,
           y = mean_time,
           color = model)) +
  geom_line() +
  geom_point() +
  geom_errorbar(
    aes(
      ymin = pmax(0, mean_time - sd_time),
      ymax = mean_time + sd_time
    ),
    width = 0
  ) +
  scale_x_continuous(labels = scales::comma) +
  labs(
    title = "Computational Scaling by Model",
    x = "Training Sample Size",
    y = "Mean Training Time (Seconds)"
  ) +
  theme_minimal()


speedup_results <- benchmark_summary |>
  group_by(sample_size) |>
  mutate(
    relative_runtime = mean_time / mean_time[model == "OLS"]
  ) |>
  ungroup()

ggplot(speedup_results,
       aes(x = sample_size, y = relative_runtime, color = model)) +
  geom_line() +
  geom_point() +
  geom_hline(yintercept = 1, linetype = "dashed") +
  scale_y_log10(labels = scales::comma) +
  scale_x_continuous(labels = scales::comma) +
  labs(
    title = "Relative Runtime Compared to OLS",
    x = "Training Sample Size",
    y = "Relative Runtime to OLS"
  ) +
  theme_minimal()

ggplot(performance_results,
       aes(x = sample_size, y = RMSE, color = model)) +
  geom_line() +
  geom_point() +
  scale_y_continuous(labels = scales::comma) +
  labs(
    title = "Predictive Learning Curves",
    x = "Training Sample Size",
    y = "Test RMSE"
  ) +
  theme_minimal()
performance_results
performance_results = read_rds('benchmark_results/performance_raw.rds') |>
  bind_rows()

performance_results |>
  pivot_longer(
    cols = c(RMSE, MAE, R2),
    names_to = "metric",
    values_to = "value"
  ) |>
  ggplot(aes(x = sample_size, y = value, color = model)) +
  geom_line() +
  geom_point() +
  facet_wrap(~metric, scales = "free_y") +
  scale_x_log10(labels = scales::comma) +
  labs(
    title = "Predictive Performance by Sample Size",
    x = "Training Sample Size",
    y = "Performance",
    color = "Model"
  ) +
  theme_minimal()

ggsave(
  "plots/predictive_performance.png",
  width = 8,
  height = 5,
  dpi = 300
)