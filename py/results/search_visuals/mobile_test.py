# Which reagent has to move for the model to fit? Only the listed materials diffuse (1e-2 um^2/s),
# the others stand still (1e-8 um^2/s, the lower search limit). The same k for every initial
# condition: the best fit of the random squares median. Follows from diffusion_sweep.py, takes
# about 2 min on 8 cores. 12 cells per particle, as there.

from concurrent.futures import ThreadPoolExecutor

from yag_model import ModelParameters
from yag_utils.optimization import loss

from common import CASES, K_KEYS, complete, label  # also puts ic_param_search on the path
import cases

best = min((t for t in complete("random_squares_median") if "fixed_params" not in t.system_attrs), key=lambda t: t.value)
k = [10 ** best.params[key] for key in K_KEYS]
disc = cases.discretization(12)
MOBILE = {"Al2O3": (1,), "Y2O3": (2,), "Y2O3, YAM, YAP": (2, 3, 4)}


def solve(job):
    mobile, case = job
    d = [1e-14 if i in MOBILE[mobile] else 1e-20 for i in range(1, 6)]
    return loss(cases.solve(ModelParameters(d, k), disc, cases.CASES[case].build(disc))[0])


jobs = [(m, c) for m in MOBILE for c in CASES]
with ThreadPoolExecutor(8) as pool:
    losses = dict(zip(jobs, pool.map(solve, jobs)))
print(f"{'L, mobile:':<32}" + "".join(f"{m:>16}" for m in MOBILE))
for c in CASES:
    print(f"{label(c):<32}" + "".join(f"{losses[m, c]:>16.2f}" for m in MOBILE))
