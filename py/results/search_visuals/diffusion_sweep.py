# How much each diffusion coefficient matters: starting from the best fit of a case, one D_i at a
# time is moved over the whole search range (half a decade per step), everything else stays fitted.
# A flat line = that D_i has no effect. The dots mark the fitted values.
#
#   python diffusion_sweep.py         computes the missing points (about 30 min on 8 cores), then draws
#   python diffusion_sweep.py plot    only draws what is there
#
# 12 cells per particle instead of 20: 10 times faster, and every mixture is still exactly 5:3.

import csv
import sys
from concurrent.futures import ThreadPoolExecutor, as_completed

import matplotlib.pyplot as plt
import numpy as np
from yag_model import ModelParameters
from yag_utils.optimization import loss

from common import CASES, D_KEYS, K_KEYS, LOG_D_RANGE, OUT_DIR, complete, label, save  # also finds cases
import cases

CSV = OUT_DIR / "diffusion_sweep.csv"
FIELDS = ["case", "param", "log_d", "loss", "p1", "p2", "p3", "p4", "p5", "lowest"]
GRID = np.arange(LOG_D_RANGE[0], LOG_D_RANGE[1] + 0.1, 0.5)
SPECIES = [r"Al$_2$O$_3$", r"Y$_2$O$_3$", "YAM", "YAP", "YAG"]
COLORS = ["#2a78d6", "#eb6834", "#1baf7a", "#eda100", "#6250d6"]

best = {c: min((t for t in complete(c) if "fixed_params" not in t.system_attrs), key=lambda t: t.value).params
        for c in CASES}


def read() -> dict:
    """(case, parameter, log10 D) -> row, the unchanged fit is stored under the parameter "fit"."""
    if not CSV.exists():
        return {}
    with open(CSV) as f:
        return {(r["case"], r["param"], float(r["log_d"])): r for r in csv.DictReader(f)}


def compute() -> None:
    disc = cases.discretization(12)
    ics = {c: cases.CASES[c].build(disc) for c in CASES}
    # Whole decades first, so an unfinished run already covers the range
    points = [(c, "fit", 0.0) for c in CASES]
    points += [(c, k, float(v)) for part in (GRID[::2], GRID[1::2]) for v in part for c in CASES for k in D_KEYS]
    todo = [p for p in points if p not in read()]

    def solve(point):
        case, key, value = point
        p = best[case] | ({} if key == "fit" else {key: value})
        params = ModelParameters([10 ** p[k] for k in D_KEYS], [10 ** p[k] for k in K_KEYS])
        return point, *cases.solve(params, disc, ics[case])

    new = not CSV.exists()
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    with open(CSV, "a", newline="") as f, ThreadPoolExecutor(8) as pool:
        writer = csv.writer(f)
        if new:
            writer.writerow(FIELDS)
        for i, job in enumerate(as_completed([pool.submit(solve, p) for p in todo]), 1):
            point, p_pred, lowest = job.result()
            writer.writerow([*point, loss(p_pred), *p_pred, lowest])
            f.flush()
            if i % 35 == 0:
                print(f"{i}/{len(todo)}", flush=True)


def plot() -> None:
    rows = read()
    fig, axes = plt.subplots(2, 4, figsize=(13, 6.5), sharex=True, sharey=True)
    # The ideal IC has one instance, the free panel below it holds the legend
    panels = dict(zip(CASES, [axes[0, 0], *axes[0, 1:], *axes[1, 1:]]))
    for case, ax in panels.items():
        for key, species, color in zip(D_KEYS, SPECIES, COLORS):
            line = sorted((v, float(r["loss"])) for (c, k, v), r in rows.items()
                          if c == case and k == key and float(r["lowest"]) > cases.NEGATIVE_TOLERANCE)
            line = sorted(line + [(best[case][key], float(rows[case, "fit", 0.0]["loss"]))])
            x, y = np.array(line).T
            ax.plot(10 ** (x + 12), y, color=color, lw=2, label=f"$D_{key[-1]}$ ({species})")
            ax.plot(10 ** (best[case][key] + 12), float(rows[case, "fit", 0.0]["loss"]), "o", color=color,
                    ms=8, mec="white", mew=1.2, zorder=4, clip_on=False)
        ax.set_title(label(case), fontsize=13)
        ax.set_xscale("log")
        ax.set_yscale("log")
        ax.set_xticks([10.0**e for e in range(-8, 1, 2)])
        ax.minorticks_off()
        ax.tick_params(labelleft=True, labelbottom=True)
        ax.set_xlabel(r"$D_i$, μm$^2$/s")
    axes[0, 0].set_ylabel(r"$\mathcal{L}$", rotation=0, labelpad=12, fontsize=14)
    axes[1, 1].set_ylabel(r"$\mathcal{L}$", rotation=0, labelpad=12, fontsize=14)
    axes[1, 0].axis("off")
    axes[1, 0].legend(*axes[0, 0].get_legend_handles_labels(), loc="center", frameon=False, fontsize=13)
    fig.tight_layout()
    save(fig, "diffusion_sweep.png")


if sys.argv[1:] != ["plot"]:
    compute()
plot()
