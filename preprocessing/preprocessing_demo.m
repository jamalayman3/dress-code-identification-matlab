clear; close all; clc;

% technique: load image
try
    [f, p] = uigetfile({'*.jpg;*.png;*.bmp;*.jpeg'}, 'Select a facial image');
    if isequal(f,0), img = imread('cameraman.tif'); else, img = imread(fullfile(p,f)); end
catch
    img = imread('cameraman.tif');
end

% technique: grayscale conversion
if size(img,3)==3, gray = rgb2gray(img); else, gray = img; end
figure; imshow(gray); title('1. Grayscale');

% technique: face detection (Viola-Jones)
detector = vision.CascadeObjectDetector();
detector.MinSize = [50 50];
bboxes = step(detector, gray);
if isempty(bboxes), bboxes = [1 1 size(gray,2)-1 size(gray,1)-1]; end
detected = insertObjectAnnotation(img, 'rectangle', bboxes, 'Face');
figure; imshow(detected); title('2. Face Detection');

% technique: face cropping with margin
[~,idx] = max(bboxes(:,3).*bboxes(:,4));
pad_x = round(bboxes(idx,3)*0.15); pad_y = round(bboxes(idx,4)*0.15);
x1 = max(1,bboxes(idx,1)-pad_x); y1 = max(1,bboxes(idx,2)-pad_y);
x2 = min(size(gray,2),bboxes(idx,1)+bboxes(idx,3)+pad_x);
y2 = min(size(gray,1),bboxes(idx,2)+bboxes(idx,4)+pad_y);
face_crop = imresize(gray(y1:y2, x1:x2), [128 128]);
figure; imshow(face_crop); title('3. Face Cropping (128x128)');

% technique: global histogram equalization
face_he = histeq(face_crop);
figure;
subplot(2,2,1); imshow(face_crop);  title('Before');
subplot(2,2,2); imshow(face_he);    title('After GHE');
subplot(2,2,3); imhist(face_crop);  title('Histogram Before');
subplot(2,2,4); imhist(face_he);    title('Histogram After');
sgtitle('4. Global Histogram Equalization');

% technique: CLAHE
face_clahe = adapthisteq(face_crop, 'NumTiles',[8 8], 'ClipLimit',0.01);
figure;
subplot(1,3,1); imshow(face_crop);  title('Original');
subplot(1,3,2); imshow(face_he);    title('Global HE');
subplot(1,3,3); imshow(face_clahe); title('CLAHE');
sgtitle('5. CLAHE vs Global HE');

% technique: gaussian filtering
noisy = imnoise(face_crop, 'gaussian', 0, 0.005);
h = fspecial('gaussian', [5 5], 1.0);
face_gauss = imfilter(noisy, h, 'replicate');
figure;
subplot(1,3,1); imshow(face_crop);   title('Original');
subplot(1,3,2); imshow(noisy);       title('+ Gaussian Noise');
subplot(1,3,3); imshow(face_gauss);  title('After Gaussian Filter');
sgtitle('6. Gaussian Filtering');

% technique: median filtering
noisy_sp = imnoise(face_crop, 'salt & pepper', 0.02);
face_med = medfilt2(noisy_sp, [3 3]);
figure;
subplot(1,3,1); imshow(face_crop);   title('Original');
subplot(1,3,2); imshow(noisy_sp);    title('+ S&P Noise');
subplot(1,3,3); imshow(face_med);    title('After Median Filter');
sgtitle('7. Median Filtering');

% technique: bilateral filtering
face_bilateral = imbilatfilt(noisy, 0.1, 2);
figure;
subplot(2,2,1); imshow(noisy);          title('Noisy Image');
subplot(2,2,2); imshow(face_gauss);     title('Gaussian Filter');
subplot(2,2,3); imshow(face_med);       title('Median Filter');
subplot(2,2,4); imshow(face_bilateral); title('Bilateral Filter');
sgtitle('8. Bilateral Filtering (Comparison)');

% technique: local contrast normalization (LCN)
local_window = fspecial('average', 9);
local_mean = imfilter(double(face_crop), local_window, 'replicate');
local_var = imfilter(double(face_crop).^2, local_window, 'replicate') - local_mean.^2;
local_std = sqrt(max(local_var, 0));
face_lcn = (double(face_crop) - local_mean) ./ (local_std + 1);
face_lcn_disp = (face_lcn - min(face_lcn(:))) / (max(face_lcn(:)) - min(face_lcn(:)));
figure;
subplot(1,2,1); imshow(face_crop);      title('Original');
subplot(1,2,2); imshow(face_lcn_disp);  title('LCN');
sgtitle('9. Local Contrast Normalization');

