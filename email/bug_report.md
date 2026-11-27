# Bug-report email (draft)

**To:** Tianru Zhang \<tianru.zhang@it.uu.se\>, Manos Athanassoulis \<mathan@bu.edu\>  
**Cc:** Tarikul Islam Papon \<t.papon@umb.edu\>, Teona Bagashvili \<teona@bu.edu\>, Salman Toor \<salman.toor@it.uu.se\>  
**Subject:** ReStore artifact: cannot reproduce Fig. 8 from released `Run_RL` (possible NaN overflow in agent)

---

Dear ReStore authors,

I am a student at IIT Bombay reproducing your SIGMOD 2026 paper
(*ReStore*, PACMMOD 4(3), doi:10.1145/3802104) from the public artifact
[BU-DiSC/ReStore](https://github.com/BU-DiSC/ReStore) at commit `594368d`.

I can match your **baseline** Fig. 7/8 bars closely, but I **cannot** match the
**ReStore / Fig. 8** bars from the released `Run_RL` path, and I believe I have
found a numeric bug that may explain part of the gap. I would be grateful if you
could confirm whether Fig. 8 was produced by a different binary, commit, or
unpublished configuration.

### What matches

Using your workloads and `scripts/reproduce.sh` arguments, with a simulated-tier
setup calibrated **only** on the baselines (CPU times from Table 8; never fitted
to ReStore):

- Fig. 8 baselines: median relative error vs the paper bars ≈ **0.2%** (154/165 bars within 5%).
- Fig. 7 released ReStore is close to the paper — but see below.

Paper bars were read from the vector PDF (not estimated from screenshots).

### What does not match (Fig. 8)

At the setting quoted in the text (Tier1 3%, Tier2 8%):

| Workload | Paper: ReStore vs LRFU | Released `Run_RL` vs LRFU | Released runtime / paper ReStore bar |
|---|---:|---:|---:|
| A | 2.81× | 0.63× | 4.49× |
| C | 3.51× | 1.21× | 2.89× |
| D | 4.28× | 0.97× | 4.39× |

Across all 24 Fig. 8 cells, released ReStore is about **2.6× slower** than the
paper’s ReStore bars (geo-mean). TEMP is typically faster than released ReStore
under drift.

I also ran the same headline cells on an **unmodified** build of `594368d` (no
instrumentation, stock `restore` CLI, exact `reproduce.sh` flags):

| Cell | LRFU (paper → stock) | TEMP | ReStore (paper → stock) |
|---|---|---|---|
| C @ 300/800 | 246.1 → **241.8 s** | 78.6 → **77.1 s** | 70.2 → **201.2 s** (2.87× paper) |
| D @ 300/800 | 551.1 → **541.4 s** | 140.0 → **137.8 s** | 128.9 → **568.8 s** (4.41× paper) |

So the Fig. 8 gap is not an artifact of my calibrated simulator. Stock logs are in
the packet linked below.

### Suspected bug in the released agent

In `cpp/RL_Agent_2states.h`, membership for the queue signal is effectively

```text
1 / (1 + a2 * exp(-b2 * s2))  with  a2 = exp(b2 * centre)
```

When the backlog is large relative to the recent range, `a2` overflows to `+inf`
and the promotion test becomes **NaN**. NaN comparisons fail, so promotions stop.

- `Run_RL_device.cpp` comments that it rescales “to prevent overflow”.
- **`Run_RL.cpp` (used for Figs. 7, 8, 10, 11 per the README) does not.**

With counters on the released numerics I see **~93–99% NaN decisions** on most
static and untuned drifting settings; promotions concentrate in the first ~5% of
the run. The 7 Fig. 8 settings that `reproduce.sh` specially tunes keep adapting
longer (larger `num_elements_to_consider`), which matches where released ReStore
moves at all.

Interestingly, the review-artifact agent at `432735f` is overflow-safe but still
does **not** reach the paper’s Fig. 8 speed (~0.32× of the paper bars in my grids).

### Questions

1. Was Fig. 8 produced with `Run_RL`, `Run_RL_device`, or another tree/commit?
2. Are there hyperparameters for Fig. 8 beyond what `scripts/reproduce.sh` encodes?
3. Could you share one raw log for workload C (or D) at capacities 300/800 so I can
   compare promotion counts and runtime?
4. Is the NaN/`a2` overflow in `Run_RL` known, and was a patched agent used for the paper figures?

### Reproducibility packet

Full tables, stock spot-check script, and notes:

https://github.com/Quasar-iwnl/ReStore-fig8-repro

Instrumented fork (NaN counters; defaults remain bit-identical to upstream):

https://github.com/Quasar-iwnl/ReStore/tree/cs632

I am happy to be wrong about any of this — my goal is to finish a faithful
reproduction and, if useful, help fix the artifact. Thank you for your time and
for releasing the code.

Best regards,  
Gautam Siddharth  
IIT Bombay  
(CS 632 course project)

---

## Shorter GitHub issue variant

Title: `Fig. 8 not reproducible from Run_RL @ 594368d; possible NaN overflow in RL_Agent_2states.h`

Body: paste the “What matches / What does not match / Suspected bug / Questions”
sections and link the packet repo.
