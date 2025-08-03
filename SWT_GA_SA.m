function savoniusGA_CpSweep
    % Constants
    rho = 1.2250;        % Air density (kg/m^3)
    V = 2.08;            % Wind speed (m/s)
    Cp_targets = 0.21:0.02:0.59;  % Cp sensitivity range

    n = length(Cp_targets);
    results = zeros(n, 7);  % [Cp_target, H, D, Overlap, Helix, TSR, Cp_opt]

    fprintf('Running Sensitivity Analysis from Cp 0.21 to 0.59...\n');

    for i = 1:n
        Cp_target = Cp_targets(i);
        P_theoretical = Cp_target * 0.5 * rho * V^3;

        % Bounds: [H, D, OverlapRatio, HelixAngle, TSR]
        lb = [1.0, 0.1, 0.1, 90, 0.5];
        ub = [2.0, 1.0, 0.3231, 180, 1.0];

        options = optimoptions('ga', ...
            'Display', 'off', ...
            'PopulationSize', 50, ...
            'MaxGenerations', 30);

        [x_opt, Cp_opt] = ga(@(x)objectiveCp(x, rho, V, P_theoretical), ...
                             5, [], [], [], [], lb, ub, ...
                             @(x)nonlcon(x), options);

        results(i, :) = [Cp_target, x_opt, -Cp_opt];
    end

    %% Plotting
    figure('Name','Sensitivity Analysis - Savonius Turbine','NumberTitle','off');

    subplot(3,2,1);
    plot(results(:,1), results(:,2), '-o'); grid on;
    title('Height vs Cp Target'); xlabel('Cp Target'); ylabel('Height (m)');

    subplot(3,2,2);
    plot(results(:,1), results(:,3), '-o'); grid on;
    title('Diameter vs Cp Target'); xlabel('Cp Target'); ylabel('Diameter (m)');

    subplot(3,2,3);
    plot(results(:,1), results(:,4), '-o'); grid on;
    title('Overlap Ratio vs Cp Target'); xlabel('Cp Target'); ylabel('Overlap Ratio');

    subplot(3,2,4);
    plot(results(:,1), results(:,5), '-o'); grid on;
    title('Helical Angle vs Cp Target'); xlabel('Cp Target'); ylabel('Angle (deg)');

    subplot(3,2,5);
    plot(results(:,1), results(:,6), '-o'); grid on;
    title('TSR vs Cp Target'); xlabel('Cp Target'); ylabel('Tip Speed Ratio');

    subplot(3,2,6);
    plot(results(:,1), results(:,7), '-o'); grid on;
    title('Optimized Cp vs Target Cp'); xlabel('Cp Target'); ylabel('Achieved Cp');

    sgtitle('Sensitivity Analysis of Savonius Wind Turbine (Cp = 0.21 to 0.59)');
end

%% Objective Function
function Cp = objectiveCp(x, rho, V, P_theoretical)
    H = x(1);
    D = x(2);
    e_ratio = x(3); 
    theta = x(4);   
    TSR = x(5);

    R = D / 2;
    A = H * D;
    omega = TSR * V / R;

    % Simplified torque model
    torque = 0.3 * A * (1 - e_ratio) * cosd(theta - 90);
    torque = max(0, torque);

    P_rotor = torque * omega;
    Cp_val = P_rotor / P_theoretical;

    if Cp_val < 0.21 || Cp_val > 0.59
        Cp = 100;  % Penalty
    else
        Cp = -Cp_val;  % Maximize Cp
    end
end

%% Nonlinear Constraint
function [c, ceq] = nonlcon(x)
    c = [];
    ceq = [];
end
