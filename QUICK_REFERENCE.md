# CANADA SFC MODEL - QUICK REFERENCE GUIDE

## Installation

```r
install.packages(c("bimets", "cansim", "dplyr", "tidyr", "zoo", "ggplot2"))
```

## Basic Usage

### Run Complete Model
```r
source("canada_sfc_model.R")
results <- run_canada_sfc_model()
```

### Run Simple Example
```r
source("canada_sfc_simple_example.R")
# Follow interactive prompts
```

## Key Functions

### Data Collection
```r
# Get Statistics Canada data
raw_data <- get_statscan_data()

# Prepare time series
model_data <- prepare_model_data(raw_data)
```

### Model Operations
```r
# Load model
model <- LOAD_MODEL(modelText = canada_sfc_model)

# Load data
model <- LOAD_MODEL_DATA(model, model_data)

# Estimate
model <- ESTIMATE(model, TSRANGE = c(2000, 1, 2023, 4))

# Simulate
model <- SIMULATE(model, TSRANGE = c(2020, 1, 2024, 4))
```

### Policy Analysis
```r
# Run policy scenarios
scenarios <- run_policy_scenarios(results$model, results$data)

# Access scenario results
scenario1_gdp <- scenarios$scenario1$simulation$Y
scenario2_gdp <- scenarios$scenario2$simulation$Y
```

### Results Export
```r
# Export coefficients
coef_summary <- export_results_summary(results$model)

# Save model
save(results, file = "my_model.RData")

# Load saved model
load("my_model.RData")
```

## Model Variables

### Endogenous (Determined by Model)
- **Y**: GDP
- **C**: Consumption
- **I**: Investment
- **X**: Exports
- **M**: Imports
- **W**: Wages
- **YD**: Disposable income
- **T**: Taxes
- **GB**: Government balance

### Exogenous (Given)
- **G**: Government spending
- **theta**: Tax rate

## Common Tasks

### Check Model Structure
```r
# View equations
names(model$behaviorals)
names(model$identities)

# View estimation results
print(model$behaviorals$C)  # Consumption equation
```

### Modify Parameters
```r
# Change tax rate
model$modelData <- within(model$modelData, {
  theta <- 0.30  # 30% tax rate
})

# Change government spending
model$modelData <- within(model$modelData, {
  G <- G * 1.10  # 10% increase
})
```

### Extract Results
```r
# Get simulated GDP
gdp_sim <- model$simulation$Y

# Get specific period
gdp_2024 <- window(gdp_sim, start = c(2024, 1), end = c(2024, 4))

# Calculate statistics
mean(gdp_sim)
sd(gdp_sim)
```

### Plot Results
```r
# Basic plot
plot(model$simulation$Y, main = "GDP Simulation")

# Compare actual vs simulated
plot(model_data[, 'Y'], col = 'blue', lwd = 2)
lines(model$simulation$Y, col = 'red', lwd = 2, lty = 2)
legend('topleft', c('Actual', 'Simulated'), 
       col = c('blue', 'red'), lwd = 2, lty = c(1, 2))
```

## Statistics Canada Tables

| Variable | Table Number |
|----------|--------------|
| GDP Components | 36-10-0104-01 |
| Income | 36-10-0112-01 |
| Labour | 14-10-0287-01 |
| Interest Rates | 10-10-0122-01 |
| Government Finance | 36-10-0477-01 |

## Troubleshooting

### Data Download Issues
```r
# Check internet connection
# Update cansim package
update.packages("cansim")

# Manual data download
library(cansim)
test_data <- get_cansim("36-10-0104-01")
```

### Estimation Errors
```r
# Check data range
start(model_data)
end(model_data)

# Check for missing values
sum(is.na(model_data))

# Reduce time range
model <- ESTIMATE(model, TSRANGE = c(2010, 1, 2023, 4))
```

### Simulation Convergence
```r
# Increase iterations
model <- SIMULATE(model, 
                 TSRANGE = c(2020, 1, 2024, 4),
                 simIterLimit = 1000)

# Check convergence
model$simulation$convergence
```

## Key Equations

### Consumption
```
C = α₀ + α₁·YD + α₂·C₋₁
```
- Depends on disposable income and habits

### Investment
```
I = β₀ + β₁·(Y - Y₋₁) + β₂·I₋₁
```
- Accelerator model with adjustment costs

### GDP Identity
```
Y = C + I + G + X - M
```
- National accounts identity

### Disposable Income
```
YD = Y - T
T = θ·Y
```
- After-tax income

## Multiplier Calculation

```r
# Government spending multiplier
baseline_y <- mean(baseline$simulation$Y)
policy_y <- mean(policy$simulation$Y)
delta_g <- mean(policy_g - baseline_g)
multiplier <- (policy_y - baseline_y) / delta_g
```

## Example Scenarios

### Fiscal Expansion
```r
# 5% increase in G
model$modelData$G <- model$modelData$G * 1.05
model <- SIMULATE(model)
```

### Tax Cut
```r
# Reduce tax rate to 20%
model$modelData$theta <- 0.20
model <- SIMULATE(model)
```

### Export Shock
```r
# Add to export equation
model$behaviorals$X$eqFull <- "X = c1 + c2*TSLAG(Y,1) + c3*TSLAG(X,1) + SHOCK"
model$modelData$SHOCK <- 10000  # Export increase
model <- SIMULATE(model)
```

## File Locations

```
/mnt/user-data/outputs/
├── canada_sfc_model.R              # Main script
├── canada_sfc_simple_example.R     # Simple example
├── SFC_MODEL_DOCUMENTATION.md      # Full documentation
├── README.md                       # Overview
└── QUICK_REFERENCE.md             # This file
```

## Getting Help

1. **Documentation**: Read SFC_MODEL_DOCUMENTATION.md
2. **Examples**: Run canada_sfc_simple_example.R
3. **Bimets Help**: `?ESTIMATE`, `?SIMULATE`, etc.
4. **Statistics Canada**: https://www.statcan.gc.ca/

## Best Practices

1. ✅ Always check data availability before estimation
2. ✅ Validate model fit before using for policy
3. ✅ Test sensitivity to parameter changes
4. ✅ Document any modifications to equations
5. ✅ Save results after long simulations

## Performance Tips

- Use shorter time ranges for faster estimation
- Reduce number of lags if computational burden is high
- Cache Statistics Canada data to avoid repeated downloads
- Use parallel processing for multiple scenarios

## References

- **Bimets**: https://cran.r-project.org/package=bimets
- **SFC Theory**: Godley & Lavoie (2007)
- **Statistics Canada**: https://www.statcan.gc.ca/
- **cansim Package**: https://github.com/mountainMath/cansim

---

**Quick Start**: `source("canada_sfc_simple_example.R")`  
**Full Model**: `source("canada_sfc_model.R"); run_canada_sfc_model()`  
**Documentation**: See SFC_MODEL_DOCUMENTATION.md
