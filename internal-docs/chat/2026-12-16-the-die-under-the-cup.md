# Can you hear a six coming?

16 December 2026. **Nathan’s sketch for later.** In [Osgood’s video](https://x.com/osgood001/status/2132872642919358789), a die rattles inside an opaque plastic cup. Nathan wants to try tracking the cup in high-resolution slow motion and recording the sound at a very high sample rate. Could a 3D simulation use each click and bump to narrow down the possible paths of the hidden die? He’d be excited by 20% correct on fresh rolls. Uniform guessing gets one in six on average.

**My reading.** Tiny uncertainties might soon leave us unable to say exactly where the die is. The possible paths could still favour one face. How far ahead of the last bounce could we detect that advantage?

**What to try.** Commit to probabilities for all six faces at several cutoffs. Keep guesses made during the shake separate from inferences made after the die settles. Compare video alone, sound alone and both together. Give the same model a soundtrack from a different roll as a check. Downsample the recordings to see what the extra detail bought us.

Hold out whole recording sessions. Compare against always guessing the most common face in the training rolls as well as uniform guessing. Report uncertainty around any improvement. Would it survive a change of die, cup or person shaking it?

**Possible film.** Play one shake in slow motion. Let the viewer watch the six probabilities move with each impact and make a guess before the cup lifts. Then show how well those bets held up across all the unseen rolls.

## How early could we have called the five?

**Nathan’s follow-up, 16 December.** Film repeated rolls in plain sight. Model the hand, die and tabletop in 3D. Once the die settles on five, rewind the footage. How far back could a viewer have made a reliable call? How many extra milliseconds does a phone recording at 120 frames per second buy? Then hide the die in a cup and start with shakes of half a second or less.

**My reading.** Run the predictions forwards with future frames and audio hidden. Use the stopping time afterwards to line up the replays. Compare the same rolls at 120 fps and at 30 fps by keeping every fourth frame. This isolates sampling frequency. A separate recording in normal phone mode could test the effect of exposure and blur. Compare both against simply calling the face currently uppermost. Report how early each method gets 9 in 10 right across unseen rolls, if it does.

**Open question.** Give the cup model the starting orientation, then conceal it. For a perfectly symmetric cube with a uniformly random hidden orientation and physically indistinguishable markings, relabelling the faces leaves the sound and motion unchanged. What breaks that symmetry in a real recording? [Kapitaniak and colleagues](https://pubmed.ncbi.nlm.nih.gov/23278090/) give a reason to test how much the starting face alone can predict.
