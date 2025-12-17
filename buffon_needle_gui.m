%% BUFFON'S NEEDLE - PI ESTIMATION (IMPROVED FOR WOODEN TOOTHPICKS)
% This version can detect wooden/beige colored needles on white background
% Run: buffon_needle_gui

function buffon_needle_gui()
    fig = figure('Name', 'Buffon''s Needle - Pi Estimation', ...
                 'NumberTitle', 'off', ...
                 'Position', [100, 100, 1200, 800], ...
                 'MenuBar', 'none', ...
                 'ToolBar', 'none', ...
                 'Color', [0.94 0.94 0.94]);
    
    setappdata(fig, 'results', struct());
    tabgroup = uitabgroup(fig, 'Position', [0.01 0.01 0.98 0.98]);
    
    tab1 = uitab(tabgroup, 'Title', 'Simulation');
    tab2 = uitab(tabgroup, 'Title', 'Image Analysis');
    tab3 = uitab(tabgroup, 'Title', 'Results & Statistics');
    tab4 = uitab(tabgroup, 'Title', 'Theory & Help');
    
    buildSimulationTab(tab1, fig);
    buildImageAnalysisTab(tab2, fig);
    buildResultsTab(tab3, fig);
    buildHelpTab(tab4);
end

%% BUILD SIMULATION TAB
function buildSimulationTab(tab, fig)
    cp = uipanel(tab, 'Title', 'Simulation Parameters', 'Position', [0.01 0.01 0.25 0.98]);
    h = struct();
    uicontrol(cp, 'Style', 'text', 'String', 'Number of Needles (N):', 'Units', 'normalized', 'Position', [0.05 0.92 0.9 0.04], 'HorizontalAlignment', 'left');
    h.numNeedles = uicontrol(cp, 'Style', 'edit', 'String', '1000', 'Units', 'normalized', 'Position', [0.05 0.88 0.9 0.04]);
    uicontrol(cp, 'Style', 'text', 'String', 'Line Spacing (d):', 'Units', 'normalized', 'Position', [0.05 0.82 0.9 0.04], 'HorizontalAlignment', 'left');
    h.lineSpacing = uicontrol(cp, 'Style', 'edit', 'String', '2', 'Units', 'normalized', 'Position', [0.05 0.78 0.9 0.04]);
    uicontrol(cp, 'Style', 'text', 'String', 'Needle Length (l <= d):', 'Units', 'normalized', 'Position', [0.05 0.72 0.9 0.04], 'HorizontalAlignment', 'left');
    h.needleLength = uicontrol(cp, 'Style', 'edit', 'String', '1', 'Units', 'normalized', 'Position', [0.05 0.68 0.9 0.04]);
    h.animate = uicontrol(cp, 'Style', 'checkbox', 'String', 'Animate (slower)', 'Units', 'normalized', 'Position', [0.05 0.62 0.9 0.04], 'Value', 0);
    h.showConv = uicontrol(cp, 'Style', 'checkbox', 'String', 'Show Convergence Plot', 'Units', 'normalized', 'Position', [0.05 0.57 0.9 0.04], 'Value', 1);
    vp = uipanel(tab, 'Title', 'Visualization', 'Position', [0.27 0.01 0.72 0.98]);
    h.mainAxes = axes('Parent', vp, 'Position', [0.05 0.35 0.9 0.6]);
    h.convAxes = axes('Parent', vp, 'Position', [0.05 0.05 0.9 0.25]);
    uicontrol(cp, 'Style', 'text', 'String', 'Results:', 'Units', 'normalized', 'Position', [0.05 0.22 0.9 0.04], 'HorizontalAlignment', 'left', 'FontWeight', 'bold');
    h.resultsText = uicontrol(cp, 'Style', 'text', 'String', 'Run simulation to see results...', 'Units', 'normalized', 'Position', [0.05 0.02 0.9 0.20], 'HorizontalAlignment', 'left', 'BackgroundColor', 'white');
    setappdata(fig, 'simHandles', h);
    uicontrol(cp, 'Style', 'pushbutton', 'String', 'Run Simulation', 'Units', 'normalized', 'Position', [0.05 0.48 0.9 0.06], 'BackgroundColor', [0.2 0.6 0.2], 'ForegroundColor', 'white', 'FontWeight', 'bold', 'Callback', @(~,~) runSim(fig));
    uicontrol(cp, 'Style', 'text', 'String', 'Quick Simulations:', 'Units', 'normalized', 'Position', [0.05 0.40 0.9 0.04], 'HorizontalAlignment', 'left', 'FontWeight', 'bold');
    uicontrol(cp, 'Style', 'pushbutton', 'String', '100', 'Units', 'normalized', 'Position', [0.05 0.35 0.22 0.05], 'Callback', @(~,~) quickRun(fig, 100));
    uicontrol(cp, 'Style', 'pushbutton', 'String', '1K', 'Units', 'normalized', 'Position', [0.28 0.35 0.22 0.05], 'Callback', @(~,~) quickRun(fig, 1000));
    uicontrol(cp, 'Style', 'pushbutton', 'String', '10K', 'Units', 'normalized', 'Position', [0.51 0.35 0.22 0.05], 'Callback', @(~,~) quickRun(fig, 10000));
    uicontrol(cp, 'Style', 'pushbutton', 'String', '100K', 'Units', 'normalized', 'Position', [0.74 0.35 0.22 0.05], 'Callback', @(~,~) quickRun(fig, 100000));
