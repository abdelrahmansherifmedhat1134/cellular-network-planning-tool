function cellularPlanningGUI()
% CELLULARPLANNINGGUI Interactive MATLAB GUI for Part A Cellular Network Planning.
% Wraps planCellularNetwork.m (Requirements 1-6) into a polished desktop interface
% (Requirement 7) with an extra interactive Hexagonal Cell & Cluster Structure Diagram.
%
% Dependencies (must be in the same MATLAB folder or on the MATLAB path):
%   - planCellularNetwork.m
%   - getErlangB_A_fzero.m
%
% Usage:
%   cellularPlanningGUI

    %% 1. Main Window & Top-Level Grid Layout
    fig = uifigure('Name', 'Cellular Network Planning Tool (Part A - ECE451s / ECE353s)', ...
                   'Position', [70, 50, 1260, 740], ...
                   'Color', [0.95, 0.96, 0.98]);

    mainGrid = uigridlayout(fig, [1, 2]);
    mainGrid.ColumnWidth   = {350, '1x'};
    mainGrid.Padding       = [14, 14, 14, 14];
    mainGrid.ColumnSpacing = 14;

    %% 2. Left Column: Inputs + Fixed Specifications
    leftGrid = uigridlayout(mainGrid, [2, 1]);
    leftGrid.RowHeight  = {'4x', '3x'};
    leftGrid.Padding    = [0, 0, 0, 0];
    leftGrid.RowSpacing = 12;

    % --- Input Parameters Panel ---
    inputPanel = uipanel(leftGrid, ...
                         'Title', 'System Input Parameters', ...
                         'FontWeight', 'bold', ...
                         'FontSize', 12, ...
                         'BackgroundColor', [1, 1, 1], ...
                         'ForegroundColor', [0.11, 0.21, 0.36]);

    inGrid = uigridlayout(inputPanel, [7, 2]);
    inGrid.RowHeight     = {32, 32, 32, 32, 32, 40, 36};
    inGrid.ColumnWidth   = {'5x', '4x'};
    inGrid.Padding       = [12, 12, 12, 12];
    inGrid.RowSpacing    = 10;
    inGrid.ColumnSpacing = 8;

    % GOS (%)
    uilabel(inGrid, 'Text', 'Grade of Service, GOS (%):', 'FontWeight', 'bold');
    efGOS = uieditfield(inGrid, 'numeric', ...
                        'Value', 2, ...
                        'Limits', [0.001, 99.999], ...
                        'ValueDisplayFormat', '%.3g %%');

    % City Area (km^2)
    uilabel(inGrid, 'Text', 'City Area (km^2):', 'FontWeight', 'bold');
    efArea = uieditfield(inGrid, 'numeric', ...
                         'Value', 100, ...
                         'Limits', [0.01, Inf], ...
                         'ValueDisplayFormat', '%.4g');

    % User Density (users/km^2)
    uilabel(inGrid, 'Text', 'User Density (users/km^2):', 'FontWeight', 'bold');
    efDensity = uieditfield(inGrid, 'numeric', ...
                            'Value', 1400, ...
                            'Limits', [0.1, Inf], ...
                            'ValueDisplayFormat', '%.5g');

    % Minimum SIR (dB)
    uilabel(inGrid, 'Text', 'Minimum SIR, SIR_min (dB):', 'FontWeight', 'bold');
    efSIR = uieditfield(inGrid, 'numeric', ...
                        'Value', 19, ...
                        'Limits', [-10, 60], ...
                        'ValueDisplayFormat', '%.4g dB');

    % Sectorization Method
    uilabel(inGrid, 'Text', 'Sectorization Method:', 'FontWeight', 'bold');
    ddSector = uidropdown(inGrid, ...
                          'Items', {'Omnidirectional (360 deg)', '120-deg Sectorization', '60-deg Sectorization'}, ...
                          'ItemsData', {'omni', '120', '60'}, ...
                          'Value', '120');

    % Calculate Button (spans 2 columns)
    btnRun = uibutton(inGrid, 'push', ...
                      'Text', 'Calculate Network Design', ...
                      'FontWeight', 'bold', ...
                      'FontSize', 12, ...
                      'BackgroundColor', [0.11, 0.35, 0.65], ...
                      'FontColor', [1, 1, 1]);
    btnRun.Layout.Row    = 6;
    btnRun.Layout.Column = [1, 2];

    % Export Active Plot Button (spans 2 columns)
    btnExport = uibutton(inGrid, 'push', ...
                         'Text', 'Export Active Plot (300 DPI PNG)', ...
                         'FontWeight', 'bold', ...
                         'BackgroundColor', [0.92, 0.94, 0.97], ...
                         'FontColor', [0.11, 0.21, 0.36]);
    btnExport.Layout.Row    = 7;
    btnExport.Layout.Column = [1, 2];

    % --- Fixed Project Specifications Panel ---
    specPanel = uipanel(leftGrid, ...
                        'Title', 'Fixed Part A Specifications', ...
                        'FontWeight', 'bold', ...
                        'FontSize', 12, ...
                        'BackgroundColor', [1, 1, 1], ...
                        'ForegroundColor', [0.11, 0.21, 0.36]);

    specGrid = uigridlayout(specPanel, [1, 1]);
    specGrid.Padding = [8, 8, 8, 8];

    specData = {
        'Total Channels (S)',        '340 channels';
        'Carrier Frequency (f_c)',   '900 MHz';
        'BS Effective Height (h_b)', '20 m';
        'MS Effective Height (h_m)', '1.5 m';
        'MS Sensitivity (P_r,min)',  '-95 dBm';
        'Traffic per User (A_u)',    '0.025 Erlang';
        'Path Loss Exponent (n)',    '4';
        'Blocking Model',            'Erlang B (BCC)';
        'Propagation Model',         'Hata (Urban-Medium)'
    };

    uitable(specGrid, ...
            'Data', specData, ...
            'ColumnName', {'Parameter', 'Fixed Value'}, ...
            'RowName', {}, ...
            'ColumnEditable', [false, false], ...
            'ColumnWidth', {'6x', '5x'});

    %% 3. Right Column: Results Table + Tabbed Plots (Req. 6 & Extra Cell Diagram)
    rightGrid = uigridlayout(mainGrid, [2, 1]);
    rightGrid.RowHeight  = {235, '1x'};
    rightGrid.Padding    = [0, 0, 0, 0];
    rightGrid.RowSpacing = 12;

    % --- Design Outputs Table Panel ---
    outPanel = uipanel(rightGrid, ...
                       'Title', 'Calculated Design Parameters (Requirements 1 - 5)', ...
                       'FontWeight', 'bold', ...
                       'FontSize', 12, ...
                       'BackgroundColor', [1, 1, 1], ...
                       'ForegroundColor', [0.11, 0.21, 0.36]);

    outGrid = uigridlayout(outPanel, [1, 1]);
    outGrid.Padding = [8, 8, 8, 8];

    tblOut = uitable(outGrid, ...
                     'ColumnName', {'Design Parameter', 'Calculated Value', 'Units / Details'}, ...
                     'RowName', {}, ...
                     'ColumnEditable', [false, false, false], ...
                     'ColumnWidth', {'8x', '5x', '7x'});

    % --- Tabbed Plot Area (Preserves Full Space for Both Plots) ---
    tabGroup = uitabgroup(rightGrid);

    % Tab 1: Requirement 6 - MS Received Power vs. Distance
    tabPower = uitab(tabGroup, 'Title', 'MS Received Power vs. Distance (Req. 6)');
    tabPowerGrid = uigridlayout(tabPower, [1, 1]);
    tabPowerGrid.Padding = [10, 10, 10, 10];
    axPower = uiaxes(tabPowerGrid);

    % Tab 2: Extra Visual - Hexagonal Cell & Cluster Structure Diagram
    tabCell = uitab(tabGroup, 'Title', 'Cell & Cluster Structure Diagram (Visual)');
    tabCellGrid = uigridlayout(tabCell, [1, 1]);
    tabCellGrid.Padding = [10, 10, 10, 10];
    axCell = uiaxes(tabCellGrid);

    %% 4. Assign Callbacks & Run Initial Default Case
    btnRun.ButtonPushedFcn    = @(~, ~) updateDesign();
    btnExport.ButtonPushedFcn = @(~, ~) exportActivePlot();

    % Populate GUI immediately on launch
    updateDesign();

    %% ====================================================================
    %  NESTED CALLBACK: Compute Plan & Refresh Table + Both Visualizations
    %  ====================================================================
    function updateDesign()
        GOS_val     = efGOS.Value / 100; % Convert % to decimal
        area_val    = efArea.Value;
        density_val = efDensity.Value;
        sir_val     = efSIR.Value;
        sector_val  = ddSector.Value;

        try
            res = planCellularNetwork(GOS_val, area_val, density_val, sir_val, sector_val, false);
        catch ME
            uialert(fig, ME.message, 'Calculation Error', 'Icon', 'error');
            return;
        end

        % Convert BS transmit power from dBm to Watts for practical reference
        Pt_W = 10^((res.Pt_dBm - 30) / 10);
        D_km = res.cellRadius_km * sqrt(3 * res.clusterSize);

        % --- Update Results Table (Requirements 1 - 5) ---
        tblOut.Data = {
            '1) Cluster Size (N)',                 sprintf('%d', res.clusterSize), ...
                sprintf('N_min = %.2f | Reuse Dist D = %.3f km', res.N_min, D_km);
            '2) Number of Cells (N_cells)',        sprintf('%d', res.numCells), ...
                sprintf('Total Traffic = %.1f Erl (%.0f users)', res.A_total, res.U_total);
            '3) Cell Radius (R)',                  sprintf('%.4f', res.cellRadius_km), ...
                sprintf('km (Hex Cell Area = %.4f km^2)', res.cellArea_km2);
            '4a) Traffic Intensity per Cell',      sprintf('%.3f', res.A_cell), ...
                sprintf('Erlangs/cell (%d ch/cell)', res.C_cell);
            '4b) Traffic Intensity per Sector',    sprintf('%.3f', res.A_sector), ...
                sprintf('Erlangs/sector (%d ch/sector, %d sec)', res.C_sector, res.Ns);
            '5) Base Station Transmit Power (P_t)', sprintf('%.2f dBm', res.Pt_dBm), ...
                sprintf('%.3f W (Edge Hata Loss = %.2f dB)', Pt_W, res.PL_edge_dB)
        };

        % --- Update Tab 1: MS Received Power vs. Distance (Req. 6) ---
        plotReceivedPower(axPower, res);

        % --- Update Tab 2: Hexagonal Cell & Cluster Structure Diagram ---
        plotCellStructureDiagram(axCell, res, D_km, Pt_W, GOS_val * 100, sir_val);
    end

    %% ====================================================================
    %  NESTED CALLBACK: Export Currently Selected Tab's Axes as 300-DPI PNG
    %  ====================================================================
    function exportActivePlot()
        if tabGroup.SelectedTab == tabPower
            defaultName = 'MS_Received_Power_vs_Distance.png';
            targetAx    = axPower;
        else
            defaultName = 'Cell_Cluster_Structure_Diagram.png';
            targetAx    = axCell;
        end

        [file, path] = uiputfile({'*.png', 'PNG Image (*.png)'}, 'Save Plot As', defaultName);
        if isequal(file, 0) || isequal(path, 0)
            return;
        end

        try
            exportgraphics(targetAx, fullfile(path, file), 'Resolution', 300);
            uialert(fig, sprintf('Saved successfully to:\n%s', fullfile(path, file)), ...
                    'Export Complete', 'Icon', 'success');
        catch ME
            uialert(fig, ME.message, 'Export Error', 'Icon', 'error');
        end
    end
