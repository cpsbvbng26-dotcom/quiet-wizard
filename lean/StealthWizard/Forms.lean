/-
SPDX-License-Identifier: MIT

Stealth Wizard (quiet-wizard): forms of statements.  Each theorem here copies only
the form of a statement of the canon (src/canon.md) or the principles
(src/strict.md): a count, or a law taken as its own premise.  They are
counted apart in the README, because their proofs are one step.
Written by Claude (Anthropic) at the operator's request; Claude is not an
author.
-/

namespace StealthWizard.Forms


theorem nine_definitions_ten_laws : 9 + 10 = 19 ∧ 10 - 9 = 1 := by decide

/-- Law 5 (rule of thumb): the switch can precede the age.  Model:
switch present, age threshold not yet reached. -/
theorem switch_can_precede_age_in_model :
    ∃ switchOccurred ageThresholdReached : Prop,
      switchOccurred ∧ ¬ ageThresholdReached :=
  ⟨True, False, trivial, fun h => h⟩

/-- Law 7 (common) and Law 8 (quagmire), conditional forms with the
laws themselves as premises: becoming implies continuing productive
action, and becoming implies the brain does not stop.  Premises are
the stated laws; nothing empirical follows. -/
theorem law7_law8_conditional
    {became continuesProductiveAction brainDoesNotStop : Prop}
    (h7 : became → continuesProductiveAction)
    (h8 : became → brainDoesNotStop)
    (h : became) :
    continuesProductiveAction ∧ brainDoesNotStop :=
  ⟨h7 h, h8 h⟩

/-- Law 9 (secrecy), conditional form: writing the specifics brings
harm back (premise as stated), so under a no-harm premise the
specifics are not written.  Pure contraposition. -/
theorem law9_contrapositive_conditional
    {writesSpecifics harmReturns : Prop}
    (h9 : writesSpecifics → harmReturns)
    (hnoharm : ¬ harmReturns) : ¬ writesSpecifics :=
  fun hw => hnoharm (h9 hw)

/-- Postulate 2 (value): a person's value does not depend on being a
wizard or not, nor on virginity or not.  Model: value present in all
four combinations of the two booleans. -/
theorem value_independent_in_model :
    ∀ wizard virgin : Bool, (fun _ _ => True) wizard virgin := by
  intro _ _
  trivial

end StealthWizard.Forms
