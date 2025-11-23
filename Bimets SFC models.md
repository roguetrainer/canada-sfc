# The bimets package - overview & use cases
## International Stock-Flow Consistent Models with bimets

### Overview of bimets Package

The bimets package is an R framework developed by researchers at the Bank of Italy for time series analysis and econometric modeling. It enables users to create and simulate simultaneous equation models, including SFC models, with support for advanced features like rational expectations, stochastic simulation, and optimal control.

### International SFC Models: Key Applications

While bimets is primarily designed as a general-purpose econometric modeling tool, researchers have successfully used it to implement international SFC models:

#### 1. **Italy SFC Model (Empirical Application)**

Canelli, Fontana, Realfonzo, and Veronese Passarella developed a medium-scale, stock-flow consistent structural macroeconometric model for Italy using the bimets package. This model has been used to analyze Italian government debt sustainability, EU policies during the Covid-19 crisis, and energy crisis impacts.

The model code is available on GitHub: [Italy-SFC-Model](https://github.com/marcoverpas/Italy-SFC-Model)

#### 2. **Two-Area Ecological SFC Models**

Research by Carnevali, Deleidi, Pariboni, and Veronese Passarella has produced "Cross-Border Financial Flows and Global Warming in a Two-Area Ecological SFC Model" which examines international dimensions, though this was implemented in EViews rather than bimets.

### Traditional SFC Open Economy Models (Non-bimets)

For comparison, the SFC literature includes several important international models:

**Godley & Lavoie Framework:**
The OPEN and OPENFLEX models from Godley and Lavoie's (2007) "Monetary Economics" represent the benchmark for two-country SFC models with fixed and flexible exchange rates respectively. The OPENFLEX model contains approximately 90 equations modeling two countries with independent fiscal and monetary policies.

**Simpler Alternatives:**
The OPENSIME model by Carnevali (2021) provides a simplified alternative that replicates OPENFLEX dynamics using only one-third of the equations, making it more accessible for teaching and extensions.

### Alternative R Packages for International SFC Models

While bimets can handle international models, other R packages are more commonly used specifically for SFC modeling:

1. **sfcr package**: Designed specifically for SFC models with tidy R syntax, supporting simulation, validation, and visualization of stock-flow consistent models.

2. **godley package**: Includes templates for classic SFC models from Godley & Lavoie (2007), including the OPEN model for two-country analysis.

3. **PKSFC package**: A package specifically for simulating Post-Keynesian Stock-Flow Consistent Models following Godley and Lavoie's approach.

### Key Features for International Modeling

Bimets supports essential features for international SFC models including handling of simultaneous equations, lagged variables through TSLAG functions, and forward-looking expectations through TSLEAD functions for rational expectations models.

### Accessing Resources

Marco Veronese Passarella maintains extensive R codes for various SFC models including the OPEN, OPENFLEX, and OPENSIME models on his GitHub repository and teaching website, providing practical examples for researchers interested in international SFC modeling.

### Current Limitations

While bimets is powerful for general econometric modeling, the main limitation is that most published international SFC models have been implemented using other tools (EViews, specialized SFC packages). However, bimets has been successfully tested for estimating and simulating SFC model coefficients empirically, demonstrating its capability for this type of work.