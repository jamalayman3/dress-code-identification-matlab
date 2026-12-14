%% DRESS_CODE_SYSTEM.M
% University Professional Attire Identification
% CT103-3-M-IPCV Assignment Part 2

clear; close all; clc;
fprintf('=== APU DRESS CODE IDENTIFICATION SYSTEM ===\n\n');

%% STEP 1: LOAD IMAGE
try
    [f, p] = uigetfile({'*.jpg;*.png;*.bmp;*.jpeg'}, 'Select person image');
    if isequal(f,0), img = generate_test_person(); else, img = imread(fullfile(p,f)); end
catch
    img = generate_test_person();
end
if max(size(img,1), size(img,2)) > 800, img = imresize(img, 800/max(size(img,1), size(img,2))); end
[h0, w0, ~] = size(img);
fprintf('Image: %d x %d\n', w0, h0);

%% STEP 2: PREPROCESSING
img_proc = zeros(size(img), 'uint8');
for c = 1:3
    img_proc(:,:,c) = imbilatfilt(adapthisteq(img(:,:,c), ...
        'NumTiles',[8 8], 'ClipLimit',0.01), 0.05, 2);
end
figure('Name','1. Preprocessing'); subplot(1,2,1); imshow(img); title('Original');
subplot(1,2,2); imshow(img_proc); title('CLAHE + Bilateral Filter');

%% STEP 3: SKIN DETECTION
img_hsv = rgb2hsv(img_proc);
skin = (img_hsv(:,:,1)>0.01 & img_hsv(:,:,1)<0.15) & ...
       (img_hsv(:,:,2)>0.15 & img_hsv(:,:,2)<0.85) & ...
       (img_hsv(:,:,3)>0.25 & img_hsv(:,:,3)<0.95);
skin = bwareaopen(skin, 800); skin = imclose(skin, strel('disk', 5));
figure('Name','2. Skin Detection'); subplot(1,2,1); imshow(img_proc); title('Preprocessed');
subplot(1,2,2); imshow(skin); title(sprintf('Skin Mask (%.1f%%)', sum(skin(:))/numel(skin)*100));

%% STEP 4: BODY SEGMENTATION
gray = rgb2gray(img_proc);
ef = edge(gray,'canny',[0.04 0.12]);
ec=sum(ef,1); er=sum(ef,2);
ac=find(ec>max(ec)*0.08); ar=find(er>max(er)*0.08);
if ~isempty(ac)&&~isempty(ar), bx1=ac(1);bx2=ac(end);by1=ar(1);by2=ar(end);
else, bx1=round(w0*0.2);bx2=round(w0*0.8);by1=round(h0*0.05);by2=round(h0*0.95); end
bw=bx2-bx1; bh=by2-by1; mid_y=by1+round(bh*0.55);
upper=img_proc(by1:mid_y,bx1:bx2,:); lower=img_proc(mid_y:by2,bx1:bx2,:);
uh=size(upper,1); uw=size(upper,2); lh=size(lower,1); lw=size(lower,2);

figure('Name','3. Body Segmentation'); subplot(1,3,1); imshow(img_proc); hold on;
rectangle('Position',[bx1 by1 bw bh],'EdgeColor','g','LineWidth',2);
line([1 w0],[mid_y mid_y],'Color','r','LineStyle','--'); title('Body Region'); hold off;
subplot(1,3,2); imshow(upper); title('Upper Body (55%)');
subplot(1,3,3); imshow(lower); title('Lower Body (45%)');

%% STEP 5: COLLAR DETECTION (18-38% = neck/chest, skips face)
crTop=round(uh*0.22); crBot=round(uh*0.42);
cr = upper(crTop:crBot,:,:);
cr_gray = adapthisteq(rgb2gray(cr),'NumTiles',[4 4],'ClipLimit',0.02);
cr_edges = edge(cr_gray,'canny',[0.06 0.18]);
[H,T,R]=hough(cr_edges);
peaks=houghpeaks(H,12,'Threshold',ceil(0.2*max(H(:))));
lines=houghlines(cr_edges,T,R,peaks,'FillGap',20,'MinLength',12);
v_lines=0; for k=1:length(lines), a=abs(lines(k).theta); if a>20&&a<70, v_lines=v_lines+1; end; end
cr_h_edges = edge(cr_gray,'sobel',0.03,'horizontal');
h_edges = sum(cr_h_edges(:));
cr_L = rgb2lab(cr); cr_L=cr_L(:,:,1);
c_step = abs(mean2(cr_L(1:max(3,round(size(cr_L,1)*0.3)),:)) - ...
              mean2(cr_L(end-max(3,round(size(cr_L,1)*0.3))+1:end,:)));
