# ReStore Fig. 8 reproducibility packet

Independent reproduction of
[*ReStore: A Reinforcement Learning Approach for Data Migration in Multi-Tiered Storage*](https://dl.acm.org/doi/10.1145/3802104)
(Zhang et al., PACMMOD / SIGMOD 2026).

**Upstream artifact:** [BU-DiSC/ReStore](https://github.com/BU-DiSC/ReStore) @ `594368d`  
**Instrumented fork (methods, CSVs, extensions):** see [Code](#code) below.

## Claim

The paper’s **Fig. 8** (drifting synthetic workloads) **does not reproduce** from the
released `Run_RL` binary / `scripts/reproduce.sh fig8`, even though:

1. All **baseline** policies match the paper’s Fig. 8 bars to a **median ~0.2%** error.
2. A concrete numeric bug (overflow → **NaN** → promotion freeze) is present in the
   released agent used for Figs. 7/8/10/11.
3. The same gap appears on **unmodified** upstream builds (this packet’s stock spot-check)
   and on the earlier review artifact agent (`432735f`).

Fig. 7 *appears* to match the released code because the NaN freeze stops migration early,
which suits static hot sets — not because the agent keeps learning.

## Headline evidence (Tier1=3%, Tier2=8%)

| Workload | Paper: ReStore vs LRFU | Measured released ReStore vs LRFU | ReStore measured / paper |
|---|---:|---:|---:|
| A | **2.81×** faster | **0.63×** (slower) | 4.49× slower than paper bar |
| B | 1.00× | 1.06× | 0.95× (matches; barely migrates) |
| C | **3.51×** faster | **1.21×** | 2.89× slower than paper bar |
| D | **4.28×** faster | **0.97×** | 4.39× slower than paper bar |

Full tables: [`evidence/table_fig8_headline.md`](evidence/table_fig8_headline.md),
[`evidence/table_fig8_aggregate.md`](evidence/table_fig8_aggregate.md).  
Root cause: [`evidence/root_cause_nan.md`](evidence/root_cause_nan.md).

Across all **24** Fig. 8 settings, released ReStore’s geometric-mean runtime is
**~2.63×** the paper’s ReStore bars (≈ **0.38×** the claimed speed).

## Soft-hole closer: stock upstream spot-check ✅

Ran on **unmodified** upstream @ `594368d` (no virtual clock, no cs632 flags),
exact `reproduce.sh` args. Baselines match; released ReStore does not:

| Cell | LRFU stock / paper | TEMP stock / paper | **ReStore stock / paper** | Paper speedup vs LRFU | Stock speedup vs LRFU |
|---|---:|---:|---:|---:|---:|
| C @ 300/800 | 0.98× | 0.98× | **2.87× slower** | 3.51× | **1.20×** |
| D @ 300/800 | 0.98× | 0.98× | **4.41× slower** | 4.28× | **0.95×** |

Full table + logs: [`evidence/table_stock_spotcheck.md`](evidence/table_stock_spotcheck.md),
`results/stock_spotcheck/`.

```bash
git clone https://github.com/BU-DiSC/ReStore.git ReStore-stock
cd ReStore-stock && git checkout 594368d
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build -j
ONLY="C:300:800 D:300:800" STOCK_ROOT=$PWD/ReStore-stock \
  ./ReStore-fig8-repro/scripts/stock_fig8_spotcheck.sh
```

## Bug-report email

Draft for the authors: [`email/bug_report.md`](email/bug_report.md).

## Code

| Piece | Where |
|---|---|
| Upstream | https://github.com/BU-DiSC/ReStore @ `594368d` |
| This packet | this repository |
| Instrumented fork + full lab notebook | [`Quasar-iwnl/ReStore`](https://github.com/Quasar-iwnl/ReStore) branch `cs632` — see `cs632/README.md` |

The fork is bit-identical to upstream when run with **no** extra flags (checked on
dozens of settings). Flags add NaN counters, a virtual clock, and the course extensions.

## Reproduce the calibrated grids (optional)

```bash
git clone -b cs632 https://github.com/Quasar-iwnl/ReStore.git
cd ReStore
# build, then:
python cs632/summarize_final.py
# CSVs already under cs632/results/; see cs632/README.md for full batches
```

## Contact

Reproduction by Gautam Siddharth (Yash) — CS 632 course project, IIT Bombay.
Issues / corrections welcome via GitHub issues on this repo.
