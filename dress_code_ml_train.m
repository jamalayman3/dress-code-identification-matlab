%% DRESS_CODE_ML_TRAIN.M
% Train ML classifiers for dress code detection
% Generates: dress_code_models.mat

clear;
close all;
clc;

fprintf('=== DRESS CODE ML - TRAINING MODE ===\n\n');

%% ================================================================
% STEP 1: LOAD LABELS.CSV
% ================================================================

labelsFile = 'labels.csv';

if ~isfile(labelsFile)
    error('labels.csv was not found in the current folder.');
end

% Read CSV as a table
T = readtable(labelsFile, ...
    'Delimiter', ',', ...
    'TextType', 'string');

fprintf('CSV columns detected:\n');

disp(T.Properties.VariableNames);

%% ================================================================
% CHECK CSV FORMAT
% ================================================================

if width(T) < 7
    error(['labels.csv must contain 7 columns:' newline ...
           'filename, collar, sleeve, bottom, color, shoe, cap']);
end

if height(T) == 0
    error('labels.csv contains no image rows.');
end

%% ================================================================
% EXTRACT COLUMNS
% ================================================================

filenames = string(T{:,1});

collar_labels = T{:,2};

sleeve_labels = string(T{:,3});

bottom_labels = string(T{:,4});

color_labels = string(T{:,5});

shoe_labels = string(T{:,6});

cap_labels = T{:,7};

nImages = height(T);

fprintf('\nLoaded %d labeled images\n\n', nImages);

%% ================================================================
% MAKE SURE COLLAR/CAP ARE NUMERIC
% ================================================================

if ~isnumeric(collar_labels)

    collar_labels = str2double(string(collar_labels));

end

if ~isnumeric(cap_labels)

    cap_labels = str2double(string(cap_labels));

end

%% ================================================================
% CLEAN TEXT LABELS
% ================================================================

filenames = strtrim(filenames);

sleeve_labels = lower(strtrim(sleeve_labels));

bottom_labels = lower(strtrim(bottom_labels));

color_labels = lower(strtrim(color_labels));

shoe_labels = lower(strtrim(shoe_labels));

%% ================================================================
% DISPLAY LABELS
% ================================================================

fprintf('Labels found in CSV:\n');

for i = 1:nImages

    fprintf('%d: file=%s | collar=%d | sleeve=%s | bottom=%s | color=%s | shoe=%s | cap=%d\n', ...
        i, ...
        char(filenames(i)), ...
        collar_labels(i), ...
        char(sleeve_labels(i)), ...
        char(bottom_labels(i)), ...
        char(color_labels(i)), ...
        char(shoe_labels(i)), ...
        cap_labels(i));

end

fprintf('\n');

%% ================================================================
% STEP 2: CONVERT TEXT LABELS TO NUMERIC
% ================================================================

%% COLLAR

collar_y = double(collar_labels(:));

%% SLEEVE
%
% 1 = long
% 2 = short
% 3 = none

sleeve_y = zeros(nImages,1);

for i = 1:nImages

    if sleeve_labels(i) == "long"

        sleeve_y(i) = 1;

    elseif sleeve_labels(i) == "short"

        sleeve_y(i) = 2;

    elseif sleeve_labels(i) == "none"

        sleeve_y(i) = 3;

    else

        error('Invalid sleeve label on image %d: %s', ...
            i, sleeve_labels(i));

    end

end

%% BOTTOM
%
% 1 = formal
% 2 = khaki
% 3 = jeans
% 4 = joggers
% 5 = shorts

bottom_y = zeros(nImages,1);

for i = 1:nImages

    if bottom_labels(i) == "formal"

        bottom_y(i) = 1;

    elseif bottom_labels(i) == "khaki"

        bottom_y(i) = 2;

    elseif bottom_labels(i) == "jeans"

        bottom_y(i) = 3;

    elseif bottom_labels(i) == "joggers"

        bottom_y(i) = 4;

    elseif bottom_labels(i) == "shorts"

        bottom_y(i) = 5;

    else

        error('Invalid bottom label on image %d: %s', ...
            i, bottom_labels(i));

    end

end

%% COLOR
%
% 1 = professional
% 0 = casual

color_y = zeros(nImages,1);

for i = 1:nImages

    if color_labels(i) == "prof"

        color_y(i) = 1;

    elseif color_labels(i) == "casual"

        color_y(i) = 0;

    else

        error('Invalid color label on image %d: %s', ...
            i, color_labels(i));

    end

