#!/usr/bin/env bash
# Soft-hole closer: run headline Fig. 8 cells with UNMODIFIED upstream at 594368d.
# Exact CLI arguments match scripts/reproduce.sh (fig8 + rl_args + temp_args).
#
# Usage:
#   STOCK_ROOT=../ReStore-stock OUT=../ReStore-repro/results ./stock_fig8_spotcheck.sh
# Optional: only a subset, e.g. ONLY="C:300:800 D:300:800"
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKET="$(cd "$SCRIPT_DIR/.." && pwd)"
STOCK_ROOT="${STOCK_ROOT:-$PACKET/../ReStore-stock}"
OUT="${OUT:-$PACKET/results/stock_spotcheck}"
ONLY="${ONLY:-A:300:800 B:300:800 C:300:800 D:300:800}"

RESTORE="$STOCK_ROOT/build/restore"
[[ -x "$RESTORE" ]] || { echo "missing $RESTORE — build ReStore-stock first"; exit 1; }

declare -A WL=(
  [A]="5hf90+10hf80_1e4_rw1_1e6"
  [B]="5hf90+10hf80+20hf80_1e4_rw1_1e6"
  [C]="5hf90*10_1e4_rw1_1e6"
  [D]="5hf90*50_1e4_rw1_1e6"
)

# From reproduce.sh RL_TUNED for fig8
rl_extra() {  # letter t1 t2
  case "$1:$2:$3" in
    A:300:800)  echo "-a_b_update_freq_s1 6 -a_b_update_freq_s2 6 -num_elements_to_consider_s1 1000 -num_elements_to_consider_s2 1000" ;;
    A:300:1600) echo "-a_b_update_freq_s1 3 -a_b_update_freq_s2 3 -num_elements_to_consider_s1 1500 -num_elements_to_consider_s2 1500" ;;
    A:600:800)  echo "-a_b_update_freq_s1 6 -a_b_update_freq_s2 6 -num_elements_to_consider_s1 1000 -num_elements_to_consider_s2 1000" ;;
    C:100:400)  echo "-a_b_update_freq_s1 5 -a_b_update_freq_s2 5 -num_elements_to_consider_s1 2000 -num_elements_to_consider_s2 2000" ;;
    C:100:800)  echo "-a_b_update_freq_s1 5 -a_b_update_freq_s2 5 -num_elements_to_consider_s1 2000 -num_elements_to_consider_s2 2000" ;;
    C:300:800)  echo "-a_b_update_freq_s1 6 -a_b_update_freq_s2 6 -num_elements_to_consider_s1 2000 -num_elements_to_consider_s2 2000" ;;
    C:300:1600) echo "-a_b_update_freq_s1 6 -a_b_update_freq_s2 6 -num_elements_to_consider_s1 1500 -num_elements_to_consider_s2 1500" ;;
    *) echo "" ;;
  esac
}

mkdir -p "$OUT"
CSV="$OUT/stock_spotcheck.csv"
if [[ ! -f "$CSV" ]]; then
  echo "letter,workload,t1,t2,policy,total_s,promotions_t2t1,logfile,commit,started_utc" > "$CSV"
fi

# Link workloads into OUT so restore finds them
ln -sfn "$STOCK_ROOT/workloads" "$OUT/workloads"
ln -sfn "$STOCK_ROOT/ML_models" "$OUT/ML_models"
COMMIT="$(git -C "$STOCK_ROOT" rev-parse --short HEAD)"

run_one() {
  local letter=$1 t1=$2 t2=$3 policy=$4
  local workload="${WL[$letter]}"
  local sub="capacity_tests_30-200-500/${t1}-${t2}"
  local logfile="$OUT/Results_${workload}/${sub}/output_${workload}_${policy}.log"
  if [[ -f "$logfile" ]] && grep -q "Total requests time" "$logfile"; then
    echo "skip (done) $letter $policy ${t1}-${t2}"
    return
  fi
  local extra=()
  if [[ $policy == TEMP ]]; then
    extra+=(-min_access_toT1 2 -min_access_toT2 2)
  fi
  if [[ $policy == RL ]]; then
    # shellcheck disable=SC2206
    local rlextra; rlextra=$(rl_extra "$letter" "$t1" "$t2")
    if [[ -n $rlextra ]]; then
      # shellcheck disable=SC2206
      extra+=($rlextra)
    fi
  fi
  echo "[$(date -u +%H:%M:%S)] RUN $letter $policy ${t1}-${t2} ${extra[*]-}"
  local start; start="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  # Keep the machine awake if possible (lid close still suspends)
  local cmd=("$RESTORE" run -policy "$policy" -workload "$workload"
             -max_capacity_tier1 "$t1" -max_capacity_tier2 "$t2" "${extra[@]+"${extra[@]}"}")
  if command -v systemd-inhibit >/dev/null; then
    (cd "$OUT" && systemd-inhibit --what=idle --who=stock-spotcheck --why="ReStore fig8 spotcheck" \
      "${cmd[@]}") || { echo "FAILED $letter $policy"; return 1; }
  else
    (cd "$OUT" && "${cmd[@]}") || { echo "FAILED $letter $policy"; return 1; }
  fi
  local total promotions
  total="$(grep -E 'Total requests time' "$logfile" | tail -1 | grep -oE '[0-9.]+' | head -1)"
  promotions="$(grep -E 'Number of page upgraded from Tier2 to Tier1' "$logfile" | grep -oE '[0-9]+' | tail -1 || true)"
  echo "$letter,$workload,$t1,$t2,$policy,$total,$promotions,$logfile,$COMMIT,$start" >> "$CSV"
  echo "[$(date -u +%H:%M:%S)] DONE $letter $policy  total_field=$total"
}

# Parse Total requests time from log into seconds (authors print microseconds as integer-ish)
parse_and_rewrite() {
  python3 - <<'PY' "$OUT" "$CSV"
import re, sys, csv
from pathlib import Path
out, csv_path = Path(sys.argv[1]), Path(sys.argv[2])
rows=[]
with csv_path.open() as f:
    r=csv.DictReader(f)
    fields=r.fieldnames
    for row in r:
        log=Path(row['logfile'])
        text=log.read_text(errors='replace') if log.exists() else ''
        m=re.search(r'Total requests time[^0-9]*([0-9.]+)', text)
        if m:
            v=float(m.group(1))
            # authors' logs use microseconds
            row['total_s'] = round(v/1e6, 3) if v > 1e5 else round(v, 3)
        m2=re.search(r'Number of page upgraded from Tier2 to Tier1:\s*(\d+)', text)
        if m2:
            row['promotions_t2t1']=m2.group(1)
        rows.append(row)
# rewrite with clean columns
cols=['letter','workload','t1','t2','policy','total_s','promotions_t2t1','logfile','commit','started_utc']
with csv_path.open('w', newline='') as f:
    w=csv.DictWriter(f, fieldnames=cols, extrasaction='ignore')
    w.writeheader(); w.writerows(rows)
print(f'rewrote {csv_path} ({len(rows)} rows)')
PY
}

POLICIES=(LRFU TEMP RL)

for spec in $ONLY; do
  IFS=: read -r letter t1 t2 <<< "$spec"
  for policy in "${POLICIES[@]}"; do
    run_one "$letter" "$t1" "$t2" "$policy"
  done
done

parse_and_rewrite
echo "Results in $CSV"
echo "Commit: $COMMIT (unmodified upstream)"
