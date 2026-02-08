# Load the terra package
library(terra)
# Check if the directory exists, if not create it
if (!dir.exists("D:/R_temp/")) {
  dir.create("D:/R_temp/")
}

# Set the temporary directory to a different location (e.g., D: drive)
Sys.setenv(TEMP = "D:/R_temp/")
Sys.setenv(TEMPDIR = "D:/R_temp/")
# Set the temporary directory to a different location (e.g., D: drive)
Sys.setenv(TEMP = "D:/R_temp/")
Sys.setenv(TEMPDIR = "D:/R_temp/")

# Load your multi-band TIFF files
r1 <- rast("CITRA SUMBAR-0000000000-0000000000.tif")
r2 <- rast("CITRA SUMBAR-0000000000-0000010496.tif")
r3 <- rast("CITRA SUMBAR-0000010496-0000000000.tif")
r4 <- rast("CITRA SUMBAR-0000010496-0000010496.tif")


# Mosaic the multi-band images
mosaic_image <- mosaic(r1, r2, r3, r4)

# Save the mosaic image with all bands to a new file
writeRaster(mosaic_image, "mosaic_output_multiband.tif", filetype = "GTiff", overwrite = TRUE)
