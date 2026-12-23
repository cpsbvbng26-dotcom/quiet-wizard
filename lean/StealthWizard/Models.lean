import StealthWizard.Core

/-
SPDX-License-Identifier: MIT

Stealth Wizard (quiet-wizard), Book II of the principles (src/strict.md):
the ten laws and D6 as a Lean structure, the model M0 (theorem 8,
consistency), the models M1 to M10 (theorem 9, independence), and M0prime
and M0minus (theorem 10).  M0 here also carries a second person with
lifespan 0, who does nothing; the principles' M0 has one person.
Written by Claude (Anthropic) at the operator's request; Claude is not an
author.
-/

namespace StealthWizard.Models

open StealthWizard

/-- A multi-sorted first-order-style model, following the reading of the ten
laws in Book II of the Stealth Wizard principles.  The sorts are people,
contexts, elements, faces, acts, and results.  Time is `Nat`.

Translation choices are exactly those stated on the principles page:
Law 1 is read as becoming a wizard while alive; Law 2 quantifies over every
element of every person; Law 5 is existential; Law 6 omits the instant of
return; Law 7 requires a productive act in every year from becoming a wizard
through the lifespan; Law 9 omits the recommendation not to write specifics;
Law 10 reads long life as lifespan at least `lambda`, with `lambda > 30`, and
difficulty as strictly increasing toil.  This formalizes implications inside
the stated system, not empirical truth. -/
structure Model where
  Person : Type
  Context : Type
  Element : Type
  Face : Type
  Act : Type
  Result : Type
  owner : Element → Person
  faceElement : Face → Element
  opposite : Face → Face
  opposite_involutive : ∀ u, opposite (opposite u) = u
  opposite_ne : ∀ u, opposite u ≠ u
  phi : Element → Nat → Context → Face
  phi_element : ∀ e t c, faceElement (phi e t c) = e
  sigma : Face → Nat → Context → Sign
  lifespan : Person → Nat
  virgin : Person → Nat → Prop
  kappa : Person → Nat
  lambda : Nat
  lambda_gt : 30 < lambda
  retained : Person → Nat → Element → Nat → Context → Prop
  accumulation : Person → Nat → Nat
  actOwner : Act → Person
  actExists : Act → Prop
  actTime : Act → Nat
  uses : Act → Element → Nat → Context → Prop
  use_owner : ∀ a e s c, uses a e s c → owner e = actOwner a
  use_time_le : ∀ a e s c, uses a e s c → s ≤ actTime a
  actResult : Act → Result → Prop
  rel : Person → Result → Prop
  obs : Result → Prop
  brain : Person → Nat → Prop
  writes : Person → Result → Prop
  harm : Person → Prop
  toil : Person → Nat → Nat

/-- Negative-orientation events in the history `H(x,t)`. -/
def History (m : Model) (x : m.Person) (t : Nat) (e : m.Element)
    (s : Nat) (c : m.Context) : Prop :=
  m.owner e = x ∧ s ≤ t ∧ m.sigma (m.phi e s c) s c = Sign.neg

/-- Definition 1: by time `t`, some existing act of `x` has a result and uses
both a negative and a positive orientation. -/
def Wizard (m : Model) (x : m.Person) (t : Nat) : Prop :=
  ∃ a, m.actExists a ∧ m.actOwner a = x ∧ m.actTime a ≤ t ∧
    (∃ r, m.actResult a r) ∧
    (∃ e s c, m.uses a e s c ∧ m.sigma (m.phi e s c) s c = Sign.neg) ∧
    (∃ e s c, m.uses a e s c ∧ m.sigma (m.phi e s c) s c = Sign.pos)

/-- Definition 8: a retained negative event whose opposite face is now
turned positive. -/
def Switch (m : Model) (x : m.Person) (t : Nat) : Prop :=
  ∃ e s c c', m.owner e = x ∧ m.retained x t e s c ∧ s < t ∧
    m.phi e t c' = m.opposite (m.phi e s c) ∧
    m.sigma (m.opposite (m.phi e s c)) t c' = Sign.pos

/-- Definition 6: every face is negative somewhere and positive somewhere. -/
def D6 (m : Model) : Prop :=
  ∀ x e, m.owner e = x → ∀ u, m.faceElement u = e →
    (∃ t c, m.sigma u t c = Sign.neg) ∧
    (∃ t c, m.sigma u t c = Sign.pos)

def Law1 (m : Model) : Prop :=
  ∀ x, m.lifespan x ≥ 30 → m.virgin x 30 →
    ∃ t, t ≤ m.lifespan x ∧ Wizard m x t

def Law2 (m : Model) : Prop :=
  ∀ x e, m.owner e = x →
    ∃ t c t' c', t ≤ m.lifespan x ∧ t' ≤ m.lifespan x ∧
      m.phi e t c ≠ m.phi e t' c'

def Law3 (m : Model) : Prop :=
  ∀ x t, t ≤ m.lifespan x → ∀ e s c,
    m.retained x t e s c ↔ History m x t e s c

def Law4 (m : Model) : Prop :=
  ∀ x t₀, t₀ ≤ m.lifespan x → m.accumulation x t₀ ≥ m.kappa x →
    (∀ t, t < t₀ → m.accumulation x t < m.kappa x) →
    ∃ t, t₀ ≤ t ∧ t ≤ m.lifespan x ∧ Switch m x t

def Law5 (m : Model) : Prop :=
  ∃ x t, t < 30 ∧ t ≤ m.lifespan x ∧ Switch m x t

def Law6 (m : Model) : Prop :=
  (∀ x a r, m.actExists a → m.actOwner a = x → m.actResult a r → m.rel x r) ∧
  ∀ x r, m.rel x r → ¬ m.obs r

def Law7 (m : Model) : Prop :=
  ∀ x t, Wizard m x t → ∀ s, t ≤ s → s ≤ m.lifespan x →
    ∃ a, m.actExists a ∧ m.actOwner a = x ∧ m.actTime a = s ∧
      ∃ r, m.actResult a r

def Law8 (m : Model) : Prop :=
  ∀ x t, Wizard m x t → ∀ s, t ≤ s → s ≤ m.lifespan x → m.brain x s

def Law9 (m : Model) : Prop :=
  ∀ y r, m.writes y r → m.harm y

def Law10 (m : Model) : Prop :=
  (∀ x, (∃ t, Wizard m x t) → m.lifespan x ≥ m.lambda) ∧
  ∀ x s, s < m.lifespan x → m.toil x s < m.toil x (s + 1)

/-- Law by number, for the independence statement. -/
def LawOfNat (m : Model) : Nat → Prop
  | 1 => Law1 m
  | 2 => Law2 m
  | 3 => Law3 m
  | 4 => Law4 m
  | 5 => Law5 m
  | 6 => Law6 m
  | 7 => Law7 m
  | 8 => Law8 m
  | 9 => Law9 m
  | 10 => Law10 m
  | _ => True

def ConsistentModel (m : Model) : Prop :=
  D6 m ∧ ∀ k, 1 ≤ k → k ≤ 10 → LawOfNat m k

def IndependenceModel (k : Nat) (m : Model) : Prop :=
  D6 m ∧ ¬ LawOfNat m k ∧
    ∀ j, 1 ≤ j → j ≤ 10 → j ≠ k → LawOfNat m j

/-- Face schedules used in the base model and its ten variants. -/
inductive PhiMode where
  | normal
  | stay
  | late
  | constant
  | alternating
deriving DecidableEq, Repr

/-- Parameters for a uniform two-person, two-element family.  In the base
model the second person is dormant (lifespan 0, no acts) and the second
element belongs to the first person, so the active part is the one-person
model M₀.  Variants activate the second person or element exactly where the
independence table requires an added person or element. -/
structure Params where
  mainPhi : PhiMode
  extraPhi : PhiMode
  negTime : Nat
  mainLife : Nat
  extraLife : Nat
  mainVirgin : Prop
  extraVirgin : Prop
  mainKappa : Nat
  extraKappa : Nat
  mainAccum : Nat
  extraAccum : Nat
  ownerExtra : Bool
  actMain : Nat → Prop
  actExtra : Nat → Prop
  retainedEmptyAfter50 : Prop
  obs21 : Prop
  brainException : Prop
  writesMode : Prop

