function res = planCellularNetwork(GOS, cityArea, userDensity, SIR_min_dB, sectorMethod, doPlot)
% PLANCELLULARNETWORK Performs Part A cellular network planning using
% Erlang B (blocked calls cleared) and the Okumura-Hata urban-medium model.
%
% Inputs:
%   GOS          - Grade of Service (0 < GOS < 1), e.g., 0.02
%   cityArea     - Total city area in km^2, e.g., 100
%   userDensity  - User density in users/km^2, e.g., 1400
%   SIR_min_dB   - Minimum required SIR in dB, e.g., 19
%   sectorMethod - 'omni' (or 360), '120', or '60'
%   doPlot       - (Optional) true to plot Pr(d) vs distance (default = true)
%
% Output:
%   res          - Struct containing all required design parameters and plot vectors

    if nargin < 6 || isempty(doPlot)
        doPlot = true;
    end

    %% 1. Input Validation & Fixed Project Constants
    if GOS <= 0 || GOS >= 1
        error('GOS must be strictly between 0 and 1.');
    end
    if cityArea <= 0 || userDensity <= 0
        error('cityArea and userDensity must be positive values.');
    end

    S        = 340;    % Total channels owned by the service provider
    fc       = 900;    % Carrier frequency (MHz)
    hb       = 20;     % BS effective antenna height (m)
    hm       = 1.5;    % MS effective antenna height (m)
    Pr_min   = -95;    % MS receiver sensitivity (dBm)
    Au       = 0.025;  % Traffic intensity per user (Erlangs)
    n_exp    = 4;      % Path loss exponent for SIR calculation

    %% 2. Sectorization Mapping (N_s = sectors/cell, i0 = first-tier interferers)
    secKey = lower(strtrim(string(sectorMethod)));
    switch secKey
        case {"omni", "omnidirectional", "360", "1"}
            Ns = 1;
            i0 = 6;
            secLabel = 'Omnidirectional (360 deg)';
        case {"120", "120deg", "3"}
            Ns = 3;
            i0 = 2;
            secLabel = '120-degree Sectorization';
        case {"60", "60deg", "6"}
            Ns = 6;
            i0 = 1;
            secLabel = '60-degree Sectorization';
        otherwise
            error('Invalid sectorMethod "%s". Use ''omni'', ''120'', or ''60''.', secKey);
    end

    %% 3. Cluster Size N (Requirement 1)
    SIR_lin = 10^(SIR_min_dB / 10);
    N_min   = (1 / 3) * (i0 * SIR_lin)^(2 / n_exp);
    N       = getValidClusterSize(N_min);

    %% 4. Channel Allocation & Traffic Intensity (Requirement 4)
    C_sector = floor(S / (N * Ns));
    if C_sector < 1
        error(['Insufficient channels per sector (C_sector = 0) for N = %d and Ns = %d. ' ...
               'Try lowering SIR_min or changing sectorization.'], N, Ns);
    end
    C_cell = C_sector * Ns;

    % High-precision Erlang B inverse solver from Task 1
    A_sector = getErlangB_A_fzero(C_sector, GOS);
    A_cell   = Ns * A_sector;

    %% 5. Number of Cells & Cell Radius (Requirements 2 & 3)
    U_total     = userDensity * cityArea;
    A_total     = U_total * Au;
    N_cells     = ceil(A_total / A_cell);
    cellArea    = cityArea / N_cells;
    R_km        = sqrt((2 * cellArea) / (3 * sqrt(3)));

    %% 6. Okumura-Hata Path Loss & BS Transmitted Power (Requirement 5)
    PL_edge_dB  = hataUrbanMedium(fc, hb, hm, R_km);
    Pt_dBm      = Pr_min + PL_edge_dB;

    %% 7. MS Received Power Profile vs. Distance (Requirement 6)
    d_min  = min(0.05, R_km / 100);  % Avoid log10(0) singularity at BS
    d_km   = linspace(d_min, R_km, 300);
    PL_dB  = hataUrbanMedium(fc, hb, hm, d_km);
    Pr_dBm = Pt_dBm - PL_dB;

    %% 8. Pack Results into Output Struct
    res.sectorMethod = secLabel;
    res.Ns           = Ns;
    res.i0           = i0;
    res.N_min        = N_min;
    res.clusterSize  = N;
    res.C_sector     = C_sector;
    res.C_cell       = C_cell;
    res.A_sector     = A_sector;
    res.A_cell       = A_cell;
    res.U_total      = U_total;
    res.A_total      = A_total;
    res.numCells     = N_cells;
    res.cellArea_km2 = cellArea;
    res.cellRadius_km = R_km;
    res.PL_edge_dB   = PL_edge_dB;
    res.Pt_dBm       = Pt_dBm;
    res.d_km         = d_km;
    res.Pr_dBm       = Pr_dBm;
    res.A_cluster    = N * A_cell;
    %% 9. Optional Standalone Plot
    if doPlot
        figure('Name', 'MS Received Power vs. Distance', 'Color', 'w');
        plot(d_km, Pr_dBm, 'b-', 'LineWidth', 2.0);
        hold on; grid on;
        yline(Pr_min, 'r--', 'LineWidth', 1.4, ...
            'Label', sprintf('MS Sensitivity (%.0f dBm)', Pr_min), ...
            'LabelHorizontalAlignment', 'left');
        plot(R_km, Pr_min, 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 6);
        xlabel('Distance from Base Station, d (km)');
        ylabel('MS Received Power, P_r (dBm)');
        title(sprintf('MS Received Power vs. Distance (%s, N = %d, R = %.3f km)', ...
              secLabel, N, R_km));
        legend('P_r(d) [Hata Urban-Medium]', 'Receiver Sensitivity', 'Cell Edge (d = R)', ...
               'Location', 'northeast');
    end
end

%% --- Local Helper Functions ---

function N = getValidClusterSize(N_min)
    % Generates valid hexagonal cluster sizes N = i^2 + i*j + j^2
    % and returns the smallest N >= N_min.
    maxIdx = max(10, ceil(sqrt(N_min)) + 2);
    [I, J] = meshgrid(0:maxIdx, 0:maxIdx);
    validN = unique(I(:).^2 + I(:).*J(:) + J(:).^2);
    validN = validN(validN >= 1);
    N      = validN(find(validN >= N_min, 1, 'first'));
end

function L_dB = hataUrbanMedium(fc, hb, hm, d_km)
    % Okumura-Hata median path loss (dB) for an urban small/medium city.
    a_hm = (1.1 * log10(fc) - 0.7) * hm - (1.56 * log10(fc) - 0.8);
    L_dB = 69.55 + 26.16 * log10(fc) - 13.82 * log10(hb) - a_hm ...
           + (44.9 - 6.55 * log10(hb)) .* log10(d_km);
end