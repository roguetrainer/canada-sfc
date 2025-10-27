# ================================================================================
# STOCK-FLOW CONSISTENT (SFC) MACROECONOMIC MODEL FOR CANADA
# Using Bimets Package with Statistics Canada Data
# ================================================================================

# Install and load required packages
install.packages(c("bimets", "cansim", "dplyr", "tidyr", "zoo", "ggplot2"))

library(bimets)
library(cansim)  # For Statistics Canada data
library(dplyr)
library(tidyr)
library(zoo)
library(ggplot2)

# ================================================================================
# PART 1: DATA COLLECTION FROM STATISTICS CANADA
# ================================================================================

# Function to get and prepare Statistics Canada data
get_statscan_data <- function() {
  
  cat("Fetching data from Statistics Canada...\n")
  
  # GDP and National Accounts (Table 36-10-0104)
  gdp_data <- get_cansim("36-10-0104-01") %>%
    filter(Prices == "Current prices",
           `Seasonal adjustment` == "Seasonally adjusted at annual rates") %>%
    filter(grepl("Gross domestic product", `North American Industry Classification System (NAICS)`))
  
  # Household consumption (Table 36-10-0104)
  consumption_data <- get_cansim("36-10-0104-01") %>%
    filter(Prices == "Current prices",
           `Seasonal adjustment` == "Seasonally adjusted at annual rates",
           grepl("household final consumption", `North American Industry Classification System (NAICS)`, ignore.case = TRUE))
  
  # Government expenditure (Table 36-10-0104)
  govt_data <- get_cansim("36-10-0104-01") %>%
    filter(Prices == "Current prices",
           `Seasonal adjustment` == "Seasonally adjusted at annual rates",
           grepl("government final consumption", `North American Industry Classification System (NAICS)`, ignore.case = TRUE))
  
  # Investment (Gross fixed capital formation - Table 36-10-0104)
  investment_data <- get_cansim("36-10-0104-01") %>%
    filter(Prices == "Current prices",
           `Seasonal adjustment` == "Seasonally adjusted at annual rates",
           grepl("Gross fixed capital formation", `North American Industry Classification System (NAICS)`, ignore.case = TRUE))
  
  # Exports and Imports (Table 36-10-0104)
  exports_data <- get_cansim("36-10-0104-01") %>%
    filter(Prices == "Current prices",
           `Seasonal adjustment` == "Seasonally adjusted at annual rates",
           grepl("Exports of goods and services", `North American Industry Classification System (NAICS)`, ignore.case = TRUE))
  
  imports_data <- get_cansim("36-10-0104-01") %>%
    filter(Prices == "Current prices",
           `Seasonal adjustment` == "Seasonally adjusted at annual rates",
           grepl("Imports of goods and services", `North American Industry Classification System (NAICS)`, ignore.case = TRUE))
  
  # Labour market data (Table 14-10-0287)
  labour_data <- get_cansim("14-10-0287-01") %>%
    filter(`Labour force characteristics` == "Employment",
           Sex == "Both sexes",
           `Age group` == "15 years and over",
           Statistics == "Estimate")
  
  # Wages and salaries (Table 36-10-0112)
  wages_data <- get_cansim("36-10-0112-01") %>%
    filter(Prices == "Current prices",
           grepl("Compensation of employees", `Estimates`))
  
  # Interest rates - Bank of Canada overnight rate (Table 10-10-0122)
  interest_data <- get_cansim("10-10-0122-01") %>%
    filter(grepl("Overnight", `Rates`))
  
  # Government revenue and expenditure (Table 36-10-0477)
  govt_finance <- get_cansim("36-10-0477-01") %>%
    filter(grepl("Total revenue|Total expenditure", `Government finance statistics`))
  
  # Household disposable income (Table 36-10-0112)
  income_data <- get_cansim("36-10-0112-01") %>%
    filter(Prices == "Current prices",
           grepl("Household disposable income", `Estimates`))
  
  cat("Data collection complete!\n")
  
  # Return list of datasets
  return(list(
    gdp = gdp_data,
    consumption = consumption_data,
    government = govt_data,
    investment = investment_data,
    exports = exports_data,
    imports = imports_data,
    labour = labour_data,
    wages = wages_data,
    interest = interest_data,
    govt_finance = govt_finance,
    income = income_data
  ))
}