/-- A face is `(element, face index, side)`.  The opposite flips the side,
so it is a fixed-point-free involution.  Indices 0, 1, 2 play the roles of
`f`, `g`, and a third face; `(e,0,true)` is `f*`. -/
abbrev CFace := Bool × Fin 3 × Bool

def phiOf (mode : PhiMode) (e : Bool) (t : Nat) : CFace :=
  match mode with
  | .normal =>
      if t < 20 then (e, 1, false)
      else if t = 20 then (e, 0, false)
      else (e, 0, true)
  | .stay =>
      if t < 20 then (e, 1, false) else (e, 0, false)
  | .late =>
      if t < 40 then (e, 1, false)
      else if t = 40 then (e, 0, false)
      else (e, 0, true)
  | .constant => (e, 1, false)
  | .alternating =>
      if t % 2 = 0 then (e, 0, false) else (e, 1, false)

theorem phiOf_fst (mode : PhiMode) (e : Bool) (t : Nat) :
    (phiOf mode e t).1 = e := by
  cases mode <;> simp only [phiOf] <;> split <;> try split
  all_goals rfl

def ownerOf (p : Params) (e : Bool) : Bool :=
  if e then p.ownerExtra else false

def actExistsOf (p : Params) (a : Bool × Nat) : Prop :=
  if a.1 then p.actExtra a.2 else p.actMain a.2

/-- The concrete model determined by parameters.  Accumulation is the count
of retained negative events in each instantiation: the parameter values are
chosen to match the history count of that variant. -/
def concrete (p : Params) : Model where
  Person := Bool
  Context := Unit
  Element := Bool
  Face := CFace
  Act := Bool × Nat
  Result := Bool × Nat
  owner := ownerOf p
  faceElement := fun u => u.1
  opposite := fun u => (u.1, u.2.1, !u.2.2)
  opposite_involutive := by
    intro u
    obtain ⟨e, i, b⟩ := u
    cases b <;> rfl
  opposite_ne := by
    intro u h
    have := congrArg (fun v : CFace => v.2.2) h
    cases u.2.2 <;> simp at this
  phi := fun e t _ => phiOf (if e then p.extraPhi else p.mainPhi) e t
  phi_element := by
    intro e t c
    exact phiOf_fst _ e t
  sigma := fun _ t _ => if t = p.negTime then Sign.neg else Sign.pos
  lifespan := fun x => if x then p.extraLife else p.mainLife
  virgin := fun x _ => if x then p.extraVirgin else p.mainVirgin
  kappa := fun x => if x then p.extraKappa else p.mainKappa
  lambda := 80
  lambda_gt := by decide
  retained := fun x t e s _ =>
    ownerOf p e = x ∧ s ≤ t ∧ s = p.negTime ∧
      ¬ (p.retainedEmptyAfter50 ∧ 50 < t)
  accumulation := fun x t =>
    if p.negTime ≤ t then (if x then p.extraAccum else p.mainAccum) else 0
  actOwner := fun a => a.1
  actExists := actExistsOf p
  actTime := fun a => a.2
  uses := fun a e s _ =>
    ownerOf p e = a.1 ∧ ((s = p.negTime ∧ p.negTime ≤ a.2) ∨ s = a.2)
  use_owner := by intro a e s c h; exact h.1
  use_time_le := by
    intro a e s c h
    rcases h.2 with ⟨rfl, hle⟩ | rfl
    · exact hle
    · exact Nat.le_refl _
  actResult := fun a r => r = a
  rel := fun x r => r.1 = x ∧ actExistsOf p r
  obs := fun r => p.obs21 ∧ r = (false, 21)
  brain := fun x t => ¬ (p.brainException ∧ x = false ∧ t = 50)
  writes := fun x r => p.writesMode ∧ x = false ∧ r = (false, 21)
  harm := fun _ => False
  toil := fun _ t => t

def defaultParams : Params where
  mainPhi := .normal
  extraPhi := .normal
  negTime := 20
  mainLife := 100
  extraLife := 0
  mainVirgin := True
  extraVirgin := False
  mainKappa := 1
  extraKappa := 1
  mainAccum := 2
  extraAccum := 0
  ownerExtra := false
  actMain := fun s => 21 ≤ s ∧ s ≤ 100
  actExtra := fun _ => False
  retainedEmptyAfter50 := False
  obs21 := False
  brainException := False
  writesMode := False

/-- M₀, with a dormant second sort inhabitant. -/
def M0 : Model := concrete defaultParams

def params1 : Params := { defaultParams with
  extraLife := 100
  extraVirgin := True
  extraKappa := 2
  mainAccum := 1
  extraAccum := 1
  ownerExtra := true
  extraPhi := .alternating }

def params2 : Params := { defaultParams with extraPhi := .constant }

def params3 : Params := { defaultParams with retainedEmptyAfter50 := True }

def params4 : Params := { defaultParams with
  mainPhi := .stay
  extraLife := 100
  extraVirgin := True
  mainAccum := 1
  extraAccum := 1
  ownerExtra := true
  actExtra := fun s => 21 ≤ s ∧ s ≤ 100 }

def params5 : Params := { defaultParams with
  mainPhi := .late
  extraPhi := .late
  negTime := 40
  actMain := fun s => 41 ≤ s ∧ s ≤ 100 }

def params6 : Params := { defaultParams with obs21 := True }

def params7 : Params := { defaultParams with actMain := fun s => s = 21 }

def params8 : Params := { defaultParams with brainException := True }

def params9 : Params := { defaultParams with writesMode := True }

def params10 : Params := { defaultParams with
  mainLife := 50
  actMain := fun s => 21 ≤ s ∧ s ≤ 50 }

def M1 : Model := concrete params1
def M2 : Model := concrete params2
def M3 : Model := concrete params3
def M4 : Model := concrete params4
def M5 : Model := concrete params5
def M6 : Model := concrete params6
def M7 : Model := concrete params7
def M8 : Model := concrete params8
def M9 : Model := concrete params9
def M10 : Model := concrete params10

section ConcreteLemmas

variable {p : Params}

theorem concrete_d6 : D6 (concrete p) := by
  intro x e _ u _
  constructor
  · exact ⟨p.negTime, (), by simp [concrete]⟩
  · exact ⟨p.negTime + 1, (), by simp [concrete]⟩

theorem concrete_history_iff {x : Bool} {t : Nat} {e : Bool} {s : Nat}
    {c : Unit} :
    History (concrete p) x t e s c ↔
      ownerOf p e = x ∧ s ≤ t ∧ s = p.negTime := by
  constructor
  · rintro ⟨h1, h2, h3⟩
    refine ⟨h1, h2, ?_⟩
    by_cases hs : s = p.negTime
    · exact hs
    · simp [concrete, hs] at h3
  · rintro ⟨h1, h2, rfl⟩
    exact ⟨h1, h2, by simp [concrete]⟩

theorem concrete_retained_iff {x : Bool} {t : Nat} {e : Bool} {s : Nat}
    {c : Unit} :
    (concrete p).retained x t e s c ↔
      ownerOf p e = x ∧ s ≤ t ∧ s = p.negTime ∧
        ¬ (p.retainedEmptyAfter50 ∧ 50 < t) := Iff.rfl

