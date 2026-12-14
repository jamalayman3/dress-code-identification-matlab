classdef APU_DressCode_App < matlab.apps.AppBase


    properties (Access = public)
        % --- Main Figure ---
        UIFigure            matlab.ui.Figure

        % --- Header ---
        HeaderPanel         matlab.ui.container.Panel
        TitleLabel          matlab.ui.control.Label
        SubtitleLabel       matlab.ui.control.Label

        % --- Left Column ---
        LeftPanel           matlab.ui.container.Panel
        ImageAxes           matlab.ui.control.UIAxes
        PlaceholderLabel    matlab.ui.control.Label

        % --- Right Column ---
        RightPanel          matlab.ui.container.Panel

        % Controls Panel (top-right)
        ControlsPanel       matlab.ui.container.Panel
        ControlsTitleLabel  matlab.ui.control.Label
        WebcamButton        matlab.ui.control.Button
        UploadButton        matlab.ui.control.Button
        AnalyzeButton       matlab.ui.control.Button
        ShowStepsButton     matlab.ui.control.Button
        StatusLabel         matlab.ui.control.Label

        % Results Panel (bottom-right)
        ResultsPanel        matlab.ui.container.Panel
        ResultsTitleLabel   matlab.ui.control.Label
        VerdictLabel        matlab.ui.control.Label
        ScoreTitleLabel     matlab.ui.control.Label
        ScoreLabel          matlab.ui.control.Label
        DividerLabel        matlab.ui.control.Label
        ChecklistTitleLabel matlab.ui.control.Label

        % Checklist rows  [icon label, rule label]
        Check1Icon          matlab.ui.control.Label
        Check1Label         matlab.ui.control.Label
        Check2Icon          matlab.ui.control.Label
        Check2Label         matlab.ui.control.Label
        Check3Icon          matlab.ui.control.Label
        Check3Label         matlab.ui.control.Label
        Check4Icon          matlab.ui.control.Label
        Check4Label         matlab.ui.control.Label
        Check5Icon          matlab.ui.control.Label
        Check5Label         matlab.ui.control.Label
        Check6Icon          matlab.ui.control.Label
        Check6Label         matlab.ui.control.Label

        WarningsTitleLabel  matlab.ui.control.Label
        WarningsArea        matlab.ui.control.TextArea
    end

    properties (Access = private)
        % --- App State ---
        LoadedImage         % Current RGB image matrix
        ImageLoaded  logical = false
        AnalysisDone logical = false

        % --- Color Palette ---
        C_BG        = [0.149 0.149 0.180]   % #26262E  – main bg
        C_PANEL     = [0.200 0.200 0.251]   % #333340  – panel bg
        C_HEADER    = [0.000 0.200 0.400]   % #003366  – navy header
        C_BTN_NAVY  = [0.059 0.196 0.388]   % #0F3263
        C_BTN_BLUE  = [0.196 0.400 0.600]   % #326699
        C_BTN_GREEN = [0.071 0.565 0.180]   % #12902E
        C_GREEN     = [0.149 0.651 0.290]   % #26A64A  – pass
        C_RED       = [0.851 0.204 0.169]   % #D9342B  – fail
        C_AMBER     = [0.902 0.541 0.039]   % #E68A0A  – warning
        C_GOLD      = [1.000 0.800 0.200]   % #FFCC33  – accent
        C_WHITE     = [1.000 1.000 1.000]
        C_LGRAY     = [0.780 0.780 0.800]
        C_DGRAY     = [0.400 0.400 0.440]

        % --- Webcam ---
        WebcamObj
        WebcamFigure
        WebcamAxes
        WebcamTimer
    end

    % =====================================================================
    %  STARTUP & LAYOUT
    % =====================================================================
    methods (Access = private)

        function createComponents(app)
            FW = 1280;  FH = 780;

            %% ---- Main Figure ----------------------------------------
            app.UIFigure = uifigure('Visible','off');
            app.UIFigure.Position   = [80 80 FW FH];
            app.UIFigure.Name       = 'APU Dress Code Identification System';
            app.UIFigure.Color      = app.C_BG;
            app.UIFigure.Resize     = 'off';

            %% ---- Header Bar -----------------------------------------
            HH = 72;
            app.HeaderPanel = uipanel(app.UIFigure);
            app.HeaderPanel.Position            = [0 FH-HH FW HH];
            app.HeaderPanel.BackgroundColor     = app.C_HEADER;
            app.HeaderPanel.BorderType          = 'none';

            app.TitleLabel = uilabel(app.HeaderPanel);
            app.TitleLabel.Text                 = '  ⬡  APU DRESS CODE IDENTIFICATION SYSTEM';
            app.TitleLabel.Position             = [0 30 FW 30];
            app.TitleLabel.FontSize             = 20;
            app.TitleLabel.FontWeight           = 'bold';
            app.TitleLabel.FontColor            = app.C_WHITE;
            app.TitleLabel.FontName             = 'Helvetica';
            app.TitleLabel.BackgroundColor      = app.C_HEADER;
            app.TitleLabel.HorizontalAlignment  = 'center';

            app.SubtitleLabel = uilabel(app.HeaderPanel);
            app.SubtitleLabel.Text              = 'CT046-3-M-IPCV  |  Image Processing & Computer Vision  |  Asia Pacific University';
            app.SubtitleLabel.Position          = [0 8 FW 22];
            app.SubtitleLabel.FontSize          = 11;
            app.SubtitleLabel.FontColor         = app.C_GOLD;
            app.SubtitleLabel.BackgroundColor   = app.C_HEADER;
            app.SubtitleLabel.HorizontalAlignment = 'center';

            %% ---- Body area ------------------------------------------
            BODY_Y  = 8;
            BODY_H  = FH - HH - 8;
            PAD     = 10;

            LW = round(FW * 0.60);   % Left 60 %
            RW = FW - LW - PAD*3;   % Right 40 %

            %% ---- Left Panel (image display) -------------------------
            app.LeftPanel = uipanel(app.UIFigure);
            app.LeftPanel.Position          = [PAD BODY_Y LW BODY_H];
            app.LeftPanel.BackgroundColor   = app.C_PANEL;
            app.LeftPanel.BorderType        = 'none';

            app.ImageAxes = uiaxes(app.LeftPanel);
            app.ImageAxes.Position          = [12 12 LW-24 BODY_H-24];
            app.ImageAxes.Color             = app.C_BG;
            app.ImageAxes.XColor            = 'none';
            app.ImageAxes.YColor            = 'none';
            app.ImageAxes.XTick             = [];
            app.ImageAxes.YTick             = [];
            app.ImageAxes.Box               = 'off';
            disableDefaultInteractivity(app.ImageAxes);
            axis(app.ImageAxes,'equal');

            % Placeholder overlay label
            app.PlaceholderLabel = uilabel(app.LeftPanel);
            app.PlaceholderLabel.Text               = sprintf('📷\n\nCAPTURE OR UPLOAD A PHOTO\n\nClick WEBCAM or UPLOAD PHOTO to begin');
            app.PlaceholderLabel.Position           = [0 0 LW BODY_H];
            app.PlaceholderLabel.FontSize           = 16;
            app.PlaceholderLabel.FontColor          = app.C_DGRAY;
            app.PlaceholderLabel.FontName           = 'Helvetica';
            app.PlaceholderLabel.HorizontalAlignment= 'center';
            app.PlaceholderLabel.VerticalAlignment  = 'center';
            app.PlaceholderLabel.BackgroundColor    = 'none';
            app.PlaceholderLabel.Visible            = 'on';

            %% ---- Right Panel (wrapper) ------------------------------
            RX = LW + PAD*2;
            app.RightPanel = uipanel(app.UIFigure);
            app.RightPanel.Position         = [RX BODY_Y RW BODY_H];
            app.RightPanel.BackgroundColor  = app.C_BG;
            app.RightPanel.BorderType       = 'none';

            %% ---- Controls Panel (top-right) -------------------------
            CP_H = 220;
            CP_Y = BODY_H - CP_H;

            app.ControlsPanel = uipanel(app.RightPanel);
            app.ControlsPanel.Position          = [0 CP_Y RW CP_H];
            app.ControlsPanel.BackgroundColor   = app.C_PANEL;
            app.ControlsPanel.BorderType        = 'none';

            app.ControlsTitleLabel = uilabel(app.ControlsPanel);
            app.ControlsTitleLabel.Text             = 'CONTROLS';
            app.ControlsTitleLabel.Position         = [14 CP_H-30 RW-14 22];
            app.ControlsTitleLabel.FontSize         = 11;
            app.ControlsTitleLabel.FontWeight       = 'bold';
            app.ControlsTitleLabel.FontColor        = app.C_GOLD;
            app.ControlsTitleLabel.FontName         = 'Helvetica';
            app.ControlsTitleLabel.BackgroundColor  = 'none';

            % Gold accent line under title
            lbl = uilabel(app.ControlsPanel);
            lbl.Text = repmat('─',1,80);
            lbl.Position = [14 CP_H-42 RW-14 14];
            lbl.FontSize = 8; lbl.FontColor = app.C_GOLD;
            lbl.BackgroundColor = 'none';

            BW = RW - 28;  BH = 36;
            BY_start = CP_H - 56;

            app.WebcamButton = uibutton(app.ControlsPanel,'push');
            app.WebcamButton.Text           = '  📹  WEBCAM';
            app.WebcamButton.Position       = [14 BY_start BW BH];
            app.applyButtonStyle(app.WebcamButton, app.C_BTN_NAVY, 14);
            app.WebcamButton.ButtonPushedFcn = @(~,~) app.onWebcam();

            app.UploadButton = uibutton(app.ControlsPanel,'push');
            app.UploadButton.Text           = '  📂  UPLOAD PHOTO';
            app.UploadButton.Position       = [14 BY_start-BH-8 BW BH];
            app.applyButtonStyle(app.UploadButton, app.C_BTN_BLUE, 14);
            app.UploadButton.ButtonPushedFcn = @(~,~) app.onUpload();

            app.AnalyzeButton = uibutton(app.ControlsPanel,'push');
            app.AnalyzeButton.Text          = '  ✔  ANALYZE ATTIRE';
            app.AnalyzeButton.Position      = [14 BY_start-BH*2-16 BW BH+6];
            app.applyButtonStyle(app.AnalyzeButton, app.C_BTN_GREEN, 15);
            app.AnalyzeButton.FontWeight    = 'bold';
            app.AnalyzeButton.Enable        = 'off';
            app.AnalyzeButton.ButtonPushedFcn = @(~,~) app.onAnalyze();

            app.ShowStepsButton = uibutton(app.ControlsPanel,'push');
            app.ShowStepsButton.Text        = '  🔬  SHOW PREPROCESSING STEPS';
            app.ShowStepsButton.Position    = [14 BY_start-BH*3-28 BW BH-2];
            app.applyButtonStyle(app.ShowStepsButton, app.C_BTN_NAVY, 12);
            app.ShowStepsButton.Enable      = 'off';
            app.ShowStepsButton.ButtonPushedFcn = @(~,~) app.onShowSteps();

            app.StatusLabel = uilabel(app.ControlsPanel);
            app.StatusLabel.Text            = '●  Idle — No image loaded';
            app.StatusLabel.Position        = [14 4 RW-14 20];
            app.StatusLabel.FontSize        = 11;
            app.StatusLabel.FontColor       = app.C_DGRAY;
            app.StatusLabel.FontName        = 'Helvetica';
            app.StatusLabel.BackgroundColor = 'none';

            %% ---- Results Panel (bottom-right) -----------------------
            RP_H = CP_Y - 8;

            app.ResultsPanel = uipanel(app.RightPanel);
            app.ResultsPanel.Position           = [0 0 RW RP_H];
            app.ResultsPanel.BackgroundColor    = app.C_PANEL;
            app.ResultsPanel.BorderType         = 'none';

            app.ResultsTitleLabel = uilabel(app.ResultsPanel);
            app.ResultsTitleLabel.Text              = 'ANALYSIS RESULTS';
            app.ResultsTitleLabel.Position          = [14 RP_H-30 RW-14 22];
            app.ResultsTitleLabel.FontSize          = 11;
            app.ResultsTitleLabel.FontWeight        = 'bold';
            app.ResultsTitleLabel.FontColor         = app.C_GOLD;
            app.ResultsTitleLabel.FontName          = 'Helvetica';
            app.ResultsTitleLabel.BackgroundColor   = 'none';

            lbl2 = uilabel(app.ResultsPanel);
            lbl2.Text = repmat('─',1,80);
            lbl2.Position = [14 RP_H-42 RW-14 14];
            lbl2.FontSize = 8; lbl2.FontColor = app.C_GOLD;
            lbl2.BackgroundColor = 'none';

            %-- Verdict --
            app.VerdictLabel = uilabel(app.ResultsPanel);
            app.VerdictLabel.Text               = '– – –';
            app.VerdictLabel.Position           = [0 RP_H-96 RW 44];
            app.VerdictLabel.FontSize           = 28;
            app.VerdictLabel.FontWeight         = 'bold';
            app.VerdictLabel.FontName           = 'Helvetica';
            app.VerdictLabel.FontColor          = app.C_DGRAY;
            app.VerdictLabel.HorizontalAlignment= 'center';
            app.VerdictLabel.BackgroundColor    = 'none';

            %-- Score --
            app.ScoreTitleLabel = uilabel(app.ResultsPanel);
            app.ScoreTitleLabel.Text            = 'COMPLIANCE SCORE';
            app.ScoreTitleLabel.Position        = [0 RP_H-114 RW 16];
            app.ScoreTitleLabel.FontSize        = 9;
            app.ScoreTitleLabel.FontColor       = app.C_LGRAY;
            app.ScoreTitleLabel.FontName        = 'Helvetica';
            app.ScoreTitleLabel.HorizontalAlignment = 'center';
            app.ScoreTitleLabel.BackgroundColor = 'none';

            app.ScoreLabel = uilabel(app.ResultsPanel);
            app.ScoreLabel.Text                 = '— / 100';
            app.ScoreLabel.Position             = [0 RP_H-140 RW 26];
            app.ScoreLabel.FontSize             = 20;
            app.ScoreLabel.FontWeight           = 'bold';
            app.ScoreLabel.FontColor            = app.C_LGRAY;
            app.ScoreLabel.HorizontalAlignment  = 'center';
            app.ScoreLabel.BackgroundColor      = 'none';

            %-- Divider --
            app.DividerLabel = uilabel(app.ResultsPanel);
            app.DividerLabel.Text           = repmat('─',1,80);
            app.DividerLabel.Position       = [14 RP_H-152 RW-14 12];
            app.DividerLabel.FontSize       = 8;
            app.DividerLabel.FontColor      = app.C_DGRAY;
            app.DividerLabel.BackgroundColor= 'none';

            %-- Checklist heading --
            app.ChecklistTitleLabel = uilabel(app.ResultsPanel);
            app.ChecklistTitleLabel.Text            = 'DRESS CODE CHECKLIST';
            app.ChecklistTitleLabel.Position        = [14 RP_H-168 RW-14 16];
            app.ChecklistTitleLabel.FontSize        = 9;
            app.ChecklistTitleLabel.FontWeight      = 'bold';
            app.ChecklistTitleLabel.FontColor       = app.C_LGRAY;
            app.ChecklistTitleLabel.FontName        = 'Helvetica';
            app.ChecklistTitleLabel.BackgroundColor = 'none';

            %-- 6 Checklist rows --
            rules = {'Collared Shirt', 'Sleeves Appropriate', ...
                     'Bottom Wear', 'Footwear', ...
                     'Headwear', 'Professional Colors'};

            iconProps = {'Check1Icon','Check2Icon','Check3Icon', ...
                         'Check4Icon','Check5Icon','Check6Icon'};
            lblProps  = {'Check1Label','Check2Label','Check3Label', ...
                         'Check4Label','Check5Label','Check6Label'};

            ROW_H  = 26;
            ROW_Y0 = RP_H - 172;

            for k = 1:6
                ry = ROW_Y0 - k * ROW_H;

                % Alternating row tint
                if mod(k,2)==0
                    rowbg = app.C_PANEL + 0.03;
                else
                    rowbg = app.C_PANEL;
                end
                rowLbl = uilabel(app.ResultsPanel);
                rowLbl.Text = '';
                rowLbl.Position = [14 ry+1 RW-28 ROW_H-2];
                rowLbl.BackgroundColor = rowbg;

                % Status icon
                app.(iconProps{k}) = uilabel(app.ResultsPanel);
                app.(iconProps{k}).Text             = '○';
                app.(iconProps{k}).Position         = [18 ry+1 26 ROW_H-2];
                app.(iconProps{k}).FontSize         = 16;
                app.(iconProps{k}).FontWeight       = 'bold';
                app.(iconProps{k}).FontColor        = app.C_DGRAY;
                app.(iconProps{k}).BackgroundColor  = 'none';
                app.(iconProps{k}).HorizontalAlignment = 'center';

                % Rule name
                app.(lblProps{k}) = uilabel(app.ResultsPanel);
                app.(lblProps{k}).Text              = rules{k};
                app.(lblProps{k}).Position          = [46 ry+1 RW-60 ROW_H-2];
                app.(lblProps{k}).FontSize          = 12;
                app.(lblProps{k}).FontColor         = app.C_LGRAY;
                app.(lblProps{k}).FontName          = 'Helvetica';
                app.(lblProps{k}).BackgroundColor   = 'none';
                app.(lblProps{k}).VerticalAlignment = 'center';
            end

            %-- Warnings section --
            WY = ROW_Y0 - 6*ROW_H - 10;

            app.WarningsTitleLabel = uilabel(app.ResultsPanel);
            app.WarningsTitleLabel.Text             = 'WARNINGS';
            app.WarningsTitleLabel.Position         = [14 WY+30 RW-14 14];
            app.WarningsTitleLabel.FontSize         = 8;
            app.WarningsTitleLabel.FontWeight       = 'bold';
            app.WarningsTitleLabel.FontColor        = app.C_AMBER;
            app.WarningsTitleLabel.FontName         = 'Helvetica';
            app.WarningsTitleLabel.BackgroundColor  = 'none';

            app.WarningsArea = uitextarea(app.ResultsPanel);
            app.WarningsArea.Value                  = {'No analysis performed yet.'};
            app.WarningsArea.Position               = [14 4 RW-28 35];
            app.WarningsArea.FontSize               = 9;
            app.WarningsArea.FontColor              = app.C_AMBER;
            app.WarningsArea.FontName               = 'Helvetica';
            app.WarningsArea.BackgroundColor        = [0.12 0.12 0.15];
            app.WarningsArea.Editable               = 'off';
        end

        % Helper: Apply consistent button styling
        function applyButtonStyle(app, btn, bgColor, fontSize)
            btn.BackgroundColor     = bgColor;
            btn.FontColor           = app.C_WHITE;
            btn.FontSize            = fontSize;
            btn.FontName            = 'Helvetica';
        end
    end

    % =====================================================================
    %  CALLBACKS
    % =====================================================================
    methods (Access = private)

        % ---- UPLOAD PHOTO -----------------------------------------------
        function onUpload(app)
            [file, path] = uigetfile( ...
                {'*.jpg;*.jpeg;*.png;*.bmp','Image Files (*.jpg,*.png,*.bmp)'}, ...
                'Select Attire Photo');
            if isequal(file,0), return; end

            app.setStatus('Loading image...', app.C_LGRAY);
            drawnow;

            try
                img = imread(fullfile(path, file));
                app.displayImage(img);
                app.setStatus('✔  Image loaded — Ready to analyze', app.C_GREEN);
            catch ME
                app.setStatus(['✖  Error: ' ME.message], app.C_RED);
            end
        end

        % ---- WEBCAM -----------------------------------------------------
        function onWebcam(app)
            try
                app.setStatus('Opening webcam...', app.C_LGRAY);
                drawnow;

                camList = webcamlist;
                if isempty(camList)
                    app.setStatus('✖  No webcam detected', app.C_RED);
                    return;
                end

                app.WebcamObj = webcam(1);

                % Create webcam preview window
                app.WebcamFigure = uifigure('Name','Live Camera Preview', ...
                    'Position',[200 200 640 520], ...
                    'Color', app.C_BG, 'Resize','off');

                app.WebcamAxes = uiaxes(app.WebcamFigure);
                app.WebcamAxes.Position = [10 70 620 440];
                app.WebcamAxes.XTick = []; app.WebcamAxes.YTick = [];
                app.WebcamAxes.Box = 'off';
                disableDefaultInteractivity(app.WebcamAxes);

                captureBtn = uibutton(app.WebcamFigure,'push');
                captureBtn.Text     = '  📸  CAPTURE';
                captureBtn.Position = [220 14 200 44];
                app.applyButtonStyle(captureBtn, app.C_BTN_GREEN, 14);
                captureBtn.FontWeight = 'bold';
                captureBtn.ButtonPushedFcn = @(~,~) app.captureFromWebcam();

                % Live preview via timer
                app.WebcamTimer = timer('ExecutionMode','fixedRate', ...
                    'Period', 0.05, ...
                    'TimerFcn', @(~,~) app.updateWebcamPreview());
                start(app.WebcamTimer);

                app.setStatus('●  Webcam active — Click CAPTURE', app.C_AMBER);

            catch ME
                app.setStatus(['✖  Webcam error: ' ME.message], app.C_RED);
            end
        end

        function updateWebcamPreview(app)
            if isempty(app.WebcamObj) || ~isvalid(app.WebcamFigure)
                app.stopWebcam(); return;
            end
            try
                frame = snapshot(app.WebcamObj);
                imshow(frame, 'Parent', app.WebcamAxes);
            catch
                app.stopWebcam();
            end
        end

        function captureFromWebcam(app)
            try
                img = snapshot(app.WebcamObj);
                app.stopWebcam();
                app.displayImage(img);
                app.setStatus('✔  Photo captured — Ready to analyze', app.C_GREEN);
            catch ME
                app.setStatus(['✖  Capture error: ' ME.message], app.C_RED);
            end
        end

        function stopWebcam(app)
            if ~isempty(app.WebcamTimer) && isvalid(app.WebcamTimer)
                stop(app.WebcamTimer);
                delete(app.WebcamTimer);
                app.WebcamTimer = [];
            end
            if ~isempty(app.WebcamObj)
                clear app.WebcamObj;
                app.WebcamObj = [];
            end
            if ~isempty(app.WebcamFigure) && isvalid(app.WebcamFigure)
                close(app.WebcamFigure);
            end
        end

        % ---- DISPLAY IMAGE in left panel --------------------------------
        function displayImage(app, img)
            app.LoadedImage  = img;
            app.ImageLoaded  = true;
            app.AnalysisDone = false;

            % Hide placeholder
            app.PlaceholderLabel.Visible = 'off';

            % Show image
            imshow(img, 'Parent', app.ImageAxes);
            axis(app.ImageAxes,'off');

            % Enable controls
            app.AnalyzeButton.Enable   = 'on';
            app.ShowStepsButton.Enable = 'off';

            % Reset results
            app.resetResults();
        end

        % ---- ANALYZE ----------------------------------------------------
        function onAnalyze(app)
            if ~app.ImageLoaded, return; end

            app.setStatus('Analyzing attire...', app.C_AMBER);
            app.AnalyzeButton.Enable = 'off';
            drawnow;

            try
                r = app.analyzeAttire(app.LoadedImage);
                app.displayResults(r);

                if strcmp(r.verdict, 'APPROPRIATE')
                    app.setStatus('Analysis complete - Access Granted', app.C_GREEN);
                else
                    app.setStatus('Analysis complete - Access Denied', app.C_RED);
                end

                app.AnalysisDone         = true;
                app.ShowStepsButton.Enable = 'on';

            catch ME
                app.setStatus(['Analysis error: ' ME.message], app.C_RED);
            end

            app.AnalyzeButton.Enable = 'on';
        end

        % ---- SHOW PREPROCESSING STEPS -----------------------------------
        function onShowSteps(app)
            if ~app.ImageLoaded, return; end
            app.showPreprocessingSteps(app.LoadedImage);
        end
    end

    % =====================================================================
    %  CORE ANALYSIS ENGINE
    % =====================================================================
    methods (Access = private)

        function r = analyzeAttire(app, img)
            r = struct();
            if max(size(img,1), size(img,2)) > 800, img = imresize(img, 800/max(size(img,1), size(img,2))); end
            [h0, w0, ~] = size(img);

            imgProc = zeros(size(img), 'uint8');
            for c = 1:3
                ch = adapthisteq(img(:,:,c), 'NumTiles',[8 8], 'ClipLimit',0.01);
                imgProc(:,:,c) = imbilatfilt(ch, 0.05, 2);
            end
            r.imgProc = imgProc;
            gray = rgb2gray(imgProc);
            hsv = rgb2hsv(imgProc);

            skin = (hsv(:,:,1)>0.01 & hsv(:,:,1)<0.15) & ...
                   (hsv(:,:,2)>0.20 & hsv(:,:,2)<0.65) & ...
                   (hsv(:,:,3)>0.25 & hsv(:,:,3)<0.95);
            skin = bwareaopen(skin, 800); skin = imclose(skin, strel('disk',5));

            ef = edge(gray,'canny',[0.04 0.12]);
            ec=sum(ef,1); er=sum(ef,2);
            ac=find(ec>max(ec)*0.08); ar=find(er>max(er)*0.08);
            if ~isempty(ac)&&~isempty(ar)
                bx1=ac(1);bx2=ac(end);by1=ar(1);by2=ar(end);
            else
                bx1=round(w0*0.2);bx2=round(w0*0.8);by1=round(h0*0.05);by2=round(h0*0.95);
            end
            bh=by2-by1; mid_y=by1+round(bh*0.55);
            upper=imgProc(by1:mid_y,bx1:bx2,:); lower=imgProc(mid_y:by2,bx1:bx2,:);
            uh=size(upper,1); uw=size(upper,2); lh=size(lower,1);

            % ---- COLLAR (15-35% of upper body = neck/chest, skips face) ----
            crTop=round(uh*0.22); crBot=round(uh*0.42);
            cr=upper(crTop:crBot,:,:);
            % Check if collar zone is mostly bare skin -> tank top, auto-fail
            crSkin = skin(by1+crTop:by1+crBot-1, bx1:bx2);
            collarSkinRatio = sum(crSkin(:)) / max(numel(crSkin), 1);
            if collarSkinRatio > 0.55
                r.collarScore = 0; r.hasCollar = false;
            else
                crGray=adapthisteq(rgb2gray(cr),'NumTiles',[4 4],'ClipLimit',0.02);
                crEdges=edge(crGray,'canny',[0.06 0.18]);
                [H,T,R]=hough(crEdges);
                peaks=houghpeaks(H,12,'Threshold',ceil(0.2*max(H(:))));
                lines=houghlines(crEdges,T,R,peaks,'FillGap',20,'MinLength',12);
                vLines=0;
                for k=1:length(lines), a=abs(lines(k).theta); if a>20&&a<70, vLines=vLines+1; end; end
                crHEdges=edge(crGray,'sobel',0.03,'horizontal'); hEdges=sum(crHEdges(:));
                crL=rgb2lab(cr); crL=crL(:,:,1);
                cStep=abs(mean2(crL(1:max(3,round(size(crL,1)*0.3)),:))-mean2(crL(end-max(3,round(size(crL,1)*0.3))+1:end,:)));
                r.collarScore=min(10,(vLines*2)+(hEdges>50)*2+(cStep>5)*2);
                r.hasCollar=(r.collarScore>=4);
            end

            % ---- SLEEVES: arm strips at 12-28% from body edges ----
            at=round(uh*0.22);ab=round(uh*0.72);
            armStart = round(uw*0.03); armEnd = round(uw*0.25);
            leftCols = armStart:armEnd;
            rightCols = (uw-armEnd+1):(uw-armStart+1);
            la=upper(at:ab, leftCols, :);
            ra=upper(at:ab, rightCols, :);
            lhs=rgb2hsv(la); rhs=rgb2hsv(ra);
            ls=(lhs(:,:,1)>0.01&lhs(:,:,1)<0.15)&(lhs(:,:,2)>0.15&lhs(:,:,2)<0.85)&(lhs(:,:,3)>0.25);
            rs=(rhs(:,:,1)>0.01&rhs(:,:,1)<0.15)&(rhs(:,:,2)>0.15&rhs(:,:,2)<0.85)&(rhs(:,:,3)>0.25);
            r.armSkin=(sum(ls(:))/max(numel(ls),1)+sum(rs(:))/max(numel(rs),1))/2*100;

            if r.armSkin<10, r.sleeveType='Long Sleeve';
            elseif r.armSkin<30, r.sleeveType='Short Sleeve';
            else, r.sleeveType='Sleeveless/Tank'; end
            r.tankTop=(r.armSkin>=30);

            % ---- COLORS ----
            torso=upper(round(uh*0.38):end,round(uw*0.15):round(uw*0.85),:);
            lt=rgb2lab(torso); tOk=app.isPro(mean2(lt(:,:,1)),mean2(lt(:,:,2)),mean2(lt(:,:,3)));
            ll=rgb2lab(lower); lOk=app.isPro(mean2(ll(:,:,1)),mean2(ll(:,:,2)),mean2(ll(:,:,3)));
            r.colorsOk=tOk&&lOk;

            % ---- LOWER BODY (broadened LBP thresholds for real photos) ----
            lg=adapthisteq(rgb2gray(lower),'NumTiles',[8 8],'ClipLimit',0.01);
            lbp=extractLBPFeatures(lg,'CellSize',[32 32],'Radius',1,'NumNeighbors',8,'Upright',true);
            lbpE=std(lbp);
            % Check for shorts: bare legs = high skin ratio in lower body
            lowerLegsStart = mid_y+round(lh*0.60);
            lowerSkin = skin(lowerLegsStart:by2, bx1:bx2);
            lowerSkinRatio = sum(lowerSkin(:)) / max(numel(lowerSkin), 1);
            r.isShorts = (lh < bh*0.38) || (lowerSkinRatio > 0.15);
            if r.isShorts, r.bottomType='Shorts'; r.bottomScore=0;
            elseif lbpE<0.12, r.bottomType='Formal Trousers'; r.bottomScore=3;
            elseif lbpE<0.20, r.bottomType='Khakis/Chinos'; r.bottomScore=2;
            elseif lbpE<0.30, r.bottomType='Dark Jeans (borderline)'; r.bottomScore=1;
            else, r.bottomType='Joggers/Casual'; r.bottomScore=0; end

            % ---- FOOTWEAR ----
            frY=round(lh*0.70):lh; footR=lower(frY,:,:);
            fg=rgb2gray(footR); fe=edge(fg,'canny',[0.04 0.12]); feD=sum(fe(:))/max(numel(fe),1);
            fh=rgb2hsv(footR);
            fs=(fh(:,:,1)>0.01&fh(:,:,1)<0.15)&(fh(:,:,2)>0.15&fh(:,:,2)<0.85)&(fh(:,:,3)>0.25);
            fsPct=sum(fs(:))/max(numel(fs),1)*100;
            r.flipflop=(fsPct>35&&feD<0.01); r.shoesOk=(feD>0.015&&fsPct<25);

            % ---- HEAD (raised threshold = fewer false positives) ----
            hrTop=max(1,by1-round(bh*0.12)); headR=imgProc(hrTop:by1,bx1:bx2,:);
            hh=rgb2hsv(headR); headEdges=edge(rgb2gray(headR),'canny',[0.05 0.12]); headEdgeDensity=sum(headEdges(:))/max(numel(headEdges),1); r.hasCap=(headEdgeDensity<0.015&&size(headR,1)>20);

            % ---- DECISION (no collar = 0 points instead of 5) ----
            hardV={}; warns={}; score=0;
            if r.isShorts, hardV{end+1}='SHORTS'; end
            if r.tankTop, hardV{end+1}='TANK TOP/SLEEVELESS'; end
            if r.flipflop, hardV{end+1}='FLIP-FLOPS/SANDALS'; end
            if r.hasCap, hardV{end+1}='CAP/HAT'; end
            if r.hasCollar, score=score+30;
            elseif r.collarScore>=3, score=score+15; warns{end+1}='Collar uncertain';
            else, score=score+0; warns{end+1}='No collared shirt detected'; end
            if ~r.tankTop, score=score+20; end
            if r.bottomScore==3, score=score+25;
            elseif r.bottomScore==2, score=score+22;
            elseif r.bottomScore==1, score=score+12; warns{end+1}='Bottom wear may be casual';
            elseif ~r.isShorts, score=score+5; warns{end+1}='Casual bottom wear'; end
            if r.shoesOk, score=score+15;
            elseif ~r.flipflop, score=score+8; warns{end+1}='Footwear unclear'; end
            if r.colorsOk, score=score+10;
            else, score=score+4; warns{end+1}='Colours appear casual'; end
            r.hardViolations=hardV; r.warnings=warns;
            r.compliance=min(100,score);
            if ~isempty(hardV), r.verdict='INAPPROPRIATE';
            elseif r.compliance>=60, r.verdict='APPROPRIATE';
            else, r.verdict='INAPPROPRIATE'; end
        end

        function out = pick(app, cond, t, f)
            if cond, out=t; else, out=f; end
        end

        function ok = isPro(app, L, A, B)
            if L>82&&abs(A)<8&&abs(B)<12, ok=true;
            elseif L<28, ok=true;
            elseif abs(A)<8&&abs(B)<8, ok=true;
            elseif B<-8&&abs(A)<18, ok=true;
            elseif A>3&&B>8&&L>35&&L<82, ok=true;
            elseif A>12, ok=false;
            elseif B>18, ok=false;
            elseif A<-12&&abs(B)<20, ok=false;
            else, ok=true; end
        end

        function showPreprocessingSteps(app, img)
            if isempty(img), return; end
            if max(size(img,1), size(img,2)) > 800, img = imresize(img, 800/max(size(img,1), size(img,2))); end
            [h0, w0, ~] = size(img);

            imgProc = zeros(size(img), 'uint8');
            for c = 1:3
                ch = adapthisteq(img(:,:,c), 'NumTiles',[8 8], 'ClipLimit',0.01);
                imgProc(:,:,c) = imbilatfilt(ch, 0.05, 2);
            end
            gray = rgb2gray(imgProc);
            hsv = rgb2hsv(imgProc);
            skin = (hsv(:,:,1)>0.01&hsv(:,:,1)<0.15)&(hsv(:,:,2)>0.15&hsv(:,:,2)<0.85)&(hsv(:,:,3)>0.25&hsv(:,:,3)<0.95);
            skin = bwareaopen(skin,800); skin=imclose(skin,strel('disk',5));
            ef = edge(gray,'canny',[0.04 0.12]);
            ec=sum(ef,1); er=sum(ef,2);
            ac=find(ec>max(ec)*0.08); ar=find(er>max(er)*0.08);
            if ~isempty(ac)&&~isempty(ar), bx1=ac(1);bx2=ac(end);by1=ar(1);by2=ar(end);
            else, bx1=round(w0*0.2);bx2=round(w0*0.8);by1=round(h0*0.05);by2=round(h0*0.95); end
            bh=by2-by1; mid_y=by1+round(bh*0.55);
            uh=size(imgProc(by1:mid_y,bx1:bx2,:),1); uw=size(imgProc(by1:mid_y,bx1:bx2,:),2);
            cr=imgProc(by1:by1+round(uh*0.28),bx1:bx2,:);
            crGray=adapthisteq(rgb2gray(cr),'NumTiles',[4 4],'ClipLimit',0.02);
            crEdges=edge(crGray,'canny',[0.06 0.18]);
            [H,T,R]=hough(crEdges);
            peaks=houghpeaks(H,12,'Threshold',ceil(0.2*max(H(:))));
            lines=houghlines(crEdges,T,R,peaks,'FillGap',20,'MinLength',12);
            lg=adapthisteq(rgb2gray(imgProc(mid_y:by2,bx1:bx2,:)),'NumTiles',[8 8],'ClipLimit',0.01);
            lh=size(imgProc(mid_y:by2,bx1:bx2,:),1);
            frY=round(lh*0.70):lh; footR=imgProc(mid_y:by2,bx1:bx2,:); footR=footR(frY,:,:);
            footEdges=edge(rgb2gray(footR),'canny',[0.04 0.12]);

            armStart=round(uw*0.03); armEnd=round(uw*0.25);
            armCrop=imgProc(by1+round(uh*0.25):by1+round(uh*0.75),bx1+armStart:bx1+armEnd,:);
            torsoCrop=imgProc(by1+round(uh*0.42):mid_y,bx1+round(uw*0.15):bx1+round(uw*0.85),:);
            imgs={img, imgProc, gray, skin, imgProc, crEdges, cr, armCrop, torsoCrop, lg, lg, footEdges};
            titles={'1. Original','2. CLAHE+Bilateral','3. Grayscale','4. Skin Mask',...
                    '5. Body+Split','6. Collar:Canny','7. Collar:Hough',...
                    '8. Sleeves','9. Torso','10. Lower:CLAHE','11. LBP','12. Footwear'};

            % Create figure tall enough for 3 rows + labels + header
            FW=1250; FH=820;
            stepFig=uifigure('Name','Preprocessing Steps','Position',[20 10 FW FH],'Color',app.C_BG);
            uilabel(stepFig,'Text','PREPROCESSING PIPELINE - APU DRESS CODE SYSTEM',...
                'Position',[0 FH-30 FW 30],'FontSize',14,'FontWeight','bold','FontColor',app.C_WHITE,...
                'HorizontalAlignment','center','BackgroundColor',app.C_HEADER);

            axArray = cell(1,12);
            PW=290; PH=220; GAP=20;
            rowStarts = [510 265 35];
            for k=1:12
                col=mod(k-1,4); row=floor((k-1)/4);
                px=GAP+col*(PW+GAP);
                py=rowStarts(row+1);
                axArray{k}=uiaxes(stepFig); axArray{k}.Position=[px py PW PH];
                axArray{k}.XTick=[]; axArray{k}.YTick=[];
                imshow(imgs{k},'Parent',axArray{k});
                uilabel(stepFig,'Text',titles{k},'Position',[px py-20 PW 18],...
                    'FontSize',10,'FontWeight','bold','FontColor',app.C_GOLD,...
                    'HorizontalAlignment','center','BackgroundColor',app.C_PANEL);
            end

            % Body region overlay on panel 5
            hold(axArray{5},'on');
            rectangle(axArray{5},'Position',[bx1 by1 bx2-bx1 bh],'EdgeColor','g','LineWidth',2);
            plot(axArray{5},[1 w0],[mid_y mid_y],'r--','LineWidth',1); hold(axArray{5},'off');
            % Hough lines on panel 7
            hold(axArray{7},'on');
            for k=1:length(lines)
                xy=[lines(k).point1;lines(k).point2];
                plot(xy(:,1),xy(:,2),'g','LineWidth',2);
            end; hold(axArray{7},'off');
            % LBP on panel 11
            lbp=extractLBPFeatures(lg,'CellSize',[32 32],'Radius',1,'NumNeighbors',8,'Upright',true);
            bar(axArray{11},lbp(1:min(30,end)));
            title(axArray{11},sprintf('LBP e=%.3f',std(lbp)),'Color','w');
        end
    end

    % =====================================================================
    %  UI HELPERS
    % =====================================================================
    methods (Access = private)

        function setStatus(app, msg, color)
            app.StatusLabel.Text      = msg;
            app.StatusLabel.FontColor = color;
        end

        function resetResults(app)
            app.VerdictLabel.Text       = '– – –';
            app.VerdictLabel.FontColor  = app.C_DGRAY;
            app.ScoreLabel.Text         = '— / 100';
            app.ScoreLabel.FontColor    = app.C_LGRAY;
            app.WarningsArea.Value      = {'Run ANALYZE ATTIRE to see results.'};

            iconProps = {'Check1Icon','Check2Icon','Check3Icon', ...
                         'Check4Icon','Check5Icon','Check6Icon'};
            lblProps  = {'Check1Label','Check2Label','Check3Label', ...
                         'Check4Label','Check5Label','Check6Label'};
            for k = 1:6
                app.(iconProps{k}).Text      = '○';
                app.(iconProps{k}).FontColor = app.C_DGRAY;
                app.(lblProps{k}).FontColor  = app.C_LGRAY;
            end
        end

        function displayResults(app, r)
            % Verdict
            if strcmp(r.verdict,'APPROPRIATE')
                app.VerdictLabel.Text      = ['[PASS]  ' r.verdict];
                app.VerdictLabel.FontColor = app.C_GREEN;
            else
                app.VerdictLabel.Text      = ['[FAIL]  ' r.verdict];
                app.VerdictLabel.FontColor = app.C_RED;
            end

            % Score
            if r.compliance >= 75
                scoreColor = app.C_GREEN;
            elseif r.compliance >= 50
                scoreColor = app.C_AMBER;
            else
                scoreColor = app.C_RED;
            end
            app.ScoreLabel.Text      = [num2str(r.compliance) ' / 100'];
            app.ScoreLabel.FontColor = scoreColor;

            % Checklist - 6 checks
            iconProps = {'Check1Icon','Check2Icon','Check3Icon', ...
                         'Check4Icon','Check5Icon','Check6Icon'};
            lblProps  = {'Check1Label','Check2Label','Check3Label', ...
                         'Check4Label','Check5Label','Check6Label'};

            checkPass = [
                r.hasCollar || r.collarScore >= 3;    % 1. Collar
                ~r.tankTop;                             % 2. Sleeves
                r.bottomScore >= 1;                     % 3. Bottom
                r.shoesOk;                              % 4. Footwear
                ~r.hasCap;                              % 5. Headwear
                r.colorsOk;                             % 6. Colors
            ];

            checkLabels = {
                sprintf('Collar (score %d/10)', r.collarScore);
                sprintf('Sleeves: %s (%.0f%% skin)', r.sleeveType, r.armSkin);
                sprintf('Bottom: %s', r.bottomType);
                sprintf('Footwear: %s', app.pick(r.shoesOk,'OK','Check'));
                sprintf('Headwear: %s', app.pick(r.hasCap,'Cap detected','None'));
                sprintf('Colors: %s', app.pick(r.colorsOk,'Professional','Casual'));
            };

            for k = 1:6
                if checkPass(k)
                    app.(iconProps{k}).Text      = '[OK]';
                    app.(iconProps{k}).FontColor = app.C_GREEN;
                    app.(lblProps{k}).FontColor  = app.C_WHITE;
                else
                    app.(iconProps{k}).Text      = '[--]';
                    app.(iconProps{k}).FontColor = app.C_AMBER;
                    app.(lblProps{k}).FontColor  = app.C_AMBER;
                end
                app.(lblProps{k}).Text = checkLabels{k};
            end

            % Warnings
            if ~isempty(r.hardViolations)
                warnStr = 'HARD FAIL: ';
                for i = 1:length(r.hardViolations)
                    warnStr = [warnStr r.hardViolations{i} ' | ']; %#ok<AGROW>
                end
            elseif ~isempty(r.warnings)
                warnStr = 'Warnings: ';
                for i = 1:length(r.warnings)
                    warnStr = [warnStr r.warnings{i} ' | ']; %#ok<AGROW>
                end
            else
                warnStr = 'All checks passed. Attire complies with APU dress code.';
            end
            app.WarningsArea.Value = {warnStr};
        end
    end

    % =====================================================================
    %  APP LIFECYCLE
    % =====================================================================
    methods (Access = public)

        function app = APU_DressCode_App
            createComponents(app);
            registerApp(app, app.UIFigure);

            % Centre on screen
            movegui(app.UIFigure,'center');
            app.UIFigure.Visible = 'on';

            if nargout == 0
                clear app;
            end
        end

        function delete(app)
            app.stopWebcam();
            delete(app.UIFigure);
        end
    end
end