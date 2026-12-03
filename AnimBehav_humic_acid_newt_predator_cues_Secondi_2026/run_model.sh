#!/usr/bin/env bash
# Compile and sample one Stan program with CmdStan (plan section 5). Run inside nix-shell, from
# the repo root:
#   ./AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/run_model.sh <model> <structure> [options]
# <model>      stan/<model>.stan: normal_spline_ar1 (step B), twopart_lognormal_spline_ar1 (C),
#              hmm2_spline_transitions (D)
# <structure>  M0, M1, M2, M3 (B: M3 only), or M3_gcommon (D with one active-state mean): the
#              data file is data/derived/stan_data/<model>_<structure>.json (R/01_prepare_data.R)
# options      --prior-only          prior predictive run (the likelihood is skipped)
#              --fold K              the newts of fold K (1-10) are left out of the likelihood
#              --prior-scale X       the SD of the cue-term priors multiplied by X (sensitivity: 2)
#              --chains N --warmup N --sampling N --adapt-delta D   (defaults 4, 1000, 1000, 0.95)
# The switches are written into a copy of the data file (keys prior_only, holdout_fold,
# prior_scale); the file in the project tree is not changed.
# Draws:    $FITS_DIR/<article>/<model>/<model>_<suffix>_<chain>.csv (archive disk; never the
#           project tree), 9 significant figures. suffix = <structure>, then _fold<K>, _prior,
#           _ps<X> as applicable.
# Also there: the data copy (data/<model>_<suffix>.json), <model>_<suffix>_<chain>.log,
#           <model>_<suffix>_diagnose.txt, and one line per run in runs.log.
# Seed:     20261129 + 1000 x program (B 1, C 2, D 3) + 100 x structure (0-3) + fold (0 for the
#           full data). A prior-only or sensitivity run has the seed of the run it goes with.
# SKIP_DONE=1 in the environment skips a run whose diagnose file exists (run_all.sh resumes
# that way).
set -euo pipefail

usage() { sed -n '2,23p' "${BASH_SOURCE[0]}" >&2; exit 1; }
model="${1:-}"
structure="${2:-}"
[ -n "$model" ] && [ -n "$structure" ] || usage
shift 2

art_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
art_name="$(basename "$art_dir")"
: "${CMDSTAN:?CMDSTAN not set: run inside nix-shell}"
: "${FITS_DIR:?FITS_DIR not set: run inside nix-shell}"
[ -d "$FITS_DIR" ] || { echo "Archive disk not mounted at $FITS_DIR" >&2; exit 1; }

prior_only=0
fold=0
prior_scale=1
chains=4
warmup=1000
sampling=1000
adapt_delta=0.95
while [ $# -gt 0 ]; do
  case "$1" in
    --prior-only)  prior_only=1 ;;
    --fold)        fold="${2:?--fold needs a number}"; shift ;;
    --prior-scale) prior_scale="${2:?--prior-scale needs a value}"; shift ;;
    --chains)      chains="${2:?}"; shift ;;
    --warmup)      warmup="${2:?}"; shift ;;
    --sampling)    sampling="${2:?}"; shift ;;
    --adapt-delta) adapt_delta="${2:?}"; shift ;;
    *)             echo "unknown option: $1" >&2; usage ;;
  esac
  shift
done
case "$fold" in
  [0-9]|10) ;;
  *) echo "--fold takes 1 to 10" >&2; exit 1 ;;
esac

stan_file="$art_dir/stan/$model.stan"
data_file="$art_dir/data/derived/stan_data/${model}_${structure}.json"
exe="$art_dir/stan/$model"
[ -f "$stan_file" ] || { echo "missing $stan_file" >&2; exit 1; }
[ -f "$data_file" ] || { echo "missing $data_file: run R/01_prepare_data.R" >&2; exit 1; }
for key in prior_only holdout_fold prior_scale; do
  grep -q "\"$key\":" "$data_file" || { echo "$data_file has no $key key" >&2; exit 1; }
done

