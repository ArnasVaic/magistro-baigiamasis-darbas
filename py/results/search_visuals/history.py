# Loss of every trial by trial number and the best loss so far, one panel per IC family.
# Trial 0 is the enqueued earlier (midterm) fit, not proposed by the sampler, so it is left out.

import matplotlib.pyplot as plt
import numpy as np

from common import CASES, COLORS, QUANTILE_COLORS, complete, save

families = list(COLORS)
fig, axes = plt.subplots(1, 3, figsize=(12, 3.5), sharey=True)

for case, (family, q) in CASES.items():
    ax = axes[families.index(family)]
    ts = sorted((t for t in complete(case) if "fixed_params" not in t.system_attrs), key=lambda t: t.number)
    n = np.array([t.number for t in ts])
    loss = np.array([t.value for t in ts])
    ax.scatter(n, loss, s=3, alpha=0.1, color="gray")
    ax.step(n, np.minimum.accumulate(loss), where="post", lw=1.5, color=QUANTILE_COLORS[q], label=q or family)

for ax, family in zip(axes, families):
    ax.set_title(family)
    ax.set_yscale("log")
    ax.set_xlabel("Bandymas")
    ax.set_ylabel(r"$\mathcal{L}$", rotation=0, labelpad=12, fontsize=14)
    ax.tick_params(labelleft=True)
    ax.legend()
fig.tight_layout()

save(fig, "history.png")
