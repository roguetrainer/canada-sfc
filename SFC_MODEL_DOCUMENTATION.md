# CANADA SFC MACROECONOMIC MODEL - DOCUMENTATION

## Overview

This Stock-Flow Consistent (SFC) macroeconomic model for Canada is built using the Bimets package in R and uses real data from Statistics Canada. The model follows the Godley-Lavoie framework for macroeconomic modeling.

## Model Structure

### Theoretical Framework

The model is based on Stock-Flow Consistent (SFC) modeling principles:
- All flows come from somewhere and go somewhere
- All stocks have well-defined sources and uses
- The accounting framework ensures internal consistency

### Key Features

1. **Real Data Integration**: Directly pulls data from Statistics Canada using the cansim package
2. **Quarterly Frequency**: Uses seasonally adjusted quarterly data
3. **Behavioral Equations**: Econometrically estimated relationships
4. **Stock-Flow Consistency**: Ensures all accounting identities are satisfied
5. **Policy Simulation**: Allows testing of fiscal and monetary policy scenarios

## Model Equations

### Behavioral Equations (Estimated)

1. **Consumption Function**
   ```
   C = α₀ + α₁·YD + α₂·C₋₁
   ```
   - C: Household consumption
   - YD: Disposable income
   - C₋₁: Lagged consumption (habit formation)

2. **Investment Function**
   ```
   I = β₀ + β₁·(Y - Y₋₁) + β₂·I₋₁
   ```
   - I: Gross fixed capital formation
   - Y: GDP (accelerator effect)
   - I₋₁: Lagged investment

3. **Export Function**
   ```
   X = γ₀ + γ₁·Y₋₁ + γ₂·X₋₁
   ```
   - X: Exports of goods and services
   - Driven by foreign demand (proxied by lagged GDP)

4. **Import Function**
   ```
   M = δ₀ + δ₁·Y + δ₂·M₋₁
   ```
   - M: Imports of goods and services
   - Import propensity based on domestic demand

5. **Wage Equation**
   ```
   W = ε₀ + ε₁·Y + ε₂·W₋₁
   ```
   - W: Compensation of employees
   - Phillips curve relationship with output

### Identities (Accounting)

6. **GDP Identity**
   ```
   Y = C + I + G + X - M
   ```
   - Expenditure approach to GDP

7. **Disposable Income**
   ```
   YD = Y - T
   ```
   - Income after taxes

8. **Tax Revenue**
   ```
   T = θ·Y
   ```
   - θ: Average tax rate (calibrated to ~0.25)

9. **Government Budget Balance**
   ```
   GB = T - G
   ```
   - Government surplus/deficit

10. **Net Lending/Borrowing**
    ```
    NLB = (Y - C - T) + GB
    ```
    - Sectoral balance identity

## Data Sources (Statistics Canada Tables)

| Variable | CANSIM Table | Description |
|----------|--------------|-------------|
| GDP (Y) | 36-10-0104-01 | Gross domestic product, expenditure-based |
| Consumption (C) | 36-10-0104-01 | Household final consumption expenditure |
| Investment (I) | 36-10-0104-01 | Gross fixed capital formation |
| Government (G) | 36-10-0104-01 | Government final consumption expenditure |
| Exports (X) | 36-10-0104-01 | Exports of goods and services |
| Imports (M) | 36-10-0104-01 | Imports of goods and services |
| Wages (W) | 36-10-0112-01 | Compensation of employees |
| Employment (N) | 14-10-0287-01 | Labour force characteristics |
| Disposable Income (YD) | 36-10-0112-01 | Household disposable income |

## Installation Requirements

```r
# Required R packages
install.packages(c("bimets", "cansim", "dplyr", "tidyr", "zoo", "ggplot2"))
```

### Package Descriptions

- **bimets**: Econometric modeling and time series analysis
- **cansim**: R interface to Statistics Canada data
- **dplyr**: Data manipulation
- **tidyr**: Data tidying
- **zoo**: Time series infrastructure
- **ggplot2**: Data visualization

## Usage Instructions

### Basic Usage

```r
# Load the script
source("canada_sfc_model.R")

# Run the complete model estimation and simulation
results <- run_canada_sfc_model()

# Access model components
model <- results$model           # Estimated model object
data <- results$data             # Time series data
raw_data <- results$raw_data     # Raw Statistics Canada data

# Run policy scenarios
scenarios <- run_policy_scenarios(model, data)

# Export coefficient estimates
coef_summary <- export_results_summary(model)
```

### Step-by-Step Execution

```r
# 1. Get Statistics Canada data
raw_data <- get_statscan_data()

# 2. Prepare time series data
model_data <- prepare_model_data(raw_data)

# 3. Load model specification
canada_model <- LOAD_MODEL(modelText = canada_sfc_model)

# 4. Load data into model
canada_model <- LOAD_MODEL_DATA(canada_model, model_data)

# 5. Estimate behavioral equations
canada_model <- ESTIMATE(canada_model, TSRANGE = c(2000, 1, 2023, 4))

# 6. Simulate the model
canada_model <- SIMULATE(canada_model, TSRANGE = c(2020, 1, 2024, 4))
```

## Output Files

The script generates the following outputs in `/mnt/user-data/outputs/`:

1. **canada_sfc_model.RData**: Complete model object with results
2. **canada_sfc_gdp_fit.pdf**: Comparison of actual vs simulated GDP
3. **canada_sfc_components.pdf**: Time series plots of GDP components
4. **coefficient_estimates.csv**: Summary of estimated coefficients

