# articles_reviews — After Peer Review

*After Peer Review*: methodological appraisal of published research in psychiatry and ethology,
with reproducible checks and Bayesian re-analyses. Published at https://reviews.telepsichiatria.org.

See `CLAUDE.md` for conventions, `protocol/` for the appraisal checklist, `registry/` for the
list of papers and flagged issues.

## Reviews

<!-- reviews-table:start -->
| id | paper | track | status |
|----|-------|-------|--------|
| P001 | Bukhari et al. 2026, Scientific Reports — HRV, eye temperature and blink rate in working donkeys | selected | published 2026-12-12 |
| P002 | Shi et al. 2026, Scientific Reports — baseline cognitive impairment and cerebrovascular events in stroke-free adults | systematic (batch B01) | published 2026-12-14 |
| P003 | Secondi et al. 2026, Animal Behaviour — humic acid and the response of newts to predator olfactory cues | systematic (batch B02) | authors contacted (first contact 2026-11-28; date in force 2027-01-15) |
| P004 | Kong et al. 2026, BMC Psychiatry — regional brain function at rest in adolescents with social anxiety disorder | systematic (batch B03) | authors contacted (first contact 2026-12-17; date in force 2027-01-07) |
| P005 | Creighton et al. 2026, Ethology — group social conditions and climate and foraging behaviour in wild baboons | systematic (batch B04) | reading |
| P006 | Thornhill et al. 2003, Behavioral Ecology — MHC genes, symmetry and body scent attractiveness in men and women | selected | reading |
<!-- reviews-table:end -->

The table is written from `registry/papers.csv` by `python3 tools/readme_table.py`; it is not
edited by hand.

## One-time setup (Alberto)

Steps only you can do, in order. Everything else is in the repo.

1. **GitHub repository** `albertoalamia/articles_reviews` created and `main` pushed (done 2026-10-25).
2. **GitHub Pages** enabled (Source: GitHub Actions, done 2026-10-25). The stale `CNAME` file in
   `albertoalamia.github.io` (pointing at telepsichiatria.org) was removed the same day. The
   first address, https://albertoalamia.github.io/articles_reviews/, now redirects to the custom
   domain.
3. **Custom domain** (done 2026-12-04): Settings → Pages → Custom domain:
   `reviews.telepsichiatria.org`, HTTPS enforced. The site answered at the new address only
   after a new run of the *Publish site* workflow (Actions → Publish site → Run workflow),
   started after the domain was saved.
4. **DNS** (done 2026-12-04, by the administrator of the zone, on dnsitalia): CNAME record
   `reviews  CNAME  albertoalamia.github.io.` The panel appends the zone to the name, so the
   name is `reviews` alone; the value is the bare host with its final dot, without the path
   `/articles_reviews`. Check: `dig +short reviews.telepsichiatria.org CNAME`.
5. **Comments**: Settings → General → Features → tick *Discussions*. Create a Discussions category
   named `Reviews` (type: Announcements, so only you and giscus can open threads). Install the
   giscus app on the repository at https://github.com/apps/giscus. Then visit https://giscus.app,
   enter the repo, and compare the generated `repo-id` / `category-id`; if Quarto fails to load
   comments, add those two values under `comments.giscus` in `_quarto.yml`.
6. **WordPress**: add a menu item on telepsichiatria.org linking to
   https://reviews.telepsichiatria.org.
7. **Archive disk**: `/media/alberto/Archive/bayesian/articles_reviews/` already created; keep the disk mounted when sampling.

## Local work

One conversation per unit of work, named in its first message: see `CONVERSATIONS.md`.

```bash
nix-shell            # or: direnv allow
quarto preview
```
