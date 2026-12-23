import Lake
open Lake DSL

package «stealth-wizard» where
  leanOptions := #[⟨`autoImplicit, false⟩]

@[default_target]
lean_lib StealthWizard where
