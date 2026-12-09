#!/usr/bin/env bash
# Compile and sample one Stan model with CmdStan. Run from inside nix-shell, from the repo root:
#   ./BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026/run_model.sh <model>            e.g. ./SciRep_.../run_model.sh nb_crossover
# <model>   stan/<model>.stan, with its data in data/derived/<model>_data.json (R/01_prepare_data.R)
# Draws:    $FITS_DIR/BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026/<model>/<model>_<chain>.csv   (archive disk; never the project tree)
# Also there: <model>_<chain>.log (sampler output), <model>_diagnose.txt, and one line per run in
#           $FITS_DIR/BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026/runs.log.
# Settings: CHAINS, WARMUP, SAMPLING, SEED in the environment (defaults 4, 1000, 1000, 20261025).
# A paper with several data files or prior settings per model adds a <suffix> to the file names
# (<model>_<suffix>_<chain>.csv), as the run_model.sh of P001 and P002 do.
set -euo pipefail

model="${1:?usage: run_model.sh <model-name-without-.stan>}"
art_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
art_name="$(basename "$art_dir")"
: "${CMDSTAN:?CMDSTAN not set: run inside nix-shell}"
: "${FITS_DIR:?FITS_DIR not set: run inside nix-shell}"
[ -d "$FITS_DIR" ] || { echo "Archive disk not mounted at $FITS_DIR" >&2; exit 1; }

stan_file="$art_dir/stan/$model.stan"
data_file="$art_dir/data/derived/${model}_data.json"
exe="$art_dir/stan/$model"
[ -f "$stan_file" ] || { echo "missing $stan_file" >&2; exit 1; }
[ -f "$data_file" ] || { echo "missing $data_file" >&2; exit 1; }

chains="${CHAINS:-4}"
warmup="${WARMUP:-1000}"
sampling="${SAMPLING:-1000}"
seed="${SEED:-20261025}"

# One folder per model on the archive disk.
out_dir="$FITS_DIR/$art_name/$model"
mkdir -p "$out_dir"

echo "== compiling $model"
# The nixpkgs CmdStan lives in the read-only store: make cannot refresh the dependency files (.d)
# of the prebuilt main.o and precompiled header and prints "Permission denied" for those two scans
# before using the prebuilt objects. Those lines are dropped here; any real compiler error still
# shows and fails the script. A status of 1 from grep alone (nothing left to print) is not an error.
make -C "$CMDSTAN" "$exe" 2>&1 \
  | grep -Ev -- '-M[M]? -E -MG -MP -MF|fatal error: opening dependency file|^compilation terminated\.$' \
  || { make_status=${PIPESTATUS[0]}; [ "$make_status" -eq 0 ] || exit "$make_status"; }

echo "== sampling $model: $chains chains, warmup $warmup, sampling $sampling, seed $seed"
start_time=$(date +%s)
for chain in $(seq 1 "$chains"); do
  "$exe" sample num_warmup="$warmup" num_samples="$sampling" \
    data file="$data_file" \
    random seed="$seed" id="$chain" \
    output file="$out_dir/${model}_${chain}.csv" refresh=500 \
    > "$out_dir/${model}_${chain}.log" 2>&1 &
done
wait
elapsed=$(( $(date +%s) - start_time ))
for chain in $(seq 1 "$chains"); do
  [ -s "$out_dir/${model}_${chain}.csv" ] \
    || { echo "chain $chain wrote no draws: see $out_dir/${model}_${chain}.log" >&2; exit 1; }
done

echo "== diagnose"
"$CMDSTAN/bin/diagnose" "$out_dir"/${model}_[0-9]*.csv | tee "$out_dir/${model}_diagnose.txt"
printf '%s\t%s\tseed=%s\tchains=%s\twarmup=%s\tsampling=%s\telapsed_s=%s\n' \
  "$(date -Is)" "$model" "$seed" "$chains" "$warmup" "$sampling" "$elapsed" \
  >> "$FITS_DIR/$art_name/runs.log"
echo "== done in ${elapsed}s: $out_dir/${model}_{1..$chains}.csv"
