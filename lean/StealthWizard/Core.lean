/-
SPDX-License-Identifier: MIT

Stealth Wizard (quiet-wizard): the signs, the two laws used for external
indistinguishability, magic as an act, interfaces, the five solids, and
immunity.  These read parts of the principles (src/strict.md) as Lean
definitions.  They check implications inside the stated system, models,
and arithmetic.  They do not show that any law is true, that magic exists,
or anything about any person.  Written by Claude (Anthropic) at the
operator's request; Claude is not an author.
-/

namespace StealthWizard

/-- Sign of a face/interface.  This is a translation of the two signs in the
Stealth Wizard principles, not an empirical claim. -/
inductive Sign where
  | neg
  | pos
deriving DecidableEq, Repr

def Sign.mul : Sign → Sign → Sign
  | .pos, s => s
  | .neg, .pos => .neg
  | .neg, .neg => .pos

theorem sign_neg_mul_neg : Sign.mul .neg .neg = .pos := rfl
theorem sign_pos_mul (s : Sign) : Sign.mul .pos s = s := by cases s <;> rfl
theorem sign_mul_pos (s : Sign) : Sign.mul s .pos = s := by cases s <;> rfl
theorem sign_mul_neg_neg (s : Sign) : Sign.mul (Sign.mul s .neg) .neg = s := by
  cases s <;> rfl

/-- Abstract predicates for one person.  `wizard t` means that by time `t`
the person has performed a productive act using both signs. -/
structure PersonModel where
  virginUntil30 : Prop
  wizard : Nat → Prop
  observableResult : Prop
  resultExists : Prop

/-- Law 1, in the reading used by the formal principles: virginity until 30
is sufficient for eventually becoming a wizard.  It is a hypothesis here. -/
def Law1 (m : PersonModel) : Prop :=
  m.virginUntil30 → ∃ t, m.wizard t

/-- Law 6, reduced to the part used for external indistinguishability:
results are not observable from outside. -/
def Law6 (m : PersonModel) : Prop := ¬ m.observableResult

theorem result_not_observable {m : PersonModel} (h6 : Law6 m) :
    ¬ m.observableResult := h6

/-- A concrete countermodel showing that Law 1 does not make virginity a
necessary condition.  The person is not virgin-until-30 and is a wizard
from time 21 onward. -/
def nonVirginWizard : PersonModel where
  virginUntil30 := False
  wizard t := 21 ≤ t
  observableResult := False
  resultExists := True

theorem nonVirginWizard_law1 : Law1 nonVirginWizard := by
  intro h; exact absurd h (by simp [nonVirginWizard])

theorem nonVirginWizard_law6 : Law6 nonVirginWizard := by
  simp [Law6, nonVirginWizard]

theorem virginity_not_necessary :
    ∃ m : PersonModel, Law1 m ∧ Law6 m ∧ ¬ m.virginUntil30 ∧ m.wizard 21 :=
  ⟨nonVirginWizard, nonVirginWizard_law1, nonVirginWizard_law6,
    by simp [nonVirginWizard], by simp [nonVirginWizard]⟩

/-- A second model with the same observable result (`False`) but no wizard.
Together with `nonVirginWizard`, this formalizes external
indistinguishability at the level of the observable predicate. -/
def nonVirginNonWizard : PersonModel where
  virginUntil30 := False
  wizard _ := False
  observableResult := False
  resultExists := False

theorem same_observable_different_wizard :
    nonVirginWizard.observableResult = nonVirginNonWizard.observableResult ∧
    nonVirginWizard.wizard 100 ∧ ¬ nonVirginNonWizard.wizard 100 := by
  refine ⟨rfl, ?_, ?_⟩ <;> simp [nonVirginWizard, nonVirginNonWizard]

/-- Accumulation as a monotone count.  If the retained accumulation equals
the history count at every time, it cannot decrease. -/
theorem accumulation_monotone
    (history retained : Nat → Nat)
    (hret : ∀ t, retained t = history t)
    (hmono : ∀ s t, s ≤ t → history s ≤ history t)
    {s t : Nat} (hst : s ≤ t) :
    retained s ≤ retained t := by
  rw [hret s, hret t]; exact hmono s t hst

/-- Magic in the fourth-book sense, abstracted to its four conditions:
conversion, a result, return to relations, and external invisibility. -/
structure ActModel where
  usesNeg : Prop
  usesPos : Prop
  conversion : Prop
  hasResult : Prop
  returnsToRelations : Prop
  externallyVisible : Prop

def IsWizardAct (a : ActModel) : Prop :=
  a.usesNeg ∧ a.usesPos ∧ a.hasResult

def IsMagic (a : ActModel) : Prop :=
  a.conversion ∧ a.hasResult ∧ a.returnsToRelations ∧ ¬ a.externallyVisible