end

%% SHOES
%
% 1 = closed
% 0 = open

shoe_y = zeros(nImages,1);

for i = 1:nImages

    if shoe_labels(i) == "closed"

        shoe_y(i) = 1;

    elseif shoe_labels(i) == "open"

        shoe_y(i) = 0;

    else

        error('Invalid shoe label on image %d: %s', ...
            i, shoe_labels(i));

    end

end

%% CAP

cap_y = double(cap_labels(:));

%% ================================================================
% STEP 3: INITIALIZE FEATURE MATRICES
% ================================================================

collar_feats = [];
sleeve_feats = [];
bottom_feats = [];
color_feats = [];
shoe_feats = [];
cap_feats = [];

%% ================================================================
% FIXED REGION SIZES
% ================================================================

COLLAR_H = 96;
COLLAR_W = 128;

ARM_H = 64;
ARM_W = 64;

LOWER_H = 256;
LOWER_W = 128;

FOOT_H = 64;
FOOT_W = 128;

HEAD_H = 64;
HEAD_W = 128;

%% ================================================================
% STEP 4: FEATURE EXTRACTION
% ================================================================

fprintf('Extracting features...\n\n');

for i = 1:nImages

    fname = char(filenames(i));

    fpath = fullfile('Test Images', fname);

    fprintf('  [%d/%d] %s\n', ...
        i, nImages, fname);

    %% CHECK IMAGE

    if ~isfile(fpath)

        error('Image not found: %s', fpath);

    end

    %% LOAD IMAGE

    img = imread(fpath);

    %% GRAYSCALE -> RGB

    if ndims(img) == 2

        img = cat(3,img,img,img);

    end

    %% REMOVE ALPHA

    if size(img,3) > 3

        img = img(:,:,1:3);

    end

    %% RESIZE LARGE IMAGE

    maxDim = max(size(img,1),size(img,2));

    if maxDim > 800

        scale = 800/maxDim;

        img = imresize(img,scale);

    end

    [h0,w0,~] = size(img);

    %% ============================================================
    % PREPROCESSING
    % ============================================================

    imgProc = zeros(size(img),'uint8');

    for c = 1:3

        ch = adapthisteq( ...
            img(:,:,c), ...
            'NumTiles',[8 8], ...
            'ClipLimit',0.01);

        imgProc(:,:,c) = imbilatfilt( ...
            ch, ...
            0.05, ...
            2);

    end

    gray = rgb2gray(imgProc);

    %% ============================================================
    % BODY SEGMENTATION
    % ============================================================

    ef = edge( ...
        gray, ...
        'canny', ...
        [0.04 0.12]);

    ec = sum(ef,1);

    er = sum(ef,2);

    if max(ec) > 0

        ac = find(ec > max(ec)*0.08);

    else

        ac = [];

    end

    if max(er) > 0

        ar = find(er > max(er)*0.08);

    else

        ar = [];

    end

    %% BODY BOX

    if ~isempty(ac) && ~isempty(ar)

        bx1 = ac(1);
        bx2 = ac(end);

        by1 = ar(1);
        by2 = ar(end);

    else

        bx1 = round(w0*0.20);
        bx2 = round(w0*0.80);

        by1 = round(h0*0.05);
        by2 = round(h0*0.95);

    end

    %% SAFETY LIMITS

    bx1 = max(1,min(bx1,w0));
    bx2 = max(1,min(bx2,w0));

    by1 = max(1,min(by1,h0));
    by2 = max(1,min(by2,h0));

    if bx2 <= bx1

        bx1 = round(w0*0.20);
        bx2 = round(w0*0.80);

    end

    if by2 <= by1

        by1 = round(h0*0.05);
        by2 = round(h0*0.95);

    end

    %% BODY HEIGHT

    bh = by2-by1;

    %% SPLIT UPPER/LOWER BODY

    mid_y = by1 + round(bh*0.55);

    mid_y = max(by1+1,mid_y);

    mid_y = min(by2-1,mid_y);

    upper = imgProc( ...
        by1:mid_y, ...
        bx1:bx2, :);

    lower = imgProc( ...
        mid_y:by2, ...
        bx1:bx2, :);

    uh = size(upper,1);
    uw = size(upper,2);
    lh = size(lower,1);

    %% ============================================================
    % FEATURE 1: COLLAR
    % ============================================================

    crTop = max(1,round(uh*0.22));

    crBot = min(uh,round(uh*0.42));

    if crBot <= crTop

        crTop = 1;
        crBot = uh;

    end

    cr = upper(crTop:crBot,:,:);

    %% FIXED SIZE

    cr = imresize(cr,[COLLAR_H COLLAR_W]);

    crGray = adapthisteq( ...
        rgb2gray(cr), ...
        'NumTiles',[4 4], ...
        'ClipLimit',0.02);

    %% LBP

    lbpCr = extractLBPFeatures( ...
        crGray, ...
        'CellSize',[16 16], ...
        'Radius',1, ...
        'NumNeighbors',8, ...
        'Upright',true);

    %% HOG

    hogCr = extractHOGFeatures( ...
        crGray, ...
        'CellSize',[16 16], ...
        'BlockSize',[2 2]);

    %% LAB COLOR

    crLab = rgb2lab(cr);

    colorCr = [ ...
        mean2(crLab(:,:,1)), ...
        mean2(crLab(:,:,2)), ...
        mean2(crLab(:,:,3)), ...
        std2(crLab(:,:,1)), ...
        std2(crLab(:,:,2)), ...
        std2(crLab(:,:,3))];

    %% EDGE DENSITY

    crEdges = edge( ...
        crGray, ...
        'canny', ...
        [0.06 0.18]);

    edgeCr = sum(crEdges(:))/numel(crEdges);

    %% STORE

    collar_feats(i,:) = [ ...
        lbpCr(:)', ...
        hogCr(:)', ...
        colorCr, ...
        edgeCr];

    %% ============================================================
    % FEATURE 2: SLEEVES
    % ============================================================

    armStart = max(1,round(uw*0.03));

    armEnd = min(uw,round(uw*0.25));

    at = max(1,round(uh*0.22));

    ab = min(uh,round(uh*0.72));

    if armEnd <= armStart

        armStart = 1;
        armEnd = uw;

    end

    if ab <= at

        at = 1;
        ab = uh;

    end

    %% LEFT ARM

    la = upper( ...
        at:ab, ...
        armStart:armEnd, :);

    %% RIGHT ARM

    rightStart = max(1,uw-armEnd+1);

    rightEnd = min(uw,uw-armStart+1);

    if rightEnd <= rightStart

        rightStart = 1;
        rightEnd = uw;

    end

    ra = upper( ...
        at:ab, ...
        rightStart:rightEnd, :);

    %% FIXED SIZE

    la = imresize(la,[ARM_H ARM_W]);

    ra = imresize(ra,[ARM_H ARM_W]);

    %% HSV

    lhs = rgb2hsv(la);

    rhs = rgb2hsv(ra);

    %% SKIN

    ls = ...
        lhs(:,:,1)>0.01 & ...
        lhs(:,:,1)<0.15 & ...
        lhs(:,:,2)>0.20 & ...
        lhs(:,:,2)<0.65 & ...
        lhs(:,:,3)>0.25;

    rs = ...
        rhs(:,:,1)>0.01 & ...
        rhs(:,:,1)<0.15 & ...
        rhs(:,:,2)>0.20 & ...
        rhs(:,:,2)<0.65 & ...
        rhs(:,:,3)>0.25;

    skinPct = ...
        ((sum(ls(:))/numel(ls)) + ...
        (sum(rs(:))/numel(rs)))/2*100;

    %% LBP

    laGray = rgb2gray(la);

    raGray = rgb2gray(ra);

    lbpLa = extractLBPFeatures( ...
        laGray, ...
        'CellSize',[8 8], ...
        'Radius',1, ...
        'NumNeighbors',8, ...
        'Upright',true);

    lbpRa = extractLBPFeatures( ...
        raGray, ...
        'CellSize',[8 8], ...
        'Radius',1, ...
        'NumNeighbors',8, ...
        'Upright',true);

    %% LAB

    laLab = rgb2lab(la);

    raLab = rgb2lab(ra);

    colorArm = [ ...
        mean2(laLab(:,:,1)), ...
        mean2(laLab(:,:,2)), ...
        mean2(laLab(:,:,3)), ...
        mean2(raLab(:,:,1)), ...
        mean2(raLab(:,:,2)), ...
        mean2(raLab(:,:,3))];

    %% STORE

    sleeve_feats(i,:) = [ ...
        skinPct, ...
        lbpLa(:)', ...
        lbpRa(:)', ...
        colorArm];

    %% ============================================================
    % FEATURE 3: BOTTOM
    % ============================================================

    lowerFixed = imresize( ...
        lower, ...
        [LOWER_H LOWER_W]);

    lg = adapthisteq( ...
        rgb2gray(lowerFixed), ...
        'NumTiles',[8 8], ...
        'ClipLimit',0.01);

    %% LBP

    lbpLo = extractLBPFeatures( ...
        lg, ...
        'CellSize',[32 32], ...
        'Radius',1, ...
        'NumNeighbors',8, ...
        'Upright',true);

    lbpLoE = std(lbpLo);

    %% EDGE

    le = edge( ...
        lg, ...
        'canny', ...
        [0.05 0.12]);

    edgeLo = sum(le(:))/numel(le);

    %% LAB

    loLab = rgb2lab(lowerFixed);

    colorLo = [ ...
        mean2(loLab(:,:,1)), ...
        mean2(loLab(:,:,2)), ...
        mean2(loLab(:,:,3)), ...
        std2(loLab(:,:,1)), ...
        std2(loLab(:,:,2)), ...
        std2(loLab(:,:,3))];

    heightRatio = lh/max(bh,1);

    %% STORE

    bottom_feats(i,:) = [ ...
        lbpLoE, ...
        lbpLo(:)', ...
        edgeLo, ...
        colorLo, ...
        heightRatio];

    %% ============================================================
    % FEATURE 4: COLOR
    % ============================================================

    torsoY1 = max(1,round(uh*0.42));

    torsoY2 = uh;

    torsoX1 = max(1,round(uw*0.15));

    torsoX2 = min(uw,round(uw*0.85));

    if torsoX2 <= torsoX1

        torsoX1 = 1;
        torsoX2 = uw;

    end

    torso = upper( ...
        torsoY1:torsoY2, ...
        torsoX1:torsoX2, :);

    %% FIXED SIZE

    torso = imresize( ...
        torso, ...
        [256 128]);

    torsoLab = rgb2lab(torso);

    %% HISTOGRAMS

    tL = histcounts( ...
        torsoLab(:,:,1), ...
        8, ...
        'Normalization','probability');

    tA = histcounts( ...
        torsoLab(:,:,2), ...
        8, ...
        'Normalization','probability');

    tB = histcounts( ...
        torsoLab(:,:,3), ...
        8, ...
        'Normalization','probability');

    color_feats(i,:) = [tL tA tB];

    %% ============================================================
    % FEATURE 5: FOOTWEAR
    % ============================================================

    frStart = max(1,round(lh*0.70));

    footR = lower(frStart:lh,:,:);

    %% FIXED SIZE

    footR = imresize( ...
        footR, ...
        [FOOT_H FOOT_W]);

    fg = rgb2gray(footR);

    %% EDGE

    fe = edge( ...
        fg, ...
        'canny', ...
        [0.04 0.12]);

    feD = sum(fe(:))/numel(fe);

    %% SKIN

    fh = rgb2hsv(footR);

    fs = ...
        fh(:,:,1)>0.01 & ...
        fh(:,:,1)<0.15 & ...
        fh(:,:,2)>0.20 & ...
        fh(:,:,2)<0.65 & ...
        fh(:,:,3)>0.25;

    fsPct = sum(fs(:))/numel(fs)*100;

    %% LBP

    lbpFt = extractLBPFeatures( ...
        fg, ...
        'CellSize',[8 8], ...
        'Radius',1, ...
        'NumNeighbors',8, ...
        'Upright',true);

    shoe_feats(i,:) = [ ...
        feD, ...
        fsPct, ...
        lbpFt(:)'];

    %% ============================================================
    % FEATURE 6: HEADWEAR
    % ============================================================

    hrTop = max(1,by1-round(bh*0.12));

    hrBottom = by1;

    if hrBottom < hrTop

        hrBottom = hrTop;

    end

    headR = imgProc( ...
        hrTop:hrBottom, ...
        bx1:bx2, :);

    %% FIXED SIZE

    headR = imresize( ...
        headR, ...
        [HEAD_H HEAD_W]);

    headGray = rgb2gray(headR);

    %% EDGE

    headEdges = edge( ...
        headGray, ...
        'canny', ...
        [0.05 0.12]);

    headED = ...
        sum(headEdges(:))/numel(headEdges);

    %% LBP

    lbpHead = extractLBPFeatures( ...
        headGray, ...
        'CellSize',[8 8], ...
        'Radius',1, ...
        'NumNeighbors',8, ...
        'Upright',true);

    cap_feats(i,:) = [ ...
        headED, ...
        lbpHead(:)'];

end

%% ================================================================
% STEP 5: FEATURE SIZE CHECK
% ================================================================

fprintf('\nFeatures extracted successfully.\n\n');

fprintf('Feature dimensions:\n');

fprintf('  Collar : %d\n',size(collar_feats,2));

fprintf('  Sleeve : %d\n',size(sleeve_feats,2));

fprintf('  Bottom : %d\n',size(bottom_feats,2));

fprintf('  Color  : %d\n',size(color_feats,2));

fprintf('  Shoe   : %d\n',size(shoe_feats,2));

fprintf('  Cap    : %d\n\n',size(cap_feats,2));

%% ================================================================
% STEP 6: TRAIN CLASSIFIERS
% ================================================================

fprintf('Training classifiers...\n\n');

%% COLLAR

fprintf('Collar classifier... ');

if length(unique(collar_y)) > 1

    collarModel = fitcsvm( ...
        collar_feats, ...
        collar_y, ...
        'KernelFunction','rbf', ...
        'Standardize',true);

    collar_pred = predict( ...
        collarModel, ...
        collar_feats);

    acc = mean(collar_pred == collar_y)*100;

    fprintf('Accuracy: %.1f%%\n',acc);

else

    collarModel = [];

    fprintf('SKIPPED - only one class\n');

end

%% SLEEVE

fprintf('Sleeve classifier... ');

if length(unique(sleeve_y)) > 1

    sleeveModel = fitcecoc( ...
        sleeve_feats, ...
        sleeve_y);

    sleeve_pred = predict( ...
        sleeveModel, ...
        sleeve_feats);

    acc = mean(sleeve_pred == sleeve_y)*100;

    fprintf('Accuracy: %.1f%%\n',acc);

else

    sleeveModel = [];

    fprintf('SKIPPED - only one class\n');

end

%% BOTTOM

fprintf('Bottom classifier... ');

if length(unique(bottom_y)) > 1

    bottomModel = fitcensemble( ...
        bottom_feats, ...
        bottom_y, ...
        'Method','Bag');

    bottom_pred = predict( ...
        bottomModel, ...
        bottom_feats);

    acc = mean(bottom_pred == bottom_y)*100;

    fprintf('Accuracy: %.1f%%\n',acc);

else

    bottomModel = [];

    fprintf('SKIPPED - only one class\n');

end

%% COLOR

fprintf('Color classifier... ');

if length(unique(color_y)) > 1

    colorModel = fitcsvm( ...
        color_feats, ...
        color_y, ...
        'KernelFunction','rbf', ...
        'Standardize',true);

    color_pred = predict( ...
        colorModel, ...
        color_feats);

    acc = mean(color_pred == color_y)*100;

    fprintf('Accuracy: %.1f%%\n',acc);

else

    colorModel = [];

    fprintf('SKIPPED - only one class\n');

end

%% FOOTWEAR

fprintf('Footwear classifier... ');

if length(unique(shoe_y)) > 1

    shoeModel = fitcsvm( ...
        shoe_feats, ...
        shoe_y, ...
        'KernelFunction','rbf', ...
        'Standardize',true);

    shoe_pred = predict( ...
        shoeModel, ...
        shoe_feats);

    acc = mean(shoe_pred == shoe_y)*100;

    fprintf('Accuracy: %.1f%%\n',acc);

else

    shoeModel = [];

    fprintf('SKIPPED - only one class\n');

end

%% HEADWEAR

fprintf('Headwear classifier... ');

if length(unique(cap_y)) > 1

    capModel = fitcsvm( ...
        cap_feats, ...
        cap_y, ...
        'KernelFunction','rbf', ...
        'Standardize',true);

    cap_pred = predict( ...
        capModel, ...
        cap_feats);

    acc = mean(cap_pred == cap_y)*100;

    fprintf('Accuracy: %.1f%%\n',acc);

else

    capModel = [];

    fprintf('SKIPPED - only one class\n');

end

%% ================================================================
% STEP 7: SAVE MODELS
% ================================================================

fprintf('\nSaving models...\n');

save( ...
    'dress_code_models.mat', ...
    'collarModel', ...
    'sleeveModel', ...
    'bottomModel', ...
    'colorModel', ...
    'shoeModel', ...
    'capModel');

fprintf('\n');
fprintf('====================================================\n');
fprintf('       TRAINING COMPLETED SUCCESSFULLY\n');
fprintf('====================================================\n');
fprintf('\n');

fprintf('Models saved to:\n');
fprintf('dress_code_models.mat\n\n');

fprintf('You can now run:\n');
fprintf('dress_code_ml_predict.m\n\n');


%% ================================================================
% STEP 8: CONFUSION MATRICES FOR ALL CLASSIFIERS
% ================================================================

fprintf('Generating confusion matrices...\n');

figure( ...
    'Name','Classifier Confusion Matrices', ...
    'Position',[80 60 1350 760], ...
    'Color','w');

t = tiledlayout(2,3, ...
    'TileSpacing','compact', ...
    'Padding','compact');

title(t,'Dress Code Classifier Confusion Matrices', ...
    'FontSize',15, ...
    'FontWeight','bold');

%% 1. COLLAR
nexttile;

C = confusionmat(collar_y, collar_pred, ...
    'Order',[0 1]);

imagesc(C);
axis square;

title(sprintf('Collar - %.1f%%', ...
    mean(collar_pred == collar_y)*100));

xlabel('Predicted');
ylabel('Actual');

xticks(1:2);
yticks(1:2);

xticklabels({'No','Yes'});
yticklabels({'No','Yes'});

writeMatrixValues(C);

%% 2. SLEEVE
nexttile;

C = confusionmat(sleeve_y, sleeve_pred, ...
    'Order',[1 2 3]);

imagesc(C);
axis square;

title(sprintf('Sleeve - %.1f%%', ...
    mean(sleeve_pred == sleeve_y)*100));

xlabel('Predicted');
ylabel('Actual');

xticks(1:3);
yticks(1:3);

xticklabels({'Long','Short','None'});
yticklabels({'Long','Short','None'});

writeMatrixValues(C);

%% 3. BOTTOM
nexttile;

C = confusionmat(bottom_y, bottom_pred, ...
    'Order',[1 2 3 4 5]);

imagesc(C);
axis square;

title(sprintf('Bottom - %.1f%%', ...
    mean(bottom_pred == bottom_y)*100));

xlabel('Predicted');
ylabel('Actual');

xticks(1:5);
yticks(1:5);

xticklabels({'Formal','Khaki','Jeans','Joggers','Shorts'});
yticklabels({'Formal','Khaki','Jeans','Joggers','Shorts'});

xtickangle(35);

writeMatrixValues(C);

%% 4. COLOR
nexttile;

C = confusionmat(color_y, color_pred, ...
    'Order',[0 1]);

imagesc(C);
axis square;

title(sprintf('Color - %.1f%%', ...
    mean(color_pred == color_y)*100));

xlabel('Predicted');
ylabel('Actual');

xticks(1:2);
yticks(1:2);

xticklabels({'Casual','Professional'});
yticklabels({'Casual','Professional'});

writeMatrixValues(C);

%% 5. FOOTWEAR
nexttile;

C = confusionmat(shoe_y, shoe_pred, ...
    'Order',[0 1]);

imagesc(C);
axis square;

title(sprintf('Footwear - %.1f%%', ...
    mean(shoe_pred == shoe_y)*100));

xlabel('Predicted');
ylabel('Actual');

xticks(1:2);
yticks(1:2);

xticklabels({'Open','Closed'});
yticklabels({'Open','Closed'});

writeMatrixValues(C);

%% 6. HEADWEAR
nexttile;

C = confusionmat(cap_y, cap_pred, ...
    'Order',[0 1]);

imagesc(C);
axis square;

title(sprintf('Headwear - %.1f%%', ...
    mean(cap_pred == cap_y)*100));

xlabel('Predicted');
ylabel('Actual');

xticks(1:2);
yticks(1:2);

xticklabels({'None','Cap'});
yticklabels({'None','Cap'});

writeMatrixValues(C);

fprintf('Confusion matrices generated successfully.\n');

%% ================================================================
% LOCAL HELPER FUNCTION
% ================================================================

function writeMatrixValues(C)

    maxValue = max(C(:));

    if maxValue == 0
        maxValue = 1;
    end

    for row = 1:size(C,1)

        for col = 1:size(C,2)

            value = C(row,col);

            if value > maxValue/2
                textColor = 'w';
            else
                textColor = 'k';
            end

            text( ...
                col, ...
                row, ...
                num2str(value), ...
                'HorizontalAlignment','center', ...
                'VerticalAlignment','middle', ...
                'FontWeight','bold', ...
                'FontSize',11, ...
                'Color',textColor);

        end

    end

end
