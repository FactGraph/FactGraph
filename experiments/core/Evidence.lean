import Std

/- With prior probability 1/100, the prior odds are 1 to 99.
   Express the two likelihoods for the *whole* observed event as
   nonnegative integer weights a and b on a common scale, with b > 0.
   Bayes gives posterior probability a / (a + 99*b). We compare
   fractions by cross multiplication, with no floating-point arithmetic.
   No independence between observations is assumed. -/
namespace Evidence

def reaches (a b n d : Nat) : Prop := d * a ≥ n * (a + 99 * b)

theorem eighty_percent (a b : Nat) :
    reaches a b 80 100 ↔ 396 * b ≤ a := by
  unfold reaches
  omega

theorem ninety_five_percent (a b : Nat) :
    reaches a b 95 100 ↔ 1881 * b ≤ a := by
  unfold reaches
  omega

/-- If an alternative explains the event more often than once per 396
trials, even a perfect prediction cannot reach 80% from this prior. -/
theorem alternative_floor (a b scale : Nat) (ha : a ≤ scale)
    (hb : scale < 396 * b) : ¬ reaches a b 80 100 := by
  rw [eighty_percent]
  omega

end Evidence