end

%% BUILD IMAGE ANALYSIS TAB  
function buildImageAnalysisTab(tab, fig)
    cp = uipanel(tab, 'Title', 'Image Analysis Controls', 'Position', [0.01 0.01 0.25 0.98]);
    ih = struct();
    uicontrol(cp, 'Style', 'text', 'String', '--- Detection Parameters ---', 'Units', 'normalized', 'Position', [0.05 0.78 0.9 0.04], 'FontWeight', 'bold');
    uicontrol(cp, 'Style', 'text', 'String', 'Line Color:', 'Units', 'normalized', 'Position', [0.05 0.73 0.4 0.04], 'HorizontalAlignment', 'left');
    ih.lineColor = uicontrol(cp, 'Style', 'popupmenu', 'String', {'Black/Gray', 'Blue', 'Red', 'Green', 'Auto'}, 'Units', 'normalized', 'Position', [0.45 0.73 0.5 0.04], 'Value', 1);
    uicontrol(cp, 'Style', 'text', 'String', 'Needle Color:', 'Units', 'normalized', 'Position', [0.05 0.68 0.4 0.04], 'HorizontalAlignment', 'left');
    ih.needleColor = uicontrol(cp, 'Style', 'popupmenu', 'String', {'Wood/Beige', 'Red', 'Blue', 'Green', 'Yellow', 'Auto'}, 'Units', 'normalized', 'Position', [0.45 0.68 0.5 0.04], 'Value', 1);
    uicontrol(cp, 'Style', 'text', 'String', 'Detection Sensitivity:', 'Units', 'normalized', 'Position', [0.05 0.62 0.9 0.04], 'HorizontalAlignment', 'left');
    ih.threshold = uicontrol(cp, 'Style', 'slider', 'Units', 'normalized', 'Position', [0.05 0.58 0.9 0.03], 'Min', 0, 'Max', 1, 'Value', 0.5);
    uicontrol(cp, 'Style', 'text', 'String', 'Min Needle Length (px):', 'Units', 'normalized', 'Position', [0.05 0.52 0.9 0.04], 'HorizontalAlignment', 'left');
    ih.minLength = uicontrol(cp, 'Style', 'edit', 'String', '50', 'Units', 'normalized', 'Position', [0.05 0.48 0.9 0.04]);
    uicontrol(cp, 'Style', 'text', 'String', 'Known Line Spacing (px):', 'Units', 'normalized', 'Position', [0.05 0.42 0.9 0.04], 'HorizontalAlignment', 'left');
    ih.knownSpacing = uicontrol(cp, 'Style', 'edit', 'String', '', 'Units', 'normalized', 'Position', [0.05 0.38 0.9 0.04]);
    uicontrol(cp, 'Style', 'text', 'String', 'Known Needle Length (px):', 'Units', 'normalized', 'Position', [0.05 0.32 0.9 0.04], 'HorizontalAlignment', 'left');
    ih.knownNeedleLen = uicontrol(cp, 'Style', 'edit', 'String', '', 'Units', 'normalized', 'Position', [0.05 0.28 0.9 0.04]);
    ih.imgResultsText = uicontrol(cp, 'Style', 'text', 'String', 'Import an image to analyze...', 'Units', 'normalized', 'Position', [0.05 0.02 0.9 0.14], 'HorizontalAlignment', 'left', 'BackgroundColor', 'white');
    ip = uipanel(tab, 'Title', 'Image Analysis', 'Position', [0.27 0.01 0.72 0.98]);
    ih.origAxes = axes('Parent', ip, 'Position', [0.02 0.52 0.47 0.45]);
    ih.procAxes = axes('Parent', ip, 'Position', [0.51 0.52 0.47 0.45]);
    ih.resultAxes = axes('Parent', ip, 'Position', [0.02 0.02 0.96 0.45]);
    setappdata(fig, 'imgHandles', ih);
    uicontrol(cp, 'Style', 'pushbutton', 'String', 'Import Image', 'Units', 'normalized', 'Position', [0.05 0.92 0.9 0.06], 'BackgroundColor', [0.2 0.4 0.8], 'ForegroundColor', 'white', 'FontWeight', 'bold', 'Callback', @(~,~) loadImage(fig));
    uicontrol(cp, 'Style', 'pushbutton', 'String', 'Generate Test Image', 'Units', 'normalized', 'Position', [0.05 0.85 0.9 0.05], 'Callback', @(~,~) genTestImage(fig));
    uicontrol(cp, 'Style', 'pushbutton', 'String', 'Analyze Image', 'Units', 'normalized', 'Position', [0.05 0.18 0.9 0.06], 'BackgroundColor', [0.8 0.4 0.2], 'ForegroundColor', 'white', 'FontWeight', 'bold', 'Callback', @(~,~) analyzeImg(fig));
