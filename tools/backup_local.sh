#!/usr/bin/env bash
# backup_local.sh — an encrypted copy of what the repository keeps out of git on purpose.
#
# The messages exchanged with authors (*_RECEIVED.md, *_SENT.md, *_DRAFT.md), the address
# files, the attachments prepared for a message, the files received from authors without a
# public licence, the notes kept local (reading notes of a subscription paper, a manuscript
# under consideration) exist only on this machine: git does not hold them (CONVERSATIONS.md §3).
# This script packs them into one archive, encrypted with a passphrase (gpg, AES-256), in a
# folder outside the project volume.
#
# What goes in: every file that git ignores under */correspondence/, */notes/ and
# */data/raw/authors/. What stays out: the papers themselves (*/paper/, copyright.md §2: one
# local copy), the draws, the rendered site.
#
# Usage, from the repo root (Alberto runs it: gpg asks for the passphrase twice):
#     tools/backup_local.sh                 # writes to $BACKUP_DIR
#     tools/backup_local.sh --list          # only lists what would go in
# BACKUP_DIR defaults to /media/alberto/Archive/backup/articles_reviews (the archive disk is
# not encrypted, hence the passphrase). One file per day; a second run on the same day replaces it.
# To read a backup:   gpg -d <file>.tar.gpg | tar -tvf -      (list)
#                     gpg -d <file>.tar.gpg | tar -xf - -C <empty folder>   (restore)
set -euo pipefail

backup_dir="${BACKUP_DIR:-/media/alberto/Archive/backup/articles_reviews}"
today="$(date +%Y-%m-%d)"
list_file="$(mktemp)"
trap 'rm -f "$list_file"' EXIT

git ls-files --others --ignored --exclude-standard -z -- \
  '*/correspondence/*' '*/notes/*' '*/data/raw/authors/*' > "$list_file"
n_files="$(tr -cd '\0' < "$list_file" | wc -c)"

if [ "${1:-}" = "--list" ]; then
  tr '\0' '\n' < "$list_file"
  echo "${n_files} file(s)"
  exit 0
fi
if [ "$n_files" -eq 0 ]; then
  echo "nothing to back up"
  exit 0
fi
# The disk must be there: the folder two levels above the target is not created by this script.
disk_dir="$(dirname "$(dirname "$backup_dir")")"
if [ ! -d "$disk_dir" ]; then
  echo "${disk_dir} not found: is the archive disk mounted?" >&2
  exit 1
fi
mkdir -p "$backup_dir"
target="${backup_dir}/articles_reviews_local_${today}.tar.gpg"

tar --null --files-from="$list_file" -cf - | gpg --symmetric --cipher-algo AES256 --yes -o "$target"
echo "${n_files} file(s) -> ${target} ($(du -h "$target" | cut -f1))"
echo "sha256: $(sha256sum "$target" | cut -d' ' -f1)"
