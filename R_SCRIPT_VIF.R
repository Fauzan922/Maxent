# Load required libraries
library(terra)    # for handling raster data
library(car)      # for VIF calculation
library(raster)   # for raster handling
library(dplyr)    # for data manipulation
library(ggplot2)
install.packages("ggcorrplot")
library(ggcorrplot)

# Load raster data used as predictors
rst.list <- list.files(getwd(), pattern = "\\.tif$")
rst.list
predictor <- stack(rst.list)
names(predictor) <- c("ELEVASI", "JRKHTN", "JRKSNG", "JRKJLN", "JRKBGN", "TUTUPAN", "MSI", "NDVI", "SLOPE")

# Convert raster stack to a data frame, removing any missing data
predictor_df <- as.data.frame(predictor, na.rm = TRUE)

# Read the CSV containing coordinates and response variable
response_data <- read.csv("Rusa.csv")  # Replace with the correct path to your CSV
coordinates(response_data) <- ~POINT_X + POINT_Y  # Adjust column names as needed

# Extract predictor values for the response locations
presence_values <- extract(predictor, response_data)
presence_data <- data.frame(response_variable = 1, presence_values)
colnames(presence_data)[2:ncol(presence_data)] <- names(predictor)

# Generate background points (pseudo-absence)
# Here, 1000 background points are generated; adjust the number as needed
set.seed(42)  # For reproducibility
background_points <- spsample(as(extent(predictor), "SpatialPolygons"), 
                              n = 1000, 
                              type = "random")

# Extract predictor values for background points
background_values <- extract(predictor, background_points)
background_data <- data.frame(response_variable = 0, background_values)
colnames(background_data)[2:ncol(background_data)] <- names(predictor)

# Combine presence and background data
model_data <- rbind(presence_data, background_data)

# Convert "TUTUPAN" to a categorical variable (factor)
model_data$TUTUPAN <- as.factor(model_data$TUTUPAN)

# Remove any rows with NA values in model_data
model_data <- model_data[complete.cases(model_data), ]

# Verify levels of "TUTUPAN" and frequency for each category
print("Levels in TUTUPAN:")
print(levels(model_data$TUTUPAN))
print("Frequency of each TUTUPAN category:")
print(table(model_data$TUTUPAN))

# Fit a logistic regression model (GLM) with the predictors
model <- glm(response_variable ~ JRKBGN + ELEVASI + JRKHTN + JRKJLN + TUTUPAN + MSI + NDVI + 
               SLOPE + JRKSNG, 
             data = model_data, family = binomial)

# Calculate VIF values, including the categorical variable
vif_values <- vif(model)
print("VIF values:")
print(vif_values)

head(vif_values)

ggcorrplot(vif_values)

# Creating a correlation matrix
cor_matrix <- cor(glm[c("ELEVASI", "JRKHTN", "JRKSNG", "JRKJLN", "JRKBGN", "TUTUPAN", "MSI", "NDVI", "SLOPE")])

# Visualizing the correlation matrix
image(cor_matrix, main = "Correlation Matrix", col = colorRampPalette(c("blue", "white", "red"))(20))


# Calculate correlation matrix for continuous predictor variables only
continuous_vars <- model_data[, c("ELEVASI", "JRKHTN", "JRKSNG", "JRKJLN", "JRKBGN", "MSI", "NDVI", "SLOPE")]
cor_matrix <- cor(continuous_vars, use = "complete.obs")
print("Correlation matrix for continuous variables:")
print(cor_matrix)

ggcorrplot(cor_matrix, colors = c("green","yellow","red","red","maroon"), )
help(ggcorrplot)
