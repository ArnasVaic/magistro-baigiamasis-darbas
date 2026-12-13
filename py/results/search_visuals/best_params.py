# Best parameter set of every case, one column per IC family: log10 D on the top row, log10 k
# on the bottom row, each row's y range = its search range. Trial 0 (the enqueued earlier fit)
# is left out, as in history.py. Lines only help follow one instance across the parameters.

import matplotlib.pyplot as plt
import numpy as np

from common import CASES, COLORS, D_KEYS, K_KEYS, LOG_D_RANGE, LOG_K_RANGE, QUANTILE_COLORS, complete, save

families = list(COLORS)
fig, axes = plt.subplots(2, 3, figsize=(12, 7.5), sharey="row")

for case, (family, q) in CASES.items():
    col = families.index(family)
    cases_here = [c for c, (f, _) in CASES.items() if f == family]
    dx = (cases_here.index(case) - (len(cases_here) - 1) / 2) * 0.15  # spread the cases within a parameter
    best = min((t for t in complete(case) if "fixed_params" not in t.system_attrs), key=lambda t: t.value)
    for ax, keys in ((axes[0, col], D_KEYS), (axes[1, col], K_KEYS)):
        ax.plot(np.arange(len(keys)) + dx, [best.params[k] for k in keys], "o-", ms=6, lw=1,
                color=QUANTILE_COLORS[q], label=q or family)

for col, family in enumerate(families):
    axes[0, col].set_title(family)
    for ax, keys, lim, sym in ((axes[0, col], D_KEYS, LOG_D_RANGE, "D"), (axes[1, col], K_KEYS, LOG_K_RANGE, "k")):
        ax.set_xticks(range(len(keys)), [f"${sym}_{i}$" for i in range(1, len(keys) + 1)])
        ax.set_xlim(-0.5, len(keys) - 0.5)
        ax.set_ylim(*lim)
        ax.tick_params(labelleft=True)
    # Below the bottom panel, so it never covers a point
    axes[1, col].legend(loc="upper center", bbox_to_anchor=(0.5, -0.12), ncol=3, frameon=False)
axes[0, 0].set_ylabel(r"$\log_{10} D$, m$^2$/s")
axes[1, 0].set_ylabel(r"$\log_{10} k$, m$^3$/(mol s)")
fig.tight_layout()

save(fig, "best_params.png")
