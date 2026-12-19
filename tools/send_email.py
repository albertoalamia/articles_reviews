#!/usr/bin/env python3
"""Send an email written as a Markdown draft, through the Gmail API.

Usage (inside nix-shell, from the repo root):

    python3 tools/send_email.py path/to/2026-10-25_data_request_DRAFT.md            # preview, confirm, send
    python3 tools/send_email.py path/to/draft.md --dry-run                           # preview only
    python3 tools/send_email.py path/to/draft.md --attach review.pdf --attach x.zip  # with attachments

Draft format (what correspondence/*.md already look like):

    # anything                      <- lines before the header block are ignored
    To: a@x.org, b@y.org
    Cc: c@z.org                     <- optional; Bcc: also accepted
    Subject: ...
    ---                             <- first rule: body starts
    Dear ...                        <- body (plain text, sent as-is)
    ---                             <- second rule (optional): everything after it is notes, not sent

Header lines are matched case-insensitively. The "(optional)" word in a Cc line is dropped.

Addresses stay out of the repository (it is public). In To/Cc/Bcc write a key in braces,

    To: {secondi}
    Cc: {blanchet}, {loehr}

and keep the addresses in `addresses.local`, next to the draft (gitignored), one per line:

    secondi = name@example.org        # text after a '#' is a comment

The keys are replaced when the message is built; the file on disk keeps the keys, also after
it is renamed to *_SENT.md. A literal address in a header still works. An unknown key stops
the script before anything is sent.

In the body, {sender_email} is replaced by the sender's address when the message is built (a
signature can carry it without the address being written in the file). Any other placeholder
left in the body stops the script, in the dry run too, before anything is sent: a marker
between "@@" pairs, a {key} in braces, an angle-bracket note that starts with capitals
("<DD Month YYYY: ...>"), a date pattern YYYY-MM-DD, or a square-bracket note addressed to
Alberto ("[...: Alberto adds it]"). Added 2026-12-19, after a letter went out with a marker in
its signature.

The drafts and the sent files are private: *_DRAFT.md and *_SENT.md under correspondence/ are
gitignored (2026-12-02) and are never committed; the committed record is the Log in contacts.md.

The body is reflowed before sending: lines that were hard-wrapped by the editor (a line of 60+
characters followed by more text) are joined into one paragraph line, so the recipient's client
wraps them. Blank-line paragraph breaks, list items, quotes, URLs on their own line, fenced
blocks and short lines (greeting, signature) are left as written. --no-reflow disables this.
The preview shows the body exactly as it will be sent.

Credentials: an OAuth client secret and a token with the gmail.compose scope, in the directory
$GMAIL_CREDENTIALS_DIR (default ~/.config/gmail_sender/): client_secret*.json and token.json.
The first run (or an expired token) opens a browser for Google login and rewrites token.json.
These files are gitignored and must never be put in the repository.

After a successful send the script, unless --no-mark is given, renames a *_DRAFT.md file to
*_SENT.md and appends a "Sent: <timestamp> <gmail message id>" line to it.
"""
import argparse
import base64
import datetime as dt
import glob
import mimetypes
import os
import re
import sys
from email.message import EmailMessage
from pathlib import Path

SENDER = "alberto.alamia@telepsichiatria.org"
SCOPES = ["https://www.googleapis.com/auth/gmail.compose"]
HEADER_KEYS = ("to", "cc", "bcc", "subject")


ADDRESS_BOOK = "addresses.local"


def load_addresses(draft: Path) -> dict:
    """Read `addresses.local` beside the draft: lines `key = address`, '#' starts a comment."""
    book = {}
    f = draft.parent / ADDRESS_BOOK
    if f.is_file():
        for line in f.read_text(encoding="utf-8").splitlines():
            line = line.split("#", 1)[0].strip()
            if "=" in line:
                key, val = line.split("=", 1)
                if key.strip() and val.strip():
                    book[key.strip().lower()] = val.strip()
    return book


