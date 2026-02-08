# Load necessary libraries
library(raster)
library(rgdal)
# Load the composite Sentinel data (single TIFF file)
# Replace 'path_to_your_data' with the actual path to your TIFF file
sentinel_data <- brick("Citra 118432.tif")

# Extract the bands (assuming the order is: B2, B3, B4, B8, B11)
band2 <- sentinel_data[[3]]  # Band 2
band3 <- sentinel_data[[2]]  # Band 3
band4 <- sentinel_data[[1]]  # Band 4 (Red)
band8 <- sentinel_data[[4]]  # Band 8 (NIR)
band11 <- sentinel_data[[5]]  # Band 11

# Calculate NDVI
ndvi <- (band8 - band4) / (band8 + band4)
msi <- (band11/band8)

# Optionally, you can save the NDVI result to a file
writeRaster(ndvi, "ndvi_output.tif", format="GTiff", overwrite=TRUE)

ndvi_colors <- colorRampPalette(c("red", "yellow", "green"))(100)
# Plot the NDVI result
plot(band2, col=ndvi_colors, main="band8")
plot(ndvi,col=ndvi_colors, main="NDVI")
plot(msi, main="MSI")

hist_values <- values(ndvi)  # Extract NDVI values
hist(hist_values, breaks=30, main="Histogram of NDVI Values", xlab="NDVI", col="lightblue", border="black")
