# Data request and notice of commentary — DRAFT

To: {key}
Cc: {key}, {key}
Subject: <FirstAuthor> et al. <Year>, <Journal>, "<title>": data request and notice of a methodological commentary

---

Dear Dr <Surname>,

<Who Alberto is and why the question of the paper matters to him clinically. One paragraph,
specific to this paper.>

<The request: the data underlying the paper, as the data availability statement provides. If the
data are already public, say so and ask only for what is missing.>

<The aim, stated openly: a methodological re-analysis (which models, in one sentence), to be
published as a commentary. The authors receive the full text before publication and their
response is published with it.>

<The elements that could not be reconciled, each as "I could not reconcile X with Y", with the
admission that a misunderstanding on the reader's side is possible.>

<What would be ideal, in any format:>

1. <per-participant or per-animal records, with dates>
2. <covariates, events, exclusions>
3. <the analysis code or the software output; the datasets behind the figures>

<What the authors get: the full analysis, code, processed data and instructions in a pinned
environment, before anyone else.>

<The clock: if no reply arrives by DD Month YYYY (three weeks from the send date), or if the data
cannot be shared, the commentary on the reported numbers proceeds and is published without
further notice, with all code public so that it can be checked and challenged, by the authors
first of all.>

<Thanks.>

With kind regards,

Alberto Alamia, MD
Psychiatrist, biostatistician
telepsichiatria.org

---

## Notes for sending (not sent)

- Skill `new-review` §5 for the content, skill `correspondence` §6 for later messages. Rename
  this file with the date of the day it is sent; the date in the clock paragraph is that day
  plus 21.
- Addresses are not written in this file (public repository): the keys are resolved by the send
  script from `correspondence/addresses.local`, which is gitignored.
- Every numbered point was checked against `output/tables/<file>.csv` of the run of YYYY-MM-DD.
- Send from the repo root, dry run first:

      python3 tools/send_email.py <dir>/correspondence/YYYY-MM-DD_data_request_DRAFT.md --dry-run

- After sending: Log row in `contacts.md` with the deadline; `authors_contacted` and status
  `authors-contacted` in `registry/papers.csv`; the deadline in the STATUS.
