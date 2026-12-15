library(dplyr)
library(tidyr)
library(ggplot2)
results=read_rds('benchmark_results/benchmark_raw.rds')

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

benchmark_results <- bind_rows(results)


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
