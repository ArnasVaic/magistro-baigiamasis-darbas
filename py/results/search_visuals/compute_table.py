# Computation cost per case, from the trial timestamps and solve times in the journals.
# Wall time: first trial start to last trial end. CPU time: sum of solve times (the solver is
# single threaded, so one solve second is one CPU second).

import numpy as np
from optuna.trial import TrialState

from common import CASES, DATA, label, trials

print(f"{DATA}")
print(f"{'case':<34} {'node':<8} {'trials':>6} {'failed':>6} {'wall h':>7} {'CPU h':>7} {'solve s':>8}")
total_wall, total_cpu = 0.0, 0.0
for case in CASES:
    ts = [t for t in trials(case) if t.datetime_start and t.datetime_complete]
    wall = (max(t.datetime_complete for t in ts) - min(t.datetime_start for t in ts)).total_seconds() / 3600
    solve = np.array([t.user_attrs["solve_s"] for t in ts if "solve_s" in t.user_attrs])
    failed = sum(t.state == TrialState.FAIL for t in ts)
    node = ts[0].user_attrs.get("worker", "?").split(":")[0]
    total_wall = max(total_wall, wall)
    total_cpu += solve.sum() / 3600
    print(f"{label(case):<34} {node:<8} {len(ts):>6} {failed:>6} {wall:>7.2f} {solve.sum() / 3600:>7.1f} {solve.mean():>8.0f}")
print(f"{'all (parallel)':<34} {'':<8} {'':>6} {'':>6} {total_wall:>7.2f} {total_cpu:>7.1f}")
