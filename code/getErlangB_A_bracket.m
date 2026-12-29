function A = getErlangB_A_bracket(C, GOS, step)
% GETERLANGB_A_BRACKET Finds traffic intensity A by stepping with the
% recursive Erlang B formula to find the two closest bracketing values,
% then linearly interpolating between them.
%
% Inputs:
%   C    - Number of channels (positive integer)
%   GOS  - Grade of Service (0 < GOS < 1)
%   step - (Optional) A-axis step size (default = 0.5 Erlang)

    if nargin < 3 || isempty(step)
        step = 0.5;
    end

    A_low = 0;
    B_low = 0;

    A_high = step;
    B_high = erlangB_recursive(C, A_high);

    % Step forward until we bracket the target GOS
    while B_high < GOS
        A_low  = A_high;
        B_low  = B_high;
        A_high = A_high + step;
        B_high = erlangB_recursive(C, A_high);
    end

    % Linear interpolation between the two closest points
    if B_high == B_low
        A = A_low;
    else
        A = A_low + ((GOS - B_low) / (B_high - B_low)) * (A_high - A_low);
    end
end

function B = erlangB_recursive(C, A)
    B = 1.0;
    for k = 1:C
        B = (A * B) / (k + A * B);
    end
end