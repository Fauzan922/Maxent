# Load necessary library
library(data.table)

# Read the ASCII file into R
lines <- readLines("MSI.asc")

# Modify the NODATA_value line and replace all occurrences of 'nan'
lines <- sub("NODATA_value\\s+nan", "NODATA_value -99999", lines)  # Change NODATA_value
lines <- gsub("nan", "-99999", lines)  # Replace all 'nan' values

# Write the modified lines back to a new ASCII file
writeLines(lines, "MSI_modified.asc")
