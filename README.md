# Asphalt Emissions 2018 Visualization

## Project Overview

This project visualizes 2018 U.S. asphalt emissions by state using EPA State County Inventory data. The analysis focuses on per capita emissions, providing insights into regional variations in asphalt-related environmental impact.

## Study Description

This visualization presents total kilograms of asphalt emissions per person across all U.S. states for the year 2018. The data is derived from the EPA's State County Inventory database and processed to create an interactive choropleth map that highlights emission hotspots and low-emission regions.

## Visualization

![Asphalt Emissions Map](plots/asphalt_emissions_map.png)

## Citations

**Data Source:**
* U.S. EPA 2018 State County Inventory. Available at: https://pasteur.epa.gov/uploads/10.23719/1531683/AP_2018_State_County_Inventory.xlsx

**Research Publication:**
* Anthropogenic secondary organic aerosol and ozone production from asphalt-related emissions, *Environ. Sci.: Atmos.*, 2023, 3, 1221-1230. DOI: 10.1039/D3EA00066D

## Project Structure

```text
.
├── data/               # Raw EPA Excel files
├── plots/              # Generated choropleth maps
├── emissions_map.R     # Main processing script
└── README.md           # Project documentation
```

## Usage

To regenerate the visualization, run the following command in R:

```r
source("emissions_map.R")
```

The script will automatically:
1. Download EPA data (if not already present)
2. Process and clean the emissions data
3. Generate the choropleth map
4. Save the output to `plots/asphalt_emissions_map.png`

## License

This project is provided as-is for research and educational purposes.