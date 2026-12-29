%% Part (B): Cellular Network Planning Tool Validation & Trade-off Plots
% Validates planCellularNetwork.m across all Part (B) requirements for a
% 100 km^2 city and exports all 9 figures as 300-DPI PNGs.
clear; clc; close all;

%% Common Setup
cityArea = 100; % km^2
methods  = {'omni', '120', '60'};
labels   = {'Omni-directional (360^\circ)', '120^\circ Sectorization', '60^\circ Sectorization'};
colors   = [0.00 0.45 0.74;   % Blue  - Omni
            0.85 0.33 0.10;   % Red   - 120 deg
            0.47 0.67 0.19];  % Green - 60 deg
styles   = {'-', '--', '-.'};

% Figures are exported to <submission>/figures/partB (relative to this script)
outDir = fullfile(fileparts(mfilename('fullpath')), '..', 'figures', 'partB');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end

fprintf('Running Part (B) validation sweeps...\n');

%% ========================================================================
%  B.1: Cluster Size (N) vs. SIR_min (1 dB to 30 dB)
%  ========================================================================
SIR_sweep = 1:0.25:30;
N_vs_SIR  = zeros(3, length(SIR_sweep));

for m = 1:3
    for k = 1:length(SIR_sweep)
        res = planCellularNetwork(0.02, cityArea, 1400, SIR_sweep(k), methods{m}, false);
        N_vs_SIR(m, k) = res.clusterSize;
    end
end

fig1 = figure('Name', 'B.1 - Cluster Size vs SIR_min', 'Color', 'w', 'Position', [80 80 780 480]);
hold on; grid on;
for m = 1:3
    stairs(SIR_sweep, N_vs_SIR(m, :), styles{m}, 'Color', colors(m, :), ...
        'LineWidth', 2.0, 'DisplayName', labels{m});
end
xlabel('Minimum Required SIR, SIR_{min} (dB)', 'FontWeight', 'bold');
ylabel('Cluster Size, N', 'FontWeight', 'bold');
title('Part B.1: Cluster Size vs. SIR_{min} (n = 4)', 'FontWeight', 'bold');
xlim([1 30]);
legend('Location', 'northwest');
exportgraphics(fig1, fullfile(outDir, 'B1_ClusterSize_vs_SIR.png'), 'Resolution', 300);

%% ========================================================================
%  B.2: SIR_min = 19 dB, User Density = 1400 users/km^2, Sweep GOS (1%-30%)
%  ========================================================================
GOS_pct    = linspace(1, 30, 60); % 1% to 30%
Ncells_19  = zeros(3, length(GOS_pct));
Acell_19   = zeros(3, length(GOS_pct));

for m = 1:3
    for k = 1:length(GOS_pct)
        res = planCellularNetwork(GOS_pct(k)/100, cityArea, 1400, 19, methods{m}, false);
        Ncells_19(m, k) = res.numCells;
        Acell_19(m, k)  = res.A_cell;
    end
end

% B.2 (i): Number of cells vs. GOS
fig2a = figure('Name', 'B.2(i) - Number of Cells vs GOS (19 dB)', 'Color', 'w', 'Position', [100 100 780 480]);
hold on; grid on;
for m = 1:3
    plot(GOS_pct, Ncells_19(m, :), styles{m}, 'Color', colors(m, :), ...
        'LineWidth', 2.0, 'DisplayName', labels{m});
end
xlabel('Grade of Service, GOS (%)', 'FontWeight', 'bold');
ylabel('Number of Cells, N_{cells}', 'FontWeight', 'bold');
title('Part B.2(i): Number of Cells vs. GOS (SIR_{min} = 19 dB, \rho = 1400 users/km^2)', 'FontWeight', 'bold');
xlim([1 30]);
legend('Location', 'northeast');
exportgraphics(fig2a, fullfile(outDir, 'B2i_NumCells_vs_GOS_19dB.png'), 'Resolution', 300);

