import AllDepths

/-! Check the estimates used to pass from a subsequence to all depths. -/

/-- info: 'Bow.pad' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Bow.pad

/-- info: 'Bow.last' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Bow.last

/-- info: 'Bow.error' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Bow.error

/-- info: 'Bow.lower_limit' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Bow.lower_limit