end

%% BUILD RESULTS TAB
function buildResultsTab(tab, fig)
    rh = struct();
    sp = uipanel(tab, 'Title', 'Statistical Analysis', 'Position', [0.01 0.5 0.48 0.49]);
    rh.statsText = uicontrol(sp, 'Style', 'text', 'String', 'Run simulations to see statistics...', 'Units', 'normalized', 'Position', [0.02 0.02 0.96 0.96], 'HorizontalAlignment', 'left', 'FontName', 'Courier', 'BackgroundColor', 'white');
    hp = uipanel(tab, 'Title', 'Simulation History', 'Position', [0.5 0.5 0.49 0.49]);
    rh.historyTable = uitable(hp, 'Units', 'normalized', 'Position', [0.02 0.02 0.96 0.96], 'ColumnName', {'N', 'K', 'Pi Est.', 'Error (%)', 'Time'}, 'ColumnWidth', {60, 60, 80, 70, 60});
    compPanel = uipanel(tab, 'Title', 'Accuracy Comparison', 'Position', [0.01 0.01 0.98 0.48]);
    rh.compAxes = axes('Parent', compPanel, 'Position', [0.05 0.1 0.9 0.85]);
    setappdata(fig, 'resHandles', rh);
    uicontrol(tab, 'Style', 'pushbutton', 'String', 'Export Results', 'Units', 'normalized', 'Position', [0.85 0.92 0.12 0.05], 'Callback', @(~,~) exportRes(fig));
end

