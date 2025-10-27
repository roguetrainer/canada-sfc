# ================================================================================
# SIMPLIFIED CANADA SFC MODEL - QUICK START EXAMPLE
# ================================================================================
# This is a simplified version for learning and testing
# Uses synthetic data when Statistics Canada data is unavailable

library(bimets)

# ================================================================================
# OPTION 1: SIMPLE SFC MODEL WITH SYNTHETIC DATA
# ================================================================================

# Create synthetic quarterly data (if StatCan data unavailable)
create_synthetic_data <- function() {
  
  cat("Creating synthetic Canadian economic data...\n")
  
  # Time period: 2000 Q1 to 2024 Q4
  n_obs <- 100
  
  # Generate synthetic data with realistic trends and seasonality
  set.seed(123)
  
  # Base trend
  trend <- seq(1500000, 2500000, length.out = n_obs)
  
  # Add cycle
  cycle <- 50000 * sin(2 * pi * (1:n_obs) / 20)
  
  # Add seasonal pattern
  seasonal <- 20000 * sin(2 * pi * (1:n_obs) / 4)
  
  # GDP components
  Y <- trend + cycle + seasonal + rnorm(n_obs, 0, 10000)
  C <- 0.55 * Y + rnorm(n_obs, 0, 5000)
  I <- 0.20 * Y + rnorm(n_obs, 0, 8000)
  G <- 0.15 * Y + rnorm(n_obs, 0, 3000)
  X <- 0.35 * Y + rnorm(n_obs, 0, 7000)
  M <- 0.25 * Y + rnorm(n_obs, 0, 6000)
  W <- 0.50 * Y + rnorm(n_obs, 0, 4000)
  
  # Ensure GDP identity approximately holds
  Y <- C + I + G + X - M
  
  # Tax and disposable income
  T <- 0.25 * Y
  YD <- Y - T
  
  # Create time series object
  data_ts <- ts(cbind(Y, C, I, G, X, M, W, T, YD),
                start = c(2000, 1),
                frequency = 4)
  
  cat("Synthetic data created: 2000 Q1 to 2024 Q4\n")
  return(data_ts)
}

# ================================================================================
# SIMPLIFIED MODEL SPECIFICATION
# ================================================================================

simple_model_text <- "
MODEL

COMMENT> Simplified SFC Model for Canada

COMMENT> Consumption function
BEHAVIORAL> C
TSRANGE 2000 1 2023 4
EQ> C = a1 + a2 * YD + a3 * TSLAG(C, 1)
COEFF> a1 a2 a3

COMMENT> Investment function  
BEHAVIORAL> I
TSRANGE 2000 1 2023 4
EQ> I = b1 + b2 * Y + b3 * TSLAG(I, 1)
COEFF> b1 b2 b3

COMMENT> Export function
BEHAVIORAL> X
TSRANGE 2000 1 2023 4
EQ> X = c1 + c2 * TSLAG(Y, 1) + c3 * TSLAG(X, 1)
COEFF> c1 c2 c3

COMMENT> Import function
BEHAVIORAL> M
TSRANGE 2000 1 2023 4
EQ> M = d1 + d2 * Y + d3 * TSLAG(M, 1)
COEFF> d1 d2 d3

COMMENT> GDP identity
IDENTITY> Y
EQ> Y = C + I + G + X - M

COMMENT> Disposable income
IDENTITY> YD
EQ> YD = Y - T

COMMENT> Tax revenue
IDENTITY> T
EQ> T = tax_rate * Y

COMMENT> Government balance
IDENTITY> GB
EQ> GB = T - G

END
"

# ================================================================================
# RUN SIMPLIFIED MODEL
# ================================================================================