/-- Translation assumption: conversion uses both a negative and a later
positive orientation.  Under that explicit assumption, magic implies a
wizard act. -/
theorem magic_implies_wizard_act {a : ActModel}
    (hconv : a.conversion → a.usesNeg ∧ a.usesPos)
    (hmagic : IsMagic a) : IsWizardAct a := by
  obtain ⟨hneg, hpos⟩ := hconv hmagic.1
  exact ⟨hneg, hpos, hmagic.2.1⟩

/-- Under Law 6-style assumptions for every act, a productive conversion is
magic.  This is the formal core of theorem 19 in the principles. -/
theorem productive_conversion_is_magic {a : ActModel}
    (hlaw6 : a.hasResult → a.returnsToRelations ∧ ¬ a.externallyVisible)
    (hconv : a.conversion) (hres : a.hasResult) : IsMagic a := by
  obtain ⟨hret, hinvis⟩ := hlaw6 hres
  exact ⟨hconv, hres, hret, hinvis⟩

/-- Interface classification from the relation book. -/
inductive Interface where
  | harmony
  | bias
  | clash
deriving DecidableEq, Repr

def interfaceOf : Sign → Sign → Interface
  | .pos, .pos => .harmony
  | .neg, .neg => .clash
  | _, _ => .bias

theorem clash_sign_positive : Sign.mul .neg .neg = .pos := rfl
theorem interface_clash : interfaceOf .neg .neg = .clash := rfl
theorem interface_harmony : interfaceOf .pos .pos = .harmony := rfl

/-- Platonic-solid numerical data used in the principles.  These theorems
check the stated arithmetic; they do not prove the classification of
Platonic solids. -/
structure SolidData where
  vertices : Nat
  edges : Nat
  faces : Nat

def tetrahedron : SolidData := ⟨4, 6, 4⟩
def cube : SolidData := ⟨8, 12, 6⟩
def octahedron : SolidData := ⟨6, 12, 8⟩
def dodecahedron : SolidData := ⟨20, 30, 12⟩
def icosahedron : SolidData := ⟨12, 30, 20⟩

theorem euler_tetrahedron :
    tetrahedron.vertices + tetrahedron.faces = tetrahedron.edges + 2 := rfl
theorem euler_cube : cube.vertices + cube.faces = cube.edges + 2 := rfl
theorem euler_octahedron :
    octahedron.vertices + octahedron.faces = octahedron.edges + 2 := rfl
theorem euler_dodecahedron :
    dodecahedron.vertices + dodecahedron.faces = dodecahedron.edges + 2 := rfl
theorem euler_icosahedron :
    icosahedron.vertices + icosahedron.faces = icosahedron.edges + 2 := rfl

/-- Burnside arithmetic stated for sign assignments up to rotation
(theorem 13 of the principles).  The cycle counts of the rotations are
taken from the proof of theorem 13 as inputs; Lean checks only the sums
and the divisions, not the group actions. -/
theorem burnside_tetrahedron : (2^4 + 8 * 2^2 + 3 * 2^2) / 12 = 5 := by decide
theorem burnside_cube : (2^6 + 6 * 2^3 + 3 * 2^4 + 8 * 2^2 + 6 * 2^3) / 24 = 10 := by decide
theorem burnside_octahedron : (2^8 + 6 * 2^2 + 3 * 2^4 + 8 * 2^4 + 6 * 2^4) / 24 = 23 := by decide
theorem burnside_dodecahedron : (2^12 + 24 * 2^4 + 20 * 2^4 + 15 * 2^6) / 60 = 96 := by decide
theorem burnside_icosahedron : (2^20 + 24 * 2^4 + 20 * 2^8 + 15 * 2^10) / 60 = 17824 := by decide

/-- Falsifiability/immunity abstraction from the fifth book.  A theory is
immune, relative to a class of records, when every realizable record is
realized by some model of the theory. -/
def Immune {Record Model : Type} (realizable : Record → Prop)
    (theoryModel : Model → Prop) (realizes : Model → Record → Prop) : Prop :=
  ∀ r, realizable r → ∃ m, theoryModel m ∧ realizes m r

theorem immune_theories_realize_same_records
    {Record Model : Type} {realizable : Record → Prop}
    {realizes : Model → Record → Prop}
    {T₁ T₂ : Model → Prop}
    (h₁ : Immune realizable T₁ realizes)
    (h₂ : Immune realizable T₂ realizes)
    (r : Record) (hr : realizable r) :
    (∃ m, T₁ m ∧ realizes m r) ∧ (∃ m, T₂ m ∧ realizes m r) :=
  ⟨h₁ r hr, h₂ r hr⟩

/-- If two admitted theories assert contradictory propositions, the admitted
set is inconsistent.  This is the logical core of the fifth-book argument;
the normative admission rule itself is not proved by Lean. -/
theorem contradictory_admissions_inconsistent {P : Prop}
    (hP : P) (hNotP : ¬ P) : False := hNotP hP

end StealthWizard