%% BUILD HELP TAB
function buildHelpTab(tab)
    helpStr = sprintf(['BUFFON''S NEEDLE PROBLEM\n=======================\n\n' ...
        'THEORY:\nParallel lines with spacing d. Needle length l (l <= d).\nProbability of crossing: P = 2l/(pi*d)\n\n' ...
        'PI ESTIMATION:\nThrow N needles, K cross a line.\npi = (2*l*N) / (d*K)\n\n' ...
        'SIMULATION TAB:\n- Set N, d, l parameters\n- Run simulation\n- Watch convergence plot\n\n' ...
        'IMAGE ANALYSIS TAB:\n- Click "Import Image" to load a photo\n- Select "Wood/Beige" for toothpicks\n- Select "Black/Gray" for pencil lines\n- Click "Analyze Image"\n\n' ...
        'TIPS FOR REAL IMAGES:\n- Use contrasting colors\n- Take photo from directly above\n- Good lighting, no shadows\n- Enter known d and l for accuracy']);
    uicontrol(tab, 'Style', 'text', 'String', helpStr, 'Units', 'normalized', 'Position', [0.02 0.02 0.96 0.96], 'HorizontalAlignment', 'left', 'FontName', 'Courier', 'FontSize', 11, 'BackgroundColor', 'white');
end

%% SIMULATION CALLBACKS
function runSim(fig)
    h = getappdata(fig, 'simHandles');
    N = round(str2double(get(h.numNeedles, 'String')));
    d = str2double(get(h.lineSpacing, 'String'));
    l = str2double(get(h.needleLength, 'String'));
    doAnimate = get(h.animate, 'Value');
    showConv = get(h.showConv, 'Value');
    if isnan(N) || isnan(d) || isnan(l) || N<=0 || d<=0 || l<=0
        errordlg('Enter valid positive numbers.', 'Input Error'); return;
    end
    if l > d
        errordlg('Needle length must be <= line spacing.', 'Input Error'); return;
    end
    tic;
    x = (d/2) * rand(N, 1);
    theta = pi * rand(N, 1);
    halfProj = (l/2) * sin(theta);
    cross = x <= halfProj;
    K = sum(cross);
    if K > 0, piEst = (2*l*N) / (d*K); else, piEst = Inf; end
    cumCross = cumsum(cross);
    piHist = nan(N, 1);
    for i = 1:N
        if cumCross(i) > 0
            piHist(i) = (2*l*i) / (d*cumCross(i));
        end
    end
    elapsed = toc;
    cla(h.mainAxes); cla(h.convAxes);
    numLines = min(15, ceil(sqrt(N)/5) + 2);
    axes(h.mainAxes); hold on;
    for i = 0:numLines
        plot([0, numLines*d], [i*d, i*d], 'b-', 'LineWidth', 1.5);
    end
    cx = d + (numLines*d - 2*d) * rand(N,1);
    cy = randi([0, numLines-1], N, 1) * d + x;
    ddx = (l/2) * cos(theta);
    ddy = (l/2) * sin(theta);
    maxDisp = min(N, 3000);
    ncIdx = find(~cross, maxDisp);
    cIdx = find(cross, maxDisp);
    if doAnimate && N <= 300
        for i = 1:N
            if cross(i), col='r'; lw=1.5; else, col=[0.3 0.7 0.3]; lw=0.5; end
            plot([cx(i)-ddx(i), cx(i)+ddx(i)], [cy(i)-ddy(i), cy(i)+ddy(i)], 'Color', col, 'LineWidth', lw);
            if mod(i,10)==0, drawnow; end
        end
    else
        for i = ncIdx', plot([cx(i)-ddx(i), cx(i)+ddx(i)], [cy(i)-ddy(i), cy(i)+ddy(i)], 'Color', [0.3 0.7 0.3], 'LineWidth', 0.5); end
        for i = cIdx', plot([cx(i)-ddx(i), cx(i)+ddx(i)], [cy(i)-ddy(i), cy(i)+ddy(i)], 'r-', 'LineWidth', 1.5); end
    end
    hold off; axis equal; xlim([0, numLines*d]); ylim([0, numLines*d]); xlabel('x'); ylabel('y');
    title(sprintf('N=%d, K=%d (red=crossing)', N, K));
    if showConv
        axes(h.convAxes); hold on;
        validIdx = find(~isnan(piHist));
        if ~isempty(validIdx)
            plot(validIdx, piHist(validIdx), 'b-', 'LineWidth', 1);
            plot([1, N], [pi, pi], 'r--', 'LineWidth', 2);
        end
        hold off; xlabel('Throws'); ylabel('Estimated pi'); title('Convergence to pi');
        legend({'Estimate', 'Actual pi'}, 'Location', 'northeast'); xlim([1, N]); ylim([2.5, 4]); grid on;
    end
    drawnow;
    errPct = abs(piEst - pi) / pi * 100;
    resStr = sprintf('N: %d\nK: %d\nRate: %.4f\n-----------\npi est: %.6f\nActual: %.6f\nError: %.4f%%\nTime: %.3fs', N, K, K/N, piEst, pi, errPct, elapsed);
    set(h.resultsText, 'String', resStr);
    results = getappdata(fig, 'results');
    if ~isfield(results, 'history'), results.history = []; end
    results.history = [results.history; N, K, piEst, errPct, elapsed];
    setappdata(fig, 'results', results);
    updateResTab(fig);
