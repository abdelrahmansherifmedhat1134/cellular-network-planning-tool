function A = getErlangB_A_table(C, GOS, tableFile)
% GETERLANGB_A_TABLE Extracts traffic intensity A from a precomputed Erlang B
% table using exact integer lookup for C and 1D linear interpolation for GOS.
%
% Inputs:
%   C         - Number of channels (positive integer)
%   GOS       - Grade of Service (0 < GOS < 1)
%   tableFile - (Optional) path to .mat file (default = 'erlangB_table.mat')

    if nargin < 3 || isempty(tableFile)
        tableFile = 'erlangB_table.mat';
    end

    % Enforce integer C
    if ~isscalar(C) || C < 1 || floor(C) ~= C
        error('Number of channels C must be a positive integer.');
    end

    % Load table once and cache in memory
    persistent tbl loadedFile
    if isempty(tbl) || ~strcmp(loadedFile, tableFile)
        if ~isfile(tableFile)
            error('Table file "%s" not found. Run generateErlangBTable first.', tableFile);
        end
        tbl = load(tableFile, 'C_vec', 'GOS_vec', 'A_table');
        loadedFile = tableFile;
    end

    % Exact integer channel lookup (no interpolation across C)
    rowIdx = find(tbl.C_vec == C, 1);
    if isempty(rowIdx)
        error('C = %d is not found in the table.', C);
    end

    % Bounds check for GOS
    if GOS < tbl.GOS_vec(1) || GOS > tbl.GOS_vec(end)
        error('GOS = %.4g is outside table range [%.4g, %.4g].', ...
              GOS, tbl.GOS_vec(1), tbl.GOS_vec(end));
    end

    % 1D linear interpolation strictly along GOS
    A = interp1(tbl.GOS_vec, tbl.A_table(rowIdx, :), GOS, 'linear');
end