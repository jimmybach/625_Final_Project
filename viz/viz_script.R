library(tidyverse)
library(patchwork)

fit_lm <- lm(KSSLR6MAX ~ ., data = train_sel)
lr_model  <- h2o.loadModel("./models/lr_gridsearch_model")
ffn_model <- h2o.loadModel("./models/ffn_model")

diag_df <- data.frame(
  fitted = fitted(fit_lm),
  resid  = resid(fit_lm),
  std_resid = rstandard(fit_lm)
)

# Residuals vs fitted
res_vs_fitted <- ggplot(diag_df, aes(x = fitted, y = resid)) +
  geom_point(alpha = .05) +
  labs(x = "Fitted values", y = "Residuals")

#Q-Q Plot
car::qqPlot(fit_lm)

#VIF
car::vif(fit_lm)

#Outcome
outcome_dist <- ggplot(train_sel, aes(x = KSSLR6MAX)) +
  geom_bar() +
  labs(x = "K6 psychological distress score (0–24)", y = "Count")

res_vs_fitted
outcome_dist

#Accuracy
metrics <- function(y, pred) {
  c(RMSE = sqrt(mean((y - pred)^2)),
    MAE  = mean(abs(y - pred)),
    R2   = 1 - sum((y - pred)^2) / sum((y - mean(y))^2))
}

test_h2o <- as.h2o(test_sel)

preds <- list(
  "Baseline" = rep(mean(y_train), length(y_test)),
  "OLS"      = predict(fit_lm, newdata = test_sel),
  "L-BFGS"   = as.vector(h2o.predict(lr_model,  test_h2o)$predict),
  "FFN"      = as.vector(h2o.predict(ffn_model, test_h2o)$predict)
)

acc <- dplyr::bind_rows(lapply(preds, \(p) as.list(metrics(y_test, p))), .id = "method")
acc

acc_long <- acc |>
  pivot_longer(c(RMSE, MAE, R2), names_to = "metric") |>
  mutate(method = factor(method, levels = c("FFN", "L-BFGS", "OLS", "Baseline")),
         metric = factor(metric, levels = c("RMSE", "MAE", "R2")))

ggplot(acc_long, aes(x = value, y = method)) +
  geom_col(width = 0.6) +
  geom_text(aes(label = round(value, 3)), hjust = -0.15, size = 3) +
  facet_wrap(~ metric, scales = "free_x") +
  scale_x_continuous(expand = expansion(mult = c(0, 0.2))) +   # room for the labels
  labs(x = NULL, y = NULL,
       title = "Test-set performance on 2025 NSDUH",
       caption = "RMSE and MAE in K6 points (lower is better); R² higher is better.")