end

function quickRun(fig, N)
    h = getappdata(fig, 'simHandles');
    set(h.numNeedles, 'String', num2str(N));
    if N > 300, set(h.animate, 'Value', 0); end
    runSim(fig);
end

%% IMAGE ANALYSIS CALLBACKS
function loadImage(fig)
    [fn, pn] = uigetfile({'*.jpg;*.jpeg;*.png;*.bmp;*.tiff;*.tif', 'Image Files'; '*.*', 'All Files'}, 'Select Buffon Needle Image');
    if fn == 0, return; end
    img = imread(fullfile(pn, fn));
    setappdata(fig, 'currentImage', img);
    ih = getappdata(fig, 'imgHandles');
    axes(ih.origAxes); imshow(img); title(ih.origAxes, ['Loaded: ' fn]);
    set(ih.imgResultsText, 'String', sprintf('Image loaded: %s\nSize: %dx%d\n\nClick "Analyze Image"', fn, size(img,2), size(img,1)));
end

function genTestImage(fig)
    imgH = 600; imgW = 800; dPx = 80; lPx = 60; nNeedles = 50;
    img = ones(imgH, imgW, 3);
    for i = 0:ceil(imgH/dPx)
        y = round(i * dPx);
        if y > 0 && y <= imgH
            yr = max(1,y-1):min(imgH,y+1);
            img(yr, :, 1) = 0.2; img(yr, :, 2) = 0.2; img(yr, :, 3) = 0.2;
        end
    end
    K = 0;
    for n = 1:nNeedles
        cx = randi([lPx+10, imgW-lPx-10]); cy = randi([lPx+10, imgH-lPx-10]); theta = pi * rand();
        ddx = round((lPx/2)*cos(theta)); ddy = round((lPx/2)*sin(theta));
        nearestLine = round(cy/dPx)*dPx;
        if abs(cy - nearestLine) <= (lPx/2)*abs(sin(theta)), K = K + 1; end
        img = drawLineOnImg(img, cx-ddx, cy-ddy, cx+ddx, cy+ddy, [0.85 0.7 0.5], 2);
    end
    img = uint8(img * 255);
    setappdata(fig, 'currentImage', img);
    ih = getappdata(fig, 'imgHandles');
    axes(ih.origAxes); imshow(img); title(ih.origAxes, sprintf('Test Image (N=%d)', nNeedles));
    if K > 0, piAct = (2*lPx*nNeedles)/(dPx*K); else, piAct = Inf; end
    set(ih.imgResultsText, 'String', sprintf('Generated: N=%d, K=%d\nd=%d px, l=%d px\nGround truth pi=%.4f\n\nClick "Analyze"', nNeedles, K, dPx, lPx, piAct));
end

function img = drawLineOnImg(img, x1, y1, x2, y2, col, thick)
    [hh, ww, ~] = size(img);
    steps = max(abs(x2-x1), abs(y2-y1)) * 2;
    if steps == 0, return; end
    for t = linspace(0, 1, steps)
        xx = round(x1 + t*(x2-x1)); yy = round(y1 + t*(y2-y1));
        for ox = -thick:thick
            for oy = -thick:thick
                if ox^2+oy^2 <= thick^2
                    px = xx+ox; py = yy+oy;
                    if px>=1 && px<=ww && py>=1 && py<=hh, img(py, px, :) = col; end
                end
            end
        end
    end
