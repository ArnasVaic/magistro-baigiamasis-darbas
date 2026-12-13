# Mass fractions of the best trial of every case minus the experimental ones, per species,
# one panel per IC family. Zero = the experiment. Trial 0 (the enqueued earlier fit) is left
# out, as in history.py.

import matplotlib.pyplot as plt
import numpy as np
from yag_utils.constants import P_TRUE

from common import CASES, COLORS, QUANTILE_COLORS, complete, save

SPECIES = [r"Al$_2$O$_3$", r"Y$_2$O$_3$", "YAM", "YAP", "YAG"]

families = list(COLORS)
fig, axes = plt.subplots(1, 3, figsize=(12, 4.8), sharey=True)

for case, (family, q) in CASES.items():
    ax = axes[families.index(family)]
    cases_here = [c for c, (f, _) in CASES.items() if f == family]
    j = cases_here.index(case)
    best = min((t for t in complete(case) if "fixed_params" not in t.system_attrs), key=lambda t: t.value)
    diff = np.array(best.user_attrs["p_pred"]) - P_TRUE
    dx = (j - (len(cases_here) - 1) / 2) * 0.15  # spread the cases within a species
    name = q or family
    # Thin line only to follow one instance across the species, the points carry the values
    ax.plot(np.arange(5) + dx, diff, "o-", ms=6, lw=1, color=QUANTILE_COLORS[q], label=f"{name} ($\\mathcal{{L}}$ = {best.value:.2f})")

for ax, family in zip(axes, families):
    ax.axhline(0, color="black", lw=1)
    ax.set_title(family)
    ax.set_xticks(range(5), [f"{s}\n{p:.2f}%" for s, p in zip(SPECIES, P_TRUE)])
    ax.tick_params(labelleft=True)
    # Below the panel, so it never covers a point
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, -0.3), ncol=1, frameon=False)
axes[0].set_ylabel(r"$\hat{p}_i - p_i$, proc. p.")
fig.tight_layout()

save(fig, "mass_parts.png")