run_simple_model <- function() {
  
  cat("\n")
  cat("========================================\n")
  cat("SIMPLIFIED CANADA SFC MODEL\n")
  cat("========================================\n\n")
  
  # Step 1: Create or load data
  cat("Step 1: Loading data...\n")
  model_data <- create_synthetic_data()
  cat("✓ Data loaded\n\n")
  
  # Step 2: Load model
  cat("Step 2: Loading model specification...\n")
  canada_model <- LOAD_MODEL(modelText = simple_model_text)
  cat("✓ Model loaded\n")
  cat("  - Behavioral equations: 4\n")
  cat("  - Identities: 4\n\n")
  
  # Step 3: Load data into model
  cat("Step 3: Attaching data to model...\n")
  canada_model <- LOAD_MODEL_DATA(canada_model, model_data)
  
  # Add parameters
  canada_model$modelData <- within(canada_model$modelData, {
    tax_rate <- 0.25
    G <- TSEXTEND(G, UPTO = c(2025, 4), EXTMODE = 'CONSTANT')
  })
  cat("✓ Data attached\n\n")
  
  # Step 4: Estimate
  cat("Step 4: Estimating behavioral equations...\n")
  canada_model <- ESTIMATE(canada_model, 
                           TSRANGE = c(2000, 1, 2023, 4))
  cat("✓ Estimation complete\n\n")
  
  # Step 5: Display results
  cat("Step 5: Estimation Results\n")
  cat("---------------------------\n\n")
  
  for (eq_name in names(canada_model$behaviorals)) {
    eq <- canada_model$behaviorals[[eq_name]]
    cat("Equation:", eq_name, "\n")
    cat("Formula:", eq$eqFull, "\n")
    if (!is.null(eq$coefficients)) {
      cat("Coefficients:\n")
      print(round(eq$coefficients, 4))
    }
    if (!is.null(eq$statistics$RSquared)) {
      cat("R-squared:", round(eq$statistics$RSquared, 4), "\n")
    }
    cat("\n")
  }
  
  # Step 6: Simulate
  cat("\nStep 6: Simulating the model...\n")
  canada_model <- SIMULATE(canada_model,
                           TSRANGE = c(2020, 1, 2024, 4),
                           simType = 'DYNAMIC')
  cat("✓ Simulation complete\n\n")
  
  # Step 7: Evaluate fit
  cat("Step 7: Model Fit Statistics\n")
  cat("-----------------------------\n")
  
  actual <- window(model_data[, 'Y'], start = c(2020, 1), end = c(2024, 4))
  simulated <- window(canada_model$simulation$Y, start = c(2020, 1), end = c(2024, 4))
  
  residuals <- actual - simulated
  rmse <- sqrt(mean(residuals^2, na.rm = TRUE))
  mae <- mean(abs(residuals), na.rm = TRUE)
  mape <- mean(abs(residuals / actual) * 100, na.rm = TRUE)
  
  cat("RMSE:", format(rmse, big.mark = ",", digits = 0), "\n")
  cat("MAE:", format(mae, big.mark = ",", digits = 0), "\n")
  cat("MAPE:", round(mape, 2), "%\n")
  cat("Mean GDP:", format(mean(actual, na.rm = TRUE), big.mark = ",", digits = 0), "\n\n")
  
  # Step 8: Visualize
  cat("Step 8: Creating visualization...\n")
  
  par(mfrow = c(2, 1), mar = c(4, 4, 3, 2))
  
  # Plot 1: GDP Fit
  plot(actual, type = 'l', col = 'blue', lwd = 2,
       main = 'Actual vs Simulated GDP',
       ylab = 'GDP', xlab = 'Year')
  lines(simulated, col = 'red', lwd = 2, lty = 2)
  legend('topleft', legend = c('Actual', 'Simulated'),
         col = c('blue', 'red'), lwd = 2, lty = c(1, 2))
  grid()
  
  # Plot 2: Residuals
  plot(residuals, type = 'l', col = 'darkgreen', lwd = 2,
       main = 'Simulation Residuals',
       ylab = 'Residual', xlab = 'Year')
  abline(h = 0, col = 'red', lty = 2)
  grid()
  
  cat("✓ Plots created\n\n")
  
  cat("========================================\n")
  cat("MODEL ESTIMATION COMPLETE!\n")
  cat("========================================\n\n")
  
  return(canada_model)
}

# ================================================================================
# POLICY SIMULATION EXAMPLE
# ================================================================================

