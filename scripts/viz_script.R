library(tidyverse)
library(patchwork)

training_data <- read_parquet("data/NSDUH_2021_2024.parquet")
test_data <- read_parquet("data/NSDUH_2025.parquet")

datasets=split_data(training_data, test_data)
X_train=datasets$X_train
y_train=datasets$y_train

X_test=datasets$X_test
y_test=datasets$y_test

h2o.init(nthreads = -1, max_mem_size='8G')

training_data=h2o.importFile('data/NSDUH_2021_2024.parquet')
test_data=h2o.importFile("data/NSDUH_2025.parquet")

lr_grid_results=readRDS('models/best_lr_params.rds')
ffn_grid_results=readRDS('models/best_ffn_params.rds')

# Train models for performance evaluation
fit_lm <- run_ols(X_train, y_train)
fit_lm
lr_model <- run_lr(
  training_data,
  lr_grid_results$alpha,
  lr_grid_results$lambda
)

nn_model <- run_ffn(training_data, ffn_grid_results$hidden, ffn_grid_results$l2, 
                    ffn_grid_results$epochs)

diag_df <- data.frame(
  fitted = fit_lm$fitted.values,
  resid = fit_lm$residuals
)


# Residuals vs fitted
res_vs_fitted <- ggplot(diag_df, aes(x = fitted, y = resid)) +
  geom_point(alpha = .05) +
  labs(x = "Fitted values", y = "Residuals")

ggsave('plots/res_v_fitted.png')

#Q-Q Plot
qq_plot <- ggplot(diag_df, aes(sample = resid)) +
  stat_qq(alpha = 0.05) +
  stat_qq_line(color = "red") +
  labs(
    title = "Normal Q-Q Plot",
    x = "Theoretical Quantiles",
    y = "Observed Residual Quantiles"
  ) +
  theme_minimal()

ggsave(
  "plots/qq_plot.png",
  plot = qq_plot,
  width = 8,
  height = 5,
  dpi = 300
)

#VIF
car::vif(fit_lm)

#Outcome
outcome_dist <- ggplot(
  data.frame(outcome = y_train),
  aes(x = outcome)
) +
  geom_bar() +
  scale_x_continuous(breaks = seq(0, 24, 4)) +
  labs(
    title = "Distribution of Psychological Distress",
    x = "K6 Psychological Distress Score",
    y = "Count"
  ) +
  theme_minimal()

ggsave(
  "plots/outcome_distribution.png",
  plot = outcome_dist,
  width = 8,
  height = 5,
  dpi = 300
)

diagnostic_plot <- (
  res_vs_fitted | qq_plot
) / outcome_dist +
  plot_annotation(
    title = "OLS Model and Outcome Diagnostics"
  )

ggsave(
  "plots/model_diagnostics.png",
  plot = diagnostic_plot,
  width = 12,
  height = 10,
  dpi = 300
)