end

function analyzeImg(fig)
    img = getappdata(fig, 'currentImage');
    if isempty(img), errordlg('Import an image first.', 'No Image'); return; end
    ih = getappdata(fig, 'imgHandles');
    sensitivity = get(ih.threshold, 'Value');
    minLen = str2double(get(ih.minLength, 'String'));
    lineColIdx = get(ih.lineColor, 'Value');
    needleColIdx = get(ih.needleColor, 'Value');
    
    lineCols = {'Black', 'Blue', 'Red', 'Green', 'Auto'};
    needleCols = {'Wood', 'Red', 'Blue', 'Green', 'Yellow', 'Auto'};
    
    [~, linePos, dEst] = detectLinesInImg(img, lineCols{lineColIdx}, sensitivity);
    [~, needleData] = detectNeedlesInImg(img, needleCols{needleColIdx}, sensitivity, minLen);
    [N, K, crossDet] = countCross(needleData, linePos);
    
    dKnown = str2double(get(ih.knownSpacing, 'String'));
    lKnown = str2double(get(ih.knownNeedleLen, 'String'));
    if isnan(dKnown) || dKnown <= 0, dKnown = dEst; end
    if isnan(lKnown) || lKnown <= 0
        if ~isempty(needleData), lKnown = mean([needleData.length]); else, lKnown = dKnown / 2; end
    end
    if K > 0, piEst = (2*lKnown*N) / (dKnown*K); else, piEst = Inf; end
    
    axes(ih.procAxes); imshow(img); hold on;
    for lp = linePos', plot([1, size(img,2)], [lp, lp], 'c-', 'LineWidth', 2); end
    for i = 1:length(needleData)
        nd = needleData(i);
        if i <= length(crossDet) && crossDet(i), col = 'r'; lw = 3; else, col = 'g'; lw = 2; end
        plot([nd.x1, nd.x2], [nd.y1, nd.y2], col, 'LineWidth', lw);
        plot(nd.cx, nd.cy, 'yo', 'MarkerSize', 6, 'MarkerFaceColor', 'y');
    end
    hold off; title(ih.procAxes, sprintf('Detected: %d lines, %d needles (%d cross)', length(linePos), N, K));
    
    axes(ih.resultAxes); cla; bar([N, K, N-K], 'FaceColor', [0.3 0.5 0.8]);
    set(gca, 'XTickLabel', {'Total (N)', 'Crossings (K)', 'No Cross'}); ylabel('Count');
    if isfinite(piEst), title(sprintf('pi = %.6f (Error: %.2f%%)', piEst, abs(piEst-pi)/pi*100));
    else, title('No crossings - cannot estimate pi'); end
    grid on;
    
    if isfinite(piEst)
        resStr = sprintf('Lines: %d\nd: %.1f px\nNeedles: %d\nl: %.1f px\nK: %d\n------\npi: %.6f\nError: %.2f%%', length(linePos), dKnown, N, lKnown, K, piEst, abs(piEst-pi)/pi*100);
    else
        resStr = sprintf('Lines: %d\nNeedles: %d\nK: %d\n------\nCannot estimate pi', length(linePos), N, K);
    end
    set(ih.imgResultsText, 'String', resStr);
end

