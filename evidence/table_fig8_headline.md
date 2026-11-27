# Fig. 8 headline cells (Tier1 = 3%, Tier2 = 8%, capacities 300 / 800)

Measured **ReStore** = released `Run_RL.cpp` with `scripts/reproduce.sh` per-setting
RL tuning. Baselines use a virtual clock calibrated **only** on the paper's baseline
bars (never on ReStore); median baseline error across Fig. 8 is 0.1–0.6%.

| Workload | Policy | Paper (s) | Measured (s) | Meas/Paper | Paper speedup vs LRFU | Measured speedup vs LRFU |
|---|---|---:|---:|---:|---:|---:|
| A | **ReStore** | 69.8 | 313.2 | 4.49× | 2.81× | 0.63× |
| A | TEMP | 74.3 | 74.3 | 1.00× | — | — |
| A | LRFU | 196.3 | 196.5 | 1.00× | — | — |
| A | XGB | 77.1 | 77.0 | 1.00× | — | — |
| A | tLFU | 201.6 | 201.9 | 1.00× | — | — |
| B | **ReStore** | 433.2 | 413.2 | 0.95× | 1.00× | 1.06× |
| B | TEMP | 548.1 | 547.0 | 1.00× | — | — |
| B | LRFU | 434.6 | 436.3 | 1.00× | — | — |
| B | XGB | 426.3 | 425.2 | 1.00× | — | — |
| B | tLFU | 431.5 | 431.3 | 1.00× | — | — |
| C | **ReStore** | 70.2 | 202.6 | 2.89× | 3.51× | 1.21× |
| C | TEMP | 78.6 | 78.5 | 1.00× | — | — |
| C | LRFU | 246.1 | 245.8 | 1.00× | — | — |
| C | XGB | 86.5 | 86.6 | 1.00× | — | — |
| C | tLFU | 419.3 | 419.3 | 1.00× | — | — |
| D | **ReStore** | 128.9 | 565.5 | 4.39× | 4.28× | 0.97× |
| D | TEMP | 140.0 | 139.9 | 1.00× | — | — |
| D | LRFU | 551.1 | 549.8 | 1.00× | — | — |
| D | XGB | 176.3 | 176.6 | 1.00× | — | — |
| D | tLFU | 530.4 | 529.6 | 1.00× | — | — |

### Takeaway

Baselines match the paper. Released ReStore is **2.9–4.5× slower** than the paper on
A / C / D, so the reported speedups over LRFU (2.81× / 3.51× / 4.28×) become
**0.61× / 1.19× / 0.95×**.
