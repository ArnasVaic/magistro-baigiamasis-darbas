# Best parameter set of every case as grouped bars, one column per IC family: D on the top row,
# k on the bottom row, one bar per instance (Q1, median, Q3) for every parameter. The median
# instance is drawn solid, Q1 and Q3 lighter: its values are taken as the parameters of the IC,
# the other two show the spread. Log axes, each row's y range = its search range, so the bars
# grow from the lower search limit. Trial 0 (the enqueued earlier fit) is left out, as in history.py.
# The search runs in SI units, the figure shows um like the thesis: 1 m^2 = 1e12 um^2, 1 m^3 = 1e18 um^3.

import matplotlib.pyplot as plt
import numpy as np
from matplotlib.colors import to_rgb

from common import CASES, COLORS, D_KEYS, K_KEYS, LOG_D_RANGE, LOG_K_RANGE, QUANTILE_COLORS, complete, save

SHIFT = {**dict.fromkeys(D_KEYS, 12), **dict.fromkeys(K_KEYS, 18)}  # log10 of the m -> um factor
BAR_WIDTH = 0.26
ROWS = ((0, D_KEYS, LOG_D_RANGE, "D"), (1, K_KEYS, LOG_K_RANGE, "k"))

families = list(COLORS)
fig, axes = plt.subplots(2, 3, figsize=(12, 7.5), sharey="row")

for case, (family, q) in CASES.items():
    col = families.index(family)
    cases_here = [c for c, (f, _) in CASES.items() if f == family]
    dx = (cases_here.index(case) - (len(cases_here) - 1) / 2) * BAR_WIDTH
    best = min((t for t in complete(case) if "fixed_params" not in t.system_attrs), key=lambda t: t.value)
    color = np.array(to_rgb(QUANTILE_COLORS[q]))
    if q in ("$Q_1$", "$Q_3$"):
        color = 0.45 * color + 0.55  # mixed with white
    for row, keys, _, _ in ROWS:
        axes[row, col].bar(np.arange(len(keys)) + dx, [10 ** (best.params[k] + SHIFT[k]) for k in keys],
                           width=BAR_WIDTH * 0.9, color=color, label=q or family, zorder=2)

for col, family in enumerate(families):
    axes[0, col].set_title(family)
    for row, keys, lim, sym in ROWS:
        ax = axes[row, col]
        ax.set_yscale("log")
        ax.set_ylim(*(10 ** (v + SHIFT[keys[0]]) for v in lim))
        ax.minorticks_off()
        ax.set_xticks(range(len(keys)), [f"${sym}_{i}$" for i in range(1, len(keys) + 1)])
        ax.set_xlim(-0.5, len(keys) - 0.5)
        ax.grid(axis="x", visible=False)
        ax.tick_params(labelleft=True)
    # Below the bottom panel, so it never covers a bar
    axes[1, col].legend(loc="upper center", bbox_to_anchor=(0.5, -0.12), ncol=3, frameon=False)
axes[0, 0].set_ylabel(r"$D$, μm$^2$/s")
axes[1, 0].set_ylabel(r"$k$, μm$^3$/(mol s)")
fig.tight_layout()

save(fig, "best_params.png")