def resolve_addresses(value: str, book: dict, path: Path) -> str:
    """Replace every {key} in a To/Cc/Bcc value with its address; stop on an unknown key."""
    def rep(m):
        key = m.group(1).strip().lower()
        if key not in book:
            sys.exit(f"{path}: address key '{{{m.group(1)}}}' not found in "
                     f"{path.parent / ADDRESS_BOOK} (lines of the form: key = address)")
        return book[key]
    return re.sub(r"\{([^{}]+)\}", rep, value)


def parse_draft(path: Path):
    text = path.read_text(encoding="utf-8")
    parts = re.split(r"^\s*---\s*$", text, flags=re.M)
    if len(parts) < 2:
        sys.exit(f"{path}: no '---' rule found; cannot tell header from body")
    header_block, body = parts[0], parts[1].strip("\n")
    headers = {}
    for line in header_block.splitlines():
        m = re.match(r"^\s*(To|Cc|Bcc|Subject)\s*:\s*(.*)$", line, flags=re.I)
        if m:
            key, val = m.group(1).lower(), m.group(2).strip()
            val = re.sub(r"\(optional\)", "", val, flags=re.I).strip()
            headers[key] = val
    missing = [k for k in ("to", "subject") if not headers.get(k)]
    if missing:
        sys.exit(f"{path}: missing header line(s): {', '.join(missing)}")
    if not body.strip():
        sys.exit(f"{path}: empty body")
    book = load_addresses(path)
    for key in ("to", "cc", "bcc"):
        if headers.get(key):
            headers[key] = resolve_addresses(headers[key], book, path)
            if "@" not in headers[key]:
                sys.exit(f"{path}: no address in the {key.capitalize()} line after resolving keys")
    return headers, body


# Placeholders that must not reach a recipient: (pattern, what it is)
PLACEHOLDER_PATTERNS = (
    (re.compile(r"@@"), 'marker between "@@" pairs'),
    (re.compile(r"\{[A-Za-z_][A-Za-z0-9_]*\}"), "key in braces"),
    (re.compile(r"<[A-Z]{2,}[^<>\n]*>?"), "angle-bracket note"),
    (re.compile(r"YYYY-MM-DD"), "date pattern"),
    (re.compile(r"\[[^\[\]\n]*Alberto adds[^\[\]\n]*\]"), "note addressed to Alberto"),
)


def fill_sender(body: str) -> str:
    """Replace {sender_email} in the body with the sender's address."""
    return body.replace("{sender_email}", SENDER)


def unfilled_placeholders(body: str) -> list:
    """Return one line per placeholder left in the body: line number, kind, the text found."""
    found = []
    for number, line in enumerate(body.splitlines(), start=1):
        for pattern, kind in PLACEHOLDER_PATTERNS:
            for match in pattern.finditer(line):
                found.append(f"  body line {number}: {kind}: {match.group(0)[:60]}")
    return found


WRAP_MIN = 60   # a line at least this long followed by text is treated as hard-wrapped prose


def reflow(body: str, wrap_min: int = WRAP_MIN) -> str:
    """Join hard-wrapped lines inside paragraphs so the mail client wraps them itself.

    A line is joined to the previous one when the previous line is at least `wrap_min`
    characters long (i.e. it was wrapped by the editor, not ended on purpose) and the current
    line is not blank, not a list item, not a quote, not a bare URL and not inside a ``` fence.
    Short lines (greetings, signature, addresses) and blank-line-separated paragraphs are kept.
    """
    out, in_fence, prev = [], False, None
    starts_block = re.compile(r"^\s*(?:[-*•]\s|\d+[.)]\s|>|https?://)")
    for line in body.splitlines():
        if line.strip().startswith("```"):
            in_fence = not in_fence
            out.append(line); prev = None
            continue
        if (prev is not None and not in_fence and line.strip()
                and len(prev.rstrip()) >= wrap_min and not starts_block.match(line)):
            out[-1] = out[-1].rstrip() + " " + line.strip()
            prev = out[-1]
            continue
        out.append(line)
        prev = line if line.strip() else None
    return "\n".join(out)


