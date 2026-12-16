# Can you hear a six coming?

16 December 2026. **Nathan’s sketch for later.** In [Osgood’s video](https://x.com/osgood001/status/2132872642919358789), a die rattles inside an opaque plastic cup. In Nathan’s version the camera first sees the die on the table. The model knows its full starting orientation. Nathan covers it with the cup and shakes it. The model commits to its final prediction before Nathan lifts the cup to reveal the result.

Nathan wants to try tracking the cup in high-resolution slow motion and recording the sound at a very high sample rate. Could a 3D simulation use each click and bump to narrow down the possible paths of the hidden die? He’d be excited by 20% correct on fresh rolls. Uniform guessing gets one in six on average.

**My reading.** Tiny uncertainties might soon leave us unable to say exactly where the die is. The possible paths could still favour one face. How far ahead of the last bounce could we detect that advantage?

**What to try.** Commit to probabilities for all six faces at several cutoffs. Keep guesses made during the shake separate from inferences made after the die settles. Give every model the same starting orientation. During the hidden part, compare cup motion alone, sound alone and both together. Give the same model a soundtrack from a different roll as a check. Downsample the recordings to see what the extra detail bought us.

Hold out whole recording sessions. Compare against always guessing the most common face in the training rolls as well as uniform guessing. Report uncertainty around any improvement. Would it survive a change of die, cup or person shaking it?

**Possible film.** Play one shake in slow motion. Let the viewer watch the six probabilities move with each impact and make a guess before the cup lifts. Then show how well those bets held up across all the unseen rolls.

## How early could we have called the five?

**Nathan’s follow-up, 16 December.** Film repeated rolls in plain sight. Model the hand, die and tabletop in 3D. Once the die settles on five, rewind the footage. How far back could a viewer have made a reliable call? How many extra milliseconds does a phone recording at 120 frames per second buy? Then hide the die in a cup and start with shakes of half a second or less.

**My reading.** Run the predictions forwards with future frames and audio hidden. Use the stopping time afterwards to line up the replays. Compare the same rolls at 120 fps and at 30 fps by keeping every fourth frame. This isolates sampling frequency. A separate recording in normal phone mode could test the effect of exposure and blur. Compare both against simply calling the face currently uppermost. Report how early each method gets 9 in 10 right across unseen rolls, if it does.

**Open question.** How much do the sounds and the motion of the cup add to what we already know at the start? [Kapitaniak and colleagues](https://pubmed.ncbi.nlm.nih.gov/23278090/) give a reason to try a simple guess first. Predict that the starting top face stays on top. Can the model tell when the die has tipped onto a different face and predict which one?

**Decision, 16 December 2026.** Nathan has decided to try the experiment. The first step is to check whether the recordings capture enough of each bounce to compare predictions at different frame rates.
