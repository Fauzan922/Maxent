# Load required packages
install.packages("dismo")
install.packages("raster")
install.packages("rJava")

library(dismo)
library(raster)
library(rJava)

# Set raster options
rasterOptions(progress = "text", tmpdir = paste0(getwd(), "/tmp"))

# Load sample locations
occurence <- read.csv("rusa.csv")

# Set coordinates for locations (replace 'POINT_X' and 'POINT_Y' with actual column names)
coordinates(occurence) <- ~POINT_X + POINT_Y

# Load rasters, assuming they are in the current directory with .tif extension
variable_rasters <- list.files(getwd(), pattern = ".tif$")
variable_rasters
predictors <- stack(variable_rasters)
names(predictors) <- c("ELEVASI", "JARAK_HUTAN", "JARAK_SUNGAI", "JARAK_JALAN", "JARAK_BANGUNAN", "LANDCOVER", "MSI", "NDVI", "SLOPE")
plot(predictors)


# fit model, factor is a categorical variable
##me <- maxent(predictors, occurence, factors='LANDCOVER_20', 
#             args=c("-J",
#                    "-P",
#                    "replicates=10"
#                    ,"replicatetype=Crossvalidate"
#                    ,"outputformat=logistic"
#                    ,"maximumiterations=5000"
#                    ))

me <- maxent(predictors, occurence, factors='LANDCOVER', 
             args=c("-J",
                    "-P",
                    "randomtestpoints=40"
                    ,"outputformat=logistic"
                    ,"maximumiterations=1000"
                    ))

me

# plot showing importance of each variable
plot(me)

# response curves
response(me)

# with some options:
hasil <- predict(me, predictors, progress='text')
plot(hasil)
points(occurence)

writeRaster(hasil, "Prediksi.tif", progress='text')
