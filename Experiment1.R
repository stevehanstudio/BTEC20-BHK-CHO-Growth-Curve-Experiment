library(ggplot2)
library(scales)
library(readxl)

# Function to calculate population doubling times
calculate_doubling_times <- function(data) {
  doubling_times <- c()
  time_intervals <- c()

  for (i in 2:nrow(data)) {
    t1 <- data$Time[i - 1]
    t2 <- data$Time[i]
    n1 <- data$Average[i - 1]
    n2 <- data$Average[i]

    if (!is.na(n1) && !is.na(n2) && n1 > 0 && n2 > n1) {
      dt <- (t2 - t1) * log(2) / log(n2 / n1)
      doubling_times <- c(doubling_times, dt)
      time_intervals <- c(time_intervals, paste(t1, "-", t2, "h"))
    }
  }

  list(doubling_times = doubling_times, time_intervals = time_intervals)
}

# Function to create growth curve plot without doubling-time annotations
create_growth_plot <- function(data, concentration, doubling_times, cell_type) {
  powers <- 2:7
  multiples <- 2:9
  minor_vals <- as.vector(sapply(powers, function(p) multiples * 10^p))


  ggplot(data, aes(x = .data$Time, y = .data$Average)) +
    geom_line(color = "blue", linewidth = 1) +
    geom_point(color = "blue", size = 3) +
    geom_errorbar(
      aes(ymin = .data$Average - .data$SE, ymax = .data$Average + .data$SE),
      width = 5, color = "darkgray"
    ) +
    scale_x_continuous(
      breaks = seq(0, 220, 10),
      limits = c(0, 220)
    ) +
    scale_y_log10(
      breaks = 10^(2:7),
      minor_breaks = minor_vals,
      labels = c(expression(10^2), expression(10^3), expression(10^4),
                 expression(10^5), expression(10^6), expression(10^7))
    ) +
    annotation_logticks(sides = "l") +
    labs(title = paste(cell_type, "Growth Curve -", concentration,
                       "cells/ml starting concentration"),
         x = "Time (hours)",
         y = "Cell count (cells/ml)") +
    theme_light() +
    theme(
      panel.grid.major = element_line(color = "grey85"),
      panel.grid.minor = element_line(color = "grey92")
    )
}


# Read Excel helper: read one sheet and compute SE from Side A/B (for BHK data)
read_bhk_sheet <- function(filepath, sheet_name) {
  df <- readxl::read_excel(filepath, sheet = sheet_name)

  # Normalize column names (handle possible name variants)
  names(df) <- trimws(names(df))

  # Data is transposed: Time values are column headers, measurements are rows
  # Expected structure: Time column + time point columns (0, 48, 120, 168, 216)
  # Rows: Side A, Side B, Average

  # Check if we have the expected structure
  # Column names might be numeric, so check for both string and numeric versions
  time_cols_str <- c("0", "48", "120", "168", "216")
  time_cols_num <- c("0.0", "48.0", "120.0", "168.0", "216.0")

  # Determine which format the columns are in
  if (all(time_cols_str %in% names(df))) {
    time_cols <- time_cols_str
  } else if (all(time_cols_num %in% names(df))) {
    time_cols <- time_cols_num
  } else {
    stop(paste("Expected time columns not found in sheet", sheet_name,
               ". Found:", paste(names(df), collapse = ", ")))
  }

  # Extract data for each time point
  time_points <- as.numeric(time_cols)
  side_a_values <- as.numeric(df[df$Time == "Side A", time_cols])
  side_b_values <- as.numeric(df[df$Time == "Side B", time_cols])
  average_values <- as.numeric(df[df$Time == "Average", time_cols])

  # Create the output data frame
  out <- data.frame(
    Time = time_points,
    Average = average_values,
    SE = abs(side_a_values - side_b_values) / 2  # SE for n=2 replicates
  )

  # Remove rows with NA values
  out <- out[!(is.na(out$Time) | is.na(out$Average)), ]

  # Ensure sorted by Time
  out <- out[order(out$Time), ]
  rownames(out) <- NULL
  out
}

