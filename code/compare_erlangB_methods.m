%% Compare Erlang B Inverse Methods: Table vs. Bracket vs. fzero
clear; clc; close all;

%% 1. Generate (or overwrite) the 20-column Erlang B table
tableFile = 'erlangB_table.mat';
C_vec   = (1:340)';
GOS_vec = [0.0001, 0.0002, 0.0005, 0.001, 0.002, 0.003, 0.005, 0.007, ...
           0.01,   0.015,  0.02,   0.03,  0.05,  0.07,  0.10,  0.15,  ...
           0.20,   0.30,   0.40,   0.50];

fprintf('Generating %dx%d Erlang B table...\n', length(C_vec), length(GOS_vec));
A_table = zeros(length(C_vec), length(GOS_vec));
for i = 1:length(C_vec)
    for j = 1:length(GOS_vec)
        A_table(i, j) = getErlangB_A_fzero(C_vec(i), GOS_vec(j));
    end
end
save(tableFile, 'C_vec', 'GOS_vec', 'A_table');
clear getErlangB_A_table; % Clear persistent cache so new table is loaded

%% 2. Sweep GOS for fixed channel counts
C_list    = [10, 50, 150];                      % Representative sector/cell channel counts
GOS_sweep = logspace(log10(0.001), log10(0.2), 150); % 0.1% to 20% GOS
nC        = length(C_list);
nG        = length(GOS_sweep);

A_fzero_res   = zeros(nC, nG);
A_table_res   = zeros(nC, nG);
A_bracket_res = zeros(nC, nG);

% Benchmark: fzero (reference)
tic;
for i = 1:nC
    for j = 1:nG
        A_fzero_res(i, j) = getErlangB_A_fzero(C_list(i), GOS_sweep(j));
    end
end
t_fzero = toc;

% Benchmark: Table + 1D GOS interpolation
tic;
for i = 1:nC
    for j = 1:nG
        A_table_res(i, j) = getErlangB_A_table(C_list(i), GOS_sweep(j), tableFile);
    end
end
t_table = toc;

% Benchmark: Fast Bracket + Linear Interpolation (step = 0.5 Erlang)
tic;
for i = 1:nC
    for j = 1:nG
        A_bracket_res(i, j) = getErlangB_A_bracket(C_list(i), GOS_sweep(j), 0.5);
    end
end
t_bracket = toc;

%% 3. Compute Relative Percentage Errors vs. fzero
err_table   = 100 * abs(A_table_res   - A_fzero_res) ./ A_fzero_res;
err_bracket = 100 * abs(A_bracket_res - A_fzero_res) ./ A_fzero_res;

%% 4. Print Quantitative Summary
fprintf('\n================ BENCHMARK SUMMARY (%d evaluations) ================\n', nC * nG);
fprintf('%-18s | %-12s | %-14s | %-14s\n', 'Method', 'Time (ms)', 'Max Error (%)', 'Mean Error (%)');
fprintf('--------------------------------------------------------------------\n');
fprintf('%-18s | %10.2f   | %12.6f   | %12.6f\n', 'fzero (Exact)', t_fzero*1e3, 0, 0);
fprintf('%-18s | %10.2f   | %12.6f   | %12.6f\n', 'Table + Interp1', t_table*1e3, max(err_table(:)), mean(err_table(:)));
fprintf('%-18s | %10.2f   | %12.6f   | %12.6f\n', 'Bracket (step=0.5)', t_bracket*1e3, max(err_bracket(:)), mean(err_bracket(:)));
fprintf('====================================================================\n');

%% 5. Plot Overlapping Curves & Error Comparison
figure('Name', 'Erlang B Methods Comparison', 'Position', [100, 100, 950, 700]);
colors = lines(nC);

% --- Top Subplot: Traffic Intensity A vs. GOS ---
subplot(2, 1, 1);
hold on; grid on;
for i = 1:nC
    semilogx(GOS_sweep, A_fzero_res(i, :),   '-',  'Color', colors(i,:), 'LineWidth', 2.0, ...
        'DisplayName', sprintf('C = %d (fzero)', C_list(i)));
    semilogx(GOS_sweep, A_table_res(i, :),   '--', 'Color', colors(i,:), 'LineWidth', 1.5, ...
        'DisplayName', sprintf('C = %d (Table)', C_list(i)));
    semilogx(GOS_sweep, A_bracket_res(i, :), ':',  'Color', colors(i,:), 'LineWidth', 1.8, ...
        'DisplayName', sprintf('C = %d (Bracket)', C_list(i)));
end
set(gca, 'XScale', 'log');
xlabel('Grade of Service (GOS)');
ylabel('Traffic Intensity A (Erlangs)');
title('Traffic Intensity vs. GOS: fzero vs. Table Interpolation vs. Bracket Interpolation');
legend('Location', 'northwest', 'NumColumns', 3);

% --- Bottom Subplot: Relative Error (%) vs. GOS ---
subplot(2, 1, 2);
hold on; grid on;
for i = 1:nC
    semilogx(GOS_sweep, err_table(i, :),   '-',  'Color', colors(i,:), 'LineWidth', 1.5, ...
        'DisplayName', sprintf('Table Error (C = %d)', C_list(i)));
    semilogx(GOS_sweep, err_bracket(i, :), '--', 'Color', colors(i,:), 'LineWidth', 1.5, ...
        'DisplayName', sprintf('Bracket Error (C = %d)', C_list(i)));
end
set(gca, 'XScale', 'log');
xlabel('Grade of Service (GOS)');
ylabel('Relative Error vs. fzero (%)');
title('Relative Percentage Error Across GOS Sweep (Notice Table Error Drops to 0 at Grid Points)');
legend('Location', 'northeast', 'NumColumns', 2);
%% 6. Export Figure to ../figures/erlangB
outDirE = fullfile(fileparts(mfilename('fullpath')), '..', 'figures', 'erlangB');
if ~exist(outDirE, 'dir'); mkdir(outDirE); end
exportgraphics(gcf, fullfile(outDirE, 'erlangB_methods_comparison.png'), 'Resolution', 300);