collar_score = min(10, (v_lines*2)+(h_edges>50)*2+(c_step>5)*2);
has_collar = (collar_score >= 4);

figure('Name','4. Collar Detection');
subplot(1,3,1); imshow(cr); title(sprintf('Collar region (rows %d-%d of upper)',crTop,crBot));
subplot(1,3,2); imshow(cr_edges); title(sprintf('Canny (V-lines:%d)',v_lines));
subplot(1,3,3); imshow(cr); hold on; title('Hough Lines');
for k=1:length(lines), xy=[lines(k).point1;lines(k).point2]; plot(xy(:,1),xy(:,2),'g','LineWidth',2); end; hold off;

%% STEP 6: SLEEVE ANALYSIS (narrow strips at body edges)
at=round(uh*0.25);ab=round(uh*0.75);
armStart=round(uw*0.03); armEnd=round(uw*0.25);
leftCols=armStart:armEnd;
rightCols=(uw-armEnd+1):(uw-armStart+1);
la=upper(at:ab, leftCols, :);
ra=upper(at:ab, rightCols, :);
lhs=rgb2hsv(la); rhs=rgb2hsv(ra);
ls=(lhs(:,:,1)>0.01&lhs(:,:,1)<0.15)&(lhs(:,:,2)>0.15&lhs(:,:,2)<0.85)&(lhs(:,:,3)>0.25);
rs=(rhs(:,:,1)>0.01&rhs(:,:,1)<0.15)&(rhs(:,:,2)>0.15&rhs(:,:,2)<0.85)&(rhs(:,:,3)>0.25);
arm_skin=(sum(ls(:))/max(numel(ls),1)+sum(rs(:))/max(numel(rs),1))/2*100;
if arm_skin<10, sleeve='Long Sleeve'; sleeve_level='full';
elseif arm_skin<30, sleeve='Short Sleeve'; sleeve_level='short';
else, sleeve='Sleeveless/Tank Top'; sleeve_level='none';
end
tank_top=(arm_skin>=30);

figure('Name','5. Sleeve Analysis');
subplot(1,3,1); imshow(la); title(sprintf('Left arm strip (%.1f%% skin)',sum(ls(:))/max(numel(ls),1)*100));
subplot(1,3,2); imshow(ra); title(sprintf('Right arm strip (%.1f%% skin)',sum(rs(:))/max(numel(rs),1)*100));
subplot(1,3,3); imshow(img_proc); hold on;
r1 = rectangle('Position',[bx1, by1+at, armW, ab-at]); set(r1,'EdgeColor','r','LineWidth',2);
r2 = rectangle('Position',[bx2-armW, by1+at, armW, ab-at]); set(r2,'EdgeColor','r','LineWidth',2);
title(sprintf('Arm regions: %s (%.0f%% skin)',sleeve,arm_skin)); hold off;

%% STEP 7: COLOR ANALYSIS
torso=upper(round(uh*0.30):end,round(uw*0.18):round(uw*0.82),:);
lab_t=rgb2lab(torso); t_ok=is_pro_color(mean2(lab_t(:,:,1)),mean2(lab_t(:,:,2)),mean2(lab_t(:,:,3)));
lab_l=rgb2lab(lower); l_ok=is_pro_color(mean2(lab_l(:,:,1)),mean2(lab_l(:,:,2)),mean2(lab_l(:,:,3)));
figure('Name','6. Color Analysis'); subplot(1,2,1); imshow(torso); title('Torso (Color Analysis)');
subplot(1,2,2); imshow(lower); title('Lower Body (Color Analysis)');

