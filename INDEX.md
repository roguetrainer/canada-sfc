# Canada SFC Macroeconomic Model - Documentation Index

Welcome to the Canada Stock-Flow Consistent (SFC) Macroeconomic Model documentation. This index will help you navigate all the resources provided.

## 📚 Quick Navigation

### For First-Time Users
1. **START HERE**: [FILE_SUMMARY.txt](FILE_SUMMARY.txt) - Overview of what's included
2. **NEXT**: [README.md](README.md) - Project introduction and quick start
3. **THEN**: Run `canada_sfc_simple_example.R` - Test the model

### For Researchers/Developers
1. [SFC_MODEL_DOCUMENTATION.md](SFC_MODEL_DOCUMENTATION.md) - Complete technical documentation
2. [MODEL_STRUCTURE_DIAGRAM.md](MODEL_STRUCTURE_DIAGRAM.md) - Visual model structure
3. [QUICK_REFERENCE.md](QUICK_REFERENCE.md) - Command reference

## 📂 File Directory

### Main Scripts
| File | Size | Purpose |
|------|------|---------|
| `canada_sfc_model.R` | 18 KB | Full model with Statistics Canada data |
| `canada_sfc_simple_example.R` | 12 KB | Simplified example with synthetic data |

### Jupyter Notebooks ⭐ NEW!
| File | Size | Purpose |
|------|------|---------|
| `Canada_SFC_Model.ipynb` | 45 KB | Interactive notebook with full model |
| `Canada_SFC_Tutorial.ipynb` | 30 KB | Beginner-friendly tutorial notebook |

### Documentation
| File | Size | Purpose |
|------|------|---------|
| `README.md` | 8 KB | Project overview and introduction |
| `SFC_MODEL_DOCUMENTATION.md` | 11 KB | Complete technical documentation |
| `MODEL_STRUCTURE_DIAGRAM.md` | 10 KB | Visual diagrams and model flow |
| `QUICK_REFERENCE.md` | 6 KB | Quick command reference |
| `FILE_SUMMARY.txt` | 6 KB | Summary of all files |
| `INDEX.md` | This file | Documentation navigation |

## 🎯 Use Case Guide

### I want to...

#### Learn about SFC modeling
→ Read [README.md](README.md) § Theoretical Background  
→ Read [SFC_MODEL_DOCUMENTATION.md](SFC_MODEL_DOCUMENTATION.md) § Key Literature  
→ View [MODEL_STRUCTURE_DIAGRAM.md](MODEL_STRUCTURE_DIAGRAM.md) § Transaction Flow Matrix

#### Run the model quickly
→ Read [QUICK_REFERENCE.md](QUICK_REFERENCE.md) § Basic Usage  
→ Try [Canada_SFC_Tutorial.ipynb](Canada_SFC_Tutorial.ipynb) for interactive learning  
→ Run `canada_sfc_simple_example.R`  
→ Check [FILE_SUMMARY.txt](FILE_SUMMARY.txt) § Getting Started

#### Use real Canadian data
→ Read [SFC_MODEL_DOCUMENTATION.md](SFC_MODEL_DOCUMENTATION.md) § Data Sources  
→ Run `canada_sfc_model.R`  
→ See [QUICK_REFERENCE.md](QUICK_REFERENCE.md) § Data Collection

#### Understand the equations
→ Read [SFC_MODEL_DOCUMENTATION.md](SFC_MODEL_DOCUMENTATION.md) § Model Equations  
→ View [MODEL_STRUCTURE_DIAGRAM.md](MODEL_STRUCTURE_DIAGRAM.md) § Variable Flow Diagram  
→ Examine code comments in `canada_sfc_model.R`

#### Run policy scenarios
→ Read [SFC_MODEL_DOCUMENTATION.md](SFC_MODEL_DOCUMENTATION.md) § Policy Scenarios  
→ See [QUICK_REFERENCE.md](QUICK_REFERENCE.md) § Policy Analysis  
→ Review `run_policy_scenarios()` function

#### Modify the model
→ Read [SFC_MODEL_DOCUMENTATION.md](SFC_MODEL_DOCUMENTATION.md) § Extensions  
→ See [QUICK_REFERENCE.md](QUICK_REFERENCE.md) § Custom Model Specification  
→ Study model specification in code

#### Troubleshoot issues
→ Check [README.md](README.md) § Troubleshooting  
→ See [QUICK_REFERENCE.md](QUICK_REFERENCE.md) § Troubleshooting  
→ Review [SFC_MODEL_DOCUMENTATION.md](SFC_MODEL_DOCUMENTATION.md) § Common Issues

## 📖 Reading Order Recommendations

### Academic/Research Context
```
1. README.md (overview)
2. SFC_MODEL_DOCUMENTATION.md (theory and methods)
3. MODEL_STRUCTURE_DIAGRAM.md (structure)
4. canada_sfc_model.R (implementation)
5. QUICK_REFERENCE.md (reference)
```

### Practical/Applied Context
```
1. FILE_SUMMARY.txt (what's included)
2. README.md (quick start)
3. QUICK_REFERENCE.md (commands)
4. canada_sfc_simple_example.R (practice)
5. canada_sfc_model.R (full implementation)
```

