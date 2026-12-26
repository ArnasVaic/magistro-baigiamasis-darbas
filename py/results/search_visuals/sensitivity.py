# Loss when one parameter of the best fit moves a decade down or up, the others fixed: a flat
# row means the mass fractions say nothing about that parameter. 10 cells per particle instead
# of 20, about 40 s per case on 8 cores. Cases as arguments, by default the median instances.
# On 10 cells the Perlin Q1 and Q3 mixtures come out at about 5:2.9, not 5:3, so their loss is
# lower than in the search. Compare the rows with each other, not with the search.

import sys
from concurrent.futures import ThreadPoolExecutor

from yag_model import ModelParameters
from yag_utils.optimization import loss

from common import D_KEYS, K_KEYS, complete  # also puts ic_param_search on the path
import cases

KEYS = D_KEYS + K_KEYS
disc = cases.discretization(10)

for name in sys.argv[1:] or ["checkerboard", "random_squares_median", "perlin_median"]:
    ic = cases.CASES[name].build(disc)
    best = min((t for t in complete(name) if "fixed_params" not in t.system_attrs), key=lambda t: t.value).params

    def moved(key: str | None, by: int) -> float:
        p = {k: best[k] + (by if k == key else 0) for k in KEYS}
        params = ModelParameters([10 ** p[k] for k in D_KEYS], [10 ** p[k] for k in K_KEYS])
        return loss(cases.solve(params, disc, ic)[0])

    with ThreadPoolExecutor(8) as pool:
        base = pool.submit(moved, None, 0)
        rows = [(k, pool.submit(moved, k, -1), pool.submit(moved, k, 1)) for k in KEYS]
        print(f"\n{name}, best fit L = {base.result():.2f}\n{'':<6} {'x 0.1':>8} {'x 10':>8}")
        for key, down, up in rows:
            print(f"{key[3:]:<6} {down.result():>8.2f} {up.result():>8.2f}")