def build_message(headers, body, attachments):
    msg = EmailMessage()
    msg["From"] = SENDER
    msg["To"] = headers["to"]
    if headers.get("cc"):
        msg["Cc"] = headers["cc"]
    if headers.get("bcc"):
        msg["Bcc"] = headers["bcc"]
    msg["Subject"] = headers["subject"]
    msg.set_content(body)
    for a in attachments:
        p = Path(a)
        if not p.is_file():
            sys.exit(f"attachment not found: {a}")
        ctype, _ = mimetypes.guess_type(p.name)
        maintype, subtype = (ctype or "application/octet-stream").split("/", 1)
        msg.add_attachment(p.read_bytes(), maintype=maintype, subtype=subtype, filename=p.name)
    return msg


def gmail_service(cred_dir: Path):
    from google.auth.transport.requests import Request
    from google.oauth2.credentials import Credentials
    from google_auth_oauthlib.flow import InstalledAppFlow
    from googleapiclient.discovery import build

    token_path = cred_dir / "token.json"
    creds = None
    if token_path.exists():
        creds = Credentials.from_authorized_user_file(str(token_path), SCOPES)
    if creds and creds.expired and creds.refresh_token:
        creds.refresh(Request())
    if not creds or not creds.valid:
        secrets = glob.glob(str(cred_dir / "client_secret*.json"))
        if not secrets:
            sys.exit(f"no client_secret*.json in {cred_dir}. Copy it there (see docstring).")
        flow = InstalledAppFlow.from_client_secrets_file(secrets[0], SCOPES)
        creds = flow.run_local_server(port=8080)
    token_path.write_text(creds.to_json())
    os.chmod(token_path, 0o600)
    return build("gmail", "v1", credentials=creds)


def mark_sent(path: Path, message_id: str):
    stamp = dt.datetime.now().astimezone().isoformat(timespec="minutes")
    text = path.read_text(encoding="utf-8").rstrip("\n")
    text += f"\n\nSent: {stamp}  gmail-id {message_id}\n"
    new_path = path
    if "_DRAFT" in path.name:
        new_path = path.with_name(path.name.replace("_DRAFT", "_SENT"))
    new_path.write_text(text, encoding="utf-8")
    if new_path != path:
        path.unlink()
    return new_path


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("draft", type=Path)
    ap.add_argument("--attach", action="append", default=[], metavar="FILE")
    ap.add_argument("--dry-run", action="store_true", help="show the message and exit without sending")
    ap.add_argument("--no-mark", action="store_true", help="do not rename/annotate the draft after sending")
    ap.add_argument("--yes", action="store_true", help="skip the confirmation prompt")
    ap.add_argument("--no-reflow", action="store_true",
                    help="send the body line by line as written (default: join hard-wrapped lines within paragraphs)")
    args = ap.parse_args()

    headers, body = parse_draft(args.draft)
    body = fill_sender(body)
    left = unfilled_placeholders(body)
    if left:
        sys.exit(f"{args.draft}: unfilled placeholder(s) in the body, nothing sent:\n" + "\n".join(left))
    if not args.no_reflow:
        body = reflow(body)
    msg = build_message(headers, body, args.attach)

    print("=" * 72)
    for k in ("From", "To", "Cc", "Bcc", "Subject"):
        if msg.get(k):
            print(f"{k}: {msg[k]}")
    if args.attach:
        print("Attachments:", ", ".join(Path(a).name for a in args.attach))
    print("-" * 72)
    print(body)
    print("=" * 72)
    if args.dry_run:
        print("dry run: nothing sent")
        return
    if not args.yes and input("Send this email? (y/N): ").strip().lower() != "y":
        print("not sent")
        return

    cred_dir = Path(os.environ.get("GMAIL_CREDENTIALS_DIR", "~/.config/gmail_sender")).expanduser()
    service = gmail_service(cred_dir)
    raw = base64.urlsafe_b64encode(msg.as_bytes()).decode()
    sent = service.users().messages().send(userId="me", body={"raw": raw}).execute()
    print(f"sent, gmail id {sent['id']}")
    if not args.no_mark:
        new_path = mark_sent(args.draft, sent["id"])
        print(f"draft marked as sent: {new_path}")
        print("remember to add a row to correspondence/contacts.md → Log")


if __name__ == "__main__":
    main()