# Function to process and merge data into quarterly time series
prepare_model_data <- function(raw_data) {
  
  cat("Processing and merging data...\n")
  
  # Helper function to extract quarterly values
  extract_quarterly <- function(data, var_name) {
    data %>%
      mutate(date = as.Date(REF_DATE)) %>%
      select(date, VALUE) %>%
      arrange(date) %>%
      rename(!!var_name := VALUE)
  }
  
  # Process each variable
  Y <- extract_quarterly(raw_data$gdp, "Y")           # GDP
  C <- extract_quarterly(raw_data$consumption, "C")   # Consumption
  G <- extract_quarterly(raw_data$government, "G")    # Government spending
  I <- extract_quarterly(raw_data$investment, "I")    # Investment
  X <- extract_quarterly(raw_data$exports, "X")       # Exports
  M <- extract_quarterly(raw_data$imports, "M")       # Imports
  W <- extract_quarterly(raw_data$wages, "W")         # Wages
  N <- extract_quarterly(raw_data$labour, "N")        # Employment
  YD <- extract_quarterly(raw_data$income, "YD")      # Disposable income
  
  # Merge all data
  model_data <- Y %>%
    full_join(C, by = "date") %>%
    full_join(G, by = "date") %>%
    full_join(I, by = "date") %>%
    full_join(X, by = "date") %>%
    full_join(M, by = "date") %>%
    full_join(W, by = "date") %>%
    full_join(N, by = "date") %>%
    full_join(YD, by = "date") %>%
    arrange(date) %>%
    filter(complete.cases(.))
  
  # Convert to quarterly time series
  start_year <- as.numeric(format(min(model_data$date), "%Y"))
  start_quarter <- ceiling(as.numeric(format(min(model_data$date), "%m")) / 3)
  
  ts_data <- ts(model_data[, -1], 
                start = c(start_year, start_quarter), 
                frequency = 4)
  
  cat("Data preparation complete!\n")
  cat("Time series range:", start(ts_data), "to", end(ts_data), "\n")
  cat("Number of observations:", nrow(ts_data), "\n")
  
  return(ts_data)
}

# ================================================================================
# PART 2: SFC MODEL SPECIFICATION
# ================================================================================

# Define the SFC model for Canada
canada_sfc_model <- "
MODEL

COMMENT> ===================================================================
COMMENT> SIMPLIFIED SFC MODEL FOR CANADIAN ECONOMY
COMMENT> Based on Godley-Lavoie framework
COMMENT> ===================================================================

COMMENT> BEHAVIORAL EQUATIONS

COMMENT> 1. Consumption function (Keynesian with wealth effect)
BEHAVIORAL> C
TSRANGE 2000 1 2023 4
EQ> C = alpha0 + alpha1 * YD + alpha2 * TSLAG(C, 1)
COEFF> alpha0 alpha1 alpha2

COMMENT> 2. Investment function (accelerator model)
BEHAVIORAL> I
TSRANGE 2000 1 2023 4
EQ> I = beta0 + beta1 * (Y - TSLAG(Y, 1)) + beta2 * TSLAG(I, 1)
COEFF> beta0 beta1 beta2

COMMENT> 3. Export function (foreign demand)
BEHAVIORAL> X
TSRANGE 2000 1 2023 4
EQ> X = gamma0 + gamma1 * TSLAG(Y, 1) + gamma2 * TSLAG(X, 1)
COEFF> gamma0 gamma1 gamma2

COMMENT> 4. Import function (import propensity)
BEHAVIORAL> M
TSRANGE 2000 1 2023 4
EQ> M = delta0 + delta1 * Y + delta2 * TSLAG(M, 1)
COEFF> delta0 delta1 delta2

COMMENT> 5. Wage equation (Phillips curve)
BEHAVIORAL> W
TSRANGE 2000 1 2023 4
EQ> W = epsilon0 + epsilon1 * Y + epsilon2 * TSLAG(W, 1)
COEFF> epsilon0 epsilon1 epsilon2

COMMENT> IDENTITIES

COMMENT> 6. GDP identity (expenditure approach)
IDENTITY> Y
EQ> Y = C + I + G + X - M

COMMENT> 7. Disposable income (simplified)
IDENTITY> YD
EQ> YD = Y - T

COMMENT> 8. Tax revenue (proportional tax)
IDENTITY> T
EQ> T = theta * Y

COMMENT> 9. Government budget balance
IDENTITY> GB
EQ> GB = T - G

COMMENT> 10. Net lending/borrowing
IDENTITY> NLB
EQ> NLB = (Y - C - T) + GB

END
"

# ================================================================================
# PART 3: MODEL ESTIMATION AND SIMULATION
# ================================================================================

