# Copyright and access — version 1.2 (2026-12-28)

What this programme does with a paper, its supplements and its data, by licence class, and what
of it the public repository may contain. The appraisal protocol (`checklist.md`) says what is
examined; this file says what may be copied, quoted, processed and committed. It applies to every
paper from its scaffold on, whatever protocol version the review runs under. It is a working rule
written by a reviewer and an AI assistant, not legal advice; Alberto decides the doubtful cases,
and the Permissions Helpdesk of the publisher is the route when a doubt remains (§7).

The programme is non-commercial: the site carries no advertising, no paid content and sells
nothing; the reviews are scholarship. Every rule below assumes that and fails if it changes.

A published paper is open to criticism whatever its licence. The law protects that: quotation
for criticism (l. 633/1941 art. 70; Berne art. 10), and facts and ideas are not protected at all.
What a subscription licence restricts is the copying and processing of the text, not the
review. Class B papers are therefore reviewed to the same standard as class A; what changes is
where the text is kept, how much of it is quoted and by which tool it is read. One exception: a
paper that could only be read without the assistant may be left out as not feasible
(`selection.md`, Feasibility).

## 1. Licence classes

Classify the paper at the scaffold (article `CLAUDE.md`, line "Access and licence"; checklist A4
records data availability, this line records the text's licence).

| class | what it is | PDF, full text, figure rasters, supplements | in the public repository |
|---|---|---|---|
| **A. Open licence** (CC BY, CC BY-NC, CC BY-NC-ND, CC0) | the licence text on the article | may be committed, unmodified, with the attribution the licence requires (authors, title, journal, DOI, licence) | yes, in `paper/` |
| **B. Subscription / all rights reserved** | copyright line without a public licence, with or without the sentence "All rights are reserved, including those for text and data mining, AI training, and similar technologies" | obtained through a library, from the authors or by purchase; stay on this machine; never sent to anyone | no: `.gitignore` block for `<dir>/paper/*` except `README.md` and `.gitkeep` |
| **C. The authors' data** | its own licence (a repository record), or none ("available on request") | with a public licence: committed with its record, licence, md5 and attribution; received on request or without a licence: local only, hashed in `RECEIVED_LOG.md`, used as the authors allowed | per the licence; never without one |

Supplementary material has the class of the article unless it carries its own licence; a script
in a supplement is read and described, not committed. The ND of CC BY-NC-ND forbids adaptations:
excerpts are reproduced unmodified; translation of the paper's text is limited to the gloss of a
quoted sentence in an Italian primer, with the original beside it.

## 2. Reading and analysing a class B paper

### 2.1 Private study

Reading, extracting the text with `pdftotext`, keeping the files locally and transcribing
numbers are the normal uses of a legally accessed article. The access route is logged in
`data/raw/EXTRACTION_LOG.md` (library and date, purchase, or the authors).

**Never:** share the PDF or the full text, including with the authors (they have it); feed the
article to any bulk or automated pipeline beyond the appraisal; keep more than one copy outside
the article folder.

### 2.2 Use with the AI assistant: what was found (read 2026-11-28)

Version 1.0 rested on one sentence of Elsevier's copyright policy and on its text-and-data-mining
policy. That was too little: the website terms say more.

| source | what it says | consequence |
|---|---|---|
| Elsevier website terms, "Using our services" (last revised 12 March 2026) | "You may not use Content from the Services in combination with an artificial intelligence tool", including to "process, analyse, generate output", "except as otherwise expressly permitted under these Terms and Conditions, or any relevant license or subscription agreement" or authorisation. Where an institutional subscription or licence agreement conflicts, "the latter terms shall control". Dutch law. | The default is no AI tool of any kind, local or remote. The institution's agreement decides. |
| Elsevier, product terms for subscribed products, §1.1 (standard terms; no date) | Authorized Users may use the products with an AI tool that "(a) is used in a closed hosted (enterprise-grade) environment solely for the individual use by the Authorized User, (b) does not train the algorithm of an external artificial intelligence tool" and "(c) does not share the Subscribed Product or any part thereof with a third party". | Elsevier's current standard licence allows a closed, individual, non-training tool. Whether the Italian contract carries this clause is not known. |
| Elsevier FAQ on generative AI (updated 16 November 2026; written for corporate customers) | "Elsevier's legal agreements do not permit its content and products to be processed through public AI tools (such as public versions of chat based LLMs)". | A cloud assistant on a personal plan is what Elsevier calls a public tool. |
| Elsevier text-and-data-mining policy | Researchers at subscribing academic institutions may text mine subscribed content "for non-commercial research purposes and in accordance with their institution's agreement". | Again the institution's agreement. v1.0 §2 rested on this and on the copyright-policy sentence alone; that was too little. |
| CRUI-CARE / Elsevier ScienceDirect contract 2023–2027 | Text not public (CRUI publishes the procurement record only; the CARE page has no detail sheet). | Not asked (Alberto, 2026-11-28). §2 rests on an assumption about it. |
| Bicocca library | Remote access for institutional users with a university address; external users on site only, "solo se le licenze d'uso lo consentono". No published rule on AI tools. Use of each resource follows its licence. | Alberto is an authorised user with a university address (stated 2026-11-28). The programme is his own work, outside the university: whether the licence covers personal non-commercial research by an authorised user is assumed (personal scholarly use). |
| l. 633/1941 art. 70-ter (text as updated 9 August 2026) | Research organisations (universities included) may reproduce lawfully accessed works for text and data mining for scientific research; copies kept securely; contract clauses against this are void (c. 9). | A statutory route that a licence cannot remove, but only for work done *by or within* a research organisation, and only if analysing one article counts as mining (the definition speaks of analysing large quantities; not verified on the official text). Not available: the programme is Alberto's own work, not the university's (2026-11-28). |
| art. 70-quater | Mining by anyone, unless the right holder has expressly reserved it. Elsevier has (the line printed on the article). | Not available. |
| art. 70-septies (l. 132/2025) | Mining through AI systems, generative included, is allowed within 70-ter and 70-quater. | Adds nothing beyond those two. |
| Claude Code data handling (code.claude.com, data usage) | Text read by the assistant is sent to the provider; on a consumer plan it is kept 30 days if model training is switched off, 5 years if on; on commercial terms it is not used for training, 30 days. Session transcripts are stored locally in plain text. | Reading a class B text with the cloud assistant is a transmission to a third party, with a training setting to check. |


Not found, and said so: the CRUI contract text; the Directive (EU) 2019/790 recitals on relying
on third parties for mining (EUR-Lex did not load); the official Normattiva text of the articles
(read on a commentary site).

### 2.3 The rule: hosted assistant, individual use, no training

**Decision (Alberto, 2026-11-28).** Class B papers are read and appraised like class A, with
the assistant, on this basis:

> *Assumption.* The institution's Elsevier agreement allows an authorised user what Elsevier's
> standard terms for subscribed products allow: an AI tool in a closed hosted environment, for
> the individual use of the authorised user, that trains no external model and shares the
> content with no third party. The assistant is used on a consumer plan (Max) with model
> training disabled: one user, content not used for training, 30-day retention, nothing passed
> on. That is taken to meet the substance of the description. Personal, non-commercial
> scholarly work by an authorised user is taken to be within the licence.

What is not verified: that the CRUI contract carries the clause; that Elsevier would accept
this reading (its FAQ says its agreements do not permit "public AI tools", and a consumer plan
is one). Where the reading is weakest: "closed hosted (enterprise-grade)" most plausibly means
a provider bound by contract; on a consumer plan the protection is an account setting. The
argument is substance over form: the interests the clause protects (individual use, no
training, no onward sharing) are all met. An API key under the provider's commercial terms
would add the contractual guarantee; considered and not taken (Alberto, 2026-11-28), and it
remains the first step up if the basis is challenged. The library and the
publisher have not been asked. The risk accepted is contractual (a complaint, loss of access,
a reply that attacks the process), not the lawfulness of what is published.

**Conditions, all required.**

1. **Training off, as a checked fact.** Model training is disabled in the account's privacy
   settings: verified by Alberto on 2026-11-28, and again at the scaffold of every class B
   paper, with the date on the "Access and licence" line. If it is found on, class B work stops
   until it is off and the event is recorded here.
2. **Minimisation.** The text is read for the appraisal of that paper only; never passed to web
   tools, other services or other people; one local copy; no feedback rating (thumbs) in a
   session that has read a class B text, since a rating may submit the conversation outside
   the training setting (a precaution, not verified); local session transcripts not kept beyond
   the retention period of the assistant's settings (`cleanupPeriodDays`; a setting of
   Alberto's account, not of the repository, checked with condition 1).
3. **Output limits unchanged.** Under 400 verbatim words in the committed files
   (`tools/quote_audit.py`), every quotation discussed and attributed, numbers as facts, no
   whole tables, no figures (§3). `tools/quote_check.py` confirms each quotation is
   verbatim and gives its page.
4. **Stated in the open.** The protocol page of the site says what is done and on what
   assumption, dated.
5. **Tripwire.** If the publisher, the library or a revised text of the terms says otherwise,
   that publisher's papers go to the routes of §2.4 from that day (or to the fallback of §2.5,
   where the terms leave room for it), and the change is dated here.
