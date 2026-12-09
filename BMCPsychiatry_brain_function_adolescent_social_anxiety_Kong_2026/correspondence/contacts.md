# Contacts — <FirstAuthor> et al. <Year>

Source: author block of the article (`paper/<First>_<Year>_fulltext.txt`, lines NN–NN).
<How many corresponding authors are listed, and with what kind of address.>

Addresses are kept out of the repository (it is public): they are in `addresses.local` in this
folder, gitignored, one line per author (`key = address`); letters refer to them by key
(`To: {key}`), and filed replies show `[address]`.

| Role | Name | Email | Affiliation |
|------|------|-------|-------------|
| Corresponding, first author | | key `<key>` in `addresses.local` | |
| Co-author | | not in the article; key `<key>` (<where it was found, date>) | |

Notes
- Data availability statement: "<verbatim>".
- <What the letter asks for, given what is already public.>
- <Facts to ask if the authors engage.>

Dates in force (skill `correspondence` §2; the latest date promised in writing binds)
- First message: YYYY-MM-DD; reply window to YYYY-MM-DD (first message + 21 days).
- Publication on or after: YYYY-MM-DD.

## Log

One row per message, sent or received; skill `correspondence`. This table stays the last one in
the file: `tools/fetch_email.py` appends to it.

| Date | Direction | To/From | Channel | Summary | File |
|------|-----------|---------|---------|---------|------|
