---
name: session-end
description: Close a conversation on this repository (CONVERSATIONS.md) - STATUS entry with the next opening line, registry, plan deviations, render check, clean git status, commit command. Use when the unit of work is done or when Alberto says "let's stop here", "new conversation" or types /session-end.
---

# session-end — nothing lives only in the chat

Run through every item; say which ones did not apply.

1. **STATUS entry** in `<article>/CLAUDE.md` (newest first), dated, with four fields and a fifth
   line:
   - Done: files created or changed, runs made and by whom, results in one line each with the
     numbers that matter.
   - Decided (and why): every choice a later reader could question, with the reason.
   - Open questions: what is unresolved, including anything parked for another unit.
   - Next step: the files, the command Alberto runs, the check that defines done.
   - Open the next conversation with: `P00x stage N: ...` (the exact line).
   A conversation that stops mid-step says so here, naming the half-done files.
   For a `repo:` unit the entry goes into the root `CLAUDE.md` layout or `protocol/checklist.md`
   Changes, as appropriate, and `protocol/proposals.md` is updated.
2. **Registry.** `registry/papers.csv`: status, protocol_version, authors_contacted,
   reply_received, verdict, date_review_published, first_contact, date_in_force as they stand
   now (`date_in_force` equals the date of the STATUS line "Dates in force", or is empty).
   Then `python3 tools/readme_table.py` rewrites the Reviews table of the root `README.md`
   (`--check` only tells whether it is up to date). `registry/issues.csv` agrees
   with `notes/03_concerns.md` (same count, same severities and tags).
3. **Plan and logs.** Any departure from `notes/04_analysis_plan.md` has a row in its §7;
   reconstruction or data changes have a line in the data log; a new concern has its four places
   (concerns file, registry, inventory, review text if written).
4. **Render.** If anything was rendered, the `render-check` skill has been followed: figures
   looked at, stale freeze files removed, PDF pages checked.
5. **Working tree.** `git status --short` reviewed line by line: everything that belongs to the
   unit is listed for the commit; nothing that must stay out is there (addresses, closed-access
   PDFs and full texts, `.tex`/`.log`, `_site/`, scratch scripts). Untracked `_freeze/` files from
   a render are committed with it. For a class B paper (`protocol/copyright.md`),
   `python3 tools/quote_audit.py <dir>` passes (under 400 verbatim words) before the commit.
   When `registry/papers.csv` or `registry/issues.csv` changed for a published paper, the home
   page is rendered by name (`quarto render index.qmd`, skill `render-check` item 6).
6. **Commit command**, from the repo root, explicit paths, `-A` where deletions occur, title line
   plus bullets if useful, then the trailers:
   ```
   git add -A <paths...>
   git commit -m "<Paper or repo: what and where>

   <the attribution lines of the session>"
   ```
   The attribution lines are not fixed here: they are the ones the session's own system
   reminder gives (a `Co-Authored-By:` line with the model of that session, and a
   `Claude-Session:` line only when the reminder gives an address). Until 2026-12-19 this
   template printed a fixed model name, which was out of date from the first new model.
   Alberto pushes. Nothing uncommitted is left behind on purpose.
7. **After the push.** Alberto runs `tools/publish_status.sh` (or Claude does, read-only): the
   remote branch is at the local commit and the "Publish site" run for it has succeeded. A run
   in progress is checked again; a failed run is opened and fixed in this conversation, since
   the site otherwise stays at the previous commit without anyone noticing (20 failed runs in
   three days, November 2026). Local-only files changed in the conversation (messages, address
   files, received data): `tools/backup_local.sh` when Alberto wants a fresh encrypted copy.
8. **Scratchpad.** Anything there that a later conversation needs (a readable render, a scratch
   result) is either moved into the repository or named in the STATUS as reproducible; the
   scratchpad may be cleared at any time.
9. **Memory.** Save only what is durable and not in the repository: a preference, a tool pitfall,
   a local path. Paper content never goes to memory.
10. **Last line to Alberto:** the opening line of the next conversation and the date of the nearest
   deadline.