end

%% ========================================================================
%  HELPER 1: Plot MS Received Power vs. Distance (Requirement 6)
%  ========================================================================
function plotReceivedPower(ax, res)
    cla(ax);
    hold(ax, 'on');
    grid(ax, 'on');

    Pr_min = -95; % MS Sensitivity (dBm)

    % Subtle shaded operating margin above receiver sensitivity
    fill(ax, [res.d_km, fliplr(res.d_km)], ...
         [res.Pr_dBm, Pr_min * ones(size(res.d_km))], ...
         [0.11, 0.45, 0.78], 'FaceAlpha', 0.10, 'EdgeColor', 'none', ...
         'HandleVisibility', 'off');

    % Main received power curve
    plot(ax, res.d_km, res.Pr_dBm, '-', 'Color', [0.08, 0.35, 0.68], ...
         'LineWidth', 2.4, 'DisplayName', 'P_r(d) [Hata Urban-Medium]');

    % Receiver sensitivity line
    yline(ax, Pr_min, '--', 'Color', [0.82, 0.18, 0.15], 'LineWidth', 1.6, ...
          'DisplayName', sprintf('MS Sensitivity (%.0f dBm)', Pr_min));

    % Cell edge marker
    plot(ax, res.cellRadius_km, Pr_min, 'o', ...
         'MarkerSize', 7, 'MarkerEdgeColor', [0.82, 0.18, 0.15], ...
         'MarkerFaceColor', [0.95, 0.30, 0.25], ...
         'DisplayName', sprintf('Cell Edge (R = %.3f km)', res.cellRadius_km));

    hold(ax, 'off');

    xlabel(ax, 'Distance from Base Station, d (km)', 'FontWeight', 'bold', 'FontSize', 11);
    ylabel(ax, 'MS Received Power, P_r (dBm)', 'FontWeight', 'bold', 'FontSize', 11);
    title(ax, sprintf('MS Received Power vs. Distance  |  %s  (N = %d, P_t = %.2f dBm)', ...
          res.sectorMethod, res.clusterSize, res.Pt_dBm), 'FontWeight', 'bold', 'FontSize', 11.5);
    xlim(ax, [0, res.cellRadius_km * 1.05]);
    legend(ax, 'Location', 'northeast');
