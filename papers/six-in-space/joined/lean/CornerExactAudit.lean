import CornerExact

/-! Check the axioms used by the numerical cutoff. -/

/-- info: 'Joined.Corner.Gap.minimum' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms Joined.Corner.Gap.minimum

/-- info: 'Joined.Corner.Gap.tail' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Joined.Corner.Gap.tail

/-- info: 'Joined.Corner.Gap.replace' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms Joined.Corner.Gap.replace

/-- info: 'Joined.Corner.Gap.three' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Joined.Corner.Gap.three

/-- info: 'Joined.Corner.Gap.profile' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Joined.Corner.Gap.profile

/-- info: 'Joined.Corner.Gap.last_failure' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Joined.Corner.Gap.last_failure

/-- info: 'Joined.Corner.Gap.cutoff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Joined.Corner.Gap.cutoff