# Read Excel helper: read one sheet for CHO data (no Side A/B, only Average)
read_cho_sheet <- function(filepath, sheet_name) {
  df <- readxl::read_excel(filepath, sheet = sheet_name)

  # Normalize column names (handle possible name variants)
  names(df) <- trimws(names(df))

  # Data is transposed: Time values are column headers, measurements are rows
  # Expected structure: Time column + time point columns (0, 48, 120, 168, 216)
  # Rows: Average only

  # Check if we have the expected structure
  # Column names might be numeric, so check for both string and numeric versions
  time_cols_str <- c("0", "48", "120", "168", "216")
  time_cols_num <- c("0.0", "48.0", "120.0", "168.0", "216.0")

  # Determine which format the columns are in
  if (all(time_cols_str %in% names(df))) {
    time_cols <- time_cols_str
  } else if (all(time_cols_num %in% names(df))) {
    time_cols <- time_cols_num
  } else {
    stop(paste("Expected time columns not found in sheet", sheet_name,
               ". Found:", paste(names(df), collapse = ", ")))
  }

  # Extract data for each time point
  time_points <- as.numeric(time_cols)
  average_values <- as.numeric(df[df$Time == "Average", time_cols])

  # Create the output data frame
  out <- data.frame(
    Time = time_points,
    Average = average_values,
    SE = 0  # No replicates for CHO data
  )

  # Remove rows with NA values
  out <- out[!(is.na(out$Time) | is.na(out$Average)), ]

  # Ensure sorted by Time
  out <- out[order(out$Time), ]
  rownames(out) <- NULL
  out
}

# Function to update 216-hour data when available
update_216h_data <- function(data_5000, data_1000, data_500,
                             count_5000, count_1000, count_500,
                             se_5000 = NA, se_1000 = NA, se_500 = NA) {
  data_5000$Average[5] <- count_5000
  data_5000$SE[5] <- se_5000

  data_1000$Average[5] <- count_1000
  data_1000$SE[5] <- se_1000

  data_500$Average[5] <- count_500
  data_500$SE[5] <- se_500

  return(list(data_5000 = data_5000, data_1000 = data_1000,
              data_500 = data_500))
}

# Load data from both Excel workbooks
bhk_excel_path <- "Experiment 1 BHK Growth Curve.xlsx"
cho_excel_path <- "Experiment 1 CHO Growth Curve.xlsx"
concentrations <- c("5000", "1000", "500")
concentration_labels <- c("5000 cells/ml", "1000 cells/ml", "500 cells/ml")

# Read BHK data: sheets are named 500, 1000, 5000
bhk_data_500 <- read_bhk_sheet(bhk_excel_path, "500")
bhk_data_1000 <- read_bhk_sheet(bhk_excel_path, "1000")
bhk_data_5000 <- read_bhk_sheet(bhk_excel_path, "5000")

# Read CHO data: sheets are named 500, 1000, 5000
cho_data_500 <- read_cho_sheet(cho_excel_path, "500")
cho_data_1000 <- read_cho_sheet(cho_excel_path, "1000")
cho_data_5000 <- read_cho_sheet(cho_excel_path, "5000")

# Store all data in lists
bhk_data <- list(bhk_data_5000, bhk_data_1000, bhk_data_500)
names(bhk_data) <- concentrations

cho_data <- list(cho_data_5000, cho_data_1000, cho_data_500)
names(cho_data) <- concentrations

# Process BHK data
cat("\n=== Processing BHK Data ===\n")
for (i in seq_along(bhk_data)) {
  concentration <- concentrations[i]
  concentration_label <- concentration_labels[i]
  data <- bhk_data[[i]]

  cat("\n--- BHK", concentration_label, "---\n")

  # Calculate doubling times
  dt_results <- calculate_doubling_times(data)
  doubling_times <- dt_results$doubling_times
  time_intervals <- dt_results$time_intervals

  # Print doubling times
  cat("Population Doubling Times:\n")
  for (j in seq_along(doubling_times)) {
    cat(time_intervals[j], ":", round(doubling_times[j], 1), "hours\n")
  }


  # Create and save plot
  p <- create_growth_plot(data, concentration_label, doubling_times, "BHK")

  # Save plot as PNG file
  plot_filename <- paste0("BHK_growth_curve_", concentration,
                          "_cells_per_ml.png")
  ggsave(plot_filename, plot = p, width = 10, height = 8, dpi = 300)
  cat("Plot saved to:", plot_filename, "\n")
}

# Process CHO data
cat("\n=== Processing CHO Data ===\n")
for (i in seq_along(cho_data)) {
  concentration <- concentrations[i]
  concentration_label <- concentration_labels[i]
  data <- cho_data[[i]]

  cat("\n--- CHO", concentration_label, "---\n")

  # Calculate doubling times
  dt_results <- calculate_doubling_times(data)
  doubling_times <- dt_results$doubling_times
  time_intervals <- dt_results$time_intervals

  # Print doubling times
  cat("Population Doubling Times:\n")
  for (j in seq_along(doubling_times)) {
    cat(time_intervals[j], ":", round(doubling_times[j], 1), "hours\n")
  }


  # Create and save plot
  p <- create_growth_plot(data, concentration_label, doubling_times, "CHO")

  # Save plot as PNG file
  plot_filename <- paste0("CHO_growth_curve_", concentration,
                          "_cells_per_ml.png")
  ggsave(plot_filename, plot = p, width = 10, height = 8, dpi = 300)
  cat("Plot saved to:", plot_filename, "\n")
}