% technique: global contrast normalization (GCN)
face_mean = mean2(double(face_crop));
face_std = std2(double(face_crop));
face_gcn = (double(face_crop) - face_mean) / (face_std + 1);
face_gcn_disp = (face_gcn - min(face_gcn(:))) / (max(face_gcn(:)) - min(face_gcn(:)));
figure;
subplot(1,3,1); imshow(face_crop);      title('Original');
subplot(1,3,2); imshow(face_gcn_disp);  title('GCN');
subplot(1,3,3); imshow(face_lcn_disp);  title('LCN (better)');
sgtitle('10. GCN vs LCN');

% technique: LBP feature extraction
lbp = extractLBPFeatures(face_crop, 'CellSize',[16 16], 'Radius',1, 'NumNeighbors',8, 'Upright',true);
figure;
subplot(1,2,1); imshow(face_crop); title('Original Face');
subplot(1,2,2); bar(lbp(1:min(59,end))); title('LBP Histogram (first 59 bins)');
sgtitle('11. LBP Features');

% technique: edge detection
face_canny = edge(face_crop, 'canny', [0.1 0.3]);
face_sobel = edge(face_crop, 'sobel', 0.05);
figure;
subplot(1,3,1); imshow(face_crop);   title('Original');
subplot(1,3,2); imshow(face_sobel);  title('Sobel');
subplot(1,3,3); imshow(face_canny);  title('Canny');
sgtitle('12. Edge Detection');

% technique: data augmentation
rot15  = imrotate(face_crop,  15, 'bilinear', 'crop');
rot_15 = imrotate(face_crop, -15, 'bilinear', 'crop');
flip_h = fliplr(face_crop);
bright = imadjust(face_crop, [], [], 1.2);
dark   = imadjust(face_crop, [], [], 0.8);
scaled = imresize(face_crop, 1.1); scaled = scaled(1:128,1:128);
figure;
subplot(2,3,1); imshow(face_crop); title('Original');
subplot(2,3,2); imshow(rot15);     title('Rotate +15');
subplot(2,3,3); imshow(rot_15);    title('Rotate -15');
subplot(2,3,4); imshow(flip_h);    title('Flip Horizontal');
subplot(2,3,5); imshow(bright);    title('Brightness +20%');
subplot(2,3,6); imshow(dark);      title('Brightness -20%');
sgtitle('13. Data Augmentation');

% technique: gamma correction
face_gamma_08 = imadjust(face_crop, [], [], 0.8);
face_gamma_12 = imadjust(face_crop, [], [], 1.2);
figure;
subplot(1,3,1); imshow(face_crop);      title('Original');
subplot(1,3,2); imshow(face_gamma_08);  title('Gamma 0.8 (lighter)');
subplot(1,3,3); imshow(face_gamma_12);  title('Gamma 1.2 (darker)');
sgtitle('14. Gamma Correction');

% technique: full recommended pipeline
pipeline = adapthisteq(face_crop, 'NumTiles',[8 8], 'ClipLimit',0.01);
pipeline = imbilatfilt(pipeline, 0.1, 2);
lw = fspecial('average', 9);
lm = imfilter(double(pipeline), lw, 'replicate');
lv = imfilter(double(pipeline).^2, lw, 'replicate') - lm.^2;
ls = sqrt(max(lv, 0));
pipeline_lcn = (double(pipeline) - lm) ./ (ls + 1);
pipeline_final = uint8(255 * (pipeline_lcn - min(pipeline_lcn(:))) / (max(pipeline_lcn(:)) - min(pipeline_lcn(:))));
figure;
subplot(1,2,1); imshow(face_crop);       title('Original');
subplot(1,2,2); imshow(pipeline_final);  title('After Full Pipeline');
sgtitle('15. Full Pipeline: CLAHE → Bilateral → LCN');

disp('=== Preprocessing demo complete ===');
disp('Pipeline: Grayscale → Face Detection → Crop → CLAHE → Bilateral → LCN');
