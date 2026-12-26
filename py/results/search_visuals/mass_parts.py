# Mass fractions of the best trial of every case minus the experimental ones as grouped bars, per
# species, one panel per IC family, one bar per instance (the median solid, as in best_params.py).
# Zero = the experiment. Trial 0 (the enqueued earlier fit) is left out, as in history.py.

import matplotlib.pyplot as plt
import numpy as np
from yag_utils.constants import P_TRUE

from common import CASES, COLORS, bar_style, complete, save

SPECIES = [r"Al$_2$O$_3$", r"Y$_2$O$_3$", "YAM", "YAP", "YAG"]

families = list(COLORS)
fig, axes = plt.subplots(1, 3, figsize=(12, 4.8), sharey=True)

for case, (family, q) in CASES.items():
    best = min((t for t in complete(case) if "fixed_params" not in t.system_attrs), key=lambda t: t.value)
    diff = np.array(best.user_attrs["p_pred"]) - P_TRUE
    dx, bar = bar_style(case)
    axes[families.index(family)].bar(np.arange(len(SPECIES)) + dx, diff, **bar,
                                     label=f"{q or family} ($\\mathcal{{L}}$ = {best.value:.2f})")

for ax, family in zip(axes, families):
    ax.axhline(0, color="black", lw=1, zorder=3)
    ax.set_title(family)
    ax.set_xticks(range(len(SPECIES)), [f"{s}\n{p:.2f}%" for s, p in zip(SPECIES, P_TRUE)])
    ax.set_xlim(-0.5, len(SPECIES) - 0.5)
    ax.grid(axis="x", visible=False)
    ax.tick_params(labelleft=True)
    # Below the panel, so it never covers a bar
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, -0.3), ncol=1, frameon=False)
axes[0].set_ylabel(r"$\hat{p}_i - p_i$, proc. p.")
fig.tight_layout()

save(fig, "mass_parts.png")