/-- Wizardhood in the concrete family, reduced to an existing act after the
negative time by a person who owns an element. -/
theorem concrete_wizard_iff {x : Bool} {t : Nat} :
    Wizard (concrete p) x t ↔
      ∃ s, s ≤ t ∧ actExistsOf p (x, s) ∧ p.negTime < s ∧
        ∃ e, ownerOf p e = x := by
  constructor
  · rintro ⟨a, hex, howner, htime, _hres, ⟨e, s, c, huse, hneg⟩,
      ⟨e', s', c', huse', hpos⟩⟩
    obtain ⟨ax, atime⟩ := a
    subst howner
    have hs : s = p.negTime := by
      by_cases h : s = p.negTime
      · exact h
      · simp [concrete, h] at hneg
    have hs' : s' ≠ p.negTime := by
      intro h
      simp [concrete, h] at hpos
    have hne : atime ≠ p.negTime := by
      intro h
      rcases huse'.2 with ⟨h1, _⟩ | h1
      · exact hs' h1
      · exact hs' (by rw [h1, h])
    have hle : p.negTime ≤ atime := by
      rcases huse.2 with ⟨_, h⟩ | h
      · exact h
      · omega
    exact ⟨atime, htime, hex, by omega, e, huse.1⟩
  · rintro ⟨s, hst, hex, hneg, e, he⟩
    refine ⟨(x, s), hex, rfl, hst, ⟨(x, s), rfl⟩, ?_, ?_⟩
    · exact ⟨e, p.negTime, (), ⟨he, Or.inl ⟨rfl, by omega⟩⟩, by simp [concrete]⟩
    · refine ⟨e, s, (), ⟨he, Or.inr rfl⟩, ?_⟩
      simp [concrete, show s ≠ p.negTime by omega]

theorem concrete_wizard_main {s t : Nat} (hst : s ≤ t)
    (hex : p.actMain s) (hneg : p.negTime < s) :
    Wizard (concrete p) false t := by
  rw [concrete_wizard_iff]
  exact ⟨s, hst, hex, hneg, false, rfl⟩

theorem concrete_wizard_extra {s t : Nat} (hst : s ≤ t)
    (hex : p.actExtra s) (hneg : p.negTime < s)
    (howner : p.ownerExtra = true) :
    Wizard (concrete p) true t := by
  rw [concrete_wizard_iff]
  exact ⟨s, hst, hex, hneg, true, howner⟩

theorem phiOf_varies {mode : PhiMode} (h : mode ≠ .constant) (e : Bool) :
    ∃ t t', phiOf mode e t ≠ phiOf mode e t' := by
  cases mode with
  | normal => exact ⟨19, 20, by simp [phiOf]⟩
  | stay => exact ⟨19, 20, by simp [phiOf]⟩
  | late => exact ⟨39, 40, by simp [phiOf]⟩
  | constant => exact absurd rfl h
  | alternating => exact ⟨20, 21, by simp [phiOf]⟩

theorem concrete_law2 (hm : p.mainPhi ≠ .constant)
    (he : p.extraPhi ≠ .constant)
    (hlifeMain : 41 ≤ p.mainLife)
    (hlifeExtra : p.ownerExtra = true → 41 ≤ p.extraLife) :
    Law2 (concrete p) := by
  intro x e howner
  cases x <;> cases e
  · -- main person, main element
    have hlife : 41 ≤ (concrete p).lifespan false := hlifeMain
    cases h : p.mainPhi with
    | normal => exact ⟨19, (), 20, (), by omega, by omega, by simp [concrete, phiOf, h]⟩
    | stay => exact ⟨19, (), 20, (), by omega, by omega, by simp [concrete, phiOf, h]⟩
    | late => exact ⟨39, (), 40, (), by omega, by omega, by simp [concrete, phiOf, h]⟩
    | constant => exact absurd h hm
    | alternating => exact ⟨20, (), 21, (), by omega, by omega, by simp [concrete, phiOf, h]⟩
  · -- main person, extra element
    have hlife : 41 ≤ (concrete p).lifespan false := hlifeMain
    cases h : p.extraPhi with
    | normal => exact ⟨19, (), 20, (), by omega, by omega, by simp [concrete, phiOf, h]⟩
    | stay => exact ⟨19, (), 20, (), by omega, by omega, by simp [concrete, phiOf, h]⟩
    | late => exact ⟨39, (), 40, (), by omega, by omega, by simp [concrete, phiOf, h]⟩
    | constant => exact absurd h he
    | alternating => exact ⟨20, (), 21, (), by omega, by omega, by simp [concrete, phiOf, h]⟩
  · -- extra person, main element: impossible, main element is owned by main
    simp [concrete, ownerOf] at howner
  · -- extra person, extra element
    have hown : p.ownerExtra = true := howner
    have hlife : 41 ≤ (concrete p).lifespan true := hlifeExtra hown
    cases h : p.extraPhi with
    | normal => exact ⟨19, (), 20, (), by omega, by omega, by simp [concrete, phiOf, h]⟩
    | stay => exact ⟨19, (), 20, (), by omega, by omega, by simp [concrete, phiOf, h]⟩
    | late => exact ⟨39, (), 40, (), by omega, by omega, by simp [concrete, phiOf, h]⟩
    | constant => exact absurd h he
    | alternating => exact ⟨20, (), 21, (), by omega, by omega, by simp [concrete, phiOf, h]⟩

theorem concrete_switch_main_21 (hmode : p.mainPhi = .normal)
    (hneg : p.negTime = 20) :
    Switch (concrete p) false 21 := by
  refine ⟨false, 20, (), (), rfl, ?_, by decide, ?_, ?_⟩
  · refine ⟨rfl, by decide, hneg.symm, ?_⟩
    rintro ⟨_, h⟩; omega
  · simp [concrete, phiOf, hmode]
  · simp [concrete, phiOf, hmode, hneg]

theorem concrete_switch_extra_21 (hmode : p.extraPhi = .normal)
    (hneg : p.negTime = 20) (howner : p.ownerExtra = true) :
    Switch (concrete p) true 21 := by
  refine ⟨true, 20, (), (), howner, ?_, by decide, ?_, ?_⟩
  · refine ⟨howner, by decide, hneg.symm, ?_⟩
    rintro ⟨_, h⟩; omega
  · simp [concrete, phiOf, hmode]
  · simp [concrete, phiOf, hmode, hneg]

theorem concrete_switch_main_41 (hmode : p.mainPhi = .late)
    (hneg : p.negTime = 40) :
    Switch (concrete p) false 41 := by
  refine ⟨false, 40, (), (), rfl, ?_, by decide, ?_, ?_⟩
  · refine ⟨rfl, by decide, hneg.symm, ?_⟩
    rintro ⟨_, h⟩; omega
  · simp [concrete, phiOf, hmode]
  · simp [concrete, phiOf, hmode, hneg]

theorem concrete_no_switch_main_stay (hmode : p.mainPhi = .stay)
    (hneg : p.negTime = 20) (howner : p.ownerExtra = true)
    (t : Nat) : ¬ Switch (concrete p) false t := by
  rintro ⟨e, s, c, c', hown, hret, hst, hphi, _⟩
  have he : e = false := by
    cases e with
    | false => rfl
    | true => simp [concrete, ownerOf, howner] at hown
  subst he
  have hs : s = 20 := by
    have := hret.2.2.1
    omega
  subst hs
  have hside := congrArg (fun u : CFace => u.2.2) hphi
  simp [concrete, phiOf, hmode] at hside
  split at hside <;> simp at hside

theorem concrete_no_switch_before_30_late (hneg : p.negTime = 40)
    (x : Bool) {t : Nat} (ht : t < 30) :
    ¬ Switch (concrete p) x t := by
  rintro ⟨e, s, c, c', _hown, hret, hst, _hphi, _hsigma⟩
  have hs : s = 40 := by
    have := hret.2.2.1
    omega
  omega

theorem concrete_law1 (hmain : ∃ s, s ≤ p.mainLife ∧ p.actMain s ∧ p.negTime < s)
    (hextra : p.extraLife ≥ 30 → p.extraVirgin →
      ∃ s, s ≤ p.extraLife ∧ p.actExtra s ∧ p.negTime < s ∧
        p.ownerExtra = true) :
    Law1 (concrete p) := by
  intro x hlife hvirgin
  cases x with
  | false =>
      obtain ⟨s, hs, hex, hneg⟩ := hmain
      exact ⟨s, hs, concrete_wizard_main (Nat.le_refl s) hex hneg⟩
  | true =>
      obtain ⟨s, hs, hex, hneg, howner⟩ := hextra hlife hvirgin
      exact ⟨s, hs, concrete_wizard_extra (Nat.le_refl s) hex hneg howner⟩

