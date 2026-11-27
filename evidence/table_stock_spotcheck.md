# Stock upstream spot-check (soft-hole closer)

**Tree:** unmodified [BU-DiSC/ReStore](https://github.com/BU-DiSC/ReStore) @ `594368d`  
**Binary:** `build/restore` → `Run_*` as built by upstream CMake (no cs632 patches).  
**Args:** same as `scripts/reproduce.sh` fig8 (`rl_args` / `temp_args`).  
**Clock:** authors’ default simulated tiers (sleeping I/O threads).  

Script: `scripts/stock_fig8_spotcheck.sh`  
Raw CSV: `results/stock_spotcheck/stock_spotcheck.csv` (filled by the script).

| Workload | Policy | Paper (s) | Stock upstream (s) | Stock / paper | Promotions T2→T1 |
|---|---|---:|---:|---:|---:|
| C @ 300/800 | LRFU | 246.1 | *pending* | | |
| C @ 300/800 | TEMP | 78.6 | *pending* | | |
| C @ 300/800 | **ReStore** | **70.2** | *pending* | | |
| D @ 300/800 | LRFU | 551.1 | *pending* | | |
| D @ 300/800 | TEMP | 140.0 | *pending* | | |
| D @ 300/800 | **ReStore** | **128.9** | *pending* | | |

Pass criterion for the soft hole: baselines near the paper; released ReStore still
~2–4× slower than the paper bar on C/D (same qualitative gap as the calibrated grids).

Prior real-clock checks on the instrumented tree (bit-identical decisions when
unflagged) already showed D @ 300/800 ReStore ≈ **567 s** vs paper **129 s**
(`repro_fig8_real_check.csv`).
