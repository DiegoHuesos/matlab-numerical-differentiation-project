% Reproduce the five finite-difference formulas in the ITAM report.
x = 0.5;
h = logspace(-17, 3, 70).';
polynomials = {@(t) -0.1*t.^4 - 0.15*t.^3 - 0.5*t.^2 - 0.25*t + 1.2, ...
               @(t) t.^6 - 1};
% Analytic first and second derivatives at x, one row per polynomial.
reference = [-0.9125, -1.75; 0.1875, 1.875];
methods = ["Forward D1", "Backward D1", "Centered D1 (3 pts)", ...
           "Centered D1 (5 pts)", "Centered D2 (3 pts)"];
styles = {'-', '--', '-.', '-', ':'};
colors = [0.00 0.32 0.56; 0.79 0.30 0.05; 0.08 0.48 0.33; ...
          0.51 0.27 0.58; 0.29 0.29 0.29];

root = fileparts(fileparts(mfilename('fullpath')));
output = fullfile(root, 'figures');
if ~isfolder(output)
    mkdir(output);
end
fig = figure('Color', 'white', 'Position', [100 100 1150 590]);
layout = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
panels = gobjects(1, 2);
panelNames = ["Quartic polynomial", "Sixth-degree polynomial"];
fprintf('Polynomial  %-21s  %14s  %14s\n', 'Formula', 'Best sampled h', 'Minimum error');

for k = 1:numel(polynomials)
    f = polynomials{k};
    left = f(x-h);
    right = f(x+h);
    center = f(x);
    estimates = [(right-center)./h, (center-left)./h, ...
        (right-left)./(2*h), ...
        (-f(x+2*h) + 8*right - 8*left + f(x-2*h))./(12*h), ...
        (right - 2*center + left)./h.^2];
    errors = abs(estimates - reference(k, [1 1 1 1 2]));
    assert(all(isfinite(errors), 'all'), 'Unexpected nonfinite error.');
    [minError, idx] = min(errors, [], 1);
    bestH = h(idx);  % First (smallest) sampled step in case of an exact tie.

    ax = nexttile(layout);
    panels(k) = ax;
    hold(ax, 'on');
    for j = 1:numel(methods)
        fprintf('f%d          %-21s  %14.6e  %14.6e\n', k, methods(j), bestH(j), minError(j));
        curve = errors(:, j);
        curve(curve == 0) = NaN;  % A logarithmic axis cannot display zero.
        plot(ax, h, curve, styles{j}, 'Color', colors(j,:), 'LineWidth', 1.5);
    end
    set(ax, 'XScale', 'log', 'YScale', 'log', 'XLim', [h(1) h(end)], ...
        'XTick', 10.^(-17:4:3), 'FontSize', 11);
    grid(ax, 'on');
    title(ax, panelNames(k));
    xlabel(ax, 'Step size h');
end
linkaxes(panels, 'y');
ylabel(panels(1), 'Absolute error');
title(layout, 'Finite-difference error at x = 0.5');
key = legend(panels(1), methods, 'Orientation', 'horizontal', 'NumColumns', 3);
key.Layout.Tile = 'south';
exportgraphics(fig, fullfile(output, 'error-vs-step.png'), 'Resolution', 160);
