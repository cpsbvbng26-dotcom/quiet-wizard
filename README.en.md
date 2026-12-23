# Stealth Wizard

> [!IMPORTANT]
> Magic does not exist. The claim that a person who has had no sexual experience by thirty becomes able to use magic is empirically false.
> Magic, as this site uses the word, is a word inside the frame of a play. It is no real power, and it promises no effect of any kind.

> This is a play.
> This is an entertainment space, not academic research. It is not science.
> This site is for fun. Its subject is the urban legend that "if you are still a virgin at thirty, you become a wizard."
> The "laws" here are not scientific laws. They are not medical or psychological claims either, and they judge no one's sexual experience.
> Nor do they call any particular person a wizard.

Site: <https://quiet-wizard.vercel.app/index.en.html> (Japanese: <https://quiet-wizard.vercel.app/>)

<div align="center">

<sub>Type: Entertainment · Status: Running</sub>

[日本語](README.md) ｜ **English**

</div>

## Machine checking (Lean 4)

Theorems of the principles, mostly from Book II, are written in Lean 4 and checked by machine.
On every push and pull request, the CI job "[Lean](.github/workflows/lean.yml)" builds them again and checks the counts and the axioms again.
They are in [`lean/`](lean/).

What is checked reaches implications from the definitions and premises, countermodels, consistency, and the agreement of numbers and formulas.
It does not show that the laws themselves are true. It is neither a peer review nor an approval.
The build passes. There are 0 sorry, admit or own axioms. On every push and pull request, CI builds it again and checks it.

Checked:

- The formulas of the laws: the table of formulas in Book II (D6 and L1 to L10), written as a model with six sorts: people, contexts, elements, faces, acts and results
- Theorem 2: a model satisfies Laws 1 and 6 and has a wizard who was not a virgin at thirty
- Theorem 8: the model M₀ satisfies D6 and all ten laws (consistency)
- Theorem 9: for each law, a model in which only that law fails (M₁ to M₁₀, independence)
- Theorem 10: in M₀′ and M₀⁻ what is seen from outside is the same, and being a wizard differs
- Laws 3 and 6: what is kept does not decrease, and results are not seen from outside
- Theorems 19 and 20 (first half): under the stated assumptions, a conversion that produces a result is magic, and magic is a wizard's act
- Theorems 13 and 15: sums and divisions of numbers, and Euler's equality for the five solids, only

Not checked:

- That the readings chosen to write the laws as formulas fit the canon; other readings of the canon
- In theorem 13, Burnside's lemma and the cycles that the rotations make on the faces. The numbers of cycles are taken as inputs
- In theorem 15, that the numbers of vertices, edges and faces come from the solids. The numbers are taken as inputs
- The second half of theorem 20, and the rule of admission (postulate 5) itself in theorem 26
- Of the 33 theorems of the principles, the 24 not in the table of correspondence. For theorem 17 (the balance of a network of relations), Lean holds only equalities of the multiplication of signs
- That any law is true, that magic exists, or anything about anyone

| Item | Result |
| --- | --- |
| Theorems | 75 (43 on the models of Book II, 27 on definitions and numbers of the other books, 5 copying only the form of a statement) |
| Build | Passes with Lean 4.15.0. No dependencies (no Mathlib) |
| sorry, admit, own axioms | 0 |
| Axiom audit | `#print axioms` for all 75; every one stays within propext, Quot.sound and Classical.choice |
| Scope | Implications inside the principles, models and countermodels, consistency and independence |
| Not shown | That any law is true, that magic exists, or anything about anyone. Nor is it a peer review |

