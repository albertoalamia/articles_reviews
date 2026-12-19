#!/usr/bin/env bash
# publish_status.sh — did the last push reach GitHub, and did the site build?
#
# Prints the commit at the tip of the local branch and of the remote branch, then the latest
# runs of the "Publish site" workflow (status, conclusion, commit, time). Exits 1 when the
# remote is behind the local commit, or when the latest run for that commit has failed.
# A run still in progress exits 0 and says so: run the script again in a few minutes.
#
# Usage, from the repo root, after `git push`:
#     tools/publish_status.sh            # the three latest runs
#     tools/publish_status.sh 10         # the ten latest
#
# It reads the public API of GitHub without a token (60 requests an hour for an address) and
# sends nothing but the repository's own name, taken from `git remote get-url origin`.
set -euo pipefail

n_runs="${1:-3}"
branch="$(git rev-parse --abbrev-ref HEAD)"
local_commit="$(git rev-parse HEAD)"
remote_commit="$(git ls-remote origin "refs/heads/${branch}" | cut -f1)"
remote_url="$(git remote get-url origin)"
# owner/name from either form of the address (https://github.com/owner/name.git, git@github.com:owner/name.git)
repository="$(printf '%s' "$remote_url" | sed -E 's#^(https://github\.com/|git@github\.com:)##; s#\.git$##')"

echo "local  ${branch}: ${local_commit}"
echo "remote ${branch}: ${remote_commit}"
if [ "$local_commit" != "$remote_commit" ]; then
  echo "NOT PUSHED: the remote branch is not at the local commit."
  exit 1
fi

runs_json="$(curl -sS -m 30 -H 'Accept: application/vnd.github+json' -A 'generic-client' \
  "https://api.github.com/repos/${repository}/actions/runs?per_page=${n_runs}&branch=${branch}")"

RUNS_JSON="$runs_json" LOCAL_COMMIT="$local_commit" python3 - <<'PY'
import json
import os
import sys

answer = json.loads(os.environ["RUNS_JSON"])
runs = answer.get("workflow_runs")
if runs is None:
    sys.exit("no runs in the answer: " + str(answer.get("message", answer))[:200])
local_commit = os.environ["LOCAL_COMMIT"]
for run in runs:
    print(f"{run['created_at']}  {run['head_sha'][:7]}  {run['status']:11s} "
          f"{str(run['conclusion']):9s} {run['name']}: {run['display_title'][:70]}")
of_this_commit = [run for run in runs if run["head_sha"] == local_commit]
if not of_this_commit:
    print("No run for the local commit among these: wait a minute and run again.")
    sys.exit(0)
latest = of_this_commit[0]
if latest["status"] != "completed":
    print("The run for the local commit is still in progress: run again in a few minutes.")
elif latest["conclusion"] == "success":
    print("PUBLISHED: the run for the local commit succeeded.")
else:
    print(f"FAILED: the run for the local commit ended with '{latest['conclusion']}': {latest['html_url']}")
    sys.exit(1)
PY