### Teaching Context
```
1. README.md (introduction)
2. MODEL_STRUCTURE_DIAGRAM.md (visual aids)
3. canada_sfc_simple_example.R (demonstration)
4. SFC_MODEL_DOCUMENTATION.md (deep dive)
5. canada_sfc_model.R (real application)
```

## 🔍 Key Topics Location Guide

### Installation
- README.md § Prerequisites
- FILE_SUMMARY.txt § Requirements
- QUICK_REFERENCE.md § Installation

### Model Theory
- SFC_MODEL_DOCUMENTATION.md § Theoretical Framework
- MODEL_STRUCTURE_DIAGRAM.md § Stock-Flow Consistency Matrix
- README.md § Theoretical Background

### Data Sources
- SFC_MODEL_DOCUMENTATION.md § Data Sources
- canada_sfc_model.R § PART 1: DATA COLLECTION
- QUICK_REFERENCE.md § Statistics Canada Tables

### Equations
- SFC_MODEL_DOCUMENTATION.md § Model Equations
- MODEL_STRUCTURE_DIAGRAM.md § Model Architecture
- canada_sfc_model.R § PART 2: SFC MODEL SPECIFICATION

### Estimation
- SFC_MODEL_DOCUMENTATION.md § Estimation Method
- canada_sfc_model.R § PART 3: MODEL ESTIMATION
- QUICK_REFERENCE.md § Model Operations

### Simulation
- SFC_MODEL_DOCUMENTATION.md § Validation
- MODEL_STRUCTURE_DIAGRAM.md § Model Solution Process
- QUICK_REFERENCE.md § Simulation

### Policy Analysis
- SFC_MODEL_DOCUMENTATION.md § Policy Scenarios
- canada_sfc_model.R § PART 4: POLICY SIMULATION
- QUICK_REFERENCE.md § Policy Analysis

### Results
- README.md § Example Output
- FILE_SUMMARY.txt § Outputs Generated
- QUICK_REFERENCE.md § Extract Results

### Extensions
- SFC_MODEL_DOCUMENTATION.md § Extensions
- MODEL_STRUCTURE_DIAGRAM.md § Model Extensions
- README.md § Advanced Usage

### Troubleshooting
- README.md § Troubleshooting
- QUICK_REFERENCE.md § Troubleshooting
- SFC_MODEL_DOCUMENTATION.md § Troubleshooting

## 📊 Quick Stats

**Total Documentation**: ~70 KB  
**Code Lines**: ~1,000  
**Equations**: 10 (5 behavioral + 5 identities)  
**Data Sources**: 5 Statistics Canada tables  
**Time Period**: 2000 Q1 - 2024 Q4  
**Variables**: 9 endogenous + 2 exogenous  
**Scenarios**: 2 built-in + customizable

## 🚀 Getting Started Checklist

- [ ] Read FILE_SUMMARY.txt
- [ ] Install required R packages
- [ ] Run canada_sfc_simple_example.R
- [ ] Review output and plots
- [ ] Read SFC_MODEL_DOCUMENTATION.md
- [ ] Try canada_sfc_model.R with real data
- [ ] Experiment with policy scenarios
- [ ] Customize for your needs

## 💡 Tips for Success

1. **Start Simple**: Begin with the simple example before the full model
2. **Understand Theory**: Read about SFC modeling before diving into code
3. **Check Data**: Ensure Statistics Canada data is accessible
4. **Test Incrementally**: Run small portions of code to understand each step
5. **Document Changes**: Keep track of any modifications you make
6. **Save Often**: Use save() to preserve your results
7. **Visualize**: Always plot your results to check for issues
8. **Validate**: Compare results with known economic relationships

## 📞 Getting Help

Can't find what you need? Try:

1. **Search the docs**: Use Ctrl+F in each file
2. **Check examples**: Look at code comments
3. **Review diagrams**: Visual aids in MODEL_STRUCTURE_DIAGRAM.md
4. **Read references**: Papers cited in documentation
5. **Check package docs**: `?function_name` in R

## 🔗 External Resources

### Bimets Package
- CRAN: https://cran.r-project.org/package=bimets
- Manual: https://cran.r-project.org/web/packages/bimets/bimets.pdf

### Statistics Canada
- Portal: https://www.statcan.gc.ca/
- Data: https://www150.statcan.gc.ca/n1/en/type/data

### SFC Modeling
- Levy Institute: http://www.levyinstitute.org/
- Key Paper: Godley & Lavoie (2007)

## 📝 Version Information

**Current Version**: 1.0  
**Release Date**: October 2025  
**Last Updated**: October 26, 2025  
**Compatibility**: R >= 4.0, Bimets >= 1.0

## 📄 License

Educational and research use. See individual files for details.

---

**Welcome to the Canada SFC Macroeconomic Model!**

If this is your first time, start with [FILE_SUMMARY.txt](FILE_SUMMARY.txt) and [README.md](README.md).

For questions about specific topics, use the guides above to navigate to the right resource.

Happy modeling! 🎉
