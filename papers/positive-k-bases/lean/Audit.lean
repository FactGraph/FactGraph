import Packing

/-!
Fail the build if a main theorem acquires another axiom.
The pinned Lean compiler reports each transitive list in this order.
-/

/-- info: 'Directions.construction' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Directions.construction

/-- info: 'Blocks.construction' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Blocks.construction

/-- info: 'Blocks.failure_on_slice' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Blocks.failure_on_slice

/-- info: 'Blocks.ninety_two' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Blocks.ninety_two

/-- info: 'SmallCovers.compress' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms SmallCovers.compress

/-- info: 'Hemisphere.split_ties' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Hemisphere.split_ties

/-- info: 'Hemisphere.upper' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Hemisphere.upper

/-- info: 'Hemisphere.nine' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Hemisphere.nine

/-- info: 'Growth.floor_max' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Growth.floor_max

/-- info: 'Growth.example_lower' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Growth.example_lower

/-- info: 'Growth.growth' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Growth.growth

/-- info: 'Tolerance.extract' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Tolerance.extract

/-- info: 'Tolerance.lower' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Tolerance.lower

/-- info: 'Tolerance.growth' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Tolerance.growth

/-- info: 'Packing.core_bound' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Packing.core_bound

/-- info: 'Packing.overlap' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Packing.overlap

/-- info: 'Packing.many' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Packing.many