In the axiom audit, 28 use no axiom, 15 use propext only, 14 use propext and Quot.sound, and 18 use all three.
The breakdown is by file. The 43 on the models of Book II are in `lean/StealthWizard/Models.lean`, the 27 on definitions and numbers of the other books in `lean/StealthWizard/Core.lean`, and the 5 that copy only the form of a statement in `lean/StealthWizard/Forms.lean`.
The 75 include one-step proofs that only unfold a definition, and equalities of numbers. Their weight differs from theorem to theorem.
The laws are the table of formulas in Book II (D6 and L1 to L10), written as a Lean structure. The model M₀ here carries a second person with lifespan 0, who does nothing; the principles' M₀ has one person.
`verification/check_lean.js` recounts the numbers from lean/ and compares them with the numbers in this section.
The paper ("An Axiom System Drawn from a Folk Saying", [DOI 10.5281/zenodo.25267142](https://doi.org/10.5281/zenodo.25267142)) does not contain the Lean text. The Lean text is a separate writing of the same principles.
Claude Code (Anthropic) wrote the Lean text at the operator's request. Claude is not an author.

| Principles | Lean name | What Lean checked |
| --- | --- | --- |
| Law 3 | `StealthWizard.accumulation_monotone` | If what is kept equals the count of the history, and the count does not decrease, what is kept does not decrease |
| Law 6 | `StealthWizard.result_not_observable` | From the reading of Law 6, results are not seen from outside. One step that only unfolds the definition |
| Theorem 2 | `StealthWizard.virginity_not_necessary` | A model satisfies Laws 1 and 6 and has a wizard who was not a virgin at thirty |
| Theorem 8 | `StealthWizard.Models.M0_consistent` | The model M₀ satisfies D6 and all ten laws (consistency) |
| Theorem 9 | `StealthWizard.Models.ten_laws_independent` | For each law, a model in which only that law fails (independence) |
| Models of theorem 9 | `StealthWizard.Models.M*_independence` | M₁ to M₁₀, one each |
| Theorem 10 | `StealthWizard.Models.observational_indistinguishability` | In M₀′ and M₀⁻ what is seen from outside is the same, and being a wizard differs |
| Models of theorem 10 | `StealthWizard.Models.M0prime_consistent`, `StealthWizard.Models.M0minus_consistent` | Both models satisfy D6 and the ten laws |
| Theorem 13 | `StealthWizard.burnside_*` | Sums and divisions only. The cycle counts of the rotations are taken from the proof as inputs |
| Theorem 15 | `StealthWizard.euler_*` | Equalities only, with the numbers of vertices, edges and faces as inputs. It does not show that there are only five regular solids |
| Theorem 19 | `StealthWizard.productive_conversion_is_magic` | Under assumptions of the form of Law 6, a conversion that produces a result is magic |
| Theorem 20 (first half) | `StealthWizard.magic_implies_wizard_act` | Under the reading that a conversion uses both the negative and the positive, magic is a wizard's act |
| Theorem 26 | `StealthWizard.immune_theories_realize_same_records` | The core of the lemma only. The rule of admission (postulate 5) itself is not shown |
| Corollary | `StealthWizard.contradictory_admissions_inconsistent` | The logical core only (P and not P give a contradiction) |

This is the English version of the README. The Japanese [README.md](README.md) is the original; if the two differ, the Japanese one governs.

The site grew from a single text the operator wrote from intuition, "On the Urban Legend of the Wizard at Thirty".
It casts the wizard from that text as a game class, the "Stealth Wizard", and digs into it as a play.
A class here is a game metaphor, like a job in a role-playing game. It does not sort people into groups, and it is not something to pin on anyone.

## Pages

Every page has a Japanese version (`src/<name>.md`, the original) and an English version (`src/<name>.en.md`, a translation).
Each page links to the same page in the other language.
The pages are: Home, Canon, Principia (Books I to VI), Field Guide, Field Guide by Visitors, Playground, FAQ, Lexicon (a glossary, the ring of the ten laws, and a chronology of this site), Tales (fictions written by Claude; the people in them are no one), Disclaimers and disclosure, and the rule pages: terms of use, privacy, requests and contact, notes on legality, participation rules, legal handling of the design, and the draft plan for distribution at Comic Market (nothing is sold now; it has no price and no way to order).
The English canon page says that it is a translation, and shows the Japanese original beside each line.
In the English Principia, each item keeps its "Original" line in Japanese.
On the English rule pages, statutes are quoted in the Japanese original, and the English under them is labelled "Summary, not a translation".

## Taking part

Taking part through issues means sending a scene to the Field Guide by Visitors, and nothing else. Discord is also used as a place where readers can talk (one server shared with one other site run by the operator, with a room for each; the invitation is https://discord.gg/FmYRTTCNq). Participants must be 18 or over, and the rules are on the site's [Participation rules](https://quiet-wizard.vercel.app/sanka.en.html) page.
There is no way for anyone to sign up as a player or list themselves as a wizard.
A list of names would line up real GitHub users as wizards.
That would go against two rules of this site: no particular person is called a wizard, and no one's sexual experience is judged.
On 2026-11-23 the operator asked for participation through GitHub accounts, and Claude decided on this form.

- Scenes are sent in through a GitHub issue form (`.github/ISSUE_TEMPLATE/entry.yml`). It has fields for the law, a title, the scene and the language, and the required boxes under "Checks". The consent box for a language model was removed on 2026-11-30; a scene sent in is given to no language model. There is no credit box. The form is generated from `intake/entry.js` by `node build.js`.
- An issue is public on GitHub from the moment it is opened, before the operator reads it.
- The workflow "みんなの図鑑の受付" (`.github/workflows/entry.yml`) checks the fields, the boxes and the number of scenes sent for issues labelled entry with `intake/entry.js`, and adds a label and one comment of fixed wording. It does not close, lock or delete issues, and publishes nothing. It passes the title and body of an issue to no expression, environment variable or shell.
- Scenes on the page are shown without the sender's name, and `data/entries.json` has no field for a name. The issue itself is public under GitHub's rules, with the name of the person who opened it.
- Each GitHub account can send 3 scenes at most, over its whole life. The intake counts the issues labelled entry that the same account opened earlier, open or closed.
- Once 5 scenes of one law are on the page, no more scenes for that law are taken. The intake counts them in `data/entries.json`. The whole guide holds 50 scenes at most. The form keeps all ten laws as choices, and names the laws with 5 scenes in the field's description and on the page, because a GitHub form does not accept a field without choices, and the intake reads the law from the text of the choice.
- The operator decided these three on 2026-11-23. Following the terms of use (changes unfavourable to readers are announced before the date they take effect), they were announced on 2026-11-24 and take effect on 2026-12-08. No number of days is set, and Claude chose two weeks, so that anyone in the middle of sending a scene can read the new rules.
- Scenes to be added are added to `data/entries.json` through a pull request, by the operator or by Claude at the operator's request. The page (`site/entries.html` and its English page) is built from that file. Claude does not write the scenes.
- The rules are in "Scenes sent in" of the terms of use, "Scenes sent to the Field Guide by Visitors" and "Giving issues to a language model" of the privacy policy, "Scenes in the Field Guide by Visitors" of requests and contact, and "Taking part (Field Guide by Visitors) and the law" of the notes on legality.
- `node intake/entry.js --self-test` checks, on made-up issue bodies and a made-up API, that what should fail fails and that no issue is closed or locked. It has not been tried on real issues.

## Building

```
node build.js
node verification/check.js
node tools/card.js --check
node tools/book.js --check
node verification/check_browser.js
node verification/check_browser.js --break
node intake/entry.js --self-test
node verification/indexnow.js --dry-run
node verification/wayback.js --dry-run
(cd lean && lake build)
node verification/check_lean.js
node verification/check_lean.js --break
```

`site/` is generated, English pages included.
The book-form PDFs (`book/quiet-wizard.pdf` and the English `book/quiet-wizard.en.pdf`) are generated by `tools/book.js` from the site's pages Canon, Principia, Lexicon, Tales and Disclaimers. Each records, with its date, the site's work as of that day. The editor and publisher are the site's name, and the source is given as a commit number. `node tools/book.js --check` sets them again and confirms the bytes are the same. `node build.js` copies them to `site/book/`.
`verification/check_browser.js` is the browser check. It serves `site/` from a small local server with the same headers as `site/vercel.json`, and opens every page in both languages in Playwright's Chromium.
It checks console errors and CSP violations, horizontal overflow at phone and desktop widths in both the light and the dark scheme, keyboard movement and the focus ring, text when zoomed, the reduced-motion setting, the playground's behaviour and announcements, the language switch, the 404 page served at missing addresses inside directories, and the links and anchors within the pages.
The number of checks is printed when it runs. `--break` damages a copy of `site/` and confirms that each kind of damage fails.
CI runs both on every push and pull request.
`verification/live.js` fetches the live Japanese and English home pages and the share card from outside, without logging in, under a generic crawler name and under X's crawler name (Twitterbot). The workflow "本番" runs it once a day. `--self-test` checks, on made-up answers, that it fails what it should.
`verification/indexnow.js` tells IndexNow (the notice that Bing and some other search engines take) which pages of `site/sitemap.xml` have a new lastmod, and which pages were added or removed.
The workflow "IndexNow" runs it on each push to main that changes `site/sitemap.xml`. Run by hand with all set to yes, it sends every page of the sitemap.
The lastmod in the sitemap is the day the page's content (its HTML in `site/`) last changed. `node build.js` writes it from the record in `data/lastmod.json`.
The record keeps, for each page, that day and the SHA-256 of the content. When a built page has the recorded SHA-256, its day stays. Only a page whose SHA-256 differs gets the day of the build, in Japan time.
Rebuilding the same content changes no day. The build does not read the git history, so a shallow clone gives the same result.
The lastmod holds a day and no time, so a page changed twice on one day is sent only for the first change.
It waits until the live sitemap is the one in that commit and the key file is served, and only then sends.
The key is `INDEXNOW_KEY` in `build.js`; `node build.js` writes it to `site/<key>.txt`, whose content is the key itself. The key is not a secret.
It sends only the addresses of this site's pages, and nothing about readers. `--dry-run` prints the pages it would send, and sends nothing.
Google does not read IndexNow; it reads the sitemap, which robots.txt names.
`verification/wayback.js` asks the Internet Archive's Wayback Machine (Save Page Now) to keep a copy of this site's pages.
The workflow "Wayback Machine" runs it only when started by hand. It asks for the pages in `site/sitemap.xml`.
After asking, it checks with `archive.org/wayback/available` that a copy dated that day exists. Only the pages it confirmed are listed as saved in the summary. If any is not confirmed, the run fails.
The Field Guide by Visitors pages (Japanese and English) are not sent. They carry scenes other people sent, which the operator removes as soon as anyone asks. A copy in the Wayback Machine is beyond the operator's reach.
`site/robots.txt` closes them to the Internet Archive's crawlers (ia_archiver and archive.org_bot). `ARCHIVE_CLOSED` in `build.js` names the closed pages, and `verification/wayback.js` does not ask for any page that robots.txt closes.
It waits until the live robots.txt is the one in that commit before asking. `--dry-run` prints the pages it would ask for and the pages it leaves out, and asks for nothing.
The pages request nothing from any other server. There are no cookies and no analytics.
The pages themselves take no input. Taking part happens through a GitHub issue form ("Taking part" above).

## The paper

A paper that reads this site's canon as an axiom system in first-order logic, and checks its consistency and independence by models, is deposited in the site's name as a preprint at an outside record.
Its title is in Japanese; in English it is "An Axiom System Drawn from a Folk Saying: Consistency and Independence by First-Order Models, and the Scope of Refutation in the Philosophy of Science". The record is [DOI 10.5281/zenodo.25267142](https://doi.org/10.5281/zenodo.25267142).
It has not been peer reviewed. The same record holds this site's book (Japanese and English) as primary sources.

## Disclosure and licences

The canon is the operator's text.
The playful parts, the build of the pages and the code, and the English translations were written by Claude (a language model made by Anthropic) at the operator's request. Claude is not an author. On 2026-12-12, at the operator's request, Muse (Meta) restyled the top of the README.

- Text (including the canon): CC BY 4.0 (`LICENSE`)
- Code: MIT (`LICENSE-CODE`)
- Latin-script typeface: Inter Tight, SIL Open Font License 1.1 (`assets/OFL-InterTight.txt`), cut down to Latin characters

It is not part of any academic research. It is not linked to research pages, in either direction (decided by the user on 2026-12-03; until then, the two locations of the presupposed text were given in this README, on the home page and on the disclaimer page).
