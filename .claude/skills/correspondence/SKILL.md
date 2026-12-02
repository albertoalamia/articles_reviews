---
name: correspondence
description: Handle one correspondence event of one paper (CONVERSATIONS.md, unit "paper, correspondence") - a reply from the authors, a message to send (acknowledgement, full text before publication), or a reply window that closes - fetch and file, log row, registry, decision by Alberto, reply drafted for him to send. Use when the opening line is "P00x correspondence: ...", when Alberto says "a reply arrived", "check the mail for P00x" or "the window closes today".
---

# correspondence — file it, decide, record, then resume

Rules that frame everything below: root `CLAUDE.md` (right of reply, phrasing, copyright and
access, instructions first), `CONVERSATIONS.md` §1 and §4 (a correspondence event takes precedence
over the stage in progress and is its own conversation). The first data request or notice is not
this skill: it is stage 1, skill `new-review` §5.

Claude writes files and gives commands; Alberto runs the two mail scripts, reads every message,
decides, sends and commits. The sandbox plugin refuses Bash commands that name
`tools/send_email.py` or `tools/fetch_email.py`, or that contain an address: write those commands
in a code block for Alberto. Never open or print `correspondence/addresses.local`; refer to
addresses by key.

## 1. Which event

| opening line | event | sections |
|---|---|---|
| `P00x correspondence: reply from <name>` | a message arrived | 2, 3, 4, 5, 6, 8 |
| `P00x correspondence: send <what>` | a message is due from our side (acknowledgement, answer, full text before publication) | 2, 6, 8 |
| `P00x correspondence: window closed` | the date given to the authors has passed | 2, 7, 8 |

Read first (skill `session-start`): `correspondence/contacts.md` (authors, notes, Log), the last
filed message, the newest STATUS entry of `<dir>/CLAUDE.md`, the row of `registry/papers.csv`.

## 2. The clock, in dates

Write down, from the files and not from memory, each with the file it comes from:

- the date of the first message (`authors_contacted`, first date) and that date plus 21 days;
- any later date given to the authors in a `*_SENT.md` (data "by ...", publication "on or after
  ..."): the latest date promised in writing is the one that binds;
- whether the authors have engaged (any reply other than an automatic one): if so they receive
  the full review before publication and their reply is published with it.

## 3. Fetch and file (a message arrived)

1. Alberto runs, from the repo root inside the shell, the dry run first:
   ```
   python3 tools/fetch_email.py --article <dir> --sent-file <dir>/correspondence/<file>_SENT.md --dry-run
   python3 tools/fetch_email.py --article <dir> --sent-file <dir>/correspondence/<file>_SENT.md
   ```
   The send script sets no `In-Reply-To` header, so each of our messages may have started its own
   Gmail thread: repeat the command for **every** `*_SENT.md` of the paper, or use
   `--thread-of <Gmail id>` or `--query '<Gmail search>'` when the reply came from a new thread or
   another address. Messages already filed are skipped (by Gmail id). A request that "had gone
   to spam" has happened (P001): Alberto also looks at his own spam folder by hand.
2. What the script wrote, which Claude then checks by reading:
   - `correspondence/YYYY-MM-DD_reply_<sender>_RECEIVED.md`: header block, body verbatim,
     `Retrieved:` line. The body is never edited. The file stays local (gitignored, as every
     `_SENT.md` and `_DRAFT.md`: the email exchange with authors is private, 2026-12-02).
   - `data/raw/authors/YYYY-MM-DD_<original name>` for each attachment, with a row (bytes,
     sha256, Gmail id) in `data/raw/authors/RECEIVED_LOG.md`.
   - a row appended to the Log of `contacts.md`, whose Summary cell holds only the subject line.
3. Checks before anything else is done:
   - `grep -n '@' <RECEIVED file>`: no address survived the replacement by `[address]`.
   - Personal data other than names in the body (telephone numbers, home addresses, a third
     person's details, a confidentiality notice): list them for Alberto, who decides whether the
     file is committed as it is. The file is not edited without his decision, and an edit is
     stated in the `Retrieved:` line with its date.
   - Attachments are the authors' data, class C of `protocol/copyright.md`: received on request
     or without a licence, they stay **local** (a `.gitignore` line for
     `/<dir>/data/raw/authors/*` except `RECEIVED_LOG.md`, added before the commit), hashed in
     the log, used as the authors allowed. Write in `RECEIVED_LOG.md` any condition the message
     attaches to them, quoted. Nothing is opened in R in this conversation: the data belong to
     stage 2.
4. Rewrite the Summary cell of the new Log row: who wrote, in what role, what they say in one or
   two clauses, a short verbatim quotation of the sentence that matters, what is attached, any
   date they give. The Log stays the last table of the file.
5. `registry/papers.csv`, column `reply_received`: append `YYYY-MM-DD <Surname> (<gist in two or
   three words>)`, entries joined by `; `. The status does not change for a reply alone.

## 4. Read the message with Alberto

Summarise it in a short table: each thing the authors state, ask or send; the file and line of
ours it bears on (a concern in `notes/03_concerns.md`, a data item of the request, a date); what
it changes, if anything. Quote exactly; do not paraphrase a sentence that will be answered or
criticised. Read charitably: a factual correction from the authors is the most useful thing a
reply can contain, and a misreading on our side is possible.

## 5. Decide (Alberto), record (Claude)

| the reply | consequence | where it is recorded |
|---|---|---|
| acknowledges, promises data or an answer, no date | the authors have engaged: full review before publication, reply published with it; our dates stand unless Alberto moves them | Log, STATUS, registry |
| asks for more time | a new date, absolute, decided by Alberto and confirmed to them in writing | the acknowledgement letter, Log, STATUS "Open questions" and "Next step" |
| sends data or code | stage 2 is rerun on them in its own conversation (`P00x stage 2: reproduce on the authors' data`); the reconstruction becomes a check; the plan of stages 3–4 is unchanged unless a row of its §7 says why | `RECEIVED_LOG.md`, STATUS "Next step" |
| corrects a fact or disputes a concern | the concern is re-verified in a stage conversation, never here; an evidence tag or a severity changes only with the reason written next to it | STATUS "Open questions", naming the concern |
| declines, or the data cannot be shared | the commentary proceeds on the reported numbers, as the request states; they still receive the full text if they have engaged | Log, STATUS |
| answers the full text (the reply to be published) | the Right of reply section of `review.qmd` is filled in the stage 5 conversation: the reply reproduced in full, the changes made in response listed | STATUS "Next step" |
| automatic reply, bounce | not an engagement; a bounce means the address is looked for again and the message resent, and the clock restarts from the resend | Log, `contacts.md` Notes |

In the review, a message written in answer to the full text is the reply the letters promise to
publish in full; earlier messages (acknowledgements, logistics) are summarised with short
quotations. Nothing changes in `review.qmd`, the notes or the registry of issues in a
correspondence conversation: the decision is recorded and the work is handed to the stage.

## 6. A message from our side

1. Draft `correspondence/YYYY-MM-DD_<what>_DRAFT.md` (`acknowledgement`, `answer`, `full_text`)
   in the format of the send script: a title line, `To:` / `Cc:` with keys in braces, `Subject:`,
   `---`, the body, `---`, notes that are not sent. The subject is `Re: ` plus the subject of
   the message answered, since the subject is what keeps the thread together.
2. The body, in plain prose: thanks for what they wrote; what stands on our side and what
   changes; every date absolute (never "in three weeks" alone); what they will receive and when;
   more time on request. Methods and numbers, never intent; "I could not reconcile X with Y".
   Numbers come from `output/tables/`, with the file named in the notes block. A promise made in
   a letter (a date, the full text, the reply published in full) is binding: write none that
   Alberto has not decided.
3. **Full text before publication** (the authors have engaged, the review is drafted): attach
   `review.pdf` and the primer from `_site/<dir>/`, rendered from a committed source (name the
   commit in the notes block; skill `render-check` first). The body gives a summary of the main
   points, the data items that would matter most, the publication date (three weeks from the
   send date, as a date), the offer of more time, and the request to be told of any factual
   error. Only our own text is attached: never the paper, its supplement or a file received from
   someone else.
4. The notes block says which message is answered (Gmail id, thread id), the exact send command
   with its `--attach` lines, and what to do after sending.
5. Alberto reads, edits and sends:
   ```
   python3 tools/send_email.py <dir>/correspondence/<file>_DRAFT.md --dry-run
   python3 tools/send_email.py <dir>/correspondence/<file>_DRAFT.md
   ```
   The script renames the file to `_SENT.md` and appends the `Sent:` line; it does not touch the
   Log. Claude then adds the Log row (Date, `sent`, To with Cc, `email`, Summary with every date
   promised, File), appends to `authors_contacted` in the registry (`YYYY-MM-DD <what>`), and
   corrects the dates in the text and the file name if the message went out on another day.
   A draft not sent by the end of the conversation stays `_DRAFT.md` and is named in the STATUS.

## 7. The window closes without a reply

1. Before saying "no reply": Alberto runs the fetch on every `*_SENT.md` of the paper (§3.1) and
   looks at the spam folder. Zero messages filed is the evidence; note the date and hour of the
   check in the STATUS.
2. No second notice is sent: the request itself states that publication proceeds (root
   `CLAUDE.md`, right of reply). A reminder is Alberto's choice, never the default; if he sends
   one it is a message under §6 and it sets a new date.
3. Record: STATUS (window closed on YYYY-MM-DD, no reply at the check of YYYY-MM-DD HH:MM); the
   sentence for the Right of reply section of `review.qmd` is written in the stage 5 conversation
   ("No reply had been received by YYYY-MM-DD."). The Log holds messages only, so no row.
4. If the authors had engaged but did not answer the full text by the date given: the same, and
   the Right of reply section says what was sent, when, and that no reply to the full text had
   arrived by that date. A reply that arrives after publication is published as an addendum,
   dated, in a new correspondence conversation.

## 8. Close

Skill `session-end`, with these particulars:

- STATUS entry: what arrived or was sent (file names), what Alberto decided and why, the dates
  now in force, and the opening line that **returns to the stage** that was interrupted, or the
  new one the reply opens.
- Registry: `authors_contacted`, `reply_received` as they stand now.
- `python3 tools/quote_audit.py <dir>` for a class B paper: `correspondence/*.md` is counted, and
  a letter that quotes the paper adds to the 400 words.
- `git status --short`: `contacts.md`, `RECEIVED_LOG.md`, the article `CLAUDE.md` and the registry
  are in the commit; the `_RECEIVED.md`, `_SENT.md` and `_DRAFT.md` files, `addresses.local`,
  `eml/`, and data received without a public licence are not (gitignored). The Log row of a
  received message is written in our own words, without verbatim quotation, since it is public.
- Last line to Alberto: the next opening line and the nearest date.
