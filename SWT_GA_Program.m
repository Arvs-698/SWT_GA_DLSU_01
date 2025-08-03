function savoniusGA
    % Global constants
    rho = 1.2250;        % Air density (kg/m^3)
    V = 2.08;            % Wind speed (m/s)
    P_theoretical = 4.7549;  % Theoretical wind power (Watts)
    
    % Variable bounds: [Height, Diameter, OverlapRatio, HelicalAngle, TSR]
    lb = [1.0, 0.1, 0.1, 90, 0.5];
    ub = [2.0, 1.0, 0.3231, 180, 1.0];

    % Run GA
    options = optimoptions('ga', 'Display', 'iter', 'PopulationSize', 100, ...
        'MaxGenerations', 50, 'UseParallel', false);

    [x_opt, Cp_opt] = ga(@(x)objectiveCp(x, rho, V, P_theoretical), ...
                         5, [], [], [], [], lb, ub, ...
                         @(x)nonlcon(x), options);

    % Output Results
    fprintf('\nOptimized Parameters:\n');
    fprintf('Height (m): %.4f\n', x_opt(1));
    fprintf('Diameter (m): %.4f\n', x_opt(2));
    fprintf('Overlap Ratio: %.4f\n', x_opt(3));
    fprintf('Helical Angle (deg): %.4f\n', x_opt(4));
    fprintf('Tip Speed Ratio: %.4f\n', x_opt(5));
    fprintf('Maximum Cp: %.4f\n', -Cp_opt);
end

function Cp = objectiveCp(x, rho, V, P_theoretical)
    % Extract design variables
    H = x(1);
    D = x(2);
    e_ratio = x(3);  % Overlap ratio
    theta = x(4);    % Helical angle (unused for now)
    TSR = x(5);
    
    R = D / 2;
    A = H * D;
    omega = TSR * V / R;

    % Mock torque model (replace with surrogate or simulation model)
    % Example: Torque is proportional to swept area and overlap adjustment
    torque = 0.3 * A * (1 - e_ratio) * cosd(theta - 90);  % Arbitrary model

    % Ensure torque is non-negative
    torque = max(0, torque);

    % Power from rotor
    P_rotor = torque * omega;

    % Power coefficient
    Cp_val = P_rotor / P_theoretical;

    % Penalize if Cp is outside desired range
    if Cp_val < 0.21 || Cp_val > 0.59
        Cp = 100;  % Large penalty
    else
        Cp = -Cp_val;  % Negative for maximization in GA
    end
end

function [c, ceq] = nonlcon(x)
    % Torque must be >= 0, but already enforced in model
    % No equality constraint
    c = [];
    ceq = [];
end
