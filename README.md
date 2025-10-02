# BTEC 20 Mammalian Cell Culture - Growth Curve Experiment

This repository contains the analysis code and data for a mammalian cell culture growth curve experiment conducted in Professor Zimmerman's BTEC 20 Mammalian Cell Culture class at City College of San Francisco (CCSF).

## Project Overview

This project analyzes the growth characteristics of two mammalian cell lines:
- **BHK (Baby Hamster Kidney)** cells
- **CHO (Chinese Hamster Ovary)** cells

The experiment examines cell growth at three different starting concentrations:
- 500 cells/ml
- 1000 cells/ml
- 5000 cells/ml

## Files Description

### Data Files
- `Experiment 1 BHK Growth Curve.xlsx` - Raw growth data for BHK cells
- `Experiment 1 CHO Growth Curve.xlsx` - Raw growth data for CHO cells

### Analysis Code
- `Experiment1.R` - Main R script for data analysis and visualization

### Generated Outputs
- `BHK_growth_curve_500_cells_per_ml.png` - Growth curve plot for BHK cells at 500 cells/ml
- `BHK_growth_curve_1000_cells_per_ml.png` - Growth curve plot for BHK cells at 1000 cells/ml
- `BHK_growth_curve_5000_cells_per_ml.png` - Growth curve plot for BHK cells at 5000 cells/ml
- `CHO_growth_curve_500_cells_per_ml.png` - Growth curve plot for CHO cells at 500 cells/ml
- `CHO_growth_curve_1000_cells_per_ml.png` - Growth curve plot for CHO cells at 1000 cells/ml
- `CHO_growth_curve_5000_cells_per_ml.png` - Growth curve plot for CHO cells at 5000 cells/ml

## Analysis Features

The R script performs the following analyses:

1. **Data Processing**: Reads transposed Excel data and restructures it for analysis
2. **Population Doubling Time Calculation**: Calculates doubling times between consecutive time points
3. **Growth Curve Visualization**: Creates semi-log plots showing cell growth over time
4. **Error Bar Calculation**: Computes standard error from replicate measurements (BHK cells only)

## Time Points

The experiment includes measurements at the following time points:
- 0 hours (initial)
- 48 hours
- 120 hours (5 days)
- 168 hours (7 days)
- 216 hours (9 days)

## Requirements

To run the analysis, you need:
- R (version 4.0 or higher)
- Required R packages:
  - `ggplot2` - for plotting
  - `scales` - for axis scaling
  - `readxl` - for reading Excel files

## Usage

1. Install required R packages:
   ```r
   install.packages(c("ggplot2", "scales", "readxl"))
   ```

2. Run the analysis:
   ```bash
   Rscript Experiment1.R
   ```

## Course Information

**Course**: BTEC 20 Mammalian Cell Culture
**Instructor**: Professor Zimmerman
**Institution**: City College of San Francisco (CCSF)
**Semester**: Fall 2024

## Data Structure

The Excel files contain transposed data where:
- **Columns**: Time points (0, 48, 120, 168, 216 hours)
- **Rows**:
  - BHK data: Side A, Side B, Average
  - CHO data: Average only

The R script automatically handles this transposed format and restructures the data for analysis.

## Results

The analysis generates growth curves showing:
- Cell count (log scale) vs. time
- Population doubling times for each time interval
- Error bars representing measurement variability (BHK cells)
- Semi-log scaling to visualize exponential growth phases

## Conclusion

For a detailed analysis and conclusions from this experiment, please see the [experiment conclusion document](https://mailccsf-my.sharepoint.com/:w:/g/personal/shan22_mail_ccsf_edu/ESg8jRiJ0xNAiosQJ8YRASwBVQphf4a3WUslW0qWbS0tKQ?e=soPwIH).