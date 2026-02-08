library(raster)
library(rsample)
library(rminer)
library(rpart)
library(rpart.plot)
library(randomForest)

slope_stack <- stack("SLOPESUMBAR.tif")

#Buka file raster image yang telah distack (2016 dan 2018)
data.stack <- stack("mosaic_output_multiband.tif")
all.stack <- stack(data.stack, slope_stack)

print(all.stack)

###KLASIFIKASI###
#load csv sample dan konversi menjaid data frame
df <- read.csv("sampelslope.csv")
dframe <- as.data.frame(df)

###kalau ada kolom 1 pake
dframe <- dframe[,-1]

#ambil header saluran dari dframe ke citra
layername <- names(dframe)[2:12]
names(all.stack) <- layername

#cekstack
all.stack

#pemisahan data menjadi training dan test 
dframe_split <- initial_split(dframe, prop = .7)
train <- training(dframe_split)
test <- testing(dframe_split)

#training model dengan menggunakan metode decision tree
#ketik names(train) di console, kalo namanya LU ya factornya LU

#model dengan menggunakan metode random forest
library(randomForest)
rf.model <- randomForest(factor(sampel)~., data = train)

#evaluasi hasil dari model

rf.model
varImpPlot(rf.model)

#membuat confusion matrix dari training data dan test data
actual <- test$sampel
predicteds <- predict(rf.model, test, type = "class")
cm <- as.matrix(table(Actual = actual, Predicted = predicteds))

#load confusin matrix
cm

#memanggil object cm dan menghitung akurais model
ns <- sum(cm)
ncs <- nrow(cm)
diags <- diag(cm)
accuracy <- sum(diags) / ns
accuracy

#menghitung kappa index
rowsumd <- apply(cm, 1, sum)
colsumd <- apply(cm, 2, sum)
t <- rowsumd / ns
u <- colsumd / ns
expAccuracy <- sum(t*u)
kappas <- (accuracy - expAccuracy) / (1 - expAccuracy)
kappas

#klasifikasi dnegan raster
pred.rf <- predict(all.stack, rf.model, ext= extent(all.stack), progress = "text", type = "class")

#plot

plot(pred.rf, main = "Plot Prediksi Model Random Forest")


writeRaster(pred.rf, "Random Forest 9.tif", filetype = "GTiff")







