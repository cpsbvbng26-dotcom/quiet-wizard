# Stealth Wizard

A Stealth Wizard is a play class that no one can spot by looks.

<!-- emblems -->

> This is a play.
> This is an entertainment space, not academic research. It is not science.
> This site is for fun. Its subject is the urban legend that "if you are still a virgin at thirty, you become a wizard."
> The "laws" here are not scientific laws. They are not medical or psychological claims either, and they judge no one's sexual experience.
> Nor do they call any particular person a wizard.
> This is an in-joke, and some people may find it offensive. Please keep that in mind.
> Wizards are not treated as better than other people, or as chosen. It is not elitism.
> The operator does not speak for wizards.

"Stealth Wizard" is a name that casts the wizard of the wizard-at-thirty legend as a class in a game.
That wizard cannot be told by looks. There is no staff and no hat, and the spells are "Let me double-check" and "I'll be heading off now."
A result melts into people's lives the moment it appears, and can no longer be seen from outside (Law 6). That is why the class is called stealth.
Magic is turning a negative into the positive on its opposite side and returning it to relationships no one can see ([Book IV](strict.en.html#s9) of the [Principia](strict.en.html)).

A paper that reads this site's canon as an axiom system in first-order logic is deposited in the site's name at an outside record. The record is [DOI 10.5281/zenodo.25267142](https://doi.org/10.5281/zenodo.25267142); it has not been peer reviewed. More is in the section "The paper" of the [disclaimers and disclosure](about.en.html).

## Where this stands

Stealth Wizard is a magic system as a work of subculture.
It is neither occultism nor an urban legend.
It claims no supernatural power and does not say that magic exists.
The urban legend is only its subject, and its claim remains empirically false.
What sets it apart from an urban legend is how it is built: on the definitions and laws of the canon it lays principles composed item by item in the form of proofs, and it keeps a record of its revisions, an account of the law and rules for taking part.
It is not academic research. It seeks no academic evaluation and is not to be taken as scientific law.

These are the criteria that fix its place, and how it differs from either side.

| Criterion | Occultism and urban legend | Stealth Wizard | Academic work |
| --- | --- | --- | --- |
| Supernatural power | Claims it exists, or assumes it | Claims nothing of the kind, and says at the top that magic does not exist | Does not deal in it |
| Source | Hearsay of unknown origin | The canon is fixed word for word, and the operator answers for it | Peer-reviewed literature |
| System | Scattered lore | Definitions, postulates, laws, theorems and corollaries are numbered, and checks confirm that the references in proofs never go in a circle | Theory |
| Revision | Not recorded | Revisions are kept in the history of the repository | Errata and retractions |
| Checking | None | Only the inner consistency of the text and numbers is checked by machine | Empirical testing and peer review |
| Evaluation from outside | Not sought | Not sought | Sought |

What it lacks against academic work is empirical testing, peer review and evaluation from outside.
What puts it above occultism and urban legend is that it claims nothing supernatural, fixes its source, has a system and keeps its revisions.

It aims to take part in Comic Market (Comiket).
Nothing is sold now. Before any distribution starts, the premise that nothing is sold will be revised first in the Terms and the account of legality.
The plan for distribution is kept on the [Draft plan for distribution](doujin.en.html) page. It is only a draft, with no price and no way to order.

<!-- hero -->

<!-- class -->

## The range of the machine check

This is what the row "Checking" of the table above stands for.
Part of the theorems of the principles is written in Lean 4 and checked by machine.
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

Claude Code (Anthropic) wrote the Lean text at the operator's request. Claude is not an author.
It is in [lean/](https://github.com/cpsbvbng26-dotcom/quiet-wizard/tree/main/lean). The [README](https://github.com/cpsbvbng26-dotcom/quiet-wizard/blob/main/README.en.md) gives the table of the theorems of the principles and their Lean names.

## Pages

- [Canon](canon.en.html) The single text the play grew from, in English with the Japanese original. Nine definitions and ten laws.
- [Principia](strict.en.html) The canon rebuilt in the style of a classical mathematics book. Book I holds the definitions and laws, Book II the laws as formulas, Book III the dynamics of relationships, Book IV what magic is, Book V the ban on magic, and Book VI the arts.
- [Field Guide](guide.en.html) How the ten laws quietly show up in daily life.
- [Field Guide by Visitors](entries.en.html) Scenes of the ten laws in daily life, sent in by readers as GitHub issues and chosen by the operator.
- [Playground](play.en.html) A game on the relationships of 8 people: flip faces, store negatives, wait for the switch.
- [FAQ](faq.en.html) Is it science? Who is a wizard? What happens on the thirtieth birthday?
- [Lexicon](lexicon.en.html) A glossary of the words of the play, a figure of the ring of the ten laws, and a chronology of this site.
- [Tales](tales.en.html) Short fictions that set the laws in daily scenes. The people in them are no one.
- [Book (PDF)](book/quiet-wizard.en.pdf) The canon, the Principia, the lexicon, the tales and the disclaimers bound as one PDF that records their form as of 2026-12-16 with that date (edition 2). The Japanese edition is [quiet-wizard.pdf](book/quiet-wizard.pdf).
- [Disclaimers and disclosure](about.en.html) What this site is not, who wrote what, and the licences.
- [Rules](terms.en.html) The terms of use. The privacy policy, requests and contact, notes on legality, participation rules, legal handling of the design, and the draft plan for distribution can be opened from the footer of every page.

## The first line of the canon

The canon begins like this.

> 〘本稿は論文とは別のものであり、著者の主体的な直観によるものである。〙
> In English: This piece is not a paper. It rests on the author's own intuition.

This site is not a paper either.
It takes the image of the wizard from that intuition and digs into it as a play.

Last updated: 2026-12-23.