theorem concrete_law3 (h : ¬ p.retainedEmptyAfter50) :
    Law3 (concrete p) := by
  intro x t _ e s c
  rw [concrete_history_iff]
  constructor
  · rintro ⟨h1, h2, h3, _⟩
    exact ⟨h1, h2, h3⟩
  · rintro ⟨h1, h2, h3⟩
    exact ⟨h1, h2, h3, fun hh => h hh.1⟩

theorem concrete_not_law3 (h : p.retainedEmptyAfter50)
    (hneg : p.negTime = 20) (hlife : 51 ≤ p.mainLife) :
    ¬ Law3 (concrete p) := by
  intro h3
  have hhist : History (concrete p) false 51 false 20 () := by
    rw [concrete_history_iff]
    exact ⟨rfl, by decide, hneg.symm⟩
  have hret := (h3 false 51 hlife false 20 ()).2 hhist
  exact hret.2.2.2 ⟨h, by decide⟩

theorem concrete_law4
    (hmainKappa : 0 < p.mainKappa) (hextraKappa : 0 < p.extraKappa)
    (hmainAccum : p.mainKappa ≤ p.mainAccum)
    (hmainSwitch : ∃ w, p.negTime ≤ w ∧ w ≤ p.mainLife ∧
      Switch (concrete p) false w)
    (hextra : p.extraAccum < p.extraKappa ∨
      ∃ w, p.negTime ≤ w ∧ w ≤ p.extraLife ∧ Switch (concrete p) true w) :
    Law4 (concrete p) := by
  intro x t₀ ht₀ hacc hfirst
  have ht0 : t₀ = p.negTime := by
    cases x with
    | false =>
        by_cases hlt : t₀ < p.negTime
        · have hnot : ¬ p.negTime ≤ t₀ := by omega
          simp [concrete, hnot] at hacc
          omega
        · by_cases hgt : p.negTime < t₀
          · have := hfirst p.negTime hgt
            have hle : p.negTime ≤ t₀ := by omega
            simp only [concrete, Nat.le_refl, hle, if_true, Bool.false_eq_true, if_false] at this hacc
            omega
          · omega
    | true =>
        by_cases hlt : t₀ < p.negTime
        · have hnot : ¬ p.negTime ≤ t₀ := by omega
          simp [concrete, hnot] at hacc
          omega
        · by_cases hgt : p.negTime < t₀
          · have := hfirst p.negTime hgt
            have hle : p.negTime ≤ t₀ := by omega
            simp only [concrete, Nat.le_refl, hle, if_true, Bool.false_eq_true, if_false] at this hacc
            omega
          · omega
  subst ht0
  cases x with
  | false =>
      obtain ⟨w, hw1, hw2, hw3⟩ := hmainSwitch
      exact ⟨w, hw1, hw2, hw3⟩
  | true =>
      rcases hextra with hsmall | ⟨w, hw1, hw2, hw3⟩
      · simp only [concrete, Nat.le_refl, if_true] at hacc
        omega
      · exact ⟨w, hw1, hw2, hw3⟩

theorem concrete_law5_of_switch21 (h : Switch (concrete p) false 21)
    (hlife : 21 ≤ p.mainLife) : Law5 (concrete p) :=
  ⟨false, 21, by decide, hlife, h⟩

theorem concrete_law5_of_switch_extra21 (h : Switch (concrete p) true 21)
    (hlife : 21 ≤ p.extraLife) : Law5 (concrete p) :=
  ⟨true, 21, by decide, hlife, h⟩

theorem concrete_law6 (h : ¬ p.obs21) : Law6 (concrete p) := by
  constructor
  · intro x a r hex howner hres
    subst hres
    exact ⟨howner, hex⟩
  · intro x r _ hobs
    exact h hobs.1

theorem concrete_law7
    (hmainFirst : ∀ s, p.actMain s → 21 ≤ s)
    (hmainInterval : ∀ s, 21 ≤ s → s ≤ p.mainLife → p.actMain s)
    (hextra : (∀ s, ¬ p.actExtra s) ∨
      ((∀ s, p.actExtra s → 21 ≤ s) ∧
        ∀ s, 21 ≤ s → s ≤ p.extraLife → p.actExtra s)) :
    Law7 (concrete p) := by
  intro x t hwiz s hts hslife
  rw [concrete_wizard_iff] at hwiz
  obtain ⟨s₀, hs₀t, hex₀, _hneg, _e, _he⟩ := hwiz
  cases x with
  | false =>
      have hfirst : 21 ≤ s₀ := hmainFirst s₀ hex₀
      exact ⟨(false, s), hmainInterval s (by omega) hslife, rfl, rfl,
        (false, s), rfl⟩
  | true =>
      rcases hextra with hnone | ⟨hfirstFn, hinterval⟩
      · exact absurd hex₀ (hnone s₀)
      · have hfirst : 21 ≤ s₀ := hfirstFn s₀ hex₀
        exact ⟨(true, s), hinterval s (by omega) hslife, rfl, rfl,
          (true, s), rfl⟩

theorem concrete_law7_late
    (hmainFirst : ∀ s, p.actMain s → 41 ≤ s)
    (hmainInterval : ∀ s, 41 ≤ s → s ≤ p.mainLife → p.actMain s)
    (hextraNone : ∀ s, ¬ p.actExtra s) :
    Law7 (concrete p) := by
  intro x t hwiz s hts hslife
  rw [concrete_wizard_iff] at hwiz
  obtain ⟨s₀, hs₀t, hex₀, _hneg, _e, _he⟩ := hwiz
  cases x with
  | false =>
      have hfirst : 41 ≤ s₀ := hmainFirst s₀ hex₀
      exact ⟨(false, s), hmainInterval s (by omega) hslife, rfl, rfl,
        (false, s), rfl⟩
  | true => exact absurd hex₀ (hextraNone s₀)

theorem concrete_law8 (h : ¬ p.brainException) : Law8 (concrete p) := by
  intro x t _ s _ _
  intro hh
  exact h hh.1

theorem concrete_law9 (h : ¬ p.writesMode) : Law9 (concrete p) := by
  intro y r hw
  exact absurd hw.1 h

theorem concrete_law10
    (hmain : 80 ≤ p.mainLife)
    (hextra : (∀ s, ¬ p.actExtra s) ∨ 80 ≤ p.extraLife) :
    Law10 (concrete p) := by
  constructor
  · intro x hwiz
    cases x with
    | false => exact hmain
    | true =>
        rcases hextra with hnone | hlife
        · obtain ⟨t, ht⟩ := hwiz
          rw [concrete_wizard_iff] at ht
          obtain ⟨s, _hst, hex, _hneg, _e, _he⟩ := ht
          exact absurd hex (hnone s)
        · exact hlife
  · intro x s _
    simp [concrete]


theorem consistent_of_laws {m : Model} (hd6 : D6 m)
    (h1 : Law1 m) (h2 : Law2 m) (h3 : Law3 m) (h4 : Law4 m)
    (h5 : Law5 m) (h6 : Law6 m) (h7 : Law7 m) (h8 : Law8 m)
    (h9 : Law9 m) (h10 : Law10 m) : ConsistentModel m := by
  refine ⟨hd6, ?_⟩
  intro k hk1 hk2
  cases k with
  | zero => omega
  | succ k =>
    cases k with
    | zero => exact h1
    | succ k =>
      cases k with
      | zero => exact h2
      | succ k =>
        cases k with
        | zero => exact h3
        | succ k =>
          cases k with
          | zero => exact h4
          | succ k =>
            cases k with
            | zero => exact h5
            | succ k =>
              cases k with
              | zero => exact h6
              | succ k =>
                cases k with
                | zero => exact h7
                | succ k =>
                  cases k with
                  | zero => exact h8
                  | succ k =>
                    cases k with
                    | zero => exact h9
                    | succ k =>
                      cases k with
                      | zero => exact h10
                      | succ k =>
                        omega