%% STEP 8: LOWER BODY ANALYSIS
lg=adapthisteq(rgb2gray(lower),'NumTiles',[8 8],'ClipLimit',0.01);
lbp=extractLBPFeatures(lg,'CellSize',[32 32],'Radius',1,'NumNeighbors',8,'Upright',true);
lbp_e=std(lbp);
le=edge(lg,'canny',[0.05 0.12]); le_d=sum(le(:))/numel(le);
lowerLegsStart = mid_y+round(lh*0.60);
            lowerSkin = skin(lowerLegsStart:by2, bx1:bx2);
lowerSkinRatio=sum(lowerSkin(:))/max(numel(lowerSkin),1);
isShorts = (lh < bh*0.38) || (lowerSkinRatio > 0.15);
if is_shorts, btype='Shorts'; bscore=0;
elseif lbp_e<0.12, btype='Formal Trousers'; bscore=3;
elseif lbp_e<0.20, btype='Khakis/Chinos'; bscore=2;
elseif lbp_e<0.30, btype='Dark Jeans (borderline)'; bscore=1;
else, btype='Joggers/Casual'; bscore=0;
end

figure('Name','7. Lower Body Analysis');
subplot(2,2,1); imshow(lower); title('Lower Body');
subplot(2,2,2); imshow(lg); title('Enhanced (CLAHE)');
subplot(2,2,3); imshow(le); title(sprintf('Edges (%.3f)',le_d));
subplot(2,2,4); bar(lbp(1:min(30,end))); title(sprintf('LBP (energy=%.4f)',lbp_e));

%% STEP 9: FOOTWEAR
fr_y=round(lh*0.70):lh; foot_r=lower(fr_y,:,:);
fg=rgb2gray(foot_r);
fe=edge(fg,'canny',[0.04 0.12]); fe_d=sum(fe(:))/max(numel(fe),1);
fh=rgb2hsv(foot_r);
fs=(fh(:,:,1)>0.01&fh(:,:,1)<0.15)&(fh(:,:,2)>0.15&fh(:,:,2)<0.85)&(fh(:,:,3)>0.25);
fs_pct=sum(fs(:))/max(numel(fs),1)*100;
flipflop=(fs_pct>35&&fe_d<0.01);
shoes_closed=(fe_d>0.015&&fs_pct<25);

figure('Name','8. Footwear Analysis');
subplot(1,2,1); imshow(foot_r); title('Foot Region');
subplot(1,2,2); imshow(fe); title(sprintf('Edges (%.4f) Skin:%.1f%%',fe_d,fs_pct));

%% STEP 10: HEAD ACCESSORY
hr_top=max(1,by1-round(bh*0.12));
head_r=img_proc(hr_top:by1,bx1:bx2,:);
hh=rgb2hsv(head_r); hue_var=std2(hh(:,:,1));
headEdges=edge(rgb2gray(head_r),'canny',[0.05 0.12]); headEdgeDensity=sum(headEdges(:))/max(numel(headEdges),1); has_cap=(headEdgeDensity<0.015&&size(head_r,1)>20);

%% ========================================================================
%% STEP 11: DECISION - TIERED RULES
%% ========================================================================
% HARD VIOLATIONS = instant inappropriate
% SOFT CHECKS = contribute to compliance score, can still pass with warnings

hard_violations = {};
soft_warnings = {};
score = 0; max_score = 100;

% --- HARD VIOLATIONS (instant fail) ---
% Rule H1: Shorts
if is_shorts
    hard_violations{end+1} = 'SHORTS - not professional attire (HARD FAIL)';
end

% Rule H2: Tank top / sleeveless (no sleeves at all)
if tank_top
    hard_violations{end+1} = 'TANK TOP / SLEEVELESS - not permitted (HARD FAIL)';
end

% Rule H3: Flip-flops / open sandals
if flipflop
    hard_violations{end+1} = 'FLIP-FLOPS / OPEN SANDALS detected (HARD FAIL)';
end

% Rule H4: Cap/hat
if has_cap
    hard_violations{end+1} = 'CAP / HAT detected - not permitted (HARD FAIL)';
end

% --- SOFT CHECKS (affect score but not instant fail) ---
% Soft S1: Collar (max 30 points)
if has_collar
    score = score + 30;
elseif collar_score >= 3
    score = score + 15;
    soft_warnings{end+1} = 'Collar detection uncertain - verify manually';
