library(tidyverse)
library(arrow)

file_path='~/Downloads/NSDUH_2021_2024.Rdata'
dataset=load(file_path)
selected_dataset=NSDUH_2021_2024 |>
  select(CATAG6,
         NEWRACE2,
         IRSEX,
         EDUHIGHCAT,
         IRWRKSTAT,
         IRFAMIN3,
         CIGFLAG,
         IRPMNICDEP,
         ALCFLAG,
         MRJFLAG,
         COCFLAG,
         HERFLAG,
         HALLUCFLAG,
         INHALFLAG,
         METHAMFLAG,
         IRPYUD5ALC,
         IRPYUD5MRJ,
         IRPYUD5HAL,
         IRPYUD5INH,
         IRPYUD5COC,
         IRPYUD5MTH,
         IRPYUD5HER,
         UD5ILALANY,
         BMI2,
         KSSLR6MAX) |>
  
  mutate(across(-c(KSSLR6MAX, BMI2), as.factor)) |>
  na.omit()

write_parquet(selected_dataset, "data/NSDUH_2021_2024.parquet")

test_file_path='~/Downloads/NSDUH_2025.Rdata'
test_dataset=load(test_file_path)
selected_test=NSDUH_2025 |>
  select(CATAG6,
         NEWRACE2,
         IRSEX,
         EDUHIGHCAT,
         IRWRKSTAT,
         IRFAMIN3,
         CIGFLAG,
         IRPMNICDEP,
         ALCFLAG,
         MRJFLAG,
         COCFLAG,
         HERFLAG,
         HALLUCFLAG,
         INHALFLAG3,
         METHAMFLAG,
         IRPYUD5ALC,
         IRPYUD5MRJ,
         IRPYUD5HAL,
         IRPYUD5INH,
         IRPYUD5COC,
         IRPYUD5MTH,
         IRPYUD5HER,
         UD5ILALANY,
         BMICALC2,
         KSSLR6MAX) |>
  mutate(across(-c(KSSLR6MAX, BMICALC2), as.factor)) |>
  mutate(BMI2=BMICALC2) |>
  na.omit() |>
  mutate(INHALFLAG=INHALFLAG3) |>
  select(-c(INHALFLAG3, BMICALC2))

write_parquet(selected_test, "data/NSDUH_2025.parquet")
