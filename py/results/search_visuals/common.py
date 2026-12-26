# Shared loading and styling for the search visuals.
# IC_PARAM_SEARCH_RATIO picks the run, as in ic_param_search/cases.py:
#   stoichiometric (default, 5:3) -> data/,  experiment (about 5:2.76) -> data-experiment/

import os
import sys
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
import optuna
from matplotlib.colors import to_rgb
from optuna.storages import JournalStorage
from optuna.storages.journal import JournalFileBackend
from optuna.trial import TrialState
from yag_utils.constants import P_TRUE

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "ic_param_search"))
from cases import fitted_target

RATIO = os.environ.get("IC_PARAM_SEARCH_RATIO", "stoichiometric")
DATA = {"stoichiometric": "data", "5:3": "data", "experiment": "data-experiment"}[RATIO]
DATA_DIR = Path(__file__).resolve().parent.parent / "ic_param_search" / DATA
OUT_DIR = Path(__file__).resolve().parent / "out" / DATA

# case -> (IC family, quantile)
CASES = {
    "checkerboard": ("Ideali", None),
    "random_squares_q1": ("Atsitiktinės dalelės", "$Q_1$"),
    "random_squares_median": ("Atsitiktinės dalelės", "Mediana"),
    "random_squares_q3": ("Atsitiktinės dalelės", "$Q_3$"),
    "perlin_q1": ("Perlino triukšmas", "$Q_1$"),
    "perlin_median": ("Perlino triukšmas", "Mediana"),
    "perlin_q3": ("Perlino triukšmas", "$Q_3$"),
}
COLORS = {"Ideali": "#257de0", "Atsitiktinės dalelės": "#f47230", "Perlino triukšmas": "#00b894"}
MARKERS = {None: "s", "$Q_1$": "v", "Mediana": "o", "$Q_3$": "^"}
# For figures with a panel per IC family: colour tells the instance apart, the same in every panel
QUANTILE_COLORS = {None: "#444444", "$Q_1$": "#257de0", "Mediana": "#f47230", "$Q_3$": "#00b894"}

D_KEYS = [f"logD{i}" for i in range(1, 6)]
K_KEYS = [f"logk{i}" for i in range(1, 4)]
LOG_D_RANGE = (-20.0, -12.0)
LOG_K_RANGE = (-12.0, -6.0)

optuna.logging.set_verbosity(optuna.logging.WARNING)
plt.style.use("ggplot")
# Same font as the thesis (doc/config/text.typ), math included. Needs Libertinus Serif installed.
plt.rcParams.update({
    "font.family": "Libertinus Serif",
    # The figures are ~12 in wide and shrink to the page width, so a larger base size
    "font.size": 13,
    "legend.fontsize": 11,
    "mathtext.fontset": "custom",
    "mathtext.rm": "Libertinus Serif",
    "mathtext.it": "Libertinus Serif:italic",
    "mathtext.bf": "Libertinus Serif:bold",
    # Computer Modern, like Typst's default math font in the thesis
    "mathtext.cal": "cmsy10",
})


def label(case: str) -> str:
    family, q = CASES[case]
    return family if q is None else f"{family}, {q}"


def style(case: str) -> dict:
    family, q = CASES[case]
    return dict(color=COLORS[family], marker=MARKERS[q])


BAR_WIDTH = 0.26  # of a group, one bar per instance of an IC family


def bar_style(case: str) -> tuple[float, dict]:
    """Offset of the case's bar in its group and its look: the median solid, Q1 and Q3 lighter."""
    family, q = CASES[case]
    group = [c for c, (f, _) in CASES.items() if f == family]
    color = np.array(to_rgb(QUANTILE_COLORS[q]))
    if q in ("$Q_1$", "$Q_3$"):
        color = 0.45 * color + 0.55  # mixed with white
    offset = (group.index(case) - (len(group) - 1) / 2) * BAR_WIDTH
    return offset, dict(width=BAR_WIDTH * 0.9, color=color, zorder=2)


def trials(case: str) -> list[optuna.trial.FrozenTrial]:
    """All trials of the case's study, failed ones included."""
    path = DATA_DIR / case / "optuna-journal.log"
    study = optuna.load_study(study_name=case, storage=JournalStorage(JournalFileBackend(str(path))))
    target = fitted_target(study)
    if target is not None and not np.allclose(target, P_TRUE):
        print(f"WARNING: {case} was fitted to {target.tolist()}, not to P_TRUE, its losses are outdated", file=sys.stderr)
    return study.get_trials(deepcopy=False)


def complete(case: str) -> list[optuna.trial.FrozenTrial]:
    return [t for t in trials(case) if t.state == TrialState.COMPLETE]


def save(fig, name: str) -> None:
    OUT_DIR.mkdir(exist_ok=True)
    fig.savefig(OUT_DIR / name, dpi=200, bbox_inches="tight")
    print(OUT_DIR / name)
