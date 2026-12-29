%% Part (A): Example Runs of the Cellular Planning Tool
% Runs planCellularNetwork.m for a reference case (GOS = 2%, city area =
% 100 km^2, user density = 1400 users/km^2, SIR_min = 19 dB) for all three
% sectorization methods, prints the design parameters (Requirements 1-5),
% and exports the MS received power vs. distance plots (Requirement 6).
% The GUI (Requirement 7) is launched with: cellularPlanningGUI
clear; clc; close all;

outDir = fullfile(fileparts(mfilename('fullpath')), '..', 'figures', 'partA');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end

GOS         = 0.02;   % 2 %
cityArea    = 100;    % km^2
userDensity = 1400;   % users/km^2
SIR_min_dB  = 19;     % dB
methods     = {'omni', '120', '60'};
fileTags    = {'Omni', '120deg', '60deg'};

fprintf('Part (A) reference case: GOS = %.0f%%, Area = %g km^2, rho = %g users/km^2, SIR_min = %g dB\n\n', ...
        100*GOS, cityArea, userDensity, SIR_min_dB);
fprintf('%-28s | %3s | %6s | %7s | %7s | %8s | %8s | %8s | %8s\n', ...
        'Sectorization', 'N', 'C_sec', 'N_cells', 'R (km)', 'A_sec', 'A_cell', 'L(R) dB', 'Pt (dBm)');

for m = 1:numel(methods)
    res = planCellularNetwork(GOS, cityArea, userDensity, SIR_min_dB, methods{m}, true);
    fprintf('%-28s | %3d | %6d | %7d | %7.4f | %8.3f | %8.3f | %8.2f | %8.2f\n', ...
            res.sectorMethod, res.clusterSize, res.C_sector, res.numCells, res.cellRadius_km, ...
            res.A_sector, res.A_cell, res.PL_edge_dB, res.Pt_dBm);
    set(gcf, 'Position', [100 + 30*m, 100 + 30*m, 780, 480]);
    exportgraphics(gcf, fullfile(outDir, sprintf('A6_ReceivedPower_vs_Distance_%s_19dB.png', fileTags{m})), ...
                   'Resolution', 300);
end
fprintf('\nPart (A) figures exported to: %s\n', outDir);