% B.2 (ii): Traffic intensity per cell vs. GOS
fig2b = figure('Name', 'B.2(ii) - Traffic Intensity per Cell vs GOS (19 dB)', 'Color', 'w', 'Position', [120 120 780 480]);
hold on; grid on;
for m = 1:3
    plot(GOS_pct, Acell_19(m, :), styles{m}, 'Color', colors(m, :), ...
        'LineWidth', 2.0, 'DisplayName', labels{m});
end
xlabel('Grade of Service, GOS (%)', 'FontWeight', 'bold');
ylabel('Traffic Intensity per Cell, A_{cell} (Erlangs)', 'FontWeight', 'bold');
title('Part B.2(ii): Traffic Intensity per Cell vs. GOS (SIR_{min} = 19 dB, \rho = 1400 users/km^2)', 'FontWeight', 'bold');
xlim([1 30]);
legend('Location', 'northwest');
exportgraphics(fig2b, fullfile(outDir, 'B2ii_TrafficPerCell_vs_GOS_19dB.png'), 'Resolution', 300);

%% ========================================================================
%  B.3: SIR_min = 14 dB, User Density = 1400 users/km^2, Sweep GOS (1%-30%)
%  ========================================================================
Ncells_14 = zeros(3, length(GOS_pct));
Acell_14  = zeros(3, length(GOS_pct));

for m = 1:3
    for k = 1:length(GOS_pct)
        res = planCellularNetwork(GOS_pct(k)/100, cityArea, 1400, 14, methods{m}, false);
        Ncells_14(m, k) = res.numCells;
        Acell_14(m, k)  = res.A_cell;
    end
end

% B.3 (i): Number of cells vs. GOS
fig3a = figure('Name', 'B.3(i) - Number of Cells vs GOS (14 dB)', 'Color', 'w', 'Position', [140 140 780 480]);
hold on; grid on;
for m = 1:3
    plot(GOS_pct, Ncells_14(m, :), styles{m}, 'Color', colors(m, :), ...
        'LineWidth', 2.0, 'DisplayName', labels{m});
end
xlabel('Grade of Service, GOS (%)', 'FontWeight', 'bold');
ylabel('Number of Cells, N_{cells}', 'FontWeight', 'bold');
title('Part B.3(i): Number of Cells vs. GOS (SIR_{min} = 14 dB, \rho = 1400 users/km^2)', 'FontWeight', 'bold');
xlim([1 30]);
legend('Location', 'northeast');
exportgraphics(fig3a, fullfile(outDir, 'B3i_NumCells_vs_GOS_14dB.png'), 'Resolution', 300);

% B.3 (ii): Traffic intensity per cell vs. GOS
fig3b = figure('Name', 'B.3(ii) - Traffic Intensity per Cell vs GOS (14 dB)', 'Color', 'w', 'Position', [160 160 780 480]);
hold on; grid on;
for m = 1:3
    plot(GOS_pct, Acell_14(m, :), styles{m}, 'Color', colors(m, :), ...
        'LineWidth', 2.0, 'DisplayName', labels{m});
end
xlabel('Grade of Service, GOS (%)', 'FontWeight', 'bold');
ylabel('Traffic Intensity per Cell, A_{cell} (Erlangs)', 'FontWeight', 'bold');
title('Part B.3(ii): Traffic Intensity per Cell vs. GOS (SIR_{min} = 14 dB, \rho = 1400 users/km^2)', 'FontWeight', 'bold');
xlim([1 30]);
legend('Location', 'northwest');
exportgraphics(fig3b, fullfile(outDir, 'B3ii_TrafficPerCell_vs_GOS_14dB.png'), 'Resolution', 300);

%% ========================================================================
%  B.4 & B.5: GOS = 2%, Sweep User Density (100 - 2000 users/km^2)
%             B.4 -> SIR_min = 14 dB,  B.5 -> SIR_min = 19 dB
%  ========================================================================
rho_sweep = 100:10:2000;
SIR_cases = [14, 19];
partTags  = {'B4', 'B5'};
partNames = {'B.4', 'B.5'};

