# Root cause: floating-point overflow → NaN freeze

In `cpp/RL_Agent_2states.h` (upstream commit `594368d`), queue-signal membership is

```text
1 / (1 + a2 * exp(-b2 * s2))   with   a2 = exp(b2 * centre)
```

When the Tier-3 backlog is large compared with the recent range, `a2` overflows to
`inf`, `exp(-b2 * s2)` underflows to `0`, and the membership / value / promotion test
become **NaN**. For NaN, `left <= right` is false, so the page is **never promoted**.

`Run_RL_device.cpp` rescales `a2` “to prevent overflow”. **`Run_RL.cpp` — the binary
behind Figs. 7, 8, 10 and 11 — does not.**

## Measurements (released numerics = `code`)

| Grid | NaN share of promotion decisions | Notes |
|---|---|---|
| Fig. 7 static (18 settings) | median **96%**, range 93–99% | Explains why Fig. 7 “reproduces”: learning freezes after an early burst |
| Fig. 8 drift (24 settings) | median **98.5%**, range 0–99% | The 7 settings specially tuned in `reproduce.sh` keep NaN lower; the other 17 freeze |

Source: `p3_variants_fig{7,8}.csv`, rows with
`rl_variant` containing `numerics=code` (bit-identical to released `Run_RL` aside from
NaN counters).

Traces with `--trace-every` show essentially all promotions in the first ~50,000
requests (~5% of a 1e6-request run); after that every decision is NaN while the
Tier-3 backlog grows to hundreds of thousands of tasks.

## Other public agent versions also miss Fig. 8

| Agent | Fig. 8 speed vs paper (geo-mean) | Fig. 7 vs paper |
|---|---|---|
| Review artifact `432735f` (overflow-safe) | **0.32×** | 0.22× |
| Final commit `594368d` (overflow / NaN) | **0.37×** | 0.95× (via freeze) |
| Best hyperparameter search over released knobs | 0.71× | 0.85× |

Neither public version reproduces the paper’s Fig. 8 ReStore bars.