theorem independence_of_laws {m : Model} {k : Nat} (hd6 : D6 m)
    (hnot : ¬ LawOfNat m k)
    (h1 : k ≠ 1 → Law1 m) (h2 : k ≠ 2 → Law2 m)
    (h3 : k ≠ 3 → Law3 m) (h4 : k ≠ 4 → Law4 m)
    (h5 : k ≠ 5 → Law5 m) (h6 : k ≠ 6 → Law6 m)
    (h7 : k ≠ 7 → Law7 m) (h8 : k ≠ 8 → Law8 m)
    (h9 : k ≠ 9 → Law9 m) (h10 : k ≠ 10 → Law10 m) :
    IndependenceModel k m := by
  refine ⟨hd6, hnot, ?_⟩
  intro j hj1 hj2 hjk
  cases j with
  | zero => omega
  | succ j =>
    cases j with
    | zero => exact h1 (fun h => hjk h.symm)
    | succ j =>
      cases j with
      | zero => exact h2 (fun h => hjk h.symm)
      | succ j =>
        cases j with
        | zero => exact h3 (fun h => hjk h.symm)
        | succ j =>
          cases j with
          | zero => exact h4 (fun h => hjk h.symm)
          | succ j =>
            cases j with
            | zero => exact h5 (fun h => hjk h.symm)
            | succ j =>
              cases j with
              | zero => exact h6 (fun h => hjk h.symm)
              | succ j =>
                cases j with
                | zero => exact h7 (fun h => hjk h.symm)
                | succ j =>
                  cases j with
                  | zero => exact h8 (fun h => hjk h.symm)
                  | succ j =>
                    cases j with
                    | zero => exact h9 (fun h => hjk h.symm)
                    | succ j =>
                      cases j with
                      | zero => exact h10 (fun h => hjk h.symm)
                      | succ j =>
                        omega

/-- Theorem 8 (consistency), in the concrete family. -/
theorem M0_consistent : ConsistentModel M0 :=
  consistent_of_laws concrete_d6
    (concrete_law1 ⟨21, by simp [defaultParams, defaultParams], by simp [defaultParams, defaultParams], by simp [defaultParams, defaultParams]⟩ (fun hlife _ => by simp [defaultParams, defaultParams] at hlife))
    (concrete_law2 (by simp [defaultParams, defaultParams]) (by simp [defaultParams, defaultParams]) (by simp [defaultParams, defaultParams]) (fun h => by simp [defaultParams, defaultParams] at h ⊢))
    (concrete_law3 (by simp [defaultParams, defaultParams]))
    (concrete_law4 (by simp [defaultParams, defaultParams]) (by simp [defaultParams, defaultParams]) (by simp [defaultParams, defaultParams]) ⟨21, by simp [defaultParams, defaultParams], by simp [defaultParams, defaultParams], concrete_switch_main_21 (by simp [defaultParams, defaultParams]) (by simp [defaultParams, defaultParams])⟩ (Or.inl (by simp [defaultParams, defaultParams])))
    (concrete_law5_of_switch21 (concrete_switch_main_21 (by simp [defaultParams, defaultParams]) (by simp [defaultParams, defaultParams])) (by simp [defaultParams, defaultParams]))
    (concrete_law6 (by simp [defaultParams, defaultParams]))
    (concrete_law7 (fun s hs => by simp [defaultParams, defaultParams] at hs ⊢; omega) (fun s hs1 hs2 => by simp [defaultParams, defaultParams] at hs2 ⊢; omega) (Or.inl (fun s hs => by simp [defaultParams, defaultParams] at hs)))
    (concrete_law8 (by simp [defaultParams, defaultParams]))
    (concrete_law9 (by simp [defaultParams, defaultParams]))
    (concrete_law10 (by simp [defaultParams, defaultParams]) (Or.inl (fun s hs => by simp [defaultParams, defaultParams] at hs)))

/-- Independence model M1: Law 1 fails, D6 and the other nine laws hold. -/
theorem M1_independence : IndependenceModel 1 M1 :=
  independence_of_laws concrete_d6 (by
    intro h
    obtain ⟨t, _ht, hwiz⟩ := h true (by simp [M1, params1, defaultParams, concrete]) (by simp [M1, params1, defaultParams, concrete])
    have hwiz' : Wizard (concrete params1) true t := hwiz
    rw [concrete_wizard_iff] at hwiz'
    obtain ⟨s, _hst, hex, _hneg, _e, _he⟩ := hwiz'
    simp [params1, defaultParams, actExistsOf] at hex)
    (fun h => absurd rfl h)
    (fun _ => concrete_law2 (by simp [params1, defaultParams]) (by simp [params1, defaultParams]) (by simp [params1, defaultParams]) (fun h => by simp [params1, defaultParams] at h ⊢))
    (fun _ => concrete_law3 (by simp [params1, defaultParams]))
    (fun _ => concrete_law4 (by simp [params1, defaultParams]) (by simp [params1, defaultParams]) (by simp [params1, defaultParams]) ⟨21, by simp [params1, defaultParams], by simp [params1, defaultParams], concrete_switch_main_21 (by simp [params1, defaultParams]) (by simp [params1, defaultParams])⟩ (Or.inl (by simp [params1, defaultParams])))
    (fun _ => concrete_law5_of_switch21 (concrete_switch_main_21 (by simp [params1, defaultParams]) (by simp [params1, defaultParams])) (by simp [params1, defaultParams]))
    (fun _ => concrete_law6 (by simp [params1, defaultParams]))
    (fun _ => concrete_law7 (fun s hs => by simp [params1, defaultParams] at hs ⊢; omega) (fun s hs1 hs2 => by simp [params1, defaultParams] at hs2 ⊢; omega) (Or.inl (fun s hs => by simp [params1, defaultParams] at hs)))
    (fun _ => concrete_law8 (by simp [params1, defaultParams]))
    (fun _ => concrete_law9 (by simp [params1, defaultParams]))
    (fun _ => concrete_law10 (by simp [params1, defaultParams]) (Or.inl (fun s hs => by simp [params1, defaultParams] at hs)))

/-- Independence model M2: Law 2 fails, D6 and the other nine laws hold. -/
theorem M2_independence : IndependenceModel 2 M2 :=
  independence_of_laws concrete_d6 (by
    intro h
    obtain ⟨t, c, t', c', _ht, _ht', hne⟩ := h false true rfl
    apply hne
    simp [M2, params2, defaultParams, concrete, phiOf])
    (fun _ => concrete_law1 ⟨21, by simp [params2, defaultParams], by simp [params2, defaultParams], by simp [params2, defaultParams]⟩ (fun hlife _ => by simp [params2, defaultParams] at hlife))
    (fun h => absurd rfl h)
    (fun _ => concrete_law3 (by simp [params2, defaultParams]))
    (fun _ => concrete_law4 (by simp [params2, defaultParams]) (by simp [params2, defaultParams]) (by simp [params2, defaultParams]) ⟨21, by simp [params2, defaultParams], by simp [params2, defaultParams], concrete_switch_main_21 (by simp [params2, defaultParams]) (by simp [params2, defaultParams])⟩ (Or.inl (by simp [params2, defaultParams])))
    (fun _ => concrete_law5_of_switch21 (concrete_switch_main_21 (by simp [params2, defaultParams]) (by simp [params2, defaultParams])) (by simp [params2, defaultParams]))
    (fun _ => concrete_law6 (by simp [params2, defaultParams]))
    (fun _ => concrete_law7 (fun s hs => by simp [params2, defaultParams] at hs ⊢; omega) (fun s hs1 hs2 => by simp [params2, defaultParams] at hs2 ⊢; omega) (Or.inl (fun s hs => by simp [params2, defaultParams] at hs)))
    (fun _ => concrete_law8 (by simp [params2, defaultParams]))
    (fun _ => concrete_law9 (by simp [params2, defaultParams]))
    (fun _ => concrete_law10 (by simp [params2, defaultParams]) (Or.inl (fun s hs => by simp [params2, defaultParams] at hs)))