for c = 1:2
    sirVal = SIR_cases(c);
    Ncells_rho = zeros(3, length(rho_sweep));
    R_rho      = zeros(3, length(rho_sweep));
    for m = 1:3
        for k = 1:length(rho_sweep)
            res = planCellularNetwork(0.02, cityArea, rho_sweep(k), sirVal, methods{m}, false);
            Ncells_rho(m, k) = res.numCells;
            R_rho(m, k)      = res.cellRadius_km;
        end
    end

    % (i) Number of cells vs. user density
    figA = figure('Name', sprintf('%s(i) - Number of Cells vs User Density (%d dB)', partNames{c}, sirVal), ...
                  'Color', 'w', 'Position', [180 180 780 480]);
    hold on; grid on;
    for m = 1:3
        plot(rho_sweep, Ncells_rho(m, :), styles{m}, 'Color', colors(m, :), ...
            'LineWidth', 2.0, 'DisplayName', labels{m});
    end
    xlabel('User Density, \rho (users/km^2)', 'FontWeight', 'bold');
    ylabel('Number of Cells, N_{cells}', 'FontWeight', 'bold');
    title(sprintf('Part %s(i): Number of Cells vs. User Density (SIR_{min} = %d dB, GOS = 2%%)', ...
          partNames{c}, sirVal), 'FontWeight', 'bold');
    xlim([100 2000]);
    legend('Location', 'northwest');
    exportgraphics(figA, fullfile(outDir, sprintf('%si_NumCells_vs_Density_%ddB.png', partTags{c}, sirVal)), ...
                   'Resolution', 300);

    % (ii) Cell radius vs. user density
    figB = figure('Name', sprintf('%s(ii) - Cell Radius vs User Density (%d dB)', partNames{c}, sirVal), ...
                  'Color', 'w', 'Position', [200 200 780 480]);
    hold on; grid on;
    for m = 1:3
        plot(rho_sweep, R_rho(m, :), styles{m}, 'Color', colors(m, :), ...
            'LineWidth', 2.0, 'DisplayName', labels{m});
    end
    xlabel('User Density, \rho (users/km^2)', 'FontWeight', 'bold');
    ylabel('Cell Radius, R (km)', 'FontWeight', 'bold');
    title(sprintf('Part %s(ii): Cell Radius vs. User Density (SIR_{min} = %d dB, GOS = 2%%)', ...
          partNames{c}, sirVal), 'FontWeight', 'bold');
    xlim([100 2000]);
    legend('Location', 'northeast');
    exportgraphics(figB, fullfile(outDir, sprintf('%sii_CellRadius_vs_Density_%ddB.png', partTags{c}, sirVal)), ...
                   'Resolution', 300);
end

%% ========================================================================
%  Reference Summary Table (GOS = 2%, rho = 1400 users/km^2)
%  ========================================================================
fprintf('\nReference design summary (city = %g km^2, GOS = 2%%, rho = 1400 users/km^2)\n', cityArea);
fprintf('%-6s | %-8s | %3s | %5s | %8s | %8s | %7s | %7s | %8s\n', ...
        'SIR', 'Method', 'N', 'C_sec', 'A_sec', 'A_cell', 'N_cells', 'R (km)', 'Pt (dBm)');
for sirVal = [14, 19]
    for m = 1:3
        r = planCellularNetwork(0.02, cityArea, 1400, sirVal, methods{m}, false);
        fprintf('%-6d | %-8s | %3d | %5d | %8.2f | %8.2f | %7d | %7.3f | %8.2f\n', ...
                sirVal, methods{m}, r.clusterSize, r.C_sector, r.A_sector, r.A_cell, ...
                r.numCells, r.cellRadius_km, r.Pt_dBm);
    end
end
fprintf('\nAll 9 Part (B) figures exported to: %s\n', outDir);
