# Stock upstream spot-check (soft-hole closer)

**Tree:** unmodified [BU-DiSC/ReStore](https://github.com/BU-DiSC/ReStore) @ `594368d`
**Binary:** stock `build/restore` (no cs632 patches, no virtual clock).
**Args:** same as `scripts/reproduce.sh` fig8 (`rl_args` / `temp_args`).

Script: `scripts/stock_fig8_spotcheck.sh`  
Raw CSV: `results/stock_spotcheck/stock_spotcheck.csv`

| Workload | Policy | Paper (s) | Stock upstream (s) | Stock / paper | Promotions T2→T1 |
|---|---|---:|---:|---:|---:|
| C @ 300/800 | LRFU | 246.1 | 241.8 | 0.98× | 97017 |
| C @ 300/800 | TEMP | 78.6 | 77.1 | 0.98× | 16614 |
| C @ 300/800 | **ReStore** | 70.2 | **201.2** | **2.87×** | 229862 |
| D @ 300/800 | LRFU | 551.1 | 541.4 | 0.98× | 72151 |
| D @ 300/800 | TEMP | 140.0 | 137.8 | 0.98× | 22505 |
| D @ 300/800 | **ReStore** | 128.9 | **568.8** | **4.41×** | 3896 |

### Takeaway

Soft hole **closed**. On unmodified upstream, baselines are within **2%** of the
paper; released ReStore is **2.87×** (C) and **4.41×** (D) slower than the paper
bars. Speedup vs LRFU: paper claims 3.51× / 4.28×; stock yields **1.20× / 0.95×**.

Raw stock logs (excerpt): `results/stock_spotcheck/logs/{C,D}_{LRFU,RL}.log`.
