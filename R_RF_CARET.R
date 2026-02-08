# Load necessary libraries
library(raster)
library(rsample)
library(rpart)
library(caret)
library(rpart.plot)

# Set raster options
rasterOptions(progress = "Text", tmpdir = paste0(getwd(), "/tmp"))

# Load the raster data (Sentinel 10 bands)
input <- raster::stack("mosaic_output_multiband.tif")

# Load the CSV data
sample_data <- read.csv("training_data_clean.csv")  # Use the correct path for your CSV

# Check structure of the sample data
str(sample_data)

# The sample_data has columns: 'sampel', 'B4', 'B3', 'B2', 'B8', 'B11', 'B5', 'B6', 'B7', 'B8A', 'B12'
# We will use 'sampel' as the class label and the bands (B2, B3, ..., B12) as the features.

# Split the data into training and testing datasets (using rsample)
dframe_split <- initial_split(sample_data, prop = .6)
training <- training(dframe_split)
testing <- testing(dframe_split)


# Random Forest Model (with cross-validation)
tr_control <- trainControl(method = "cv", number = 5, search = "random", verboseIter = TRUE)
tune_grid <- expand.grid(mtry = 10)
rf_train <- caret::train(factor(sampel) ~ B2 + B3 + B4 + B5 + B6 + B7 + B8 + B8A + B11 + B12, 
                         data = training, method = "rf", metric = "Accuracy", tuneGrid = tune_grid, trControl = tr_control)

# Print Random Forest model summary
rf_train

# Plot variable importance for Random Forest
plot(caret::varImp(rf_train))


actual <- testing$sampel

# Evaluate model with test data (Random Forest)
predicted_rf <- predict(rf_train, testing)
cm_rf <- confusionMatrix(as.factor(predicted_rf), as.factor(actual))
print(cm_rf)

# Prediction on the raster stack (if applicable)
# Ensure the raster bands match the column names ('B2', 'B3', ..., 'B12') for prediction

# Assign names to the input raster stack
names(input) <- c("B2", "B3", "B4", "B5", "B6", "B7", "B8", "B8A", "B11", "B12")


# Apply Random Forest model to the raster data
pred.rf <- predict(input, rf_train, ext = extent(input), progress = "text")

# Plot the predictions
plot(pred.rf, main = "Random Forest Prediction")

writeRaster(pred.rf, "Random Forest 3.tif", filetype = "GTiff")