# Main execution function
run_canada_sfc_model <- function() {
  
  cat("\n")
  cat("================================================================================\n")
  cat("CANADA SFC MACROECONOMIC MODEL - ESTIMATION AND SIMULATION\n")
  cat("================================================================================\n\n")
  
  # Step 1: Get data from Statistics Canada
  cat("STEP 1: Data Collection\n")
  cat("------------------------\n")
  raw_data <- get_statscan_data()
  
  # Step 2: Prepare time series data
  cat("\nSTEP 2: Data Preparation\n")
  cat("------------------------\n")
  model_data <- prepare_model_data(raw_data)
  
  # Step 3: Load and parse the model
  cat("\nSTEP 3: Model Specification\n")
  cat("----------------------------\n")
  canada_model <- LOAD_MODEL(modelText = canada_sfc_model)
  cat("Model loaded successfully!\n")
  cat("Number of equations:", length(canada_model$behaviorals) + length(canada_model$identities), "\n")
  cat("Behavioral equations:", length(canada_model$behaviorals), "\n")
  cat("Identities:", length(canada_model$identities), "\n")
  
  # Step 4: Load data into model
  cat("\nSTEP 4: Loading Data into Model\n")
  cat("--------------------------------\n")
  canada_model <- LOAD_MODEL_DATA(canada_model, model_data)
  
  # Step 5: Estimate behavioral equations
  cat("\nSTEP 5: Estimating Behavioral Equations\n")
  cat("----------------------------------------\n")
  
  # Set exogenous variable (Government spending)
  canada_model$modelData <- within(canada_model$modelData, {
    G <- TSEXTEND(model_data[, 'G'], UPTO = c(2025, 4), EXTMODE = 'CONSTANT')
  })
  
  # Add tax rate parameter
  canada_model$modelData <- within(canada_model$modelData, {
    theta <- 0.25  # Average tax rate of 25%
  })
  
  # Estimate the model
  canada_model <- ESTIMATE(canada_model, 
                           TSRANGE = c(2000, 1, 2023, 4),
                           quietly = FALSE)
  
  # Step 6: Display estimation results
  cat("\nSTEP 6: Estimation Results\n")
  cat("--------------------------\n")
  print(canada_model$behaviorals)
  
  # Step 7: Simulate the model
  cat("\nSTEP 7: Model Simulation\n")
  cat("------------------------\n")
  canada_model <- SIMULATE(canada_model,
                           TSRANGE = c(2020, 1, 2024, 4),
                           simType = 'DYNAMIC',
                           quietly = FALSE)
  
  # Step 8: Analyze results
  cat("\nSTEP 8: Simulation Analysis\n")
  cat("---------------------------\n")
  
  # Get simulated values
  simulated_Y <- TSERIES(canada_model$simulation$Y, START = c(2020, 1), END = c(2024, 4))
  actual_Y <- TSERIES(model_data[, 'Y'], START = c(2020, 1), END = c(2024, 4))
  
  # Calculate fit statistics
  residuals <- actual_Y - simulated_Y
  rmse <- sqrt(mean(residuals^2, na.rm = TRUE))
  mae <- mean(abs(residuals), na.rm = TRUE)
  
  cat("\nModel Fit Statistics:\n")
  cat("RMSE:", round(rmse, 2), "\n")
  cat("MAE:", round(mae, 2), "\n")
  cat("Mean GDP:", round(mean(actual_Y, na.rm = TRUE), 2), "\n")
  cat("RMSE as % of mean GDP:", round(100 * rmse / mean(actual_Y, na.rm = TRUE), 2), "%\n")
  
  return(list(
    model = canada_model,
    data = model_data,
    raw_data = raw_data
  ))
}

# ================================================================================
# PART 4: POLICY SIMULATION FUNCTIONS
# ================================================================================

# Function to run policy scenarios
run_policy_scenarios <- function(base_model, model_data) {
  
  cat("\n")
  cat("================================================================================\n")
  cat("POLICY SCENARIO ANALYSIS\n")
  cat("================================================================================\n\n")
  
  # Scenario 1: 10% increase in government spending
  cat("Scenario 1: 10% Increase in Government Spending\n")
  cat("------------------------------------------------\n")
  
  scenario1_model <- base_model
  scenario1_model$modelData <- within(scenario1_model$modelData, {
    G_policy <- G * 1.10
  })
  
  # Re-specify with policy variable
  scenario1_model$identities$Y$eqFull <- "Y = C + I + G_policy + X - M"
  
  scenario1_model <- SIMULATE(scenario1_model,
                               TSRANGE = c(2024, 1, 2025, 4),
                               simType = 'DYNAMIC')
  
  cat("Scenario 1 complete!\n\n")
  
  # Scenario 2: Tax rate increase
  cat("Scenario 2: Tax Rate Increase to 30%\n")
  cat("-------------------------------------\n")
  
  scenario2_model <- base_model
  scenario2_model$modelData <- within(scenario2_model$modelData, {
    theta <- 0.30
  })
  
  scenario2_model <- SIMULATE(scenario2_model,
                               TSRANGE = c(2024, 1, 2025, 4),
                               simType = 'DYNAMIC')
  
  cat("Scenario 2 complete!\n\n")
  
  return(list(
    scenario1 = scenario1_model,
    scenario2 = scenario2_model
  ))
}