6. **Per publisher.** The assumption is about Elsevier's wording. At the scaffold of the first
   paper of any other publisher, its terms on AI tools are read and a row is added below.

| publisher | terms read | basis for the assistant | since |
|---|---|---|---|
| Elsevier | website terms 12 March 2026; subscribed-product terms §1.1; FAQ 16 November 2026 | assumption above (consumer plan, training off), conditions 1–6 | 2026-11-28 |
| Wiley | general terms of use, section 1 (no date; read 2026-12-28): "Use or enable artificial intelligence technologies and tools to ingest, train, test, analyze, process" the content is barred "Except as expressly permitted herein"; service-specific terms prevail in a conflict. **Not read** (access refused or no answer): the Wiley Online Library terms, the text-and-data-mining licence, the CRUI contract 2024–2027 | **none: the assistant does not read Wiley text** (Alberto, 2026-12-28, P005). An openly licensed preprint is read instead and checked by Alberto against the version of record. Permission asked of Wiley's permissions department on 2026-12-28; a written yes would be the basis | 2026-12-28 |
| Oxford University Press | Oxford Academic terms of use (updated 3 September 2026; read 2026-12-31, part of the long page only in summary): "You may not use any portion of the Content in combination with any artificial intelligence (AI) tool or system", except where the subscriber agreement, a Creative Commons licence or a government licence expressly allows it; copies "for personal, non-commercial use only". **Not found**: the text of the CRUI contract | **none: the assistant does not read OUP subscription text** (§2.4; first case P006). Permission asked of OUP on 2026-12-31; a written yes would be the basis | 2026-12-31 |