/-- Independence model M3: Law 3 fails, D6 and the other nine laws hold. -/
theorem M3_independence : IndependenceModel 3 M3 :=
  independence_of_laws concrete_d6 (concrete_not_law3 (by simp [params3, defaultParams]) (by simp [params3, defaultParams]) (by simp [params3, defaultParams]))
    (fun _ => concrete_law1 ⟨21, by simp [params3, defaultParams], by simp [params3, defaultParams], by simp [params3, defaultParams]⟩ (fun hlife _ => by simp [params3, defaultParams] at hlife))
    (fun _ => concrete_law2 (by simp [params3, defaultParams]) (by simp [params3, defaultParams]) (by simp [params3, defaultParams]) (fun h => by simp [params3, defaultParams] at h ⊢))
    (fun h => absurd rfl h)
    (fun _ => concrete_law4 (by simp [params3, defaultParams]) (by simp [params3, defaultParams]) (by simp [params3, defaultParams]) ⟨21, by simp [params3, defaultParams], by simp [params3, defaultParams], concrete_switch_main_21 (by simp [params3, defaultParams]) (by simp [params3, defaultParams])⟩ (Or.inl (by simp [params3, defaultParams])))
    (fun _ => concrete_law5_of_switch21 (concrete_switch_main_21 (by simp [params3, defaultParams]) (by simp [params3, defaultParams])) (by simp [params3, defaultParams]))
    (fun _ => concrete_law6 (by simp [params3, defaultParams]))
    (fun _ => concrete_law7 (fun s hs => by simp [params3, defaultParams] at hs ⊢; omega) (fun s hs1 hs2 => by simp [params3, defaultParams] at hs2 ⊢; omega) (Or.inl (fun s hs => by simp [params3, defaultParams] at hs)))
    (fun _ => concrete_law8 (by simp [params3, defaultParams]))
    (fun _ => concrete_law9 (by simp [params3, defaultParams]))
    (fun _ => concrete_law10 (by simp [params3, defaultParams]) (Or.inl (fun s hs => by simp [params3, defaultParams] at hs)))

/-- Independence model M4: Law 4 fails, D6 and the other nine laws hold. -/
theorem M4_independence : IndependenceModel 4 M4 :=
  independence_of_laws concrete_d6 (by
    intro h
    obtain ⟨t, _ht1, _ht2, hswitch⟩ :=
      h false 20 (by decide) (by decide) (fun s hs => by
        simp [M4, params4, defaultParams, concrete]
        omega)
    exact concrete_no_switch_main_stay (by simp [params4, defaultParams])
      (by simp [params4, defaultParams]) (by simp [params4, defaultParams]) t hswitch)
    (fun _ => concrete_law1 ⟨21, by simp [params4, defaultParams], by simp [params4, defaultParams], by simp [params4, defaultParams]⟩ (fun _ _ => ⟨21, by simp [params4, defaultParams], by simp [params4, defaultParams], by simp [params4, defaultParams], by simp [params4, defaultParams]⟩))
    (fun _ => concrete_law2 (by simp [params4, defaultParams]) (by simp [params4, defaultParams]) (by simp [params4, defaultParams]) (fun h => by simp [params4, defaultParams] at h ⊢))
    (fun _ => concrete_law3 (by simp [params4, defaultParams]))
    (fun h => absurd rfl h)
    (fun _ => concrete_law5_of_switch_extra21 (concrete_switch_extra_21 (by simp [params4, defaultParams]) (by simp [params4, defaultParams]) (by simp [params4, defaultParams])) (by simp [params4, defaultParams]))
    (fun _ => concrete_law6 (by simp [params4, defaultParams]))
    (fun _ => concrete_law7 (fun s hs => by simp [params4, defaultParams] at hs ⊢; omega) (fun s hs1 hs2 => by simp [params4, defaultParams] at hs2 ⊢; omega) (Or.inr ⟨fun s hs => by simp [params4, defaultParams] at hs ⊢; omega, fun s hs1 hs2 => by simp [params4, defaultParams] at hs2 ⊢; omega⟩))
    (fun _ => concrete_law8 (by simp [params4, defaultParams]))
    (fun _ => concrete_law9 (by simp [params4, defaultParams]))
    (fun _ => concrete_law10 (by simp [params4, defaultParams]) (Or.inr (by simp [params4, defaultParams])))

/-- Independence model M5: Law 5 fails, D6 and the other nine laws hold. -/
theorem M5_independence : IndependenceModel 5 M5 :=
  independence_of_laws concrete_d6 (by
    rintro ⟨x, t, ht, _hlife, hswitch⟩
    exact concrete_no_switch_before_30_late (by simp [params5, defaultParams]) x ht hswitch)
    (fun _ => concrete_law1 ⟨41, by simp [params5, defaultParams], by simp [params5, defaultParams], by simp [params5, defaultParams]⟩ (fun hlife _ => by simp [params5, defaultParams] at hlife))
    (fun _ => concrete_law2 (by simp [params5, defaultParams]) (by simp [params5, defaultParams]) (by simp [params5, defaultParams]) (fun h => by simp [params5, defaultParams] at h ⊢))
    (fun _ => concrete_law3 (by simp [params5, defaultParams]))
    (fun _ => concrete_law4 (by simp [params5, defaultParams]) (by simp [params5, defaultParams]) (by simp [params5, defaultParams]) ⟨41, by simp [params5, defaultParams], by simp [params5, defaultParams], concrete_switch_main_41 (by simp [params5, defaultParams]) (by simp [params5, defaultParams])⟩ (Or.inl (by simp [params5, defaultParams])))
    (fun h => absurd rfl h)
    (fun _ => concrete_law6 (by simp [params5, defaultParams]))
    (fun _ => concrete_law7_late (fun s hs => by simp [params5, defaultParams] at hs ⊢; omega) (fun s hs1 hs2 => by simp [params5, defaultParams] at hs2 ⊢; omega) (fun s hs => by simp [params5, defaultParams] at hs))
    (fun _ => concrete_law8 (by simp [params5, defaultParams]))
    (fun _ => concrete_law9 (by simp [params5, defaultParams]))
    (fun _ => concrete_law10 (by simp [params5, defaultParams]) (Or.inl (fun s hs => by simp [params5, defaultParams] at hs)))

/-- Independence model M6: Law 6 fails, D6 and the other nine laws hold. -/
theorem M6_independence : IndependenceModel 6 M6 :=
  independence_of_laws concrete_d6 (by
    intro h
    exact h.2 false (false, 21) ⟨rfl, by simp [params6, defaultParams, actExistsOf]⟩ ⟨by simp [params6, defaultParams], rfl⟩)
    (fun _ => concrete_law1 ⟨21, by simp [params6, defaultParams], by simp [params6, defaultParams], by simp [params6, defaultParams]⟩ (fun hlife _ => by simp [params6, defaultParams] at hlife))
    (fun _ => concrete_law2 (by simp [params6, defaultParams]) (by simp [params6, defaultParams]) (by simp [params6, defaultParams]) (fun h => by simp [params6, defaultParams] at h ⊢))
    (fun _ => concrete_law3 (by simp [params6, defaultParams]))
    (fun _ => concrete_law4 (by simp [params6, defaultParams]) (by simp [params6, defaultParams]) (by simp [params6, defaultParams]) ⟨21, by simp [params6, defaultParams], by simp [params6, defaultParams], concrete_switch_main_21 (by simp [params6, defaultParams]) (by simp [params6, defaultParams])⟩ (Or.inl (by simp [params6, defaultParams])))
    (fun _ => concrete_law5_of_switch21 (concrete_switch_main_21 (by simp [params6, defaultParams]) (by simp [params6, defaultParams])) (by simp [params6, defaultParams]))
    (fun h => absurd rfl h)
    (fun _ => concrete_law7 (fun s hs => by simp [params6, defaultParams] at hs ⊢; omega) (fun s hs1 hs2 => by simp [params6, defaultParams] at hs2 ⊢; omega) (Or.inl (fun s hs => by simp [params6, defaultParams] at hs)))
    (fun _ => concrete_law8 (by simp [params6, defaultParams]))
    (fun _ => concrete_law9 (by simp [params6, defaultParams]))
    (fun _ => concrete_law10 (by simp [params6, defaultParams]) (Or.inl (fun s hs => by simp [params6, defaultParams] at hs)))