function [mask, linePos, dEst] = detectLinesInImg(img, colType, sensitivity)
    [hh, ~, c] = size(img);
    if c == 1, gray = img; else, gray = rgb2gray(img); end
    gray = double(gray);
    
    switch colType
        case 'Black'
            threshold = 100 + (1-sensitivity) * 80;
            colMask = gray < threshold;
        case 'Blue'
            if c == 3
                colMask = img(:,:,3) > img(:,:,1)+20 & img(:,:,3) > img(:,:,2)+20;
            else
                colMask = gray < 128;
            end
        case 'Red'
            if c == 3
                colMask = img(:,:,1) > img(:,:,2)+20 & img(:,:,1) > img(:,:,3)+20;
            else
                colMask = gray < 128;
            end
        case 'Green'
            if c == 3
                colMask = img(:,:,2) > img(:,:,1)+20 & img(:,:,2) > img(:,:,3)+20;
            else
                colMask = gray < 128;
            end
        otherwise
            colMask = gray < 120;
    end
    
    hProj = sum(double(colMask), 2);
    hSmooth = movmean(hProj, 7);
    
    if max(hSmooth) > 0
        peakThresh = max(hSmooth) * (0.2 + 0.3 * sensitivity);
        [~, linePos] = findpeaks(hSmooth, 'MinPeakHeight', peakThresh, 'MinPeakDistance', 30);
    else
        linePos = [];
    end
    
    if length(linePos) > 1
        dEst = median(diff(sort(linePos)));
    else
        dEst = hh / 6;
    end
    
    mask = colMask;
end

function [mask, needleData] = detectNeedlesInImg(img, colType, sensitivity, minLen)
    [~, ~, c] = size(img);
    if c == 1, gray = double(img); else, gray = double(rgb2gray(img)); end
    
    switch colType
        case 'Wood'
            if c == 3
                R = double(img(:,:,1));
                G = double(img(:,:,2));
                B = double(img(:,:,3));
                notTooWhite = gray < (240 - sensitivity * 30);
                notTooBlack = gray > (80 + sensitivity * 40);
                warmTone = (R > B + 5) | (G > B + 5);
                colMask = notTooWhite & notTooBlack & warmTone;
                beigeR = R > 150 & R < 250;
                beigeG = G > 120 & G < 220;
                beigeB = B > 80 & B < 180;
                beigeMask = beigeR & beigeG & beigeB & (R > B + 20);
                colMask = colMask | beigeMask;
            else
                colMask = gray > 100 & gray < 220;
            end
        case 'Red'
            if c == 3
                colMask = img(:,:,1) > img(:,:,2)+30 & img(:,:,1) > img(:,:,3)+30;
            else
                colMask = gray > 128;
            end
        case 'Blue'
            if c == 3
                colMask = img(:,:,3) > img(:,:,1)+30 & img(:,:,3) > img(:,:,2)+30;
            else
                colMask = gray > 128;
            end
        case 'Green'
            if c == 3
                colMask = img(:,:,2) > img(:,:,1)+30 & img(:,:,2) > img(:,:,3)+30;
            else
                colMask = gray > 128;
            end
        case 'Yellow'
            if c == 3
                colMask = img(:,:,1)>150 & img(:,:,2)>150 & img(:,:,3)<120;
            else
                colMask = gray > 180;
            end
        otherwise
            if c == 3
                notWhite = gray < 230;
                notBlack = gray > 60;
                colMask = notWhite & notBlack;
            else
                colMask = gray > 60 & gray < 230;
            end
    end
    
    colMask = bwareaopen(colMask, round(minLen));
    se = strel('line', 5, 0);
    colMask = imclose(colMask, se);
    se = strel('line', 5, 90);
    colMask = imclose(colMask, se);
    
    [H, T, R] = hough(colMask, 'RhoResolution', 1, 'Theta', -90:0.5:89.5);
    
    if max(H(:)) > 0
        numPeaks = min(100, round(50 + sensitivity * 50));
        peaks = houghpeaks(H, numPeaks, 'Threshold', ceil(0.2 * max(H(:))));
    else
        peaks = [];
    end
    
    needleData = struct('x1',{},'y1',{},'x2',{},'y2',{},'cx',{},'cy',{},'length',{});
    
    if ~isempty(peaks)
        lines = houghlines(colMask, T, R, peaks, 'FillGap', 15, 'MinLength', minLen);
        for k = 1:length(lines)
            x1 = lines(k).point1(1); y1 = lines(k).point1(2);
            x2 = lines(k).point2(1); y2 = lines(k).point2(2);
            len = sqrt((x2-x1)^2 + (y2-y1)^2);
            if len >= minLen
                isDuplicate = false;
                cx_new = (x1+x2)/2;
                cy_new = (y1+y2)/2;
                for j = 1:length(needleData)
                    dist = sqrt((needleData(j).cx - cx_new)^2 + (needleData(j).cy - cy_new)^2);
                    if dist < minLen/2
                        isDuplicate = true;
                        break;
                    end
                end
                if ~isDuplicate
                    idx = length(needleData) + 1;
                    needleData(idx).x1 = x1; needleData(idx).y1 = y1;
                    needleData(idx).x2 = x2; needleData(idx).y2 = y2;
                    needleData(idx).cx = cx_new;
                    needleData(idx).cy = cy_new;
                    needleData(idx).length = len;
                end
            end
        end
    end
    
    mask = colMask;
