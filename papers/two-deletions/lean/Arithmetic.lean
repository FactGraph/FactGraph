import Parameters

/-!
The finite part of the arithmetic, checked by reduction in the kernel.
All tests are integer inequalities after clearing positive denominators.
N counts the two ends as well as the available places on the long side.
-/

namespace Two
def p (N : ℕ) := N - N/3

def W (N : ℕ) :=
  if N = 3 then 4 else p N + (N-p N)*(p N*(p N-1)/2)

def T (N : ℕ) := W N + 1

def M (N : ℕ) := max (N-4) ((N-1)/2)

def D (l : ℕ) := l*(l-1)*(l-2)

def C (r : ℕ) := r*(r-1)/2

/-- Count no more than one guaranteed neighbour of the same support size. -/
def tie (N r b : ℕ) :=
  if W (N-1) + 3 + b*(N-r-1) ≤ W N then 1 else 0

def sideTest (N r d m k : ℕ) : Bool :=
  decide (((N-r)*d+2)*C r*m < T N * d * (m + 2*(r-1-d)*k*C r))

def leafTest (N r b : ℕ) : Bool :=
  let j := tie N r b
  let e := D r
  let f := D (N-1)
  let g := D (r+M N)
  decide (((N-r+1)*b+1)*C r*e*f*g <
    T N*b*(e*f*g + C r*(j*f*g+(b-1-j)*e*g + 4*(r-b-1)*e*f)))

def below (test : ℕ → Bool) : ℕ → Bool
  | 0 => true
  | n+1 => test n && below test n

def atSize (N : ℕ) : Bool :=
  decide (W (N-1) + 2 ≤ W N) &&
  below (fun r => if 3 ≤ r then
    below (fun d =>
      (if 2 ≤ d then
          sideTest N r d (D (N+d-2)) 1 && sideTest N r d (D (r+M N)) 2
        else true) &&
      (if 1 ≤ d ∧ d ≤ N-r+1 ∧ W N ≤ W (N-1) + d*(N-r+1)
        then leafTest N r d else true)) r
    else true) N

theorem get {test : ℕ → Bool} {m i : ℕ} (h : below test m = true) (hi : i < m) :
    test i = true := by
  induction m with
  | zero => omega
  | succ n ih =>
    rw [below, Bool.and_eq_true] at h
    rcases eq_or_lt_of_le (show i ≤ n by omega) with e|lt
    · exact e.symm ▸ h.1
    exact ih h.2 lt

private theorem atOffset {k len N : ℕ}
    (h : below (fun i => atSize (i+k)) len = true) (l : k ≤ N) (u : N < k+len) :
    atSize N = true := by
  have := get h (show N-k < len by omega)
  simpa only [Nat.sub_add_cancel l] using this

-- Separate reductions keep peak memory down.
set_option Elab.async false
set_option maxHeartbeats 0
set_option maxRecDepth 10000

private theorem a : below (fun i => atSize (i+4)) 28 = true := by decide +kernel
private theorem b : below (fun i => atSize (i+32)) 12 = true := by decide +kernel
private theorem c : below (fun i => atSize (i+44)) 8 = true := by decide +kernel
private theorem d : below (fun i => atSize (i+52)) 6 = true := by decide +kernel
private theorem e : below (fun i => atSize (i+58)) 6 = true := by decide +kernel

theorem small_check {N : ℕ} (l : 4 ≤ N) (u : N < 64) : atSize N = true := by
  by_cases h : N < 32
  · exact atOffset a l h
  by_cases h' : N < 44
  · exact atOffset b (by omega) h'
  by_cases h'' : N < 52
  · exact atOffset c (by omega) h''
  by_cases h''' : N < 58
  · exact atOffset d (by omega) h'''
  exact atOffset e (by omega) u

end Two
