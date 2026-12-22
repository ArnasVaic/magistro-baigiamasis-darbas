# Why Al2O3 is too low in every fit. The solver conserves both oxides, so a 5:3 start can only
# reach mass fractions whose total Al2O3 : Y2O3 is 5:3. The experiment's percentages imply less
# Y2O3, so some error is left whatever D and k are. Prints that error (the closest 5:3 mass
# fractions to each experimental column, sum 100%) and the residuals of the best trials.
# IC_PARAM_SEARCH_RATIO=experiment shows the run that started from the experiment's own ratio.

import numpy as np
from yag_utils.constants import MOLAR_MASSES, P_TRUE
from yag_utils.stoichiometry import OXIDE_UNITS, y2o3_per_al2o3

from common import CASES, DATA, complete, label

# Columns of the experimental data table in the thesis
EXPERIMENT = {
    "1300 C, 24 h": [29.26, 18.27, 15.10, 30.76, 6.61],
    "1400 C, 6 h": [29.48, 19.32, 14.84, 24.30, 12.05],
    "1600 C, 19 h": [29.21, 19.37, 15.08, 24.06, 12.27],
}
np.set_printoptions(precision=2, suppress=True)


def closest(p: np.ndarray, ratio: float) -> np.ndarray:
    """Mass percentages nearest to p that sum to 100 and hold Y2O3 / Al2O3 = ratio."""
    units = OXIDE_UNITS / np.asarray(MOLAR_MASSES)[:, None]
    a = np.stack([np.ones(5), units[:, 1] - ratio * units[:, 0]])
    return p - a.T @ np.linalg.solve(a @ a.T, a @ p - np.array([100, 0]))


print("Residuals: Al2O3, Y2O3, YAM, YAP, YAG, percentage points\n")
for name, p in EXPERIMENT.items():
    p = np.array(p)
    d = closest(p, 3 / 5) - p
    target = "  <- P_TRUE" if np.allclose(p, P_TRUE) else ""
    print(f"{name:<13} 5:{5 * y2o3_per_al2o3(p):.2f}  lowest error from a 5:3 start {d}, L = {np.mean(d**2):.2f}{target}")

print(f"\nBest trials, {DATA}")
for case in CASES:
    best = min((t for t in complete(case) if "fixed_params" not in t.system_attrs), key=lambda t: t.value)
    print(f"{label(case):<30} L = {best.value:.2f} {np.array(best.user_attrs['p_pred']) - P_TRUE}")
