# Answer to the reply of 2026-11-30: purpose, meeting, timeline — DRAFT

To: {secondi}
Cc: {blanchet}, {loehr}, {arzel}
Subject: Re: Secondi et al. 2026, Animal Behaviour, humic acid and newt response to predator cues: questions on the data and notice of a methodological commentary

---

Dear Dr Secondi,

Thank you for your quick and open reply, and for the offer to meet. I would be glad to. I am
free on Thursday 3 December 2026 at 15:00 (Central European Time). If that suits you, I can send
a link, or use one of yours, as you prefer.

On the purpose: you have read it correctly. The aim is to work out more refined methods on real
studies and to make them usable by other researchers, with all the code public and with my
support to anyone who wants to apply them, yourselves included. The programme also has a broader
aim: to examine how methodologically sound published papers actually are, and to let readers
without a strong statistical background understand how strong the evidence of a study is. For
that reason the commentary on your article will have two parts: the alternative models, and an
appraisal of the methods and reporting of the article as published. The second part includes the
points I raised in my first message and some critical remarks on the analysis. It concerns
methods and numbers only, and you will read all of it before anyone else does.

On the timeline: I have refitted your models on the deposited data and written the analysis
plan, and I am now starting to fit the alternative models. No publication date is fixed. Since
you have answered, the three-week term of my first message no longer applies: when the text is
ready you will receive it in full, and you will have all the time you need to read it carefully
and to write a proper response, which will be published together with it. The commentary will be
published on the programme's site, https://reviews.telepsichiatria.org, freely available with
all code.

One result of the refit may be useful to you before we meet. The model for total distance
reproduces from the deposited file: the three-way likelihood ratio statistic is 75.113, as in
your Results. The model for the proportion of time spent moving does not: on the deposited file
I obtain 55.94 on 42 degrees of freedom (P = 0.073), against 62.697 (P = 0.021) in Table 1. If
the 72 sequences with a distance of 0 are given a time moving of 0, and the 38 sequences without
a distance are left missing, I obtain 62.59 (P = 0.021). I infer that this is what the second
file read by the script contains ("VideotrackingData-reprise-time_moving.xlsx"), but it is an
inference. If you can find that file, it would settle the point.

One practical matter about the meeting. Everything in this programme rests on written records,
so afterwards I would send you a short written summary of what we said, for you to correct. I
would use or quote only what you have confirmed in writing.

Thank you again, and I look forward to speaking with you.

With kind regards,

Alberto Alamia, MD
Psychiatrist, biostatistician; ethologist in training
telepsichiatria.org
alberto.alamia@telepsichiatria.org

---

## Notes for sending
- Answers `2026-11-30_reply_secondi_RECEIVED.md` (Gmail id `1a22cf9e622c58e7`, thread
  `1a222b695362c7ec`). The subject is his, unchanged, so that the thread holds.
- Decided by Alberto on 2026-11-30: the meeting is accepted (Thursday 2026-12-03, 15:00 CET); a
  written summary follows the call and only what Secondi confirms in writing is used; no
  publication date is given, and the authors have all the time they need to answer the full
  text; the update on the deposited file (parked in the STATUS of 2026-11-29) goes in this
  message; the purpose in his words (refined methods made usable, support on request; the
  broader aim of the programme).
- By Claude, for Alberto to keep or cut: the sentence "For that reason the commentary on your
  article will have two parts ..." and the two that follow. Secondi agreed on the reading that
  his study is an example for a method; `notes/03_concerns.md` holds entries on the article
  itself, some major. The sentence tells him so before the meeting.
- By Claude, for Alberto to check: "I can send a link, or use one of yours" (no platform was
  named); the co-authors stay in Cc, as in his reply.
- Place of publication (Alberto, 2026-11-30): the letter names the site only. PubPeer is not
  mentioned: none for now; if that changes, the authors are told with the full text.
- Promises in this letter, binding once sent: publication on the programme's site; the full text before publication; all the time
  they need for the response, with no term; the response published with the review; a written
  summary of the call, and nothing from the call used unless confirmed in writing.
- Numbers: `output/tables/reproduction_J_three_way_lrt.csv` (run of 2026-11-28): distance as
  supplied 75.113; time moving as supplied 55.942, P 0.0735; 72 zeros restored 62.593,
  P 0.0212; Table 1 62.697, P 0.021. The file name of the second data file is quoted from the
  authors' script, as in the letter of 2026-11-28.
- Send, from the repo root inside the shell:
  ```
  python3 tools/send_email.py AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/correspondence/2026-11-30_answer_DRAFT.md --dry-run
  python3 tools/send_email.py AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/correspondence/2026-11-30_answer_DRAFT.md
  ```
  No attachment. The script sets no `In-Reply-To`, so the message may open a new Gmail thread:
  a later fetch is run on this `_SENT.md` as well as on the one of 2026-11-28.
- After sending: Claude adds the Log row and `2026-11-30 answer` to `authors_contacted`, and
  corrects the date in the file name and the text if the message goes out on another day.

Sent: 2026-11-30T18:57+01:00  gmail-id 1a22d9b1b2913a81