end

function [N, K, crossDet] = countCross(needleData, linePos)
    N = length(needleData); 
    crossDet = false(N, 1);
    if N == 0 || isempty(linePos), K = 0; return; end
    
    for i = 1:N
        nd = needleData(i);
        y1 = nd.y1;
        y2 = nd.y2;
        for lp = linePos'
            tolerance = 5;
            if (min(y1,y2) - tolerance <= lp) && (max(y1,y2) + tolerance >= lp)
                crossDet(i) = true;
                break;
            end
        end
    end
    K = sum(crossDet);
end

%% RESULTS TAB FUNCTIONS
function updateResTab(fig)
    results = getappdata(fig, 'results'); rh = getappdata(fig, 'resHandles');
    if isempty(rh), return; end
    if ~isfield(results, 'history') || isempty(results.history), return; end
    hist = results.history;
    tData = cell(size(hist,1), 5);
    for i = 1:size(hist,1)
        tData{i,1} = hist(i,1); tData{i,2} = hist(i,2);
        tData{i,3} = sprintf('%.6f', hist(i,3)); tData{i,4} = sprintf('%.4f', hist(i,4)); tData{i,5} = sprintf('%.3f', hist(i,5));
    end
    set(rh.historyTable, 'Data', tData);
    piEsts = hist(:,3); valid = piEsts(isfinite(piEsts));
    if ~isempty(valid)
        statsStr = sprintf(['STATS\n=====\nSims: %d\nTotal N: %d\nTotal K: %d\n\nPi estimates:\nMean: %.6f\nStd: %.6f\n\nActual pi: %.6f\nMean Err: %.4f%%'], ...
            size(hist,1), sum(hist(:,1)), sum(hist(:,2)), mean(valid), std(valid), pi, mean(hist(:,4)));
        set(rh.statsText, 'String', statsStr);
        axes(rh.compAxes); cla; hold on;
        scatter(hist(:,1), valid, 50, 'b', 'filled');
        plot([min(hist(:,1)), max(hist(:,1))], [pi, pi], 'r--', 'LineWidth', 2);
        hold off; xlabel('N'); ylabel('Estimated pi'); title('Pi vs N');
        legend({'Estimates', 'Actual pi'}, 'Location', 'northeast'); grid on; ylim([2.5, 4]);
        if max(hist(:,1)) > 10*min(hist(:,1)), set(gca, 'XScale', 'log'); end
    end
end

function exportRes(fig)
    results = getappdata(fig, 'results');
    if ~isfield(results, 'history') || isempty(results.history), errordlg('No results.', 'Error'); return; end
    [fn, pn] = uiputfile({'*.csv', 'CSV'; '*.mat', 'MAT'}, 'Export');
    if fn == 0, return; end
    fp = fullfile(pn, fn);
    if endsWith(fn, '.csv')
        fid = fopen(fp, 'w'); fprintf(fid, 'N,K,Pi,Error,Time\n');
        for i = 1:size(results.history, 1), fprintf(fid, '%d,%d,%.6f,%.4f,%.3f\n', results.history(i,:)); end
        fclose(fid);
    else, save(fp, 'results');
    end
    msgbox(sprintf('Exported to:\n%s', fp), 'Done');
end