end

%% ========================================================================
%  HELPER 2: Draw Hexagonal Cell & Cluster Structure Diagram (Extra Visual)
%  ========================================================================
function plotCellStructureDiagram(ax, res, D_km, Pt_W, gosPct, sirVal)
    cla(ax);
    hold(ax, 'on');
    axis(ax, 'equal');

    N  = res.clusterSize;
    Ns = res.Ns;
    R  = res.cellRadius_km;

    % Generate N compact non-overlapping axial hex coordinates centered at (0, 0)
    [qList, rList] = generateClusterHexCoords(N);

    % Pointy-top hexagon vertex angles (30, 90, 150, 210, 270, 330 deg)
    hexAngles = deg2rad(30:60:330);
    vxUnit    = cos(hexAngles);
    vyUnit    = sin(hexAngles);

    % Soft, harmonious palette for surrounding cluster cells
    basePalette = [
        0.84, 0.91, 0.97;   % Soft sky blue
        0.86, 0.95, 0.89;   % Soft mint
        0.99, 0.93, 0.84;   % Soft peach
        0.93, 0.88, 0.97;   % Soft lavender
        0.98, 0.88, 0.90;   % Soft rose
        0.85, 0.95, 0.95;   % Soft teal
        0.97, 0.96, 0.84;   % Soft cream
    ];

    allX = [];
    allY = [];

    % 1. Draw all N cells in the cluster
    for idx = 1:N
        q = qList(idx);
        r = rList(idx);

        % Center coordinates in km (pointy-top hex geometry)
        cx = R * sqrt(3) * (q + r / 2);
        cy = R * 1.5 * r;

        hx = cx + R * vxUnit;
        hy = cy + R * vyUnit;
        allX = [allX, hx]; %#ok<AGROW>
        allY = [allY, hy]; %#ok<AGROW>

        if idx == 1
            % Central Reference Cell (f_1)
            patch(ax, hx, hy, [0.95, 0.98, 1.00], ...
                  'EdgeColor', [0.08, 0.28, 0.56], ...
                  'LineWidth', 2.4);
        else
            cIdx = mod(idx - 2, size(basePalette, 1)) + 1;
            patch(ax, hx, hy, basePalette(cIdx, :), ...
                  'EdgeColor', [0.35, 0.45, 0.58], ...
                  'LineWidth', 1.2, ...
                  'FaceAlpha', 0.85);

            % Channel group label in surrounding cells
            text(ax, cx, cy, sprintf('f_{%d}', idx), ...
                 'HorizontalAlignment', 'center', ...
                 'VerticalAlignment', 'middle', ...
                 'FontWeight', 'bold', ...
                 'FontSize', max(8, 11 - floor(N / 10)), ...
                 'Color', [0.22, 0.30, 0.42]);
        end
    end

    % 2. Highlight Sectorization Inside the Central Reference Cell (cx=0, cy=0)
    if Ns == 1
        % Omnidirectional: concentric coverage ring
        thetaRing = linspace(0, 2*pi, 100);
        plot(ax, 0.62 * R * cos(thetaRing), 0.62 * R * sin(thetaRing), ...
             '--', 'Color', [0.11, 0.45, 0.78], 'LineWidth', 1.3);
        text(ax, 0, -0.34 * R, sprintf('Omni 360^\\circ\n%d ch', res.C_sector), ...
             'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
             'FontSize', 8.5, 'FontWeight', 'bold', 'Color', [0.08, 0.28, 0.56]);
    elseif Ns == 3
        % 120-degree Sectorization: 3 tinted wedges + rays to vertices 30, 150, 270 deg
        sectorColors = [0.20, 0.55, 0.88; 0.16, 0.68, 0.52; 0.90, 0.52, 0.18];
        vPairs = [1 2 3; 3 4 5; 5 6 1];
        midAngles = deg2rad([90, 210, 330]);
        for s = 1:3
            wx = [0, R * vxUnit(vPairs(s, :))];
            wy = [0, R * vyUnit(vPairs(s, :))];
            patch(ax, wx, wy, sectorColors(s, :), 'FaceAlpha', 0.18, 'EdgeColor', 'none');
            rayIdx = vPairs(s, 1);
            plot(ax, [0, R * vxUnit(rayIdx)], [0, R * vyUnit(rayIdx)], ...
                 '--', 'Color', [0.08, 0.28, 0.56], 'LineWidth', 1.4);
            text(ax, 0.50 * R * cos(midAngles(s)), 0.50 * R * sin(midAngles(s)), ...
                 sprintf('S%d', s), 'HorizontalAlignment', 'center', ...
                 'VerticalAlignment', 'middle', 'FontWeight', 'bold', ...
                 'FontSize', 9, 'Color', [0.08, 0.22, 0.42]);
        end
    elseif Ns == 6
        % 60-degree Sectorization: 6 alternating tinted triangles + rays to all 6 vertices
        sectorColors = [0.20, 0.55, 0.88; 0.16, 0.68, 0.52];
        for s = 1:6
            v1 = s;
            v2 = mod(s, 6) + 1;
            wx = [0, R * vxUnit(v1), R * vxUnit(v2)];
            wy = [0, R * vyUnit(v1), R * vyUnit(v2)];
            cRow = mod(s - 1, 2) + 1;
            patch(ax, wx, wy, sectorColors(cRow, :), 'FaceAlpha', 0.20, 'EdgeColor', 'none');
            plot(ax, [0, R * vxUnit(v1)], [0, R * vyUnit(v1)], ...
                 '--', 'Color', [0.08, 0.28, 0.56], 'LineWidth', 1.2);
            midAng = deg2rad(60 * s);
            text(ax, 0.56 * R * cos(midAng), 0.56 * R * sin(midAng), ...
                 sprintf('S%d', s), 'HorizontalAlignment', 'center', ...
                 'VerticalAlignment', 'middle', 'FontWeight', 'bold', ...
                 'FontSize', 8, 'Color', [0.08, 0.22, 0.42]);
        end
    end

    % 3. Radius Dimension Line (from BS to vertex 1 at 30 deg)
    rvx = R * vxUnit(1);
    rvy = R * vyUnit(1);
    plot(ax, [0, rvx], [0, rvy], '-', 'Color', [0.82, 0.18, 0.15], 'LineWidth', 2.0);
    plot(ax, rvx, rvy, 'o', 'MarkerSize', 5, 'MarkerFaceColor', [0.82, 0.18, 0.15], ...
         'MarkerEdgeColor', [0.82, 0.18, 0.15]);
    text(ax, 0.54 * rvx, 0.54 * rvy + 0.10 * R, sprintf('R = %.3f km', R), ...
         'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
         'FontSize', 8.5, 'FontWeight', 'bold', ...
         'Color', [0.75, 0.12, 0.10], ...
         'BackgroundColor', [1, 1, 1], 'Margin', 1.5);

    % 4. Base Station Marker at Center of Reference Cell (f_1)
    plot(ax, 0, 0, '^', 'MarkerSize', 9, ...
         'MarkerEdgeColor', [0.08, 0.21, 0.36], ...
         'MarkerFaceColor', [0.95, 0.65, 0.10], 'LineWidth', 1.2);

    % Re-draw Reference Cell outer border cleanly on top
    plot(ax, [R * vxUnit, R * vxUnit(1)], [R * vyUnit, R * vyUnit(1)], ...
         '-', 'Color', [0.08, 0.28, 0.56], 'LineWidth', 2.4);

    % 5. Axis Bounds with Room on Left for the Info Card
    xMin = min(allX); xMax = max(allX);
    yMin = min(allY); yMax = max(allY);
    spanX = max(xMax - xMin, 2 * R);
    spanY = max(yMax - yMin, 2 * R);

    xlim(ax, [xMin - 0.55 * spanX, xMax + 0.14 * spanX]);
    ylim(ax, [yMin - 0.14 * spanY, yMax + 0.14 * spanY]);

    % 6. Live Engineering Info Badge (Top-Left Corner)
    infoLines = {
        'CLUSTER & CELL SUMMARY';
        '-----------------------------------';
        sprintf('Cluster Size (N): %d', N);
        sprintf('Sectorization: %s', res.sectorMethod);
        sprintf('Interferers (i_0): %d', res.i0);
        sprintf('Channels: %d / sec (%d / cell)', res.C_sector, res.C_cell);
        sprintf('Traffic: %.2f Erl/sec | %.2f Erl/cell', res.A_sector, res.A_cell);
        sprintf('Total Cells Needed: %d', res.numCells);
        sprintf('Cell Radius (R): %.3f km', R);
        sprintf('Reuse Distance (D): %.3f km', D_km);
        sprintf('BS Power (P_t): %.2f dBm (%.2f W)', res.Pt_dBm, Pt_W);
        sprintf('Target: GOS = %.2g%% | SIR = %.2g dB', gosPct, sirVal)
    };

    text(ax, 0.02, 0.97, infoLines, ...
         'Units', 'normalized', ...
         'HorizontalAlignment', 'left', ...
         'VerticalAlignment', 'top', ...
         'FontName', 'Consolas', ...
         'FontSize', 8.5, ...
         'Color', [0.10, 0.18, 0.30], ...
         'BackgroundColor', [0.98, 0.99, 1.00], ...
         'EdgeColor', [0.11, 0.28, 0.52], ...
         'LineWidth', 1.2, ...
         'Margin', 6);

    hold(ax, 'off');
    grid(ax, 'on');
    ax.GridAlpha = 0.25;
    xlabel(ax, 'Horizontal Distance, X (km)', 'FontWeight', 'bold', 'FontSize', 10.5);
    ylabel(ax, 'Vertical Distance, Y (km)', 'FontWeight', 'bold', 'FontSize', 10.5);
    title(ax, sprintf('Hexagonal Cluster & Sectorization Diagram  |  N = %d, %s  (Reference Cell f_1 Centered)', ...
          N, res.sectorMethod), 'FontWeight', 'bold', 'FontSize', 11.5);
end

%% ========================================================================
%  HELPER 3: Generate Compact Spiral Axial Coordinates for Any Cluster Size N
%  ========================================================================
function [qOut, rOut] = generateClusterHexCoords(N)
    % Generates N non-overlapping hexagonal axial coordinates (q, r)
    % starting from (0, 0) and expanding outward ring by ring.
    qOut = zeros(1, N);
    rOut = zeros(1, N);
    if N == 1
        return;
    end

    % Verified axial ring-traversal step directions starting from (ring, 0)
    dirs = [-1,  1;
            -1,  0;
             0, -1;
             1, -1;
             1,  0;
             0,  1];

    count = 1;
    ring  = 1;
    while count < N
        q = ring;
        r = 0;
        for side = 1:6
            dq = dirs(side, 1);
            dr = dirs(side, 2);
            for step = 1:ring
                if count >= N
                    break;
                end
                count = count + 1;
                qOut(count) = q;
                rOut(count) = r;
                q = q + dq;
                r = r + dr;
            end
            if count >= N
                break;
            end
        end
        ring = ring + 1;
    end
end