function generateErlangBTable(C_max, GOS_vec, outputFile)
% GENERATEERLANGBTABLE Generates and saves an Erlang B lookup table (.mat)
% using the high-precision fzero solver.
%
% Optional Inputs:
%   C_max      - Maximum number of channels (default = 340)
%   GOS_vec    - Row vector of GOS values in (0, 1) (default = 20 standard values)
%   outputFile - Output .mat filename (default = 'erlangB_table.mat')

    if nargin < 1 || isempty(C_max)
        C_max = 340;
    end
    if nargin < 2 || isempty(GOS_vec)
        GOS_vec = [0.0001, 0.0002, 0.0005, 0.001, 0.002, 0.003, 0.005, 0.007, ...
                   0.01,   0.015,  0.02,   0.03,  0.05,  0.07,  0.10,  0.15,  ...
                   0.20,   0.30,   0.40,   0.50];
    end
    if nargin < 3 || isempty(outputFile)
        outputFile = 'erlangB_table.mat';
    end

    C_vec   = (1:C_max)';
    GOS_vec = sort(unique(GOS_vec(:)))'; % Ensure sorted row vector
    A_table = zeros(length(C_vec), length(GOS_vec));

    fprintf('Generating %dx%d Erlang B table...\n', length(C_vec), length(GOS_vec));
    for i = 1:length(C_vec)
        for j = 1:length(GOS_vec)
            A_table(i, j) = getErlangB_A_fzero(C_vec(i), GOS_vec(j));
        end
    end

    save(outputFile, 'C_vec', 'GOS_vec', 'A_table');
    clear getErlangB_A_table; % Clear persistent cache so the new table loads next call
    fprintf('Saved table to %s\n', outputFile);
end