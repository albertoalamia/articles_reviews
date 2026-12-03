#!/usr/bin/env bash
# All the posterior runs of stage 4 (plan sections 5 and 8, step S4), through run_model.sh.
# Run inside nix-shell, from the repo root:
#   ./AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/run_all.sh
# Runs (104):
#   full data      B under M3; C and D under M0, M1, M2, M3                       9
#   folds          the same nine, each with one of the 10 folds left out         90
#   sensitivity    C and D under M3 with the cue-term prior SDs x 2 and x 4;      5
#                  D under M3 with one active-state mean (M3_gcommon)
# Resumable: a run whose diagnose file exists is skipped, so the script can be stopped and
# started again. To do a run again, delete its <model>_<suffix>_diagnose.txt first.
# Divergences (plan section 5, condition 1; applied to every run): a run that ends with any
# divergent transition at adapt_delta 0.95 is run once more at 0.99, same seed. The diagnose
# file of the first attempt is kept as <model>_<suffix>_diagnose_delta095.txt; the draws of the
# first attempt are overwritten. Both attempts have their line in runs.log.
# P003_JOBS (default 3): runs side by side, each with 4 chains on 4 cores. The seeds belong to
# the runs, so the draws do not depend on P003_JOBS.
# Output of each run: $FITS_DIR/<article>/<model>/ (run_model.sh), and what run_model.sh prints
# in $FITS_DIR/<article>/run_all_logs/<model>_<suffix>.out.
# P003_RUN_OPTIONS: options of run_model.sh added to every run (scratch use only, for instance
# "--warmup 300 --sampling 250" with FITS_DIR pointing outside the archive).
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
run_options="${P003_RUN_OPTIONS:-}"
export art_dir fits_dir log_dir run_options

# One run: <model> <structure> <fold, 0 for the full data> <prior scale>. The suffix is built
# as run_model.sh builds it; the script stops if the diagnose file is not where it expects it.
run_one() {
  local model="$1"
  local structure="$2"
  local fold="$3"
  local prior_scale="$4"
  local suffix="$structure"
  local options=()
  read -r -a options <<< "$run_options"
  if [ "$fold" != 0 ]; then
    suffix="${suffix}_fold${fold}"
    options+=(--fold "$fold")
  fi
  if [ "$prior_scale" != 1 ]; then
    suffix="${suffix}_ps${prior_scale}"
    options+=(--prior-scale "$prior_scale")
  fi
  local diagnose="$fits_dir/$model/${model}_${suffix}_diagnose.txt"
  local first_attempt="$fits_dir/$model/${model}_${suffix}_diagnose_delta095.txt"
  local output="$log_dir/${model}_${suffix}.out"

  if [ -f "$first_attempt" ] && [ ! -f "$diagnose" ]; then
    # The second attempt was interrupted: it is done again.
    "$art_dir/run_model.sh" "$model" "$structure" "${options[@]}" --adapt-delta 0.99 \
      >> "$output" 2>&1
  else
    SKIP_DONE=1 "$art_dir/run_model.sh" "$model" "$structure" "${options[@]}" >> "$output" 2>&1
    [ -f "$diagnose" ] || { echo "no diagnose file for $model [$suffix]: see $output" >&2; return 1; }
    if [ ! -f "$first_attempt" ] && grep -q 'transitions ended with a divergence' "$diagnose"; then
      mv "$diagnose" "$first_attempt"
      "$art_dir/run_model.sh" "$model" "$structure" "${options[@]}" --adapt-delta 0.99 \
        >> "$output" 2>&1
    fi
  fi
  [ -f "$diagnose" ] || { echo "no diagnose file for $model [$suffix]: see $output" >&2; return 1; }

  local note=""
  [ ! -f "$first_attempt" ] || note=" (second attempt, adapt_delta 0.99)"
  if grep -q 'transitions ended with a divergence' "$diagnose"; then
    note="$note DIVERGENT"
  fi
  echo "$(date +%H:%M:%S) $model [$suffix]$note"
}
export -f run_one

# The list of runs: one line each, "<model> <structure> <fold> <prior scale>".
model_b="normal_spline_ar1"
model_c="twopart_lognormal_spline_ar1"
model_d="hmm2_spline_transitions"
list_runs() {
  local fold structure
  for fold in 0 1 2 3 4 5 6 7 8 9 10; do
    echo "$model_b M3 $fold 1"
    for structure in M0 M1 M2 M3; do
      echo "$model_c $structure $fold 1"
      echo "$model_d $structure $fold 1"
    done
  done
  echo "$model_c M3 0 2"
  echo "$model_c M3 0 4"
  echo "$model_d M3 0 2"
  echo "$model_d M3 0 4"
  echo "$model_d M3_gcommon 0 1"
}

# The three programs are compiled first, one at a time, so that no two runs build the same
# binary side by side (make does nothing when the binary is up to date).
for model in "$model_b" "$model_c" "$model_d"; do
  make -C "$CMDSTAN" "$art_dir/stan/$model" 2>&1 \
    | grep -Ev -- '-M[M]? -E -MG -MP -MF|fatal error: opening dependency file|^compilation terminated\.$' \
    || { make_status=${PIPESTATUS[0]}; [ "$make_status" -eq 0 ] || exit "$make_status"; }
done

echo "== $(list_runs | wc -l) runs, $jobs side by side; started $(date -Is)"
list_runs | xargs -P "$jobs" -L 1 bash -c 'run_one "$@"' run_one \
  || { echo "== some runs failed: see $log_dir; start the script again to resume" >&2; exit 1; }
echo "== finished $(date -Is); diagnose files: $(ls "$fits_dir"/*/*_diagnose.txt | wc -l)"
echo "== second attempts at adapt_delta 0.99: $(ls "$fits_dir"/*/*_diagnose_delta095.txt 2>/dev/null | wc -l)"