## Policy Scenarios

### Included Scenarios

1. **Government Spending Increase**: 10% increase in G
   - Tests fiscal multiplier effects
   - Shows impact on GDP, consumption, and budget balance

2. **Tax Rate Increase**: From 25% to 30%
   - Analyzes impact on disposable income
   - Shows consumption and GDP effects

### Custom Scenario Example

```r
# Create custom policy scenario
custom_model <- base_model

# Modify exogenous variables or parameters
custom_model$modelData <- within(custom_model$modelData, {
  G_custom <- G * 1.15  # 15% increase in government spending
  theta <- 0.28         # Increase tax rate to 28%
})

# Simulate
custom_model <- SIMULATE(custom_model,
                        TSRANGE = c(2024, 1, 2025, 4),
                        simType = 'DYNAMIC')
```

## Model Calibration and Validation

### Estimation Method

- **OLS**: Ordinary Least Squares for behavioral equations
- **Sample Period**: Typically 2000 Q1 to 2023 Q4
- **Dynamic Simulation**: Uses lagged endogenous variables

### Validation Metrics

- **RMSE**: Root Mean Squared Error
- **MAE**: Mean Absolute Error
- **R²**: Coefficient of determination for each equation
- **Tracking Performance**: In-sample and out-of-sample comparison

## Limitations and Caveats

1. **Simplified Structure**: This is a baseline model and abstracts from many real-world complexities
2. **Exogenous Variables**: Government spending is treated as exogenous
3. **No Financial Sector**: Limited representation of banks and financial flows
4. **No Foreign Sector Details**: Exchange rates and foreign assets not modeled
5. **Linear Relationships**: Most behavioral equations are linear
6. **No Supply Constraints**: Purely demand-driven model

## Extensions and Future Enhancements

Possible extensions to enhance the model:

1. **Financial Sector**:
   - Add banking sector
   - Include interest rate determination
   - Model credit creation

2. **Open Economy**:
   - Exchange rate determination
   - Foreign asset accumulation
   - Terms of trade effects

3. **Supply Side**:
   - Production function
   - Capital accumulation
   - Productivity growth

4. **Labor Market**:
   - Unemployment dynamics
   - Wage bargaining
   - Labor force participation

5. **Prices**:
   - Inflation dynamics
   - Price-wage spiral
   - Monetary policy reaction function

6. **Government Debt**:
   - Stock of government bonds
   - Interest payments on debt
   - Debt sustainability analysis

## References

### Key Literature

1. **Godley, W., & Lavoie, M. (2007)**. *Monetary Economics: An Integrated Approach to Credit, Money, Income, Production and Wealth*. Palgrave Macmillan.

2. **Nikiforos, M., & Zezza, G. (2017)**. "Stock-Flow Consistent Macroeconomic Models: A Survey". *Journal of Economic Surveys*, 31(5), 1204-1239.

3. **Caverzasi, E., & Godin, A. (2015)**. "Post-Keynesian Stock-Flow-Consistent Modelling: A Survey". *Cambridge Journal of Economics*, 39(1), 157-187.

4. **Dafermos, Y. (2012)**. "Liquidity Preference, Uncertainty, and Recession in a Stock-Flow Consistent Model". *Journal of Post Keynesian Economics*, 34(4), 749-776.

### Bimets Package

- **CRAN Page**: https://cran.r-project.org/package=bimets
- **Documentation**: https://cran.r-project.org/web/packages/bimets/bimets.pdf
- **Vignette**: https://cran.r-project.org/web/packages/bimets/vignettes/bimets.pdf

### Statistics Canada

- **Data Portal**: https://www150.statcan.gc.ca/
- **CANSIM Tables**: https://www150.statcan.gc.ca/n1/en/type/data
- **API Documentation**: https://www.statcan.gc.ca/eng/developers/wds

## Troubleshooting

### Common Issues

1. **Data Download Fails**:
   - Check internet connection
   - Verify Statistics Canada API is accessible
   - Try updating the cansim package

2. **Estimation Errors**:
   - Check for missing data in time series
   - Verify TSRANGE matches available data
   - Ensure sufficient observations for estimation

3. **Simulation Convergence**:
   - Try different starting values
   - Adjust convergence tolerance
   - Check for specification errors

4. **Memory Issues**:
   - Reduce sample period
   - Use fewer policy scenarios
   - Clear workspace between runs

## Contact and Support

For questions or issues with the model:

1. Check Bimets documentation
2. Review Statistics Canada data documentation
3. Consult SFC modeling literature
4. Verify data table numbers are current

## License and Citation

This model is provided for educational and research purposes. If using this code or model in research:

**Suggested Citation**:
```
Canada SFC Macroeconomic Model (2025). Stock-Flow Consistent Model using 
Statistics Canada Data and Bimets Package. R Implementation.
```

## Appendix: Mathematical Notation

| Symbol | Description |
|--------|-------------|
| Y | Gross Domestic Product |
| C | Consumption expenditure |
| I | Investment (Gross fixed capital formation) |
| G | Government expenditure |
| X | Exports |
| M | Imports |
| YD | Disposable income |
| W | Wage bill (Compensation of employees) |
| T | Tax revenue |
| θ | Average tax rate |
| GB | Government budget balance |
| NLB | Net lending/borrowing |
| α, β, γ, δ, ε | Estimated coefficients |
| ₋₁ | One period lag |

---

**Last Updated**: October 2025
**Model Version**: 1.0
