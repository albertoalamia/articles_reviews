#!/usr/bin/env bash
# The 12 runs of run_all.sh that were outside the sampler thresholds of plan section 5
# (R-hat or tail ESS; output/tables/stage4_runs.csv of 2026-12-03, column meets_thresholds),
# done again with longer chains: 2000 warmup and 4000 sampling iterations per chain instead of
# 1000 and 1000. Same seeds, same adapt_delta (0.95), 4 chains. Plan section 7, v1.9.
# Run inside nix-shell, from the repo root, after run_all.sh:
#   ./AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/rerun_longer.sh
# The diagnose file of the first run is kept as <model>_<suffix>_diagnose_w1000.txt; its draws
# are overwritten; both runs have their line in runs.log.
# Resumable: a run whose _diagnose_w1000.txt and _diagnose.txt both exist is skipped.
# Divergences: as in run_all.sh, one more attempt at adapt_delta 0.99 (same lengths), the
# diagnose file of the attempt at 0.95 kept as <model>_<suffix>_diagnose_delta095.txt.
# P003_JOBS (default 3): runs side by side, each with 4 chains.
# Afterwards: Rscript AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/R/03_postprocess.R
set -euo pipefail

art_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
art_name="$(basename "$art_dir")"
: "${CMDSTAN:?CMDSTAN not set: run inside nix-shell}"
: "${FITS_DIR:?FITS_DIR not set: run inside nix-shell}"
[ -d "$FITS_DIR" ] || { echo "Archive disk not mounted at $FITS_DIR" >&2; exit 1; }
jobs="${P003_JOBS:-3}"
fits_dir="$FITS_DIR/$art_name"
log_dir="$fits_dir/run_all_logs"
mkdir -p "$log_dir"
export art_dir fits_dir log_dir

# One run: <model> <structure> <fold, 0 for the full data> <prior scale>, as in run_all.sh.
rerun_one() {
  local model="$1"
  local structure="$2"
  local fold="$3"
  local prior_scale="$4"
  local suffix="$structure"
  local options=(--warmup 2000 --sampling 4000)
  if [ "$fold" != 0 ]; then
    suffix="${suffix}_fold${fold}"
    options+=(--fold "$fold")
  fi
  if [ "$prior_scale" != 1 ]; then
    suffix="${suffix}_ps${prior_scale}"
    options+=(--prior-scale "$prior_scale")
  fi
  local diagnose="$fits_dir/$model/${model}_${suffix}_diagnose.txt"
  local first_run="$fits_dir/$model/${model}_${suffix}_diagnose_w1000.txt"
  local first_attempt="$fits_dir/$model/${model}_${suffix}_diagnose_delta095.txt"
  local output="$log_dir/${model}_${suffix}_longer.out"

  # The diagnose file of the first run is set aside once; from then on a missing diagnose
  # file means that the longer run is still to do (or was interrupted).
  if [ ! -f "$first_run" ]; then
    [ -f "$diagnose" ] || { echo "no first run for $model [$suffix]" >&2; return 1; }
    mv "$diagnose" "$first_run"
  fi
  if [ ! -f "$diagnose" ]; then
    if [ -f "$first_attempt" ]; then
      options+=(--adapt-delta 0.99)
    fi
    "$art_dir/run_model.sh" "$model" "$structure" "${options[@]}" >> "$output" 2>&1
    [ -f "$diagnose" ] || { echo "no diagnose file for $model [$suffix]: see $output" >&2; return 1; }
    if [ ! -f "$first_attempt" ] && grep -q 'transitions ended with a divergence' "$diagnose"; then
      mv "$diagnose" "$first_attempt"
      "$art_dir/run_model.sh" "$model" "$structure" "${options[@]}" --adapt-delta 0.99 \
        >> "$output" 2>&1
      [ -f "$diagnose" ] || { echo "no diagnose file for $model [$suffix]: see $output" >&2; return 1; }
    fi
  fi

  local note=""
  [ ! -f "$first_attempt" ] || note=" (second attempt, adapt_delta 0.99)"
  if grep -q 'transitions ended with a divergence' "$diagnose"; then
    note="$note DIVERGENT"
  fi
  echo "$(date +%H:%M:%S) $model [$suffix]$note"
}
export -f rerun_one

# The 12 runs: one line each, "<model> <structure> <fold> <prior scale>".
model_c="twopart_lognormal_spline_ar1"
model_d="hmm2_spline_transitions"
list_reruns() {
  echo "$model_c M1 0 1"
  echo "$model_c M3 1 1"
  echo "$model_c M1 3 1"
  echo "$model_c M2 4 1"
  echo "$model_c M2 5 1"
  echo "$model_c M3 0 2"
  echo "$model_d M3 2 1"
  echo "$model_d M0 3 1"
  echo "$model_d M0 7 1"
  echo "$model_d M1 7 1"
  echo "$model_d M2 10 1"
  echo "$model_d M3 0 4"
}

echo "== $(list_reruns | wc -l) runs, $jobs side by side; started $(date -Is)"
list_reruns | xargs -P "$jobs" -L 1 bash -c 'rerun_one "$@"' rerun_one \
  || { echo "== some runs failed: see $log_dir; start the script again to resume" >&2; exit 1; }
echo "== finished $(date -Is); longer runs: $(ls "$fits_dir"/*/*_diagnose_w1000.txt | wc -l)"
