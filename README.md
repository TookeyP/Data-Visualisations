# Data Visualisations & Mining Portfolio

A collection of self-contained Python and R tasks demonstrating data visualisation, exploratory analysis, preprocessing, and basic modelling. These are specific, bite-sized exercises compared to my [Triage Classification Repo](https://github.com/TookeyP/Triage-Classification).

## Repository Contents

### R Tasks
- **`Road Traffic Accident Visualisation.Rmd`**: Combines DfT collision data with UK local authority GeoJSON boundaries to create bar plots, heatmaps, and dot/choropleth maps for Greater Manchester.
- **`R Shiny Dashboard.R`**: Extends the traffic accident analysis into an interactive R Shiny dashboard covering UK-wide data.Video demonstration below:

  [![R Shiny Dashboard Demo](https://img.youtube.com/vi/ne-5isIIbDw/0.jpg)](https://www.youtube.com/watch?v=ne-5isIIbDw)

### Python Notebooks
- **`Adult Dataset Mining and Visualisation.ipynb`**: Explores the 1994 US Census Adult dataset (`>$50k` income) with distribution plots, correlation heatmaps, PCA scree plots, feature selection, Logistic Regression, and Random Forest comparisons.
- **`Outlier Detection and Imputation.ipynb`**: Focuses on outlier detection in diabetes data, iterative imputation across multiple features, and linear regression imputation for a single feature.
- **`Dimensionality reduction and model interpretation.ipynb`**: Uses the scikit-learn breast cancer dataset to demonstrate PCA and compare Logistic Regression on original vs. PCA features.
- **`Temporal Visualisation.ipynb`**: Visualises Dow Jones price data with a trendline, rolling averages, and anomaly highlights.
- **`Geospatial Visualisation.ipynb`**: Uses GeoPandas' built-in countries dataset to build continent maps, population and GDP per capita choropleths, and an animated bubble chart.
- **`Housing Data Visualisation.ipynb`**: Uses the Melbourne housing dataset to create scatter plots, histograms, and a simple linear regression feature-importance chart.

## Setup & Usage
- **Datasets:** Included in the `Data/` directory or loaded directly from Python/R libraries.
- **Running locally:** Open `.ipynb` files in Jupyter/VS Code, knit `.Rmd` in RStudio, and run `R Shiny Dashboard.R` in R with the required packages installed.