else
    soft_warnings{end+1} = 'No collared shirt detected';
end

% Soft S2: Sleeves on collared shirt (max 20 points)
% Short sleeves + collared shirt = perfectly fine per dress code
if ~tank_top
    if strcmp(sleeve_level,'full')
        score = score + 20;
    elseif strcmp(sleeve_level,'short')
        score = score + 20;  % Short sleeve on collared shirt = OK
    end
else
    score = score + 0;  % Already caught by hard violation H2
end

% Soft S3: Bottom wear formality (max 25 points)
if bscore == 3, score = score + 25;
elseif bscore == 2, score = score + 22;
elseif bscore == 1, score = score + 12; soft_warnings{end+1}='Bottom wear may be too casual (jeans)';
elseif ~is_shorts, score = score + 5; soft_warnings{end+1}='Casual bottom wear (joggers/cargo)';
end

% Soft S4: Footwear (max 15 points)
if shoes_closed, score = score + 15;
elseif ~flipflop, score = score + 8; soft_warnings{end+1}='Footwear unclear from image';
end

% Soft S5: Professional colors (max 10 points)
if t_ok&&l_ok, score = score + 10;
else, score = score + 4; soft_warnings{end+1}='Colors appear casual';
end

% --- FINAL VERDICT ---
hard_fail = ~isempty(hard_violations);
compliance = min(100, score);

if hard_fail
    verdict = 'INAPPROPRIATE';
elseif compliance >= 60
    verdict = 'APPROPRIATE';
else
    verdict = 'INAPPROPRIATE';
end

%% ========================================================================
%% STEP 12: RESULTS DISPLAY
%% ========================================================================
fprintf('\n========================================\n');
fprintf('  DRESS CODE RESULT: %s\n', verdict);
fprintf('  Compliance Score: %d/100\n', compliance);
fprintf('========================================\n');

if ~isempty(hard_violations)
    fprintf('\nHARD VIOLATIONS:\n');
    for i=1:length(hard_violations), fprintf('  [FAIL] %s\n',hard_violations{i}); end
end
if ~isempty(soft_warnings)
    fprintf('\nWarnings:\n');
    for i=1:length(soft_warnings), fprintf('  [WARN] %s\n',soft_warnings{i}); end
end
if isempty(hard_violations)&&isempty(soft_warnings)
    fprintf('\nAll checks passed. Attire complies with APU dress code.\n');
end

fprintf('\nAnalysis:\n');
fprintf('  Collar: %s (score %d/10)\n',ternary(has_collar,'Detected','Not detected'),collar_score);
fprintf('  Sleeves: %s (%.1f%% skin)\n',sleeve,arm_skin);
fprintf('  Bottom: %s (LBP energy: %.4f)\n',btype,lbp_e);
fprintf('  Shoes: %s | Cap: %s\n',ternary(shoes_closed,'Closed','Check'),ternary(has_cap,'Yes','No'));

%% FIGURE 9: FINAL RESULT PANEL
fig = figure('Name','9. Dress Code Result','NumberTitle','off',...
    'Position',[50 50 1100 650],'Color','w');

% Left panel: image with body overlay
subplot(1,2,1); imshow(img); hold on;
rectangle('Position',[bx1 by1 bw bh],'EdgeColor',[0 0.4 0.8],'LineWidth',2.5);
plot([bx1 bx2],[mid_y mid_y],'--','Color',[0 0.4 0.8],'LineWidth',1.5);
text(bx1,by1-8,'BODY REGION','Color',[0 0.4 0.8],'FontSize',9,'FontWeight','bold');
title('Input Image','FontSize',13,'FontWeight','bold'); hold off;

% Right panel: results card
subplot(1,2,2); axis off; hold on;

% Verdict banner
if strcmp(verdict,'APPROPRIATE')
    text(0.05,0.94,'APPROPRIATE','FontSize',24,'FontWeight','bold','Color',[0 0.45 0]);
else
    text(0.05,0.94,'INAPPROPRIATE','FontSize',24,'FontWeight','bold','Color',[0.8 0 0]);
end
text(0.05,0.87,sprintf('Compliance: %d/100',compliance),'FontSize',12,'Color',[0.3 0.3 0.3]);

