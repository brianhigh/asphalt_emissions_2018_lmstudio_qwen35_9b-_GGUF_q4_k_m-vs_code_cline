# =============================================================================
# asphalt_emissions_map.R
# 
# Description: Reproducible R project that visualizes 2018 U.S. asphalt emissions
#              by state using EPA State County Inventory data.
#
# Author: Brian High
# Date: 2026
# =============================================================================

# -----------------------------------------------------------------------------
# 1. Environment & Setup
# -----------------------------------------------------------------------------

# Load required packages using pacman for convenient package management
pacman::p_load(
  dplyr,      # Data manipulation
  ggplot2,    # Visualization
  readxl,     # Excel file reading
  usmap,      # US map plotting
  scales      # Scales for legends and formatting
)

# -----------------------------------------------------------------------------
# 2. Directory Logic
# -----------------------------------------------------------------------------

# Programmatically check for and create required directories
if (!dir.exists("data")) {
  dir.create("data", recursive = TRUE)
  message("Created 'data/' directory")
}

if (!dir.exists("plots")) {
  dir.create("plots", recursive = TRUE)
  message("Created 'plots/' directory")
}

# -----------------------------------------------------------------------------
# 3. File Handling - Download EPA Data
# -----------------------------------------------------------------------------

epa_url <- "https://pasteur.epa.gov/uploads/10.23719/1531683/AP_2018_State_County_Inventory.xlsx"
data_file <- "data/AP_2018_State_County_Inventory.xlsx"

# Download the Excel file only if it doesn't already exist
if (!file.exists(data_file)) {
  # Use tryCatch to handle potential download errors gracefully
  result <- tryCatch({
    message("Downloading EPA data from: ", epa_url)
    utils::download.file(
      url = epa_url,
      destfile = data_file,
      mode = "wb",
      quiet = FALSE
    )
    message("Download completed successfully.")
    TRUE
  }, error = function(e) {
    message("ERROR: Failed to download EPA data.")
    message("Details: ", conditionMessage(e))
    message("Please check your internet connection and try again manually if needed.")
    FALSE
  })
  
  if (!result) {
    stop("Data download failed. Please ensure the URL is accessible.")
  }
} else {
  message("EPA data file already exists: ", data_file)
}

# -----------------------------------------------------------------------------
# 4. Data Processing - Extract and Clean
# -----------------------------------------------------------------------------

# Read the "Output - State" sheet from the Excel file
emissions_data <- tryCatch({
  readxl::read_excel(
    path = data_file,
    sheet = "Output - State",
    .name_repair = "unique_quiet"  # Repair duplicate column names quietly
  )
}, error = function(e) {
  message("ERROR: Failed to read Excel file.")
  message("Details: ", conditionMessage(e))
  stop("Please check the Excel file format and try again.")
})

# -----------------------------------------------------------------------------
# Data Cleaning Steps
# -----------------------------------------------------------------------------

# Rename columns to standard names
emissions_data <- emissions_data %>%
  rename(
    state = `State`,                    # Standardize state name column
    emissions_per_capita = `Total kg/person`  # Standardize emissions column
  )

# Convert emissions to numeric, suppressing warnings for NA values from non-numeric placeholders
emissions_data <- emissions_data %>%
  mutate(
    emissions_per_capita = suppressWarnings(as.numeric(as.character(emissions_per_capita)))
  )

# Convert state strings to lowercase to match standard mapping IDs used by usmap
emissions_data <- emissions_data %>%
  mutate(state = tolower(trimws(state)))

# -----------------------------------------------------------------------------
# 5. Visualization - Create Choropleth Map
# -----------------------------------------------------------------------------

# Create the base map using usmap with emissions data (usmap v0.4+ API)
p <- plot_usmap(
  data = emissions_data,
  values = "emissions_per_capita"
)

# Apply color theory with three-color gradient
p <- p + 
  scale_fill_gradient2(
    name = "Emissions\n(kg/person)",
    low = "darkgreen",   # Low emissions: dark green
    mid = "yellow",      # Mid emissions: yellow
    high = "red",        # High emissions: red
    midpoint = median(emissions_data$emissions_per_capita, na.rm = TRUE),  # Dynamic midpoint
    na.value = "grey90"  # NA values colored grey
  )

# Apply styling with theme_void() and custom background
p <- p + 
  theme_void() +
  theme(
    panel.background = element_rect(fill = "white", color = NA),
    plot.background = element_rect(fill = "white", color = NA)
  )

# Add legend on the right side with comma-formatted labels
p <- p +
  theme(
    legend.position = "right",
    legend.text = element_text(size = 10),
    legend.title = element_text(size = 11, face = "bold")
  )

# Add title, subtitle, and caption using labs() for proper ggplot2 compatibility
p <- p +
  labs(
    title = "Per Capita Asphalt Emissions by State (2018)",
    subtitle = "Total kilograms per person based on EPA State County Inventory data.",
    caption = "Source: EPA (2023) | DOI: 10.1039/D3EA00066D"
  )

# -----------------------------------------------------------------------------
# 6. Export - Save High-Quality PNG
# -----------------------------------------------------------------------------

output_file <- "plots/asphalt_emissions_map.png"

# Save the plot with high resolution settings
ggsave(
  filename = output_file,
  plot = p,
  width = 10,
  height = 7,
  dpi = 300,
  bg = "white",        # White background for PNG
  limitsize = FALSE    # Use specified dimensions exactly
)

message("Map saved successfully to: ", output_file)

# -----------------------------------------------------------------------------
# 7. Summary Statistics
# -----------------------------------------------------------------------------

message("\n--- Summary Statistics ---")
message("States with data: ", sum(!is.na(emissions_data$emissions_per_capita)))
message("Median emissions: ", round(median(emissions_data$emissions_per_capita, na.rm = TRUE), 2), " kg/person")
message("Mean emissions: ", round(mean(emissions_data$emissions_per_capita, na.rm = TRUE), 2), " kg/person")
message("Max emissions: ", round(max(emissions_data$emissions_per_capita, na.rm = TRUE), 2), " kg/person")
message("Min emissions: ", round(min(emissions_data$emissions_per_capita, na.rm = TRUE), 2), " kg/person")