import Std

/- Arithmetic audit of two editions of the Eric Stansifer decision, §7.6.
   The displayed numbers were transcribed manually. The hashes identify
   the PDFs checked separately. Lean does not read the PDFs, certify these
   numbers as evidence, or decide the question under debate.

   Dec 18 edition, page 65
   https://ermsta.com/r/covid_decision_20240131.pdf#page=65
   SHA-256 e456a0aa49790d6bdf26fd714b3d8141a0b5fc9177994e199fa20bef370ae3a1
   Feb 17 revision, page 67
   https://ermsta.com/r/covid_decision_20240217.pdf#page=67
   SHA-256 8303daac7112dc4274b477ecb81976a80855c5f2cd01c5e1c8fe64d77b357b19
   CruxGraph, commit 3d544fba1eacbd20801d7f37c1af91f49bd83390
   cases/covid/model-audit/analyst_models.yml, analyst.eric (opposite odds direction).

   Run with lean experiments/core/OddsReplay.lean from the workspace root.
-/
namespace OddsReplay

structure Edition where
  prior : Rat
  factors : List Rat
  printedOdds : Rat
  printedPercent : Rat

def original : Edition :=
  ⟨188235 / 100000, [1 / 10000, 20, 2, 1 / 10], 1255 / 1000000, 7529 / 100000⟩

def revised : Edition :=
  ⟨188235 / 100000, [1 / 5000, 4, 2, 1 / 10], 3011 / 10000000, 3 / 100⟩

def replay (e : Edition) : Rat := e.factors.foldl (· * ·) e.prior
def percent (odds : Rat) : Rat := 100 * odds / (1 + odds)

theorem original_product : replay original = 75294 / 100000000 := by decide +kernel
theorem original_conflict : replay original ≠ original.printedOdds := by decide +kernel
theorem original_percent : 75237 / 1000000 < percent (replay original) ∧
    percent (replay original) < 75238 / 1000000 := by decide +kernel
theorem original_printed_pair_conflicts :
    percent original.printedOdds > original.printedPercent + 5 / 100 := by decide +kernel

-- CruxGraph stores odds in the reverse direction. Check its decimal
-- against both possible readings of the original, allowing numerical error.
def cruxGraphOdds : Rat := 13281270751985548 / 10000000000000

theorem graph_matches_product :
    cruxGraphOdds - 1 / 1000000000 < 1 / replay original ∧
    1 / replay original < cruxGraphOdds + 1 / 1000000000 := by decide +kernel

theorem graph_differs_from_printed :
    cruxGraphOdds - 1 / original.printedOdds > 500 := by decide +kernel

theorem revised_product : replay revised = 301176 / 1000000000 := by decide +kernel
theorem revision_factor : replay revised = 2 / 5 * replay original := by decide +kernel

-- The revised printed total is slightly truncated. Its displayed
-- probability agrees with rounding the recomputed percent to two decimals.
theorem revised_precision :
    revised.printedOdds < replay revised ∧
    replay revised < revised.printedOdds + 1 / 10000000 ∧
    revised.printedPercent - 1 / 200 < percent (replay revised) ∧
    percent (replay revised) < revised.printedPercent + 1 / 200 := by decide +kernel

end OddsReplay