### 2.4 Publishers that bar AI tools: the reading routes

Decided by Alberto on 2026-12-28 (first case: P005). When a publisher's terms bar AI tools and
no licence, agreement or written permission is found that allows our use, the assistant does not
read that publisher's text. The routes and their order are in `selection.md` (Reading route);
the route goes in the registry column `reading_route`, and a change of route is dated in the
article STATUS.

- **Permission** may be asked of the publisher's permissions department. Silence is not
  permission. A written yes opens the route `assistant` within its terms, and is recorded in the
  table of §2.3.
- **Route `preprint`.** The openly licensed version is class A and is read like any class A
  text. The review names it as the version read, and says that each point was checked by Alberto
  against the published version. He marks each item `same`, `changed` or `absent`, methods and
  main tables first; a concern that does not hold for the published version is dropped.
- **Route `reviewer`.** Alberto reads alone. What reaches the assistant is numbers and
  descriptions of design and methods in his own words.
- **What the assistant is not given**, on both routes: the publisher's PDF, supplement, passages
  or screenshots. The copy is kept outside the repository folder, where no session reads it.
- **Quotations.** On the route `preprint`, from the open version only. On the route `reviewer`,
  paraphrase; a sentence that has to be quoted is added by Alberto himself, last, with its page.
  The row "the sentences the review criticises" of the open-zone table (§2.5) does not apply to
  these publishers.
  `quote_audit.py` and `quote_check.py` need the text in the article folder and print passages of
  it, so they are
  not run on it: Alberto checks the few quotations by hand, and the 400-word ceiling holds.

