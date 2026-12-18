library(dplyr)
library(tidyr)
library(ggplot2)
library(ggh4x)

#results: saved benchmark results from run_benchmarking function
#Returns cleaned results with mean, median, and standard deviations of runtimes
make_benchmark_results=function(results){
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
  
  return(benchmark_summary)
}

#Plot runtime results with error bars
make_comp_scaling_plot = function(results, save_path, design_matrix='reduced') {
  title=''
  
  if(design_matrix=='reduced'){
    title="Computational Scaling by Model, Reduced Dataset"}
  else {
    title="Computational Scaling by Model, Full Dataset"
  }
  
  comp_scaling_plot=ggplot(results, aes(x = sample_size, 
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
      title = title,
      x = "Training Sample Size",
      y = "Mean Training Time (Seconds)"
    ) +
    theme_minimal()
 
   ggsave(save_path, width = 8, height = 5,dpi = 300)
   
   return(comp_scaling_plot)
}

#Plot runtime of FFN and H2O IRLSM compared to OLS
make_rel_run_plot=function(results, save_path, design_matrix='reduced') {
  title=''
  
  if(design_matrix=='reduced'){
    title="Relative Runtime Compared to OLS, Reduced Dataset"}
  else {
    title="Relative Runtime Compared to OLS, Full Dataset"
  }
  
  speedup_results <- results |>
  group_by(sample_size) |>
  mutate(
    relative_runtime = mean_time / mean_time[model == "OLS"]
  ) |>
  ungroup()

  rel_run_plot= ggplot(speedup_results,
         aes(x = sample_size, y = relative_runtime, color = model)) +
    geom_line() +
    geom_point() +
    geom_hline(yintercept = 1, linetype = "dashed") +
    scale_y_log10(labels = scales::comma) +
    scale_x_continuous(labels = scales::comma) +
    labs(
      title = title,
      x = "Training Sample Size",
      y = "Relative Runtime to OLS"
    ) +
    theme_minimal()
  
  ggsave(
    save_path,
    width = 8,
    height = 5,
    dpi = 300
  )
  
  return(rel_run_plot)
}


#Clean performance results from run_benchmarking function
make_performance_results=function(performance_results) {
  performance_summary=performance_results |> 
  bind_rows() |>
  pivot_longer(
    cols = c(RMSE, MAE, R2),
    names_to = "metric",
    values_to = "value"
  ) 
  
  return(performance_summary)
}

#Plot test RMSE, MAE, and R2 across different sample sizes and models  
make_performance_plot = function(performance_summary, save_path, design_matrix='reduced') {
  title=''
  
  if(design_matrix=='reduced'){
    title="Predictive Performance by Sample Size, Reduced Dataset"}
  else {
    title="Predictive Performance by Sample Size, Full Dataset"
  }
  
  performance_plot = ggplot(
    performance_summary, 
    aes(x = sample_size, y = value, color = model)
  ) +
    geom_line() +
    geom_point() +
    facet_wrap(~metric, scales = "free_y") +
    scale_x_log10(labels = scales::comma) +
    facetted_pos_scales(
      y = list(
        metric == "RMSE" ~ scale_y_continuous(
          limits = c(5.75, 6.25)
        ),
        metric == "MAE" ~ scale_y_continuous(
          limits = c(4.5, 5)
        ),
        metric == "R2" ~ scale_y_continuous(
          limits = c(0.15, 0.25)
        )
      )
    ) +
    labs(
      title = title,
      x = "Training Sample Size",
      y = "Performance",
      color = "Model"
    ) +
    theme_minimal()
  
  ggsave(
    save_path,
    plot = performance_plot,
    width = 8,
    height = 5,
    dpi = 300
  )
  
  return(performance_plot)
}