% Hard violations
y=0.80;
if ~isempty(hard_violations)
    text(0.05,y,'HARD VIOLATIONS:','FontSize',12,'FontWeight','bold','Color',[0.8 0 0]);
    y=y-0.05;
    for i=1:length(hard_violations)
        text(0.08,y,['[X] ' hard_violations{i}],'FontSize',10,'Color',[0.8 0 0]);
        y=y-0.04;
    end
end

% Soft checks
y=y-0.02;
text(0.05,y,'CHECKS:','FontSize',12,'FontWeight','bold','Color',[0.2 0.2 0.2]);
y=y-0.05;
checks = {
    sprintf('Collared Shirt (score %d/10)',collar_score), has_collar||collar_score>=3;
    sprintf('Sleeves Appropriate (%s)',sleeve), ~tank_top;
    sprintf('Bottom Wear (%s)',btype), bscore>=1;
    sprintf('Closed Shoes'), shoes_closed;
    sprintf('No Cap/Hat'), ~has_cap;
    sprintf('Professional Colors (top:%s bot:%s)',ternary(t_ok,'yes','no'),ternary(l_ok,'yes','no')), t_ok||l_ok;
};
for i=1:size(checks,1)
    if checks{i,2}
        text(0.05,y,'[PASS]','FontSize',10,'Color',[0 0.5 0],'FontWeight','bold');
    else
        text(0.05,y,'[CHECK]','FontSize',10,'Color',[0.8 0.5 0],'FontWeight','bold');
    end
    text(0.22,y,checks{i,1},'FontSize',10,'Color',[0.2 0.2 0.2]);
    y=y-0.05;
end

% Warnings
if ~isempty(soft_warnings)
    y=y-0.02;
    for i=1:length(soft_warnings)
        text(0.08,y,['[!] ' soft_warnings{i}],'FontSize',9,'Color',[0.6 0.5 0]);
        y=y-0.03;
    end
end

hold off;
fprintf('\nDone.\n');

%% HELPER FUNCTIONS

function out = ternary(c,t,f)
    if c, out=t; else, out=f; end
end

function ok = is_pro_color(L,A,B)
    if L>82&&abs(A)<8&&abs(B)<12, ok=true;        % White/Light
    elseif L<28, ok=true;                           % Black/Dark
    elseif abs(A)<8&&abs(B)<8, ok=true;            % Grey
    elseif B<-8&&abs(A)<18, ok=true;               % Blue
    elseif A>3&&B>8&&L>35&&L<82, ok=true;         % Khaki/Beige
    elseif A>12, ok=false;                          % Red/Pink
    elseif B>18, ok=false;                          % Yellow/Orange
    elseif A<-12&&abs(B)<20, ok=false;             % Green
    else, ok=true;
    end
end

function img = generate_test_person()
    [X,Y]=meshgrid(1:400,1:600);
    R=uint8(ones(600,400)*200);G=uint8(ones(600,400)*195);B=uint8(ones(600,400)*185);
    body=(X>120&X<280&Y>100&Y<550);
    shirt=body&(Y<320);R(shirt)=240;G(shirt)=238;B(shirt)=230;
    pants=body&(Y>=320);R(pants)=40;G(pants)=40;B(pants)=50;
    v1=(X>155&X<195&Y>100&Y<145&(X-155)/40>(Y-100)/45);
    v2=(X>205&X<245&Y>100&Y<145&(245-X)/40>(Y-100)/45);
    R(v1|v2)=210;G(v1|v2)=165;B(v1|v2)=130;
    face=((X-200).^2/35^2+(Y-90).^2/45^2)<1;
    R(face)=210;G(face)=165;B(face)=130;
    la=(X>90&X<125&Y>180&Y<450);ra=(X>275&X<310&Y>180&Y<450);
    R(la|ra)=210;G(la|ra)=165;B(la|ra)=130;
    shoes=body&(Y>=530);R(shoes)=30;G(shoes)=30;B(shoes)=30;
    R=imnoise(R,'gaussian',0,0.00005);G=imnoise(G,'gaussian',0,0.00005);B=imnoise(B,'gaussian',0,0.00005);
    img=cat(3,R,G,B);
end