### 2.5 Open zone, local zone, and the fallback

**Open zone**: what any session may read and what may be committed.

| item | why it is free |
|---|---|
| bibliographic record, DOI, open metadata | facts, open licences |
| numbers transcribed from text, tables and figures, with page pointers (`data/raw/*.csv`) | facts |
| the design and methods described in the reviewer's own words (`notes/02_methods_inventory.md`) | ideas and facts; the expression is the reviewer's |
| the sentences the review criticises, each with page, total under 400 words | art. 70 |
| the authors' public data and code under an open licence (class C) | its licence |
| an openly licensed preprint or accepted manuscript | class A |
| everything the programme produces | own work |

**Local zone**: the PDF, the extracted full text, the supplement, rasters, whole copied tables,
reading notes with verbatim passages. Read by the assistant under §2.3; never committed. The local-zone
paths of every class B folder are listed in `protocol/local_zone.txt`.

**Fallback (documented, not built).** If the tripwire fires, the local zone is read by Alberto
and by offline tools only: a local language model as second reader (extraction of the inventory
with page pointers; answers to the assistant's written questions, targeted facts and never a
running paraphrase; this machine runs a quantised model of about 8–14 billion parameters on its
8 GB GPU, larger ones slowly; the pinned nixpkgs has `llama-cpp` and `ollama`), everything that
crosses to the open zone gated by `quote_audit.py` and Alberto's reading, and the pipeline
calibrated first on P001 and P002 against the assistant's direct reading. A local language model
is itself an AI tool: this fallback is not available for a publisher whose terms bar AI tools
of any kind, local ones included, and the routes of §2.4 apply instead.

### 2.6 Guard

Under §2.3 the assistant may read the local zone, so nothing blocks reading. What is guarded is
what leaves: `.gitignore` keeps the local zone out of the repository; `quote_audit.py` runs
before every commit of a class B folder; `quote_check.py` verifies the quotations.
`protocol/local_zone.txt` lists the local-zone paths of every class B folder, so that the
fallback's hook (`tools/guard_local_zone.py`, not written: it would refuse every tool call that
names one of them) can be switched on the day the tripwire fires.

## 3. What may be published, for any class

- **Quotation for criticism.** Italian law (l. 633/1941, art. 70) and the Berne Convention
  (art. 10) allow quoting passages of a work for criticism or discussion, within the limits the
  purpose justifies, with the source named. Every quotation in a review, a primer or a concern
  is therefore a sentence that the text then discusses, with page or line, attributed. A
  quotation that is not discussed is removed.
- **Ceiling for class B.** The verbatim text of a class B article reproduced across all the
  committed files of its folder stays under **400 words**, the benchmark the STM Permission
  Guidelines use for a single text extract from one article that publishers grant each other
  without a written request. It is a working ceiling, not a legal threshold. It is measured with
  `tools/quote_audit.py <dir>` (runs of seven or more consecutive words shared with the local
  full text; numeric runs excluded), which must pass before every commit of that folder.
  Since 2026-12-19 the audit also reads each PDF in reading order: on a paper set in two
  columns the layout text alone missed the sentences that run over a line end (P003: 320 words
  by the first count, 483 by the second). `tools/quote_check.py <dir>` is the companion: it
  lists every quotation of five words or more with the page where the paper has it, or "NOT
  FOUND", which is read line by line before a review is published (a quotation of another
  source is expected there, a misquotation of the paper is not).
  Class A papers have no ceiling; their reproduction follows the licence (attribution, ND).
- **Numbers.** Values read from tables, text and figures are facts. They are transcribed into
  `data/raw/*.csv` with the extraction log and committed (Elsevier's permissions FAQ: an
  original table built from data or factual information needs no permission, with the source
  acknowledged). A table copied whole is not a transcription of facts: for class B, a complete
  table (a supplementary table of all contrasts, say) is parsed by a committed script from the
  local supplement and the output stays local; the committed files hold the rows the review uses
  and the summaries the checks produce.
