function A = getErlangB_A_fzero(C, GOS)
% GETERLANGB_A_FZERO Finds high-precision traffic intensity A by solving
% B(C, A) - GOS = 0 using MATLAB's fzero.
%
% Inputs:
%   C   - Number of channels (positive integer)
%   GOS - Grade of Service (0 < GOS < 1)

    if C < 1 || floor(C) ~= C
        error('Number of channels C must be a positive integer.');
    end
    if GOS <= 0 || GOS >= 1
        error('GOS must be strictly between 0 and 1.');
    end

    objFunc = @(a) erlangB_recursive(C, a) - GOS;

    % Guaranteed sign-changing bracket: objFunc(0) = -GOS < 0
    A_low  = 0;
    A_high = max(1, C);

    % Double upper bound until B(C, A_high) > GOS
    while objFunc(A_high) < 0
        A_low  = A_high;
        A_high = A_high * 2;
    end

    opts = optimset('TolX', 1e-12);
    A = fzero(objFunc, [A_low, A_high], opts);
end

function B = erlangB_recursive(C, A)
    B = 1.0;
    for k = 1:C
        B = (A * B) / (k + A * B);
    end
end