library(tidyverse)
library(arrow)

file_path='~/Downloads/NSDUH_2021_2024.Rdata' #replace with your own path to data
dataset=load(file_path)

#Select demographic, substance use, BMI, and K6 variables
#Convert categorically encoded variables to factors
#Remove observations with missing data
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

#Save dataset as a parquet to reduce file size
write_parquet(selected_dataset, "data/NSDUH_2021_2024_full.parquet")

test_file_path='~/Downloads/NSDUH_2025.Rdata' #replace with your own path to data
test_dataset=load(test_file_path)

#Select demographic, substance use, BMI, and K6 variables
#Convert categorically encoded variables to factors
#Remove observations with missing data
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
  select(-c(BMICALC2))

write_parquet(selected_test, "data/NSDUH_2025_full.parquet")