# ================================================================================
# PART 5: VISUALIZATION
# ================================================================================

# Function to create visualization of results
plot_results <- function(model, model_data) {
  
  cat("\nGenerating visualizations...\n")
  
  # Extract data for plotting
  actual_Y <- model_data[, 'Y']
  simulated_Y <- model$simulation$Y
  
  # Create time index
  time_index <- time(actual_Y)
  
  # Plot 1: Actual vs Simulated GDP
  pdf("/mnt/user-data/outputs/canada_sfc_gdp_fit.pdf", width = 10, height = 6)
  plot(time_index, actual_Y, type = 'l', col = 'blue', lwd = 2,
       main = 'Canada SFC Model: Actual vs Simulated GDP',
       xlab = 'Year', ylab = 'GDP (millions CAD)',
       ylim = range(c(actual_Y, simulated_Y), na.rm = TRUE))
  lines(time(simulated_Y), simulated_Y, col = 'red', lwd = 2, lty = 2)
  legend('topleft', legend = c('Actual', 'Simulated'),
         col = c('blue', 'red'), lwd = 2, lty = c(1, 2))
  grid()
  dev.off()
  
  # Plot 2: Components of GDP
  pdf("/mnt/user-data/outputs/canada_sfc_components.pdf", width = 10, height = 6)
  par(mfrow = c(2, 2))
  
  plot(time(model$simulation$C), model$simulation$C, type = 'l', col = 'darkgreen', lwd = 2,
       main = 'Consumption', xlab = 'Year', ylab = 'CAD millions')
  grid()
  
  plot(time(model$simulation$I), model$simulation$I, type = 'l', col = 'purple', lwd = 2,
       main = 'Investment', xlab = 'Year', ylab = 'CAD millions')
  grid()
  
  plot(time(model$simulation$X), model$simulation$X, type = 'l', col = 'orange', lwd = 2,
       main = 'Exports', xlab = 'Year', ylab = 'CAD millions')
  grid()
  
  plot(time(model$simulation$M), model$simulation$M, type = 'l', col = 'brown', lwd = 2,
       main = 'Imports', xlab = 'Year', ylab = 'CAD millions')
  grid()
  
  dev.off()
  
  cat("Plots saved to /mnt/user-data/outputs/\n")
}

# ================================================================================
# MAIN EXECUTION
# ================================================================================

# Run the complete analysis
tryCatch({
  
  # Execute main model
  results <- run_canada_sfc_model()
  
  # Run policy scenarios
  scenarios <- run_policy_scenarios(results$model, results$data)
  
  # Create visualizations
  plot_results(results$model, results$data)
  
  # Save model for later use
  save(results, scenarios, file = "/mnt/user-data/outputs/canada_sfc_model.RData")
  
  cat("\n")
  cat("================================================================================\n")
  cat("ANALYSIS COMPLETE!\n")
  cat("================================================================================\n")
  cat("\nResults saved to: /mnt/user-data/outputs/\n")
  cat("- canada_sfc_model.RData (model object)\n")
  cat("- canada_sfc_gdp_fit.pdf (GDP comparison plot)\n")
  cat("- canada_sfc_components.pdf (GDP components plot)\n\n")
  
}, error = function(e) {
  cat("\nError occurred:\n")
  cat(conditionMessage(e), "\n")
})

# ================================================================================
# ADDITIONAL UTILITY FUNCTIONS
# ================================================================================

# Function to export results summary
export_results_summary <- function(model) {
  
  # Extract coefficient estimates
  coef_summary <- data.frame()
  
  for (eq_name in names(model$behaviorals)) {
    eq <- model$behaviorals[[eq_name]]
    if (!is.null(eq$coefficients)) {
      temp_df <- data.frame(
        Equation = eq_name,
        Coefficient = names(eq$coefficients),
        Estimate = as.numeric(eq$coefficients),
        Std.Error = if(!is.null(eq$std.error)) as.numeric(eq$std.error) else NA,
        R.Squared = if(!is.null(eq$statistics$RSquared)) eq$statistics$RSquared else NA
      )
      coef_summary <- rbind(coef_summary, temp_df)
    }
  }
  
  write.csv(coef_summary, "/mnt/user-data/outputs/coefficient_estimates.csv", row.names = FALSE)
  cat("\nCoefficient estimates exported to coefficient_estimates.csv\n")
  
  return(coef_summary)
}

cat("\n===============================================\n")
cat("Canada SFC Model Script Loaded Successfully!\n")
cat("===============================================\n")
cat("\nTo run the model, execute: results <- run_canada_sfc_model()\n\n")
