# Dress Code Identification System (MATLAB)

A MATLAB App Designer application that checks whether a person's outfit meets a university dress code from a single photo. It combines **image processing** (preprocessing, segmentation and feature extraction) with **machine-learning classifiers** that judge each clothing attribute separately:

- **Collar** (present / absent)
- **Sleeves** (none / short / long)
- **Bottoms** (formal, khaki, jeans, joggers, shorts)
- **Colour style** (professional / casual)
- **Shoes** (closed / open)
- **Cap** (worn / not worn)

The app then combines these into an overall compliant / non-compliant verdict with the reasons.

![Preprocessing pipeline](preprocessing/pipeline.png)

## Files

```
APU_DressCode_ML_App.m    main App Designer GUI (machine-learning version)
APU_DressCode_App.m       earlier rule-based GUI
dress_code_system.m       core image-processing pipeline
dress_code_ml_train.m     trains the attribute classifiers from labels.csv
dress_code_models.mat     trained models
labels.csv                attribute labels for the training images
preprocessing/            preprocessing demo and pipeline diagram
```

## Run it

Open the folder in MATLAB (R2023 or later, with the Image Processing and Statistics and Machine Learning toolboxes) and run:

```matlab
APU_DressCode_ML_App
```

To retrain, put the training photos in a `Test Images/` folder (file names as in `labels.csv`) and run `dress_code_ml_train`. The photos are not included in this repository for privacy reasons.

## Tech
MATLAB · App Designer · Image Processing Toolbox · Statistics and Machine Learning Toolbox
