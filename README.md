# Data Visualisations & Mining Portfolio

A collection of self-contained Python and R tasks demonstrating data visualisation, exploratory analysis, preprocessing, and basic modelling. These are specific, bite-sized exercises compared to my [Triage Classification Repo](https://github.com/TookeyP/Triage-Classification).

## Repository Contents

### R Tasks
- **`Road Traffic Accident Visualisation.Rmd`**: Combines DfT collision data with UK local authority GeoJSON boundaries to create bar plots, heatmaps, and dot/choropleth maps for Greater Manchester.

  
| Choropleth Map | Dot Map |
| :---: | :---: | 
| <img src="./Images/Choropleth%20Map%20of%20collisions.png" alt="Choropleth Map of GM collisions" width="600"> | <img src="./Images/Dot%20Map%20of%20collisions.png" alt="Dot Map of collisions" width="600"> |

- **`R Shiny Dashboard.R`**: Extends the traffic accident analysis into an interactive R Shiny dashboard covering UK-wide data. Video demonstration below:

<p align="center">
  <a href="https://www.youtube.com/watch?v=ne-5isIIbDw">
    <img src="https://img.youtube.com/vi/ne-5isIIbDw/0.jpg" alt="R Shiny Dashboard Demo" width="420">
  </a>
  <br>
  <em>R Shiny Dashboard Demo</em>
</p>

### Python Notebooks
- **`Adult Dataset Mining and Visualisation.ipynb`**: Explores the 1994 US Census Adult dataset (`>$50k` income) with distribution plots, correlation heatmaps, PCA scree plots, feature selection, Logistic Regression, and Random Forest comparisons with ROC plots and confusion matrices.

| KDE Plots | Feature Distribution Bar Plots |
| :---: | :---: |
| <img src="./Images/Distribution%20of%20Num%20features.png" alt="Series of KDE Plots" width="600"> | <img src="./Images/Cat%20Features%20vs%20Inc%20Dist.png" alt="Bar plot of feature dist." width="600"> |
| Correlation Heatmap | ROC Plot |
| <img src="./Images/Cat%20features%20heatmap.png" alt="Correlation Heatmap of categorical features" width="600"> | <img src="./Images/ROC%20curve%20for%20trained%20models.png" alt="Reciever Operator Curve showing model performance" width="600"> |
- **`Outlier Detection and Imputation.ipynb`**: Focuses on outlier detection in diabetes data, iterative imputation across multiple features, and linear regression imputation for a single feature. Plots produced to compare imputation techniques and outlier detection.

| Scatter Plot Comparison | 
| :---: |
| <img src="./Images/Z-score%20imputations.png" alt="Series of Scatter Plots comparing imputation methods" width="1200"> |
| KDE plot comparison |
| <img src="./Images/Impact%20of%20imputation.png" alt="KDE plot comparing effect of imputation on feature distribution" width="1200">
- **`Temporal Visualisation.ipynb`**: Visualises Dow Jones price data with a trendline, rolling averages, and anomaly highlights.

| Line Plot of Dow Jones rolling-avg| 
| :---: |
| <img src="./Images/Rolling%20avg%20dowjones.png" alt="Line plot with bounds and outliers identified" width="1200"> |

- **`Housing Data Visualisation.ipynb`**: Uses the Melbourne housing dataset to create scatter plots, histograms, and a simple linear regression feature-importance chart.

| Bar plot of feature importance (Interactive mouse-over window included in screenshot) | 
| :---: |
| <img src="./Images/feature%20importance.png" alt="Barplot of housing features by their importance towards the price" width="1200"> |
- **`Dimensionality reduction and model interpretation.ipynb`**: Uses the scikit-learn breast cancer dataset to demonstrate PCA and compare Logistic Regression on original vs. PCA features.
- **`Geospatial Visualisation.ipynb`**: Uses GeoPandas' built-in countries dataset to build continent maps, population and GDP per capita choropleths, and an animated bubble chart.


## Setup & Usage
- **Datasets:** Included in the `Data/` directory or loaded directly from Python/R libraries.
- **Running locally:** Open `.ipynb` files in Jupyter/VS Code, knit `.Rmd` in RStudio, and run `R Shiny Dashboard.R` in R with the required packages installed.
