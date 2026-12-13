# Loss of every trial against each parameter (Optuna's slice plot), all cases overlaid.
# A sharp valley means the data pins the parameter down, a flat floor means it does not.

import matplotlib.pyplot as plt

from common import CASES, D_KEYS, K_KEYS, LOG_D_RANGE, LOG_K_RANGE, complete, label, save, style

keys = D_KEYS + K_KEYS
fig, axes = plt.subplots(2, 4, figsize=(13, 6), sharey=True)

for case in CASES:
    ts = complete(case)
    for ax, key in zip(axes.flat, keys):
        ax.scatter([t.params[key] for t in ts], [t.value for t in ts], s=2, alpha=0.2,
                   color=style(case)["color"], label=label(case) if key == keys[0] else None)

for ax, key in zip(axes.flat, keys):
    ax.set_yscale("log")
    ax.set_xlim(*(LOG_D_RANGE if key.startswith("logD") else LOG_K_RANGE))
    sym, i = key[3], key[4]
    ax.set_xlabel(f"$\\log_{{10}} {sym}_{i}$")
for ax in axes[:, 0]:
    ax.set_ylabel(r"$\mathcal{L}$")
fig.legend(loc="lower center", ncol=4, fontsize=8, markerscale=5, bbox_to_anchor=(0.5, -0.06))
fig.tight_layout()

save(fig, "slices.png")