/-- Independence model M7: Law 7 fails, D6 and the other nine laws hold. -/
theorem M7_independence : IndependenceModel 7 M7 :=
  independence_of_laws concrete_d6 (by
    intro h
    have hwiz : Wizard M7 false 21 :=
      concrete_wizard_main (Nat.le_refl 21) (by simp [params7, params8, params10, defaultParams]) (by simp [params7, params8, params10, defaultParams])
    obtain ⟨a, hex, howner, htime, _hres⟩ := h false 21 hwiz 22 (by decide) (by decide)
    obtain ⟨ax, atime⟩ := a
    subst howner
    subst htime
    simp [M7, params7, defaultParams, concrete, actExistsOf] at hex)
    (fun _ => concrete_law1 ⟨21, by simp [params7, defaultParams], by simp [params7, defaultParams], by simp [params7, defaultParams]⟩ (fun hlife _ => by simp [params7, defaultParams] at hlife))
    (fun _ => concrete_law2 (by simp [params7, defaultParams]) (by simp [params7, defaultParams]) (by simp [params7, defaultParams]) (fun h => by simp [params7, defaultParams] at h ⊢))
    (fun _ => concrete_law3 (by simp [params7, defaultParams]))
    (fun _ => concrete_law4 (by simp [params7, defaultParams]) (by simp [params7, defaultParams]) (by simp [params7, defaultParams]) ⟨21, by simp [params7, defaultParams], by simp [params7, defaultParams], concrete_switch_main_21 (by simp [params7, defaultParams]) (by simp [params7, defaultParams])⟩ (Or.inl (by simp [params7, defaultParams])))
    (fun _ => concrete_law5_of_switch21 (concrete_switch_main_21 (by simp [params7, defaultParams]) (by simp [params7, defaultParams])) (by simp [params7, defaultParams]))
    (fun _ => concrete_law6 (by simp [params7, defaultParams]))
    (fun h => absurd rfl h)
    (fun _ => concrete_law8 (by simp [params7, defaultParams]))
    (fun _ => concrete_law9 (by simp [params7, defaultParams]))
    (fun _ => concrete_law10 (by simp [params7, defaultParams]) (Or.inl (fun s hs => by simp [params7, defaultParams] at hs)))

/-- Independence model M8: Law 8 fails, D6 and the other nine laws hold. -/
theorem M8_independence : IndependenceModel 8 M8 :=
  independence_of_laws concrete_d6 (by
    intro h
    have hwiz : Wizard M8 false 21 :=
      concrete_wizard_main (Nat.le_refl 21) (by simp [params7, params8, params10, defaultParams]) (by simp [params7, params8, params10, defaultParams])
    have hb := h false 21 hwiz 50 (by decide) (by decide)
    exact hb ⟨by simp [params8, defaultParams], rfl, rfl⟩)
    (fun _ => concrete_law1 ⟨21, by simp [params8, defaultParams], by simp [params8, defaultParams], by simp [params8, defaultParams]⟩ (fun hlife _ => by simp [params8, defaultParams] at hlife))
    (fun _ => concrete_law2 (by simp [params8, defaultParams]) (by simp [params8, defaultParams]) (by simp [params8, defaultParams]) (fun h => by simp [params8, defaultParams] at h ⊢))
    (fun _ => concrete_law3 (by simp [params8, defaultParams]))
    (fun _ => concrete_law4 (by simp [params8, defaultParams]) (by simp [params8, defaultParams]) (by simp [params8, defaultParams]) ⟨21, by simp [params8, defaultParams], by simp [params8, defaultParams], concrete_switch_main_21 (by simp [params8, defaultParams]) (by simp [params8, defaultParams])⟩ (Or.inl (by simp [params8, defaultParams])))
    (fun _ => concrete_law5_of_switch21 (concrete_switch_main_21 (by simp [params8, defaultParams]) (by simp [params8, defaultParams])) (by simp [params8, defaultParams]))
    (fun _ => concrete_law6 (by simp [params8, defaultParams]))
    (fun _ => concrete_law7 (fun s hs => by simp [params8, defaultParams] at hs ⊢; omega) (fun s hs1 hs2 => by simp [params8, defaultParams] at hs2 ⊢; omega) (Or.inl (fun s hs => by simp [params8, defaultParams] at hs)))
    (fun h => absurd rfl h)
    (fun _ => concrete_law9 (by simp [params8, defaultParams]))
    (fun _ => concrete_law10 (by simp [params8, defaultParams]) (Or.inl (fun s hs => by simp [params8, defaultParams] at hs)))

/-- Independence model M9: Law 9 fails, D6 and the other nine laws hold. -/
theorem M9_independence : IndependenceModel 9 M9 :=
  independence_of_laws concrete_d6 (by
    intro h
    exact h false (false, 21) ⟨by simp [params9, defaultParams], rfl, rfl⟩)
    (fun _ => concrete_law1 ⟨21, by simp [params9, defaultParams], by simp [params9, defaultParams], by simp [params9, defaultParams]⟩ (fun hlife _ => by simp [params9, defaultParams] at hlife))
    (fun _ => concrete_law2 (by simp [params9, defaultParams]) (by simp [params9, defaultParams]) (by simp [params9, defaultParams]) (fun h => by simp [params9, defaultParams] at h ⊢))
    (fun _ => concrete_law3 (by simp [params9, defaultParams]))
    (fun _ => concrete_law4 (by simp [params9, defaultParams]) (by simp [params9, defaultParams]) (by simp [params9, defaultParams]) ⟨21, by simp [params9, defaultParams], by simp [params9, defaultParams], concrete_switch_main_21 (by simp [params9, defaultParams]) (by simp [params9, defaultParams])⟩ (Or.inl (by simp [params9, defaultParams])))
    (fun _ => concrete_law5_of_switch21 (concrete_switch_main_21 (by simp [params9, defaultParams]) (by simp [params9, defaultParams])) (by simp [params9, defaultParams]))
    (fun _ => concrete_law6 (by simp [params9, defaultParams]))
    (fun _ => concrete_law7 (fun s hs => by simp [params9, defaultParams] at hs ⊢; omega) (fun s hs1 hs2 => by simp [params9, defaultParams] at hs2 ⊢; omega) (Or.inl (fun s hs => by simp [params9, defaultParams] at hs)))
    (fun _ => concrete_law8 (by simp [params9, defaultParams]))
    (fun h => absurd rfl h)
    (fun _ => concrete_law10 (by simp [params9, defaultParams]) (Or.inl (fun s hs => by simp [params9, defaultParams] at hs)))

/-- Independence model M10: Law 10 fails, D6 and the other nine laws hold. -/
theorem M10_independence : IndependenceModel 10 M10 :=
  independence_of_laws concrete_d6 (by
    intro h
    have hwiz : Wizard M10 false 21 :=
      concrete_wizard_main (Nat.le_refl 21) (by simp [params7, params8, params10, defaultParams]) (by simp [params7, params8, params10, defaultParams])
    have hlife := h.1 false ⟨21, hwiz⟩
    simp [M10, params10, defaultParams, concrete] at hlife)
    (fun _ => concrete_law1 ⟨21, by simp [params10, defaultParams], by simp [params10, defaultParams], by simp [params10, defaultParams]⟩ (fun hlife _ => by simp [params10, defaultParams] at hlife))
    (fun _ => concrete_law2 (by simp [params10, defaultParams]) (by simp [params10, defaultParams]) (by simp [params10, defaultParams]) (fun h => by simp [params10, defaultParams] at h ⊢))
    (fun _ => concrete_law3 (by simp [params10, defaultParams]))
    (fun _ => concrete_law4 (by simp [params10, defaultParams]) (by simp [params10, defaultParams]) (by simp [params10, defaultParams]) ⟨21, by simp [params10, defaultParams], by simp [params10, defaultParams], concrete_switch_main_21 (by simp [params10, defaultParams]) (by simp [params10, defaultParams])⟩ (Or.inl (by simp [params10, defaultParams])))
    (fun _ => concrete_law5_of_switch21 (concrete_switch_main_21 (by simp [params10, defaultParams]) (by simp [params10, defaultParams])) (by simp [params10, defaultParams]))
    (fun _ => concrete_law6 (by simp [params10, defaultParams]))
    (fun _ => concrete_law7 (fun s hs => by simp [params10, defaultParams] at hs ⊢; omega) (fun s hs1 hs2 => by simp [params10, defaultParams] at hs2 ⊢; omega) (Or.inl (fun s hs => by simp [params10, defaultParams] at hs)))
    (fun _ => concrete_law8 (by simp [params10, defaultParams]))
    (fun _ => concrete_law9 (by simp [params10, defaultParams]))
    (fun h => absurd rfl h)