- **Figures.** Not reproduced for class B; points read from a figure are data and are committed
  as such. For class A, a figure may be shown unmodified with attribution when the review
  discusses it.
- **Reading notes.** `notes/01_reading_notes.md` is a working document with verbatim passages.
  For class B it stays local (`.gitignore` line in the folder's block) or is written as
  paraphrase with line pointers; the concerns file and the review carry the quotations that
  the criticism needs. For class A it is committed.
- **Authors' replies.** A reply to the full text is published in full with the review, as the
  letters promise. The rest of the exchange is private and stays local (root `CLAUDE.md`,
  right of reply; 2026-12-02).

## 4. Data under a public licence (class C)

The review names the record (authors, title, repository, DOI, version), the licence and the
checksum, in `data/raw/authors/RECEIVED_LOG.md` and in the review's reproducibility section. CC BY
requires that attribution wherever the data or anything derived from it appears, including the
figures of the review.

## 5. Procedure

1. **Scaffold** (`new-review`): classify the paper; write the "Access and licence" line; for
   class B add the `.gitignore` block (paper folder, reading notes), the same paths in
   `protocol/local_zone.txt`, and `paper/README.md` from the template; Alberto checks that model
   training is off in the account's privacy settings and the date goes on the "Access and
   licence" line (§2.3, condition 1); for the first paper of a publisher, its terms on AI tools
   are read and a row is added to the table of §2.3 (condition 6); the reading route is chosen
   (§2.4) and written in the registry before the text is opened; for class C record the
   licence before downloading anything into `data/raw/`.
2. **Every commit of a class B folder**: `python3 tools/quote_audit.py <dir>` passes (not for a
   paper on the routes `preprint` and `reviewer`, §2.4).
3. **Stage 5**: the audit runs on the review and primer; `python3 tools/quote_check.py <dir>`
   is read line by line; every quotation is attributed with page; figures of the paper absent;
   dataset attribution present.
4. **Right of reply**: the full text sent to the authors is the review, not the paper.
5. **No rating** of a session that has read a class B text (§2.3, condition 2).

## 6. Applied to the papers in the registry (2026-12-19; P005 added 2026-12-28, P006 on 2026-12-31)

| paper | class | state on 2026-12-19 | to do |
|---|---|---|---|
| P001 Bukhari 2026, Sci Rep | A, CC BY-NC-ND 4.0 | paper committed, quotations attributed | none |
| P002 Shi 2026, Sci Rep | A, CC BY-NC-ND 4.0 | paper committed; verbatim text allowed by the licence | none |
| P003 Secondi 2026, Animal Behaviour | B (© ASAB, Elsevier; rights reservation printed); data C, CC BY 4.0 (Zenodo); a second data file received by email, no licence, local | paper, reading notes and the whole Tables S2–S3 local (`.gitignore`, `local_zone.txt`), parser committed. Audit: 483 verbatim words by the corrected count of 2026-12-19, brought to 377 the same day by paraphrasing the passages repeated outside the criticism (article `CLAUDE.md`, `contacts.md`, inventory). Read with the assistant on 2026-11-25 and 2026-11-27 and since, on the plan and setting of §2.3 | the commits before 2026-11-28 still hold the reading notes (823 verbatim words) and the whole tables: whether the history is rewritten is Alberto's decision (`proposals.md`); the margin under 400 is 23 words, so every new quotation in the review replaces another |
| P004 Kong 2026, BMC Psychiatry | A, CC BY-NC-ND 4.0 | paper and rasters committed unmodified | none |
| P005 Creighton 2026, Ethology | B (Wiley); preprint A, CC BY-ND | nothing read or saved on 2026-12-28; route `preprint`, provisional | the publisher's answer, or the preprint route from 2027-01-25 (article STATUS) |
| P006 Thornhill 2003, Behavioral Ecology | B (OUP), from the open records; no open version found | nothing read or saved on 2026-12-31; route `reviewer`, provisional | the copyright line of the PDF; the publisher's answer (article STATUS) |

## 7. When in doubt

Elsevier Permissions Helpdesk: https://service.elsevier.com/app/contact/supporthub/permissions-helpdesk/.
A request names the article, the use (quotation for criticism in a non-commercial methodological
commentary; reading with an AI assistant for that purpose; transcription of numbers), and asks
for written confirmation. Other publishers: their permissions page, then the same message.

## 8. Sources

- Elsevier, *Copyright* (policies and standards): rights of authors and of others for
  subscription and open-access articles. Read 2026-11-28.
- Elsevier, *Permissions*: when permission is required; STM Permission Guidelines (2022): up to
  three figures or tables and single text extracts under 400 words per article between
  signatory publishers; original tables from factual information. Read 2026-11-28.
- Elsevier website terms and conditions (last revised 12 March 2026): https://www.elsevier.com/legal/elsevier-website-terms-and-conditions
- Elsevier, terms for subscribed products: https://www.elsevier.com/legal/msa-product-specific-terms-conditions-for-subscribed-products
- Elsevier, *Text and data mining*: https://www.elsevier.com/about/policies-and-standards/text-and-data-mining
- Elsevier, FAQ on generative AI (updated 16 November 2026): https://www.elsevier.support/dataasaservice/news/faqs-on-the-commercial-use-of-elsevier-content-with-generative-ai
- CRUI, contract record: https://www.crui.it/bandi-di-gara-e-contratti-pubblici/contratto-science-direct-2023-2027.html ; CARE: https://risorselettroniche.crui.it/care-contratti/
- Wiley, terms of use: https://www.wiley.com/en-us/legal/terms (read 2026-12-28). Not opened: https://onlinelibrary.wiley.com/terms-and-conditions ; CRUI–Wiley contract 2024–2027, copy at the University of Messina: https://archivio.unime.it/sites/default/files/XVI%20CdA%2029.04.2024%20Wiley%20contratto%202024-2027.pdf ; note on authorised users and uses, University of Perugia: https://csb.unipg.it/files/webmaster/risorse_elettroniche/utenti_e_usi_autorizzati_wiley_2024-2027_unipg.pdf
- Oxford Academic, legal notice and terms of use: https://academic.oup.com/pages/legal-and-policy/legal-notice ; contacts: https://academic.oup.com/pages/contact-us (read 2026-12-31)
- Bicocca library (not consulted on the AI question), remote access and external users: https://www.biblio.unimib.it/it/risorse/accesso-alle-risorse-remoto ; https://www.biblio.unimib.it/it/servizi/utenti-esterni-e-alumni
- Legge 22 aprile 1941 n. 633, art. 70 (quotation for criticism, discussion, teaching), art.
  70-ter, 70-quater, 70-septies (text and data mining), as on brocardi.it (updated 9 August
  2026); Directive (EU) 2019/790, art. 3–4; Berne Convention, art. 10.
- Claude Code, data usage: https://code.claude.com/docs/en/data-usage
- The article's copyright line (P003): "© 2026 The Association for the Study of Animal Behaviour.
  Published by Elsevier Ltd. All rights are reserved, including those for text and data mining,
  AI training, and similar technologies."

## Changes

| version | date | change |
|---|---|---|
| 1.0 | 2026-11-28 | first version, after the first closed-access paper (P003) |
| 1.1 | 2026-12-19 | §2 rewritten from the draft of 2026-11-28 (Alberto's decision of that day, adopted on 2026-12-19): what Elsevier's terms say on AI tools, the rule (hosted assistant, individual use, no training) with its assumption stated and six conditions, the open and local zones, the fallback, the guard. `tools/quote_check.py`; `protocol/local_zone.txt`. The audit reads PDFs in reading order as well (two-column papers were undercounted). §3: authors' replies as decided on 2026-12-02. §5 and §6 brought up to date |
| 1.2 | 2026-12-28 | new §2.4: reading routes for papers whose publisher bars AI tools (first case P005), with the rule on quotations; the old §2.4 and §2.5 become §2.5 and §2.6; a local language model is excluded where AI tools of any kind are barred. §2.3 condition 5, §5 and §6 brought up to date. Goes with `selection.md` v0.6 |