run_policy_example <- function(base_model) {
  
  cat("\n")
  cat("========================================\n")
  cat("POLICY SIMULATION EXAMPLE\n")
  cat("========================================\n\n")
  
  # Baseline simulation
  cat("Running baseline simulation...\n")
  baseline <- SIMULATE(base_model,
                       TSRANGE = c(2024, 1, 2025, 4),
                       simType = 'DYNAMIC')
  
  baseline_gdp <- mean(window(baseline$simulation$Y, 
                              start = c(2024, 1), end = c(2025, 4)))
  
  # Policy scenario: 5% increase in government spending
  cat("Running policy scenario (G +5%)...\n")
  policy_model <- base_model
  policy_model$modelData <- within(policy_model$modelData, {
    G_policy <- G * 1.05
  })
  
  # Update identity
  policy_model$identities$Y$eqFull <- "Y = C + I + G_policy + X - M"
  
  policy <- SIMULATE(policy_model,
                     TSRANGE = c(2024, 1, 2025, 4),
                     simType = 'DYNAMIC')
  
  policy_gdp <- mean(window(policy$simulation$Y,
                            start = c(2024, 1), end = c(2025, 4)))
  
  # Calculate multiplier
  delta_g <- mean(window(policy_model$modelData[, 'G_policy'] - 
                        base_model$modelData[, 'G'],
                        start = c(2024, 1), end = c(2025, 4)))
  delta_y <- policy_gdp - baseline_gdp
  multiplier <- delta_y / delta_g
  
  cat("\nResults:\n")
  cat("--------\n")
  cat("Baseline GDP:", format(baseline_gdp, big.mark = ",", digits = 0), "\n")
  cat("Policy GDP:", format(policy_gdp, big.mark = ",", digits = 0), "\n")
  cat("GDP Increase:", format(delta_y, big.mark = ",", digits = 0), "\n")
  cat("Government Spending Increase:", format(delta_g, big.mark = ",", digits = 0), "\n")
  cat("Fiscal Multiplier:", round(multiplier, 2), "\n\n")
  
  # Visualize comparison
  par(mfrow = c(1, 1))
  plot(baseline$simulation$Y, type = 'l', col = 'blue', lwd = 2,
       main = 'Policy Scenario: Government Spending +5%',
       ylab = 'GDP', xlab = 'Year',
       ylim = range(c(baseline$simulation$Y, policy$simulation$Y), na.rm = TRUE))
  lines(policy$simulation$Y, col = 'red', lwd = 2, lty = 2)
  legend('topleft', legend = c('Baseline', 'Policy (+5% G)'),
         col = c('blue', 'red'), lwd = 2, lty = c(1, 2))
  grid()
  
  cat("Visualization complete!\n\n")
}

# ================================================================================
# MAIN EXECUTION
# ================================================================================

cat("\n")
cat("================================================================================\n")
cat("CANADA SFC MODEL - SIMPLIFIED EXAMPLE\n")
cat("================================================================================\n")
cat("\nThis example demonstrates:\n")
cat("  1. SFC model specification\n")
cat("  2. Model estimation with Bimets\n")
cat("  3. Dynamic simulation\n")
cat("  4. Policy scenario analysis\n")
cat("\nPress Enter to continue...\n")
readline()

# Run the model
model <- run_simple_model()

cat("\nPress Enter to run policy simulation...\n")
readline()

# Run policy example
run_policy_example(model)

cat("\n")
cat("================================================================================\n")
cat("EXAMPLE COMPLETE!\n")
cat("================================================================================\n")
cat("\nNext steps:\n")
cat("  - Examine coefficient estimates\n")
cat("  - Try different policy scenarios\n")
cat("  - Modify model equations\n")
cat("  - Use real Statistics Canada data (see full script)\n\n")

# ================================================================================
# INTERACTIVE FUNCTIONS
# ================================================================================

# Function to inspect model structure
inspect_model <- function(model) {
  cat("\n=== MODEL STRUCTURE ===\n\n")
  cat("Behavioral Equations:\n")
  print(names(model$behaviorals))
  cat("\nIdentities:\n")
  print(names(model$identities))
  cat("\nEndogenous Variables:\n")
  print(model$endogenous)
  cat("\nExogenous Variables:\n")
  print(model$exogenous)
}

# Function to get coefficient table
get_coefficients <- function(model) {
  coef_df <- data.frame()
  for (eq in names(model$behaviorals)) {
    if (!is.null(model$behaviorals[[eq]]$coefficients)) {
      temp <- data.frame(
        Equation = eq,
        Coefficient = names(model$behaviorals[[eq]]$coefficients),
        Estimate = as.numeric(model$behaviorals[[eq]]$coefficients),
        stringsAsFactors = FALSE
      )
      coef_df <- rbind(coef_df, temp)
    }
  }
  return(coef_df)
}

cat("\nHelper functions available:\n")
cat("  - inspect_model(model): View model structure\n")
cat("  - get_coefficients(model): Extract coefficient estimates\n\n")