# Name of the run and its seed.
suffix="$structure"
[ "$fold" = 0 ] || suffix="${suffix}_fold${fold}"
[ "$prior_only" = 0 ] || suffix="${suffix}_prior"
[ "$prior_scale" = 1 ] || suffix="${suffix}_ps${prior_scale}"
case "$model" in
  normal_spline_ar1)            program_index=1 ;;
  twopart_lognormal_spline_ar1) program_index=2 ;;
  hmm2_spline_transitions)      program_index=3 ;;
  *) echo "no program index for $model" >&2; exit 1 ;;
esac
structure_index="$(echo "$structure" | sed -nE 's/^M([0-3]).*$/\1/p')"
[ -n "$structure_index" ] || { echo "structure must start with M0, M1, M2 or M3" >&2; exit 1; }
seed=$((20261129 + 1000 * program_index + 100 * structure_index + fold))

# One folder per program on the archive disk; the data of the run beside its draws.
out_dir="$FITS_DIR/$art_name/$model"
mkdir -p "$out_dir/data"
if [ "${SKIP_DONE:-0}" = 1 ] && [ -f "$out_dir/${model}_${suffix}_diagnose.txt" ]; then
  echo "== $model [$suffix] already done, skipped"
  exit 0
fi
run_data="$out_dir/data/${model}_${suffix}.json"
sed -E \
  -e "s/\"prior_only\":[0-9]+/\"prior_only\":$prior_only/" \
  -e "s/\"holdout_fold\":[0-9]+/\"holdout_fold\":$fold/" \
  -e "s/\"prior_scale\":[0-9.]+/\"prior_scale\":$prior_scale/" \
  "$data_file" > "$run_data"

echo "== compiling $model"
# The nixpkgs CmdStan lives in the read-only store: make cannot refresh the dependency files (.d)
# of the prebuilt main.o and precompiled header and prints "Permission denied" for those two scans
# before using the prebuilt objects. Those lines are dropped here; any real compiler error still
# shows and fails the script. A status of 1 from grep alone (nothing left to print) is not an error.
make -C "$CMDSTAN" "$exe" 2>&1 \
  | grep -Ev -- '-M[M]? -E -MG -MP -MF|fatal error: opening dependency file|^compilation terminated\.$' \
  || { make_status=${PIPESTATUS[0]}; [ "$make_status" -eq 0 ] || exit "$make_status"; }

echo "== sampling $model [$suffix]: $chains chains, warmup $warmup, sampling $sampling, adapt_delta $adapt_delta, seed $seed"
start_time=$(date +%s)
for chain in $(seq 1 "$chains"); do
  "$exe" sample num_warmup="$warmup" num_samples="$sampling" adapt delta="$adapt_delta" \
    data file="$run_data" \
    random seed="$seed" id="$chain" \
    output file="$out_dir/${model}_${suffix}_${chain}.csv" refresh=500 sig_figs=9 \
    > "$out_dir/${model}_${suffix}_${chain}.log" 2>&1 &
done
wait
elapsed=$(( $(date +%s) - start_time ))
for chain in $(seq 1 "$chains"); do
  [ -s "$out_dir/${model}_${suffix}_${chain}.csv" ] \
    || { echo "chain $chain wrote no draws: see $out_dir/${model}_${suffix}_${chain}.log" >&2; exit 1; }
done

echo "== diagnose"
"$CMDSTAN/bin/diagnose" "$out_dir"/${model}_${suffix}_[0-9]*.csv | tee "$out_dir/${model}_${suffix}_diagnose.txt"
printf '%s\t%s\t%s\tseed=%s\tprior_only=%s\tfold=%s\tprior_scale=%s\tchains=%s\twarmup=%s\tsampling=%s\tadapt_delta=%s\telapsed_s=%s\n' \
  "$(date -Is)" "$model" "$suffix" "$seed" "$prior_only" "$fold" "$prior_scale" \
  "$chains" "$warmup" "$sampling" "$adapt_delta" "$elapsed" \
  >> "$FITS_DIR/$art_name/runs.log"
echo "== done in ${elapsed}s: $out_dir/${model}_${suffix}_{1..$chains}.csv"
