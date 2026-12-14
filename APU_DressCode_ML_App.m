classdef APU_DressCode_ML_App < matlab.apps.AppBase

    % =====================================================================
    % APU DRESS CODE IDENTIFICATION SYSTEM
    %
    % Required trained models:
    %   collarModel
    %   sleeveModel
    %   bottomModel
    %   colorModel
    %   shoeModel
    %   capModel
    %
    % Known trained feature dimensions:
    %   Collar  = 4099
    %   Sleeve  = 7559
    %   Bottom  = 1897
    %   Color   = 24
    %   Shoe    = 7554
    %   Cap     = 7553
    %
    % Numeric labels used during training:
    %
    % Collar:
    %   0 = no collar
    %   1 = collar
    %
    % Sleeve:
    %   1 = long
    %   2 = short
    %   3 = none / sleeveless
    %
    % Bottom:
    %   1 = formal
    %   2 = khaki
    %   3 = jeans
    %   4 = joggers
    %   5 = shorts
    %
    % Color:
    %   0 = casual
    %   1 = professional
    %
    % Shoe:
    %   0 = open
    %   1 = closed
    %
    % Cap:
    %   0 = no cap
    %   1 = cap
    % =====================================================================


    % =====================================================================
    % PUBLIC UI COMPONENTS
    % =====================================================================
    properties (Access = public)

        UIFigure matlab.ui.Figure

        HeaderPanel matlab.ui.container.Panel
        TitleLabel matlab.ui.control.Label
        SubtitleLabel matlab.ui.control.Label

        LeftPanel matlab.ui.container.Panel
        ImageAxes matlab.ui.control.UIAxes
        PlaceholderLabel matlab.ui.control.Label

        RightPanel matlab.ui.container.Panel

        ControlsPanel matlab.ui.container.Panel
        ControlsTitleLabel matlab.ui.control.Label

        WebcamButton matlab.ui.control.Button
        UploadButton matlab.ui.control.Button
        AnalyzeButton matlab.ui.control.Button
        ShowStepsButton matlab.ui.control.Button

        StatusLabel matlab.ui.control.Label

        ResultsPanel matlab.ui.container.Panel
        ResultsTitleLabel matlab.ui.control.Label

        VerdictLabel matlab.ui.control.Label

        ScoreTitleLabel matlab.ui.control.Label
        ScoreLabel matlab.ui.control.Label

        ChecklistTitleLabel matlab.ui.control.Label

        Check1Icon matlab.ui.control.Label
        Check1Label matlab.ui.control.Label

        Check2Icon matlab.ui.control.Label
        Check2Label matlab.ui.control.Label

        Check3Icon matlab.ui.control.Label
        Check3Label matlab.ui.control.Label

        Check4Icon matlab.ui.control.Label
        Check4Label matlab.ui.control.Label

        Check5Icon matlab.ui.control.Label
        Check5Label matlab.ui.control.Label

        Check6Icon matlab.ui.control.Label
        Check6Label matlab.ui.control.Label

        WarningsTitleLabel matlab.ui.control.Label
        WarningsArea matlab.ui.control.TextArea

    end


    % =====================================================================
    % PRIVATE APP STATE
    % =====================================================================
    properties (Access = private)

        LoadedImage = []

        ImageLoaded logical = false
        AnalysisDone logical = false

        Models = []

        % -----------------------------------------------------------------
        % Exact feature dimensions from your trained .mat file
        % -----------------------------------------------------------------
        COLLAR_FEATURES = 4099
        SLEEVE_FEATURES = 7559
        BOTTOM_FEATURES = 1897
        COLOR_FEATURES  = 24
        SHOE_FEATURES   = 7554
        CAP_FEATURES    = 7553

        % -----------------------------------------------------------------
        % Color palette
        % -----------------------------------------------------------------
        C_BG        = [0.149 0.149 0.180]
        C_PANEL     = [0.200 0.200 0.251]
        C_HEADER    = [0.000 0.200 0.400]

        C_BTN_NAVY  = [0.059 0.196 0.388]
        C_BTN_BLUE  = [0.196 0.400 0.600]
        C_BTN_GREEN = [0.071 0.565 0.180]

        C_GREEN = [0.149 0.651 0.290]
        C_RED   = [0.851 0.204 0.169]
        C_AMBER = [0.902 0.541 0.039]

        C_GOLD  = [1.000 0.800 0.200]
        C_WHITE = [1.000 1.000 1.000]
        C_LGRAY = [0.780 0.780 0.800]
        C_DGRAY = [0.400 0.400 0.440]

        % -----------------------------------------------------------------
        % Webcam
        % -----------------------------------------------------------------
        WebcamObj = []
        WebcamFigure = []
        WebcamAxes = []
        WebcamTimer = []

    end


    % =====================================================================
    % UI CREATION
    % =====================================================================
    methods (Access = private)

        function createComponents(app)

            FW = 1280;
            FH = 780;

            % =============================================================
            % MAIN WINDOW
            % =============================================================

            app.UIFigure = uifigure( ...
                'Visible','off', ...
                'Position',[80 80 FW FH], ...
                'Name','APU Dress Code Identification System', ...
                'Color',app.C_BG, ...
                'Resize','off');


            % =============================================================
            % HEADER
            % =============================================================

            HH = 72;

            app.HeaderPanel = uipanel(app.UIFigure);

            app.HeaderPanel.Position = ...
                [0 FH-HH FW HH];

            app.HeaderPanel.BackgroundColor = ...
                app.C_HEADER;

            app.HeaderPanel.BorderType = ...
                'none';


            app.TitleLabel = ...
                uilabel(app.HeaderPanel);

            app.TitleLabel.Text = ...
                'APU DRESS CODE IDENTIFICATION SYSTEM';

            app.TitleLabel.Position = ...
                [0 30 FW 30];

            app.TitleLabel.FontSize = ...
                20;

            app.TitleLabel.FontWeight = ...
                'bold';

            app.TitleLabel.FontColor = ...
                app.C_WHITE;

            app.TitleLabel.HorizontalAlignment = ...
                'center';

            app.TitleLabel.BackgroundColor = ...
                app.C_HEADER;


            app.SubtitleLabel = ...
                uilabel(app.HeaderPanel);

            app.SubtitleLabel.Text = ...
                'CT046-3-M-IPCV | Image Processing & Computer Vision | Asia Pacific University';

            app.SubtitleLabel.Position = ...
                [0 8 FW 22];

            app.SubtitleLabel.FontSize = ...
                11;

            app.SubtitleLabel.FontColor = ...
                app.C_GOLD;

            app.SubtitleLabel.HorizontalAlignment = ...
                'center';

            app.SubtitleLabel.BackgroundColor = ...
                app.C_HEADER;


            % =============================================================
            % BODY
            % =============================================================

            BODY_Y = 8;
            BODY_H = FH-HH-8;

            PAD = 10;

            LW = round(FW*0.57);

            RW = ...
                FW-LW-PAD*3;


            % =============================================================
            % LEFT PANEL
            % =============================================================

            app.LeftPanel = ...
                uipanel(app.UIFigure);

            app.LeftPanel.Position = ...
                [PAD BODY_Y LW BODY_H];

            app.LeftPanel.BackgroundColor = ...
                app.C_PANEL;

            app.LeftPanel.BorderType = ...
                'none';


            app.ImageAxes = ...
                uiaxes(app.LeftPanel);

            app.ImageAxes.Position = ...
                [12 12 LW-24 BODY_H-24];

            app.ImageAxes.Color = ...
                app.C_BG;

            app.ImageAxes.XColor = ...
                'none';

            app.ImageAxes.YColor = ...
                'none';

            app.ImageAxes.XTick = [];
            app.ImageAxes.YTick = [];

            app.ImageAxes.Box = ...
                'off';

            disableDefaultInteractivity( ...
                app.ImageAxes);


            app.PlaceholderLabel = ...
                uilabel(app.LeftPanel);

            app.PlaceholderLabel.Text = ...
                sprintf([ ...
                'CAPTURE OR UPLOAD A PHOTO\n\n' ...
                'Click WEBCAM or UPLOAD PHOTO to begin']);

            app.PlaceholderLabel.Position = ...
                [0 0 LW BODY_H];

            app.PlaceholderLabel.FontSize = ...
                16;

            app.PlaceholderLabel.FontColor = ...
                app.C_DGRAY;

            app.PlaceholderLabel.HorizontalAlignment = ...
                'center';

            app.PlaceholderLabel.VerticalAlignment = ...
                'center';

            app.PlaceholderLabel.BackgroundColor = ...
                'none';


            % =============================================================
            % RIGHT PANEL
            % =============================================================

            RX = ...
                LW + PAD*2;

            app.RightPanel = ...
                uipanel(app.UIFigure);

            app.RightPanel.Position = ...
                [RX BODY_Y RW BODY_H];

            app.RightPanel.BackgroundColor = ...
                app.C_BG;

            app.RightPanel.BorderType = ...
                'none';


            % =============================================================
            % CONTROLS PANEL
            % =============================================================

            CP_H = 220;

            CP_Y = ...
                BODY_H-CP_H;


            app.ControlsPanel = ...
                uipanel(app.RightPanel);

            app.ControlsPanel.Position = ...
                [0 CP_Y RW CP_H];

            app.ControlsPanel.BackgroundColor = ...
                app.C_PANEL;

            app.ControlsPanel.BorderType = ...
                'none';


            app.ControlsTitleLabel = ...
                uilabel(app.ControlsPanel);

            app.ControlsTitleLabel.Text = ...
                'CONTROLS';

            app.ControlsTitleLabel.Position = ...
                [14 CP_H-30 RW-14 22];

            app.ControlsTitleLabel.FontSize = ...
                11;

            app.ControlsTitleLabel.FontWeight = ...
                'bold';

            app.ControlsTitleLabel.FontColor = ...
                app.C_GOLD;

            app.ControlsTitleLabel.BackgroundColor = ...
                'none';


            BW = RW-28;
            BH = 36;

            BY = CP_H-56;


            % -------------------------------------------------------------
            % WEBCAM BUTTON
            % -------------------------------------------------------------

            app.WebcamButton = ...
                uibutton(app.ControlsPanel,'push');

            app.WebcamButton.Text = ...
                'WEBCAM';

            app.WebcamButton.Position = ...
                [14 BY BW BH];

            app.applyButtonStyle( ...
                app.WebcamButton, ...
                app.C_BTN_NAVY, ...
                14);

            app.WebcamButton.ButtonPushedFcn = ...
                @(~,~)app.onWebcam();


            % -------------------------------------------------------------
            % UPLOAD BUTTON
            % -------------------------------------------------------------

            app.UploadButton = ...
                uibutton(app.ControlsPanel,'push');

            app.UploadButton.Text = ...
                'UPLOAD PHOTO';

            app.UploadButton.Position = ...
                [14 BY-BH-8 BW BH];

            app.applyButtonStyle( ...
                app.UploadButton, ...
                app.C_BTN_BLUE, ...
                14);

            app.UploadButton.ButtonPushedFcn = ...
                @(~,~)app.onUpload();


            % -------------------------------------------------------------
            % ANALYZE BUTTON
            % -------------------------------------------------------------

            app.AnalyzeButton = ...
                uibutton(app.ControlsPanel,'push');

            app.AnalyzeButton.Text = ...
                'ANALYZE ATTIRE';

            app.AnalyzeButton.Position = ...
                [14 BY-BH*2-16 BW BH+6];

            app.applyButtonStyle( ...
                app.AnalyzeButton, ...
                app.C_BTN_GREEN, ...
                15);

            app.AnalyzeButton.FontWeight = ...
                'bold';

            app.AnalyzeButton.Enable = ...
                'off';

            app.AnalyzeButton.ButtonPushedFcn = ...
                @(~,~)app.onAnalyze();


            % -------------------------------------------------------------
            % SHOW PREPROCESSING
            % -------------------------------------------------------------

            app.ShowStepsButton = ...
                uibutton(app.ControlsPanel,'push');

            app.ShowStepsButton.Text = ...
                'SHOW PREPROCESSING STEPS';

            app.ShowStepsButton.Position = ...
                [14 BY-BH*3-28 BW BH-2];

            app.applyButtonStyle( ...
                app.ShowStepsButton, ...
                app.C_BTN_NAVY, ...
                12);

            app.ShowStepsButton.Enable = ...
                'off';

            app.ShowStepsButton.ButtonPushedFcn = ...
                @(~,~)app.onShowSteps();


            % -------------------------------------------------------------
            % STATUS
            % -------------------------------------------------------------

            app.StatusLabel = ...
                uilabel(app.ControlsPanel);

            app.StatusLabel.Text = ...
                'Idle - No image loaded';

            app.StatusLabel.Position = ...
                [14 4 RW-14 20];

            app.StatusLabel.FontSize = ...
                11;

            app.StatusLabel.FontColor = ...
                app.C_DGRAY;

            app.StatusLabel.BackgroundColor = ...
                'none';


            % =============================================================
            % RESULTS PANEL
            % =============================================================

            RP_H = ...
                CP_Y-8;


            app.ResultsPanel = ...
                uipanel(app.RightPanel);

            app.ResultsPanel.Position = ...
                [0 0 RW RP_H];

            app.ResultsPanel.BackgroundColor = ...
                app.C_PANEL;

            app.ResultsPanel.BorderType = ...
                'none';


            app.ResultsTitleLabel = ...
                uilabel(app.ResultsPanel);

            app.ResultsTitleLabel.Text = ...
                'ANALYSIS RESULTS';

            app.ResultsTitleLabel.Position = ...
                [14 RP_H-30 RW-14 22];

            app.ResultsTitleLabel.FontSize = ...
                11;

            app.ResultsTitleLabel.FontWeight = ...
                'bold';

            app.ResultsTitleLabel.FontColor = ...
                app.C_GOLD;

            app.ResultsTitleLabel.BackgroundColor = ...
                'none';


            % =============================================================
            % VERDICT
            % =============================================================

            app.VerdictLabel = ...
                uilabel(app.ResultsPanel);

            app.VerdictLabel.Text = ...
                '---';

            app.VerdictLabel.Position = ...
                [10 RP_H-94 RW-20 40];

            app.VerdictLabel.FontSize = ...
                23;

            app.VerdictLabel.FontWeight = ...
                'bold';

            app.VerdictLabel.FontColor = ...
                app.C_DGRAY;

            app.VerdictLabel.HorizontalAlignment = ...
                'center';

            app.VerdictLabel.BackgroundColor = ...
                'none';


            % =============================================================
            % SCORE
            % =============================================================

            app.ScoreTitleLabel = ...
                uilabel(app.ResultsPanel);

            app.ScoreTitleLabel.Text = ...
                'COMPLIANCE SCORE';

            app.ScoreTitleLabel.Position = ...
                [0 RP_H-112 RW 16];

            app.ScoreTitleLabel.FontSize = ...
                9;

            app.ScoreTitleLabel.FontColor = ...
                app.C_LGRAY;

            app.ScoreTitleLabel.HorizontalAlignment = ...
                'center';

            app.ScoreTitleLabel.BackgroundColor = ...
                'none';


            app.ScoreLabel = ...
                uilabel(app.ResultsPanel);

            app.ScoreLabel.Text = ...
                '--- / 100';

            app.ScoreLabel.Position = ...
                [0 RP_H-138 RW 26];

            app.ScoreLabel.FontSize = ...
                19;

            app.ScoreLabel.FontWeight = ...
                'bold';

            app.ScoreLabel.FontColor = ...
                app.C_LGRAY;

            app.ScoreLabel.HorizontalAlignment = ...
                'center';

            app.ScoreLabel.BackgroundColor = ...
                'none';


            % =============================================================
            % CHECKLIST
            % =============================================================

            app.ChecklistTitleLabel = ...
                uilabel(app.ResultsPanel);

            app.ChecklistTitleLabel.Text = ...
                'DRESS CODE CHECKLIST';

            app.ChecklistTitleLabel.Position = ...
                [16 RP_H-164 RW-32 18];

            app.ChecklistTitleLabel.FontSize = ...
                10;

            app.ChecklistTitleLabel.FontWeight = ...
                'bold';

            app.ChecklistTitleLabel.FontColor = ...
                app.C_LGRAY;

            app.ChecklistTitleLabel.BackgroundColor = ...
                'none';


            rules = { ...
                'Collared Shirt', ...
                'Sleeves Appropriate', ...
                'Bottom Wear', ...
                'Footwear', ...
                'Headwear', ...
                'Professional Colors'};


            iconProps = { ...
                'Check1Icon', ...
                'Check2Icon', ...
                'Check3Icon', ...
                'Check4Icon', ...
                'Check5Icon', ...
                'Check6Icon'};


            labelProps = { ...
                'Check1Label', ...
                'Check2Label', ...
                'Check3Label', ...
                'Check4Label', ...
                'Check5Label', ...
                'Check6Label'};


            ROW_H = 28;

            ROW_Y0 = ...
                RP_H-170;


            for k = 1:6

                ry = ...
                    ROW_Y0-k*ROW_H;


                icon = ...
                    uilabel(app.ResultsPanel);

                app.(iconProps{k}) = ...
                    icon;

                icon.Text = ...
                    'o';

                icon.Position = ...
                    [18 ry+1 58 ROW_H-2];

                icon.FontSize = ...
                    11;

                icon.FontWeight = ...
                    'bold';

                icon.FontColor = ...
                    app.C_DGRAY;

                icon.BackgroundColor = ...
                    'none';

                icon.HorizontalAlignment = ...
                    'center';


                lbl = ...
                    uilabel(app.ResultsPanel);

                app.(labelProps{k}) = ...
                    lbl;

                lbl.Text = ...
                    rules{k};

                lbl.Position = ...
                    [82 ry+1 RW-98 ROW_H-2];

                lbl.FontSize = ...
                    11;

                lbl.FontColor = ...
                    app.C_LGRAY;

                lbl.BackgroundColor = ...
                    'none';

                lbl.VerticalAlignment = ...
                    'center';

            end


            % =============================================================
            % WARNINGS
            % =============================================================

            app.WarningsTitleLabel = ...
                uilabel(app.ResultsPanel);

            app.WarningsTitleLabel.Text = ...
                'WARNINGS / DETAILS';

            app.WarningsTitleLabel.Position = ...
                [16 112 RW-32 18];

            app.WarningsTitleLabel.FontSize = ...
                10;

            app.WarningsTitleLabel.FontWeight = ...
                'bold';

            app.WarningsTitleLabel.FontColor = ...
                app.C_AMBER;

            app.WarningsTitleLabel.BackgroundColor = ...
                'none';


            app.WarningsArea = ...
                uitextarea(app.ResultsPanel);

            app.WarningsArea.Value = ...
                {'No analysis performed yet.'};

            app.WarningsArea.Position = ...
                [16 10 RW-32 96];

            app.WarningsArea.FontSize = ...
                11;

            app.WarningsArea.FontColor = ...
                app.C_LGRAY;

            app.WarningsArea.BackgroundColor = ...
                [0.105 0.105 0.135];

            app.WarningsArea.FontName = ...
                'Helvetica';

            app.WarningsArea.Editable = ...
                'off';

        end


        function applyButtonStyle(app,btn,bgColor,fontSize)

            btn.BackgroundColor = ...
                bgColor;

            btn.FontColor = ...
                app.C_WHITE;

            btn.FontSize = ...
                fontSize;

            btn.FontName = ...
                'Helvetica';

        end

    end


    % =====================================================================
    % MODEL LOADING
    % =====================================================================
    methods (Access = private)

        function loadModels(app)

            modelFile = ...
                'dress_code_models.mat';


            if ~exist(modelFile,'file')

                error( ...
                    ['dress_code_models.mat not found. ' ...
                     'Put it in the MATLAB current folder.']);

            end


            S = load(modelFile);


            required = { ...
                'collarModel', ...
                'sleeveModel', ...
                'bottomModel', ...
                'colorModel', ...
                'shoeModel', ...
                'capModel'};


            for k = 1:numel(required)

                if ~isfield(S,required{k})

                    error( ...
                        'Missing model: %s', ...
                        required{k});

                end

            end


            % -------------------------------------------------------------
            % Verify exact dimensions from the saved models
            % -------------------------------------------------------------

            if size(S.collarModel.X,2) ~= ...
                    app.COLLAR_FEATURES

                error( ...
                    'Collar model feature size mismatch.');

            end


            if size(S.sleeveModel.X,2) ~= ...
                    app.SLEEVE_FEATURES

                error( ...
                    'Sleeve model feature size mismatch.');

            end


            if size(S.bottomModel.X,2) ~= ...
                    app.BOTTOM_FEATURES

                error( ...
                    'Bottom model feature size mismatch.');

            end


            if size(S.colorModel.X,2) ~= ...
                    app.COLOR_FEATURES

                error( ...
                    'Color model feature size mismatch.');

            end


            if size(S.shoeModel.X,2) ~= ...
                    app.SHOE_FEATURES

                error( ...
                    'Shoe model feature size mismatch.');

            end


            if size(S.capModel.X,2) ~= ...
                    app.CAP_FEATURES

                error( ...
                    'Cap model feature size mismatch.');

            end


            app.Models = S;

        end

    end


    % =====================================================================
    % CALLBACKS
    % =====================================================================
    methods (Access = private)

        % -----------------------------------------------------------------
        % UPLOAD IMAGE
        % -----------------------------------------------------------------

        function onUpload(app)

            [file,path] = ...
                uigetfile( ...
                {'*.jpg;*.jpeg;*.png;*.bmp', ...
                'Image Files'}, ...
                'Select Attire Photo');


            if isequal(file,0)
                return;
            end


            try

                app.setStatus( ...
                    'Loading image...', ...
                    app.C_LGRAY);

                drawnow;


                img = ...
                    imread(fullfile(path,file));


                if ndims(img) == 2

                    img = ...
                        repmat(img,[1 1 3]);

                end


                if size(img,3) > 3

                    img = ...
                        img(:,:,1:3);

                end


                app.displayImage(img);


                app.setStatus( ...
                    'Image loaded - Ready to analyze', ...
                    app.C_GREEN);

            catch ME

                app.setStatus( ...
                    ['Upload error: ' ME.message], ...
                    app.C_RED);

            end

        end


        % -----------------------------------------------------------------
        % WEBCAM
        % -----------------------------------------------------------------

        function onWebcam(app)

            try

                camList = ...
                    webcamlist;


                if isempty(camList)

                    app.setStatus( ...
                        'No webcam detected', ...
                        app.C_RED);

                    return;

                end


                app.WebcamObj = ...
                    webcam(1);


                app.WebcamFigure = ...
                    uifigure( ...
                    'Name','Live Camera Preview', ...
                    'Position',[200 200 640 520], ...
                    'Color',app.C_BG, ...
                    'Resize','off');


                app.WebcamAxes = ...
                    uiaxes(app.WebcamFigure);

                app.WebcamAxes.Position = ...
                    [10 70 620 440];

                app.WebcamAxes.XTick = [];
                app.WebcamAxes.YTick = [];
                app.WebcamAxes.Box = 'off';


                disableDefaultInteractivity( ...
                    app.WebcamAxes);


                captureBtn = ...
                    uibutton( ...
                    app.WebcamFigure, ...
                    'push');


                captureBtn.Text = ...
                    'CAPTURE';


                captureBtn.Position = ...
                    [220 14 200 44];


                app.applyButtonStyle( ...
                    captureBtn, ...
                    app.C_BTN_GREEN, ...
                    14);


                captureBtn.FontWeight = ...
                    'bold';


                captureBtn.ButtonPushedFcn = ...
                    @(~,~)app.captureFromWebcam();


                app.WebcamTimer = ...
                    timer( ...
                    'ExecutionMode','fixedRate', ...
                    'Period',0.08, ...
                    'TimerFcn', ...
                    @(~,~)app.updateWebcamPreview());


                start(app.WebcamTimer);


                app.setStatus( ...
                    'Webcam active - Click CAPTURE', ...
                    app.C_AMBER);

            catch ME

                app.setStatus( ...
                    ['Webcam error: ' ME.message], ...
                    app.C_RED);

            end

        end


        function updateWebcamPreview(app)

            try

                if isempty(app.WebcamObj)
                    return;
                end


                if isempty(app.WebcamFigure) || ...
                        ~isvalid(app.WebcamFigure)

                    app.stopWebcam();

                    return;

                end


                frame = ...
                    snapshot(app.WebcamObj);


                imshow( ...
                    frame, ...
                    'Parent',app.WebcamAxes);

            catch

                app.stopWebcam();

            end

        end


        function captureFromWebcam(app)

            try

                img = ...
                    snapshot(app.WebcamObj);


                app.stopWebcam();


                app.displayImage(img);


                app.setStatus( ...
                    'Photo captured - Ready to analyze', ...
                    app.C_GREEN);

            catch ME

                app.setStatus( ...
                    ['Capture error: ' ME.message], ...
                    app.C_RED);

            end

        end


        function stopWebcam(app)

            % Timer
            try

                if ~isempty(app.WebcamTimer)

                    if isvalid(app.WebcamTimer)

                        stop(app.WebcamTimer);

                        delete(app.WebcamTimer);

                    end

                end

            catch
            end


            app.WebcamTimer = [];


            % Webcam
            try

                if ~isempty(app.WebcamObj)

                    clear app.WebcamObj;

                end

            catch
            end


            app.WebcamObj = [];


            % Window
            try

                if ~isempty(app.WebcamFigure)

                    if isvalid(app.WebcamFigure)

                        close(app.WebcamFigure);

                    end

                end

            catch
            end


            app.WebcamFigure = [];

        end


        % -----------------------------------------------------------------
        % DISPLAY IMAGE
        % -----------------------------------------------------------------

        function displayImage(app,img)

            app.LoadedImage = ...
                img;

            app.ImageLoaded = ...
                true;

            app.AnalysisDone = ...
                false;


            app.PlaceholderLabel.Visible = ...
                'off';


            cla(app.ImageAxes);


            imshow( ...
                img, ...
                'Parent',app.ImageAxes);


            axis( ...
                app.ImageAxes, ...
                'image');


            app.ImageAxes.XTick = [];
            app.ImageAxes.YTick = [];


            app.AnalyzeButton.Enable = ...
                'on';


            app.ShowStepsButton.Enable = ...
                'off';


            app.resetResults();

        end


        % -----------------------------------------------------------------
        % ANALYZE
        % -----------------------------------------------------------------

        function onAnalyze(app)

            if ~app.ImageLoaded
                return;
            end


            app.AnalyzeButton.Enable = ...
                'off';


            app.setStatus( ...
                'Analyzing attire...', ...
                app.C_AMBER);


            drawnow;


            try

                r = ...
                    app.analyzeAttire( ...
                    app.LoadedImage);


                app.displayResults(r);


                app.AnalysisDone = ...
                    true;


                app.ShowStepsButton.Enable = ...
                    'on';


                if strcmp( ...
                        r.verdict, ...
                        'APPROPRIATE')

                    app.setStatus( ...
                        'Analysis complete - Access Granted', ...
                        app.C_GREEN);

                else

                    app.setStatus( ...
                        'Analysis complete - Access Denied', ...
                        app.C_RED);

                end

            catch ME

                app.setStatus( ...
                    ['Analysis error: ' ME.message], ...
                    app.C_RED);


                app.WarningsArea.Value = ...
                    { ...
                    'ANALYSIS FAILED', ...
                    ME.message};


                fprintf('\n');
                fprintf('================ ANALYSIS ERROR ================\n');
                fprintf('%s\n',ME.message);

                for k = 1:numel(ME.stack)

                    fprintf( ...
                        'Function: %s | Line: %d\n', ...
                        ME.stack(k).name, ...
                        ME.stack(k).line);

                end

                fprintf('================================================\n');
                fprintf('\n');

            end


            app.AnalyzeButton.Enable = ...
                'on';

        end


        function onShowSteps(app)

            if ~app.ImageLoaded
                return;
            end


            try

                app.showPreprocessingSteps( ...
                    app.LoadedImage);

            catch ME

                app.setStatus( ...
                    ['Preprocessing error: ' ME.message], ...
                    app.C_RED);

            end

        end

    end


    % =====================================================================
    % MAIN ANALYSIS
    % =====================================================================
    methods (Access = private)

        function r = analyzeAttire(app,img)

            if isempty(app.Models)

                app.loadModels();

            end


            r = ...
                app.predictAttire(img);

        end


        % =================================================================
        % PREDICTION ENGINE
        % =================================================================

        function r = predictAttire(app,img)

            models = ...
                app.Models;


            r = struct();


            % =============================================================
            % IMAGE PREPARATION
            % =============================================================

            if isempty(img)

                error('Input image is empty.');

            end


            if ndims(img) == 2

                img = ...
                    repmat(img,[1 1 3]);

            end


            if size(img,3) > 3

                img = ...
                    img(:,:,1:3);

            end


            if ~isa(img,'uint8')

                img = ...
                    im2uint8(img);

            end


            if max(size(img,1),size(img,2)) > 800

                scale = ...
                    800/max(size(img,1),size(img,2));

                img = ...
                    imresize(img,scale);

            end


            [h0,w0,~] = ...
                size(img);


            % =============================================================
            % PREPROCESSING
            % =============================================================

            imgProc = ...
                zeros(size(img),'uint8');


            for c = 1:3

                ch = ...
                    adapthisteq( ...
                    img(:,:,c), ...
                    'NumTiles',[8 8], ...
                    'ClipLimit',0.01);


                imgProc(:,:,c) = ...
                    imbilatfilt( ...
                    ch, ...
                    0.05, ...
                    2);

            end


            gray = ...
                rgb2gray(imgProc);


            hsvImg = ...
                rgb2hsv(imgProc);


            % =============================================================
            % SKIN DETECTION
            % =============================================================

            skin = ...
                hsvImg(:,:,1)>0.01 & ...
                hsvImg(:,:,1)<0.15 & ...
                hsvImg(:,:,2)>0.20 & ...
                hsvImg(:,:,2)<0.65 & ...
                hsvImg(:,:,3)>0.25 & ...
                hsvImg(:,:,3)<0.95;


            skin = ...
                bwareaopen( ...
                skin, ...
                800);


            skin = ...
                imclose( ...
                skin, ...
                strel('disk',5));


            % =============================================================
            % BODY SEGMENTATION
            % =============================================================

            ef = ...
                edge( ...
                gray, ...
                'canny', ...
                [0.04 0.12]);


            ec = ...
                sum(ef,1);


            er = ...
                sum(ef,2);


            if max(ec) > 0

                ac = ...
                    find( ...
                    ec > max(ec)*0.08);

            else

                ac = [];

            end


            if max(er) > 0

                ar = ...
                    find( ...
                    er > max(er)*0.08);

            else

                ar = [];

            end


            if ~isempty(ac) && ...
                    ~isempty(ar)

                bx1 = ac(1);
                bx2 = ac(end);

                by1 = ar(1);
                by2 = ar(end);

            else

                bx1 = ...
                    round(w0*0.20);

                bx2 = ...
                    round(w0*0.80);

                by1 = ...
                    round(h0*0.05);

                by2 = ...
                    round(h0*0.95);

            end


            % Safety bounds
            bx1 = ...
                max(1,min(w0,bx1));

            bx2 = ...
                max(1,min(w0,bx2));

            by1 = ...
                max(1,min(h0,by1));

            by2 = ...
                max(1,min(h0,by2));


            if bx2 <= bx1

                bx1 = ...
                    round(w0*0.20);

                bx2 = ...
                    round(w0*0.80);

            end


            if by2 <= by1

                by1 = ...
                    round(h0*0.05);

                by2 = ...
                    round(h0*0.95);

            end


            bh = ...
                by2-by1;


            mid_y = ...
                by1 + ...
                round(bh*0.55);


            mid_y = ...
                max( ...
                by1+1, ...
                min(by2-1,mid_y));


            upper = ...
                imgProc( ...
                by1:mid_y, ...
                bx1:bx2,:);


            lower = ...
                imgProc( ...
                mid_y:by2, ...
                bx1:bx2,:);


            uh = ...
                size(upper,1);

            uw = ...
                size(upper,2);

            lh = ...
                size(lower,1);


            % =============================================================
            % FIXED REGION DIMENSIONS
            % =============================================================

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


            % =============================================================
            % 1. COLLAR
            % =============================================================

            crTop = ...
                max( ...
                1, ...
                round(uh*0.22));


            crBot = ...
                min( ...
                uh, ...
                round(uh*0.42));


            if crBot <= crTop

                crTop = 1;
                crBot = uh;

            end


            cr = ...
                upper( ...
                crTop:crBot,:,:);


            cr = ...
                imresize( ...
                cr, ...
                [COLLAR_H COLLAR_W]);


            crGray = ...
                adapthisteq( ...
                rgb2gray(cr), ...
                'NumTiles',[4 4], ...
                'ClipLimit',0.02);


            lbpCr = ...
                extractLBPFeatures( ...
                crGray, ...
                'CellSize',[16 16], ...
                'Radius',1, ...
                'NumNeighbors',8, ...
                'Upright',true);


            hogCr = ...
                extractHOGFeatures( ...
                crGray, ...
                'CellSize',[16 16], ...
                'BlockSize',[2 2]);


            crLab = ...
                rgb2lab(cr);


            colorCr = [ ...
                mean2(crLab(:,:,1)), ...
                mean2(crLab(:,:,2)), ...
                mean2(crLab(:,:,3)), ...
                std2(crLab(:,:,1)), ...
                std2(crLab(:,:,2)), ...
                std2(crLab(:,:,3))];


            crEdges = ...
                edge( ...
                crGray, ...
                'canny', ...
                [0.06 0.18]);


            edgeCr = ...
                sum(crEdges(:)) / ...
                max(numel(crEdges),1);


            collarFeat = [ ...
                lbpCr(:)' ...
                hogCr(:)' ...
                colorCr ...
                edgeCr];


            app.verifyFeatureSize( ...
                collarFeat, ...
                app.COLLAR_FEATURES, ...
                'Collar');


            [collarPred,collarScore] = ...
                predict( ...
                models.collarModel, ...
                collarFeat);


            collarPred = ...
                double(collarPred);


            r.hasCollar = ...
                collarPred == 1;


            if r.hasCollar

                r.collarLabel = ...
                    'Collared';

            else

                r.collarLabel = ...
                    'Not Collared';

            end


            r.collarConf = ...
                app.getBinaryConfidence( ...
                collarScore, ...
                models.collarModel.ClassNames, ...
                collarPred);


            % =============================================================
            % 2. SLEEVE
            % =============================================================

            armStart = ...
                max( ...
                1, ...
                round(uw*0.03));


            armEnd = ...
                min( ...
                uw, ...
                max( ...
                armStart+1, ...
                round(uw*0.25)));


            at = ...
                max( ...
                1, ...
                round(uh*0.22));


            ab = ...
                min( ...
                uh, ...
                round(uh*0.72));


            if ab <= at

                at = 1;
                ab = uh;

            end


            % -------------------------------------------------------------
            % LEFT ARM
            % -------------------------------------------------------------

            la = ...
                upper( ...
                at:ab, ...
                armStart:armEnd,:);


            la = ...
                imresize( ...
                la, ...
                [ARM_H ARM_W]);


            % -------------------------------------------------------------
            % RIGHT ARM
            % -------------------------------------------------------------

            rightStart = ...
                max( ...
                1, ...
                uw-armEnd+1);


            rightEnd = ...
                min( ...
                uw, ...
                uw-armStart+1);


            if rightEnd <= rightStart

                rightStart = 1;
                rightEnd = uw;

            end


            ra = ...
                upper( ...
                at:ab, ...
                rightStart:rightEnd,:);


            ra = ...
                imresize( ...
                ra, ...
                [ARM_H ARM_W]);


            % -------------------------------------------------------------
            % SKIN PERCENTAGE
            % -------------------------------------------------------------

            lhs = ...
                rgb2hsv(la);

            rhs = ...
                rgb2hsv(ra);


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


            leftSkinPct = ...
                sum(ls(:)) / ...
                max(numel(ls),1);


            rightSkinPct = ...
                sum(rs(:)) / ...
                max(numel(rs),1);


            r.armSkin = ...
                ((leftSkinPct+rightSkinPct)/2)*100;


            % -------------------------------------------------------------
            % LBP
            % -------------------------------------------------------------

            laGray = ...
                rgb2gray(la);

            raGray = ...
                rgb2gray(ra);


            lbpLa = ...
                extractLBPFeatures( ...
                laGray, ...
                'CellSize',[8 8], ...
                'Radius',1, ...
                'NumNeighbors',8, ...
                'Upright',true);


            lbpRa = ...
                extractLBPFeatures( ...
                raGray, ...
                'CellSize',[8 8], ...
                'Radius',1, ...
                'NumNeighbors',8, ...
                'Upright',true);


            % -------------------------------------------------------------
            % LAB COLOR
            % -------------------------------------------------------------

            laLab = ...
                rgb2lab(la);

            raLab = ...
                rgb2lab(ra);


            colorArm = [ ...
                mean2(laLab(:,:,1)), ...
                mean2(laLab(:,:,2)), ...
                mean2(laLab(:,:,3)), ...
                mean2(raLab(:,:,1)), ...
                mean2(raLab(:,:,2)), ...
                mean2(raLab(:,:,3))];


            sleeveFeat = [ ...
                r.armSkin ...
                lbpLa(:)' ...
                lbpRa(:)' ...
                colorArm];


            app.verifyFeatureSize( ...
                sleeveFeat, ...
                app.SLEEVE_FEATURES, ...
                'Sleeve');


            [sleevePred,sleeveScore] = ...
                predict( ...
                models.sleeveModel, ...
                sleeveFeat);


            sleevePred = ...
                double(sleevePred);


            if sleevePred == 1

                r.sleeveLabel = ...
                    'Long Sleeve';

            elseif sleevePred == 2

                r.sleeveLabel = ...
                    'Short Sleeve';

            elseif sleevePred == 3

                r.sleeveLabel = ...
                    'Sleeveless/Tank';

            else

                r.sleeveLabel = ...
                    'Unknown';

            end


            r.tankTop = ...
                sleevePred == 3;


            r.sleeveConf = ...
                app.getMulticlassConfidence( ...
                sleeveScore);


            % =============================================================
            % 3. BOTTOM
            % =============================================================

            lowerFixed = ...
                imresize( ...
                lower, ...
                [LOWER_H LOWER_W]);


            lg = ...
                adapthisteq( ...
                rgb2gray(lowerFixed), ...
                'NumTiles',[8 8], ...
                'ClipLimit',0.01);


            lbpLo = ...
                extractLBPFeatures( ...
                lg, ...
                'CellSize',[32 32], ...
                'Radius',1, ...
                'NumNeighbors',8, ...
                'Upright',true);


            lbpLoE = ...
                std(lbpLo);


            le = ...
                edge( ...
                lg, ...
                'canny', ...
                [0.05 0.12]);


            edgeLo = ...
                sum(le(:)) / ...
                max(numel(le),1);


            loLab = ...
                rgb2lab(lowerFixed);


            colorLo = [ ...
                mean2(loLab(:,:,1)), ...
                mean2(loLab(:,:,2)), ...
                mean2(loLab(:,:,3)), ...
                std2(loLab(:,:,1)), ...
                std2(loLab(:,:,2)), ...
                std2(loLab(:,:,3))];


            heightRatio = ...
                lh / max(bh,1);


            bottomFeat = [ ...
                lbpLoE ...
                lbpLo(:)' ...
                edgeLo ...
                colorLo ...
                heightRatio];


            app.verifyFeatureSize( ...
                bottomFeat, ...
                app.BOTTOM_FEATURES, ...
                'Bottom');


            [bottomPred,bottomScore] = ...
                predict( ...
                models.bottomModel, ...
                bottomFeat);


            bottomPred = ...
                double(bottomPred);


            if bottomPred == 1

                r.bottomLabel = ...
                    'Formal Trousers';

            elseif bottomPred == 2

                r.bottomLabel = ...
                    'Khakis/Chinos';

            elseif bottomPred == 3

                r.bottomLabel = ...
                    'Dark Jeans';

            elseif bottomPred == 4

                r.bottomLabel = ...
                    'Joggers/Casual';

            elseif bottomPred == 5

                r.bottomLabel = ...
                    'Shorts';

            else

                r.bottomLabel = ...
                    'Unknown';

            end


            r.isShorts = ...
                bottomPred == 5;


            r.bottomConf = ...
                app.getMulticlassConfidence( ...
                bottomScore);


            % =============================================================
            % 4. COLOR
            % =============================================================

            torsoY1 = ...
                max( ...
                1, ...
                round(uh*0.42));


            torsoX1 = ...
                max( ...
                1, ...
                round(uw*0.15));


            torsoX2 = ...
                min( ...
                uw, ...
                round(uw*0.85));


            if torsoX2 <= torsoX1

                torsoX1 = 1;
                torsoX2 = uw;

            end


            torso = ...
                upper( ...
                torsoY1:end, ...
                torsoX1:torsoX2,:);


            torso = ...
                imresize( ...
                torso, ...
                [256 128]);


            torsoLab = ...
                rgb2lab(torso);


            tL = ...
                histcounts( ...
                torsoLab(:,:,1), ...
                8, ...
                'Normalization','probability');


            tA = ...
                histcounts( ...
                torsoLab(:,:,2), ...
                8, ...
                'Normalization','probability');


            tB = ...
                histcounts( ...
                torsoLab(:,:,3), ...
                8, ...
                'Normalization','probability');


            colorFeat = ...
                [tL tA tB];


            app.verifyFeatureSize( ...
                colorFeat, ...
                app.COLOR_FEATURES, ...
                'Color');


            [colorPred,colorScore] = ...
                predict( ...
                models.colorModel, ...
                colorFeat);


            colorPred = ...
                double(colorPred);


            r.colorsOk = ...
                colorPred == 1;


            if r.colorsOk

                r.colorLabel = ...
                    'Professional';

            else

                r.colorLabel = ...
                    'Casual';

            end


            r.colorConf = ...
                app.getBinaryConfidence( ...
                colorScore, ...
                models.colorModel.ClassNames, ...
                colorPred);


            % =============================================================
            % 5. FOOTWEAR
            % =============================================================

            footStart = ...
                max( ...
                1, ...
                round(lh*0.70));


            footR = ...
                lower( ...
                footStart:lh,:,:);


            footR = ...
                imresize( ...
                footR, ...
                [FOOT_H FOOT_W]);


            fg = ...
                rgb2gray(footR);


            fe = ...
                edge( ...
                fg, ...
                'canny', ...
                [0.04 0.12]);


            feD = ...
                sum(fe(:)) / ...
                max(numel(fe),1);


            fh = ...
                rgb2hsv(footR);


            fs = ...
                fh(:,:,1)>0.01 & ...
                fh(:,:,1)<0.15 & ...
                fh(:,:,2)>0.20 & ...
                fh(:,:,2)<0.65 & ...
                fh(:,:,3)>0.25;


            fsPct = ...
                sum(fs(:)) / ...
                max(numel(fs),1)*100;


            lbpFt = ...
                extractLBPFeatures( ...
                fg, ...
                'CellSize',[8 8], ...
                'Radius',1, ...
                'NumNeighbors',8, ...
                'Upright',true);


            shoeFeat = [ ...
                feD ...
                fsPct ...
                lbpFt(:)'];


            app.verifyFeatureSize( ...
                shoeFeat, ...
                app.SHOE_FEATURES, ...
                'Footwear');


            [shoePred,shoeScore] = ...
                predict( ...
                models.shoeModel, ...
                shoeFeat);


            shoePred = ...
                double(shoePred);


            r.shoesOk = ...
                shoePred == 1;


            r.flipflop = ...
                shoePred == 0;


            if r.shoesOk

                r.shoeLabel = ...
                    'Closed Footwear';

            else

                r.shoeLabel = ...
                    'Open Footwear';

            end


            r.shoeConf = ...
                app.getBinaryConfidence( ...
                shoeScore, ...
                models.shoeModel.ClassNames, ...
                shoePred);


            % =============================================================
            % 6. HEADWEAR
            % =============================================================

            hrTop = ...
                max( ...
                1, ...
                by1-round(bh*0.12));


            headR = ...
                imgProc( ...
                hrTop:by1, ...
                bx1:bx2,:);


            headR = ...
                imresize( ...
                headR, ...
                [HEAD_H HEAD_W]);


            headGray = ...
                rgb2gray(headR);


            headEdges = ...
                edge( ...
                headGray, ...
                'canny', ...
                [0.05 0.12]);


            headED = ...
                sum(headEdges(:)) / ...
                max(numel(headEdges),1);


            lbpHead = ...
                extractLBPFeatures( ...
                headGray, ...
                'CellSize',[8 8], ...
                'Radius',1, ...
                'NumNeighbors',8, ...
                'Upright',true);


            capFeat = [ ...
                headED ...
                lbpHead(:)'];


            app.verifyFeatureSize( ...
                capFeat, ...
                app.CAP_FEATURES, ...
                'Headwear');


            [capPred,capScore] = ...
                predict( ...
                models.capModel, ...
                capFeat);


            capPred = ...
                double(capPred);


            r.hasCap = ...
                capPred == 1;


            if r.hasCap

                r.capLabel = ...
                    'Cap Detected';

            else

                r.capLabel = ...
                    'None';

            end


            r.capConf = ...
                app.getBinaryConfidence( ...
                capScore, ...
                models.capModel.ClassNames, ...
                capPred);


            % =============================================================
            % DRESS CODE DECISION
            % =============================================================

            hardV = {};
            warnings = {};

            score = 0;


            % -------------------------------------------------------------
            % HARD VIOLATIONS
            % -------------------------------------------------------------

            if r.isShorts

                hardV{end+1} = ...
                    'SHORTS';

            end


            if r.tankTop

                hardV{end+1} = ...
                    'TANK TOP / SLEEVELESS';

            end


            if r.flipflop

                hardV{end+1} = ...
                    'OPEN FOOTWEAR';

            end


            if r.hasCap

                hardV{end+1} = ...
                    'CAP / HAT';

            end


            % -------------------------------------------------------------
            % COLLAR SCORE
            % -------------------------------------------------------------

            if r.hasCollar

                score = ...
                    score + 30;

            else

                warnings{end+1} = ...
                    'No collared shirt detected';

            end


            % -------------------------------------------------------------
            % SLEEVE SCORE
            % -------------------------------------------------------------

            if ~r.tankTop

                score = ...
                    score + 20;

            end


            % -------------------------------------------------------------
            % BOTTOM SCORE
            % -------------------------------------------------------------

            if bottomPred == 1

                score = ...
                    score + 25;

            elseif bottomPred == 2

                score = ...
                    score + 22;

            elseif bottomPred == 3

                score = ...
                    score + 12;

                warnings{end+1} = ...
                    'Jeans detected';

            elseif bottomPred == 4

                score = ...
                    score + 5;

                warnings{end+1} = ...
                    'Joggers/casual bottom detected';

            elseif bottomPred == 5

                warnings{end+1} = ...
                    'Shorts detected';

            end


            % -------------------------------------------------------------
            % SHOE SCORE
            % -------------------------------------------------------------

            if r.shoesOk

                score = ...
                    score + 15;

            else

                warnings{end+1} = ...
                    'Open footwear detected';

            end


            % -------------------------------------------------------------
            % COLOR SCORE
            % -------------------------------------------------------------

            if r.colorsOk

                score = ...
                    score + 10;

            else

                score = ...
                    score + 4;

                warnings{end+1} = ...
                    'Casual colour combination';

            end


            % -------------------------------------------------------------
            % FINAL STORE
            % -------------------------------------------------------------

            r.hardViolations = ...
                hardV;


            r.warnings = ...
                warnings;


            r.compliance = ...
                min( ...
                100, ...
                round(score));


            % -------------------------------------------------------------
            % OVERALL CONFIDENCE
            % -------------------------------------------------------------

            confidences = [ ...
                r.collarConf ...
                r.sleeveConf ...
                r.bottomConf ...
                r.colorConf ...
                r.shoeConf ...
                r.capConf];


            validConf = ...
                confidences( ...
                isfinite(confidences));


            if isempty(validConf)

                r.overallConfidence = 0;

            else

                r.overallConfidence = ...
                    mean(validConf);

            end


            % -------------------------------------------------------------
            % VERDICT
            % -------------------------------------------------------------

            if ~isempty(hardV)

                r.verdict = ...
                    'INAPPROPRIATE';

            elseif r.compliance >= 60

                r.verdict = ...
                    'APPROPRIATE';

            else

                r.verdict = ...
                    'INAPPROPRIATE';

            end

        end

    end


    % =====================================================================
    % FEATURE / CONFIDENCE HELPERS
    % =====================================================================
    methods (Access = private)

        function verifyFeatureSize(~,feat,expected,name)

            actual = ...
                numel(feat);


            if actual ~= expected

                error( ...
                    '%s feature mismatch: generated %d features, model expects %d.', ...
                    name, ...
                    actual, ...
                    expected);

            end

        end


        function conf = getBinaryConfidence( ...
                ~,scores,classNames,predictedClass)

            conf = 0;


            try

                scores = ...
                    double(scores(1,:));


                classNames = ...
                    double(classNames(:)');


                idx = ...
                    find( ...
                    classNames == predictedClass, ...
                    1);


                if isempty(idx)

                    return;

                end


                if numel(scores) == 1

                    margin = ...
                        abs(scores(1));

                else

                    chosen = ...
                        scores(idx);


                    others = ...
                        scores;


                    others(idx) = [];


                    if isempty(others)

                        margin = ...
                            abs(chosen);

                    else

                        margin = ...
                            chosen - max(others);

                    end

                end


                % Convert margin to a display value
                conf = ...
                    1/(1+exp(-abs(margin)));


                conf = ...
                    max(0,min(1,conf));

            catch

                conf = 0;

            end

        end


        function conf = getMulticlassConfidence(~,scores)

            conf = 0;


            try

                scores = ...
                    double(scores(1,:));


                if isempty(scores)
                    return;
                end


                sortedScores = ...
                    sort( ...
                    scores, ...
                    'descend');


                if numel(sortedScores) >= 2

                    margin = ...
                        sortedScores(1) - ...
                        sortedScores(2);

                else

                    margin = ...
                        abs(sortedScores(1));

                end


                conf = ...
                    1/(1+exp(-abs(margin)));


                conf = ...
                    max(0,min(1,conf));

            catch

                conf = 0;

            end

        end

    end


    % =====================================================================
    % UI RESULT HELPERS
    % =====================================================================
    methods (Access = private)

        function setStatus(app,msg,color)

            app.StatusLabel.Text = ...
                msg;


            app.StatusLabel.FontColor = ...
                color;

        end


        function resetResults(app)

            app.VerdictLabel.Text = ...
                '---';


            app.VerdictLabel.FontColor = ...
                app.C_DGRAY;


            app.ScoreLabel.Text = ...
                '--- / 100';


            app.ScoreLabel.FontColor = ...
                app.C_LGRAY;


            app.WarningsArea.Value = ...
                {'Run ANALYZE ATTIRE to see results.'};


            iconProps = { ...
                'Check1Icon', ...
                'Check2Icon', ...
                'Check3Icon', ...
                'Check4Icon', ...
                'Check5Icon', ...
                'Check6Icon'};


            labelProps = { ...
                'Check1Label', ...
                'Check2Label', ...
                'Check3Label', ...
                'Check4Label', ...
                'Check5Label', ...
                'Check6Label'};


            originalLabels = { ...
                'Collared Shirt', ...
                'Sleeves Appropriate', ...
                'Bottom Wear', ...
                'Footwear', ...
                'Headwear', ...
                'Professional Colors'};


            for k = 1:6

                app.(iconProps{k}).Text = ...
                    'o';


                app.(iconProps{k}).FontColor = ...
                    app.C_DGRAY;


                app.(labelProps{k}).Text = ...
                    originalLabels{k};


                app.(labelProps{k}).FontColor = ...
                    app.C_LGRAY;

            end

        end


        function displayResults(app,r)

            % =============================================================
            % VERDICT
            % =============================================================

            if strcmp( ...
                    r.verdict, ...
                    'APPROPRIATE')

                app.VerdictLabel.Text = ...
                    '[PASS] APPROPRIATE';


                app.VerdictLabel.FontColor = ...
                    app.C_GREEN;

            else

                app.VerdictLabel.Text = ...
                    '[FAIL] INAPPROPRIATE';


                app.VerdictLabel.FontColor = ...
                    app.C_RED;

            end


            % =============================================================
            % SCORE
            % =============================================================

            app.ScoreLabel.Text = ...
                sprintf( ...
                '%d / 100', ...
                r.compliance);


            if r.compliance >= 75

                app.ScoreLabel.FontColor = ...
                    app.C_GREEN;

            elseif r.compliance >= 50

                app.ScoreLabel.FontColor = ...
                    app.C_AMBER;

            else

                app.ScoreLabel.FontColor = ...
                    app.C_RED;

            end


            % =============================================================
            % CHECKLIST
            % =============================================================

            iconProps = { ...
                'Check1Icon', ...
                'Check2Icon', ...
                'Check3Icon', ...
                'Check4Icon', ...
                'Check5Icon', ...
                'Check6Icon'};


            labelProps = { ...
                'Check1Label', ...
                'Check2Label', ...
                'Check3Label', ...
                'Check4Label', ...
                'Check5Label', ...
                'Check6Label'};


            checkPass = [ ...
                r.hasCollar; ...
                ~r.tankTop; ...
                ~r.isShorts; ...
                r.shoesOk; ...
                ~r.hasCap; ...
                r.colorsOk];


            checkText = { ...
                sprintf( ...
                    'Collar: %s', ...
                    r.collarLabel); ...

                sprintf( ...
                    'Sleeves: %s', ...
                    r.sleeveLabel); ...

                sprintf( ...
                    'Bottom: %s', ...
                    r.bottomLabel); ...

                sprintf( ...
                    'Footwear: %s', ...
                    r.shoeLabel); ...

                sprintf( ...
                    'Headwear: %s', ...
                    r.capLabel); ...

                sprintf( ...
                    'Colors: %s', ...
                    r.colorLabel)};


            for k = 1:6

                app.(labelProps{k}).Text = ...
                    checkText{k};


                if checkPass(k)

                    app.(iconProps{k}).Text = ...
                        '[OK]';


                    app.(iconProps{k}).FontColor = ...
                        app.C_GREEN;


                    app.(labelProps{k}).FontColor = ...
                        app.C_WHITE;

                else

                    app.(iconProps{k}).Text = ...
                        '[FAIL]';


                    app.(iconProps{k}).FontColor = ...
                        app.C_RED;


                    app.(labelProps{k}).FontColor = ...
                        app.C_AMBER;

                end

            end


            % =============================================================
            % WARNINGS + CONFIDENCE
            % =============================================================

            resultText = {};


            if ~isempty(r.hardViolations)

                for k = 1:numel(r.hardViolations)

                    resultText{end+1} = ...
                        ['[HARD FAIL]  ' ...
                        r.hardViolations{k}]; %#ok<AGROW>

                end

            end


            if ~isempty(r.warnings)

                for k = 1:numel(r.warnings)

                    resultText{end+1} = ...
                        ['[WARNING]  ' ...
                        r.warnings{k}]; %#ok<AGROW>

                end

            end


            resultText{end+1} = ...
                '----------------------------------------';

            resultText{end+1} = ...
                sprintf( ...
                'Overall ML confidence: %.0f%%', ...
                r.overallConfidence*100);


            if isempty(resultText)

                resultText = ...
                    {'All checks passed.'};

            end


            app.WarningsArea.Value = ...
                resultText;

        end

    end


    % =====================================================================
    % PREPROCESSING VISUALIZATION
    % =====================================================================
    methods (Access = private)

        function showPreprocessingSteps(app,img)

            if isempty(img)
                return;
            end


            if ndims(img) == 2

                img = ...
                    repmat(img,[1 1 3]);

            end


            if size(img,3) > 3

                img = ...
                    img(:,:,1:3);

            end


            if max(size(img,1),size(img,2)) > 800

                scale = ...
                    800/max(size(img,1),size(img,2));

                img = ...
                    imresize(img,scale);

            end


            [h0,w0,~] = ...
                size(img);


            % =============================================================
            % PREPROCESS
            % =============================================================

            imgProc = ...
                zeros(size(img),'uint8');


            for c = 1:3

                ch = ...
                    adapthisteq( ...
                    img(:,:,c), ...
                    'NumTiles',[8 8], ...
                    'ClipLimit',0.01);


                imgProc(:,:,c) = ...
                    imbilatfilt( ...
                    ch, ...
                    0.05, ...
                    2);

            end


            gray = ...
                rgb2gray(imgProc);


            hsvImg = ...
                rgb2hsv(imgProc);


            skin = ...
                hsvImg(:,:,1)>0.01 & ...
                hsvImg(:,:,1)<0.15 & ...
                hsvImg(:,:,2)>0.20 & ...
                hsvImg(:,:,2)<0.65 & ...
                hsvImg(:,:,3)>0.25 & ...
                hsvImg(:,:,3)<0.95;


            skin = ...
                bwareaopen( ...
                skin, ...
                800);


            skin = ...
                imclose( ...
                skin, ...
                strel('disk',5));


            % =============================================================
            % BODY REGION
            % =============================================================

            ef = ...
                edge( ...
                gray, ...
                'canny', ...
                [0.04 0.12]);


            ec = ...
                sum(ef,1);


            er = ...
                sum(ef,2);


            if max(ec)>0
                ac = find(ec>max(ec)*0.08);
            else
                ac = [];
            end


            if max(er)>0
                ar = find(er>max(er)*0.08);
            else
                ar = [];
            end


            if ~isempty(ac) && ...
                    ~isempty(ar)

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


            bx1 = max(1,min(w0,bx1));
            bx2 = max(1,min(w0,bx2));

            by1 = max(1,min(h0,by1));
            by2 = max(1,min(h0,by2));


            bh = ...
                by2-by1;


            mid_y = ...
                by1 + ...
                round(bh*0.55);


            mid_y = ...
                max(by1+1,min(by2-1,mid_y));


            upper = ...
                imgProc( ...
                by1:mid_y, ...
                bx1:bx2,:);


            lower = ...
                imgProc( ...
                mid_y:by2, ...
                bx1:bx2,:);


            uh = ...
                size(upper,1);

            uw = ...
                size(upper,2);

            lh = ...
                size(lower,1);


            % =============================================================
            % COLLAR REGION
            % =============================================================

            c1 = ...
                max(1,round(uh*0.22));

            c2 = ...
                min(uh,round(uh*0.42));


            collar = ...
                upper(c1:c2,:,:);


            collar = ...
                imresize( ...
                collar, ...
                [96 128]);


            collarGray = ...
                adapthisteq( ...
                rgb2gray(collar), ...
                'NumTiles',[4 4], ...
                'ClipLimit',0.02);


            collarEdges = ...
                edge( ...
                collarGray, ...
                'canny', ...
                [0.06 0.18]);


            % =============================================================
            % ARM
            % =============================================================

            armStart = ...
                max(1,round(uw*0.03));

            armEnd = ...
                min(uw,round(uw*0.25));


            armTop = ...
                max(1,round(uh*0.22));

            armBottom = ...
                min(uh,round(uh*0.72));


            armCrop = ...
                upper( ...
                armTop:armBottom, ...
                armStart:armEnd,:);


            armCrop = ...
                imresize( ...
                armCrop, ...
                [64 64]);


            % =============================================================
            % TORSO
            % =============================================================

            torso = ...
                upper( ...
                max(1,round(uh*0.42)):end, ...
                max(1,round(uw*0.15)): ...
                min(uw,round(uw*0.85)),:);


            torso = ...
                imresize( ...
                torso, ...
                [256 128]);


            % =============================================================
            % LOWER
            % =============================================================

            lowerFixed = ...
                imresize( ...
                lower, ...
                [256 128]);


            lowerGray = ...
                adapthisteq( ...
                rgb2gray(lowerFixed), ...
                'NumTiles',[8 8], ...
                'ClipLimit',0.01);


            % =============================================================
            % FOOT
            % =============================================================

            footStart = ...
                max(1,round(lh*0.70));


            footR = ...
                lower( ...
                footStart:end,:,:);


            footR = ...
                imresize( ...
                footR, ...
                [64 128]);


            footEdges = ...
                edge( ...
                rgb2gray(footR), ...
                'canny', ...
                [0.04 0.12]);


            % =============================================================
            % HEAD
            % =============================================================

            headTop = ...
                max( ...
                1, ...
                by1-round(bh*0.12));


            headR = ...
                imgProc( ...
                headTop:by1, ...
                bx1:bx2,:);


            headR = ...
                imresize( ...
                headR, ...
                [64 128]);


            headEdges = ...
                edge( ...
                rgb2gray(headR), ...
                'canny', ...
                [0.05 0.12]);


            % =============================================================
            % SHOW WINDOW
            % =============================================================

            FW = 1250;
            FH = 820;


            stepFig = ...
                uifigure( ...
                'Name','Preprocessing Steps', ...
                'Position',[20 10 FW FH], ...
                'Color',app.C_BG);


            uilabel( ...
                stepFig, ...
                'Text', ...
                'PREPROCESSING PIPELINE - APU DRESS CODE SYSTEM', ...
                'Position',[0 FH-30 FW 30], ...
                'FontSize',14, ...
                'FontWeight','bold', ...
                'FontColor',app.C_WHITE, ...
                'HorizontalAlignment','center', ...
                'BackgroundColor',app.C_HEADER);


            imgs = { ...
                img, ...
                imgProc, ...
                gray, ...
                skin, ...
                imgProc, ...
                collarEdges, ...
                collar, ...
                armCrop, ...
                torso, ...
                lowerGray, ...
                headEdges, ...
                footEdges};


            titles = { ...
                '1. Original', ...
                '2. CLAHE + Bilateral', ...
                '3. Grayscale', ...
                '4. Skin Mask', ...
                '5. Body Region', ...
                '6. Collar Edges', ...
                '7. Collar Crop', ...
                '8. Sleeve Crop', ...
                '9. Torso Crop', ...
                '10. Bottom Region', ...
                '11. Headwear Edges', ...
                '12. Footwear Edges'};


            PW = 290;
            PH = 210;
            GAP = 20;


            rowStarts = ...
                [520 275 30];


            axArray = ...
                cell(1,12);


            for k = 1:12

                col = ...
                    mod(k-1,4);


                row = ...
                    floor((k-1)/4);


                px = ...
                    GAP + ...
                    col*(PW+GAP);


                py = ...
                    rowStarts(row+1);


                axArray{k} = ...
                    uiaxes(stepFig);


                axArray{k}.Position = ...
                    [px py PW PH];


                axArray{k}.XTick = [];
                axArray{k}.YTick = [];


                imshow( ...
                    imgs{k}, ...
                    'Parent', ...
                    axArray{k});


                uilabel( ...
                    stepFig, ...
                    'Text',titles{k}, ...
                    'Position',[px py-20 PW 18], ...
                    'FontSize',10, ...
                    'FontWeight','bold', ...
                    'FontColor',app.C_GOLD, ...
                    'HorizontalAlignment','center', ...
                    'BackgroundColor',app.C_PANEL);

            end


            % =============================================================
            % BODY BOX OVERLAY
            % =============================================================

            hold( ...
                axArray{5}, ...
                'on');


            rectangle( ...
                axArray{5}, ...
                'Position',[ ...
                bx1 ...
                by1 ...
                bx2-bx1 ...
                bh], ...
                'EdgeColor','g', ...
                'LineWidth',2);


            plot( ...
                axArray{5}, ...
                [1 w0], ...
                [mid_y mid_y], ...
                'r--', ...
                'LineWidth',1);


            hold( ...
                axArray{5}, ...
                'off');

        end

    end


    % =====================================================================
    % APP LIFECYCLE
    % =====================================================================
    methods (Access = public)

        function app = APU_DressCode_ML_App

            createComponents(app);


            registerApp( ...
                app, ...
                app.UIFigure);


            movegui( ...
                app.UIFigure, ...
                'center');


            app.UIFigure.Visible = ...
                'on';


            % -------------------------------------------------------------
            % LOAD MODELS AT START
            % -------------------------------------------------------------

            try

                app.loadModels();


                app.setStatus( ...
                    'Models loaded successfully - Ready', ...
                    app.C_GREEN);

            catch ME

                app.setStatus( ...
                    ['Model error: ' ME.message], ...
                    app.C_RED);

            end


            if nargout == 0

                clear app;

            end

        end


        function delete(app)

            try

                app.stopWebcam();

            catch
            end


            try

                if ~isempty(app.UIFigure) && ...
                        isvalid(app.UIFigure)

                    delete(app.UIFigure);

                end

            catch
            end

        end

    end

end