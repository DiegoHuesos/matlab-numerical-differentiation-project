# Choosing a step size for numerical differentiation

How small should a finite-difference step be? Andrea del Carmen Aguilar Alva and Diego Hernández Delgado studied this question for *Algoritmos numéricos por computadora* at ITAM. The [original report (PDF, in Spanish)](docs/numerical-differentiation-report.pdf) presents their derivation and experiments. The [MATLAB script](src/compare_step_sizes.m) is a new reproduction based on that report.

![Absolute error versus step size for five finite-difference formulas on two polynomials. At very small steps, several curves rise as subtraction loses precision.](figures/error-vs-step.png)

Each panel shows one polynomial. The horizontal axis is the step size and the vertical axis is absolute error. Both axes are logarithmic. Gaps can occur where the computed error is exactly zero. Those samples still count when choosing the best step.

## The experiment

At `x = 0.5`, the script evaluates 70 logarithmically spaced steps from `1e-17` to `1e3`. Four formulas estimate the first derivative (D1): forward, backward, three-point centered and five-point centered differences. A fifth formula estimates the second derivative (D2) with a three-point centered difference.

| Polynomial | Exact first derivative at 0.5 | Exact second derivative at 0.5 |
| --- | ---: | ---: |
| −0.1x⁴ − 0.15x³ − 0.5x² − 0.25x + 1.2 | −0.9125 | −1.75 |
| x⁶ − 1 | 0.1875 | 1.875 |

Large steps can give poor local approximations. At the other extreme, nearby function values can round to the same number before subtraction. For example, in double precision, adding `1e-17` to `0.5` leaves the stored value unchanged. The forward difference then returns zero for both polynomials.

## A correction to the original report

On page 10, variables named `h_min_error_...` store the minimum absolute **error**. To find the **step** that produced it, the script uses the index returned by `min`:

```matlab
[minError, idx] = min(errors, [], 1);
bestH = h(idx);
```

Each column corresponds to one formula. The result is the best step **among the 70 sampled** for that formula and polynomial. If several steps tie, the script reports the smallest one because the grid is in ascending order. Very small errors and the selected steps can vary with floating-point evaluation.

For the quartic polynomial, the forward difference reached its smallest error of `6.96e-9` at `h = 4.96e-9`. The three-point centered formula reached a smaller error of `3.36e-13` at a larger step, `h = 5.30e-7`. The figure above and all ten reported minima come from the same [MATLAB R2024b run on GitHub Actions](https://github.com/DiegoHuesos/matlab-numerical-differentiation-project/actions/runs/51896812888).

## Run in MATLAB

From the repository root, run this command in MATLAB:

```matlab
run('src/compare_step_sizes.m')
```

Or run it from a terminal with MATLAB on the path:

```sh
matlab -batch "run('src/compare_step_sizes.m')"
```

The script prints ten rows with the best sampled step and its error. It also writes the plot to `figures/error-vs-step.png`. It uses base MATLAB, evaluates the polynomials in double precision and supplies the analytic reference values directly. The original report computed the references symbolically.