/-- Theorem 9 (independence): each law is independent of D6 and the other nine. -/
theorem ten_laws_independent :
    ∀ k, 1 ≤ k → k ≤ 10 → ∃ m, IndependenceModel k m := by
  intro k hk1 hk2
  cases k with
  | zero => omega
  | succ k =>
    cases k with
    | zero => exact ⟨M1, M1_independence⟩
    | succ k =>
      cases k with
      | zero => exact ⟨M2, M2_independence⟩
      | succ k =>
        cases k with
        | zero => exact ⟨M3, M3_independence⟩
        | succ k =>
          cases k with
          | zero => exact ⟨M4, M4_independence⟩
          | succ k =>
            cases k with
            | zero => exact ⟨M5, M5_independence⟩
            | succ k =>
              cases k with
              | zero => exact ⟨M6, M6_independence⟩
              | succ k =>
                cases k with
                | zero => exact ⟨M7, M7_independence⟩
                | succ k =>
                  cases k with
                  | zero => exact ⟨M8, M8_independence⟩
                  | succ k =>
                    cases k with
                    | zero => exact ⟨M9, M9_independence⟩
                    | succ k =>
                      cases k with
                      | zero => exact ⟨M10, M10_independence⟩
                      | succ k =>
                        omega


/-- M₀′: M₀ with virginity false. -/
def params0prime : Params := { defaultParams with mainVirgin := False }
def M0prime : Model := concrete params0prime

/-- M₀⁻: M₀′ with acts removed. -/
def params0minus : Params := { params0prime with actMain := fun _ => False }
def M0minus : Model := concrete params0minus

theorem M0prime_consistent : ConsistentModel M0prime :=
  consistent_of_laws concrete_d6
    (concrete_law1 ⟨21, by simp [params0prime, defaultParams], by simp [params0prime, defaultParams], by simp [params0prime, defaultParams]⟩
      (fun hlife _ => by simp [params0prime, defaultParams] at hlife))
    (concrete_law2 (by simp [params0prime, defaultParams]) (by simp [params0prime, defaultParams])
      (by simp [params0prime, defaultParams]) (fun h => by simp [params0prime, defaultParams] at h ⊢))
    (concrete_law3 (by simp [params0prime, defaultParams]))
    (concrete_law4 (by simp [params0prime, defaultParams]) (by simp [params0prime, defaultParams])
      (by simp [params0prime, defaultParams])
      ⟨21, by simp [params0prime, defaultParams], by simp [params0prime, defaultParams],
        concrete_switch_main_21 (by simp [params0prime, defaultParams]) (by simp [params0prime, defaultParams])⟩
      (Or.inl (by simp [params0prime, defaultParams])))
    (concrete_law5_of_switch21
      (concrete_switch_main_21 (by simp [params0prime, defaultParams]) (by simp [params0prime, defaultParams]))
      (by simp [params0prime, defaultParams]))
    (concrete_law6 (by simp [params0prime, defaultParams]))
    (concrete_law7 (fun s hs => by simp [params0prime, defaultParams] at hs ⊢; omega)
      (fun s hs1 hs2 => by simp [params0prime, defaultParams] at hs2 ⊢; omega)
      (Or.inl (fun s hs => by simp [params0prime, defaultParams] at hs)))
    (concrete_law8 (by simp [params0prime, defaultParams]))
    (concrete_law9 (by simp [params0prime, defaultParams]))
    (concrete_law10 (by simp [params0prime, defaultParams])
      (Or.inl (fun s hs => by simp [params0prime, defaultParams] at hs)))

theorem M0minus_consistent : ConsistentModel M0minus := by
  refine consistent_of_laws concrete_d6 ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_
  · intro x hlife hvirgin
    cases x <;> simp [M0minus, params0minus, params0prime, defaultParams, concrete] at hvirgin
  · exact concrete_law2 (by simp [params0minus, params0prime, defaultParams])
      (by simp [params0minus, params0prime, defaultParams])
      (by simp [params0minus, params0prime, defaultParams])
      (fun h => by simp [params0minus, params0prime, defaultParams] at h ⊢)
  · exact concrete_law3 (by simp [params0minus, params0prime, defaultParams])
  · exact concrete_law4 (by simp [params0minus, params0prime, defaultParams])
      (by simp [params0minus, params0prime, defaultParams])
      (by simp [params0minus, params0prime, defaultParams])
      ⟨21, by simp [params0minus, params0prime, defaultParams],
        by simp [params0minus, params0prime, defaultParams],
        concrete_switch_main_21 (by simp [params0minus, params0prime, defaultParams])
          (by simp [params0minus, params0prime, defaultParams])⟩
      (Or.inl (by simp [params0minus, params0prime, defaultParams]))
  · exact concrete_law5_of_switch21
      (concrete_switch_main_21 (by simp [params0minus, params0prime, defaultParams])
        (by simp [params0minus, params0prime, defaultParams]))
      (by simp [params0minus, params0prime, defaultParams])
  · exact concrete_law6 (by simp [params0minus, params0prime, defaultParams])
  · intro x t hwiz s _ _
    have hwiz' : Wizard (concrete params0minus) x t := hwiz
    rw [concrete_wizard_iff] at hwiz'
    obtain ⟨s₀, _hs, hex, _hneg, _e, _he⟩ := hwiz'
    cases x <;> simp [params0minus, params0prime, defaultParams, actExistsOf] at hex
  · intro x t hwiz s _ _
    have hwiz' : Wizard (concrete params0minus) x t := hwiz
    rw [concrete_wizard_iff] at hwiz'
    obtain ⟨s₀, _hs, hex, _hneg, _e, _he⟩ := hwiz'
    cases x <;> simp [params0minus, params0prime, defaultParams, actExistsOf] at hex
  · exact concrete_law9 (by simp [params0minus, params0prime, defaultParams])
  · exact concrete_law10 (by simp [params0minus, params0prime, defaultParams])
      (Or.inl (fun s hs => by simp [params0minus, params0prime, defaultParams] at hs))

/-- Theorem 10: the same observable set (empty in both models), with
wizardhood differing.  M₀′ also shows virginity is not necessary. -/
theorem observational_indistinguishability :
    (∀ r, ¬ M0prime.obs r) ∧ (∀ r, ¬ M0minus.obs r) ∧
    Wizard M0prime false 100 ∧ ¬ Wizard M0minus false 100 ∧
    ¬ M0prime.virgin false 30 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro r hr
    simp [M0prime, params0prime, defaultParams, concrete] at hr
  · intro r hr
    simp [M0minus, params0minus, params0prime, defaultParams, concrete] at hr
  · exact concrete_wizard_main (s := 21) (by decide) (by simp [params0prime, defaultParams])
      (by simp [params0prime, defaultParams])
  · intro hwiz
    have hwiz' : Wizard (concrete params0minus) false 100 := hwiz
    rw [concrete_wizard_iff] at hwiz'
    obtain ⟨s, _hs, hex, _hneg, _e, _he⟩ := hwiz'
    simp [params0minus, params0prime, defaultParams, actExistsOf] at hex
  · simp [M0prime, params0prime, defaultParams, concrete]


end ConcreteLemmas

end StealthWizard.Models
