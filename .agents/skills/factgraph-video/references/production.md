# Matching the first film

The reference is [Who would AI vote for in the NZ election?](https://youtu.be/Cd0NTyGRrSM). Use these as starting settings. Compare a short passage to the finished sound and picture at normal speed before committing to a full render.

## Narration

**Benji, ElevenLabs Eleven v4** (`eleven_v4`). The reference requests supplied the text and model only. Leave speed, stability, similarity and style at their defaults. Check the selected voice and model before recording. If the service has changed, audition a comparable read on the same passage and disclose the substitution. Don't silently switch to Turbo, a different narrator or an older model.

When the original project is available, match the voice ID from the final recording script. Earlier auditions used several voices. Keep IDs and credentials out of public files. Use the exported transcript as the text reference. Working scripts can contain abandoned scenes.

1. Write two versions of each passage where needed. Keep correct spellings in the script, graphics and captions. In the speech copy, use “Grock” for Grok, “Act” for the party ACT and “four point seven” for 4.7. Check ChatGPT at conversational speed. Listen for place names, acronyms, percentages and where the stress falls.
2. Record connected thoughts together. The first film used short batches under 780 characters, often several paragraphs separated by blank lines. A separate request for every sentence can produce the same rising cadence over and over.
3. Listen to a short sequence containing the opening question, a name, a number and a turn in the argument. Check the transition into the next thought. Rewrite a clumsy line before trying to fix its delivery with settings. Let a question settle. Run lightly through a familiar list.
4. Keep the audio and character timings with the exact speech text, voice and model. Reuse a take only when those match. Fix a bad phrase with a pickup that includes enough neighbouring words to preserve the read. Listen across both joins. If the creator opts to read a passage, their performance can guide an authorised voice conversion.
5. Align visual changes to the recorded words. Let the viewer see the object just before hearing “this”. Leave room after a question or a revealing count. Shorten dead travel time before speeding up a voice. The first cut's problem was repetitive emphasis and uninterrupted explanation.

For a quick comparison, listen to [the first 30 seconds](https://youtu.be/Cd0NTyGRrSM?t=0) for the names and the shift from questions to an explanation. Use [the graph close-up](https://youtu.be/Cd0NTyGRrSM?t=157) for the pace of numbers and [the final question](https://youtu.be/Cd0NTyGRrSM?t=321) for a direct read without a theatrical build-up.

## Picture

Start at **1920 × 1080, 30 fps, 16:9**. Use the production tools that fit the scene. The reference combined real footage, source captures and original graphics rendered with Swift, Core Graphics and Core Text. Verify the numbers from the research records before animating.

- **Opening.** Start on a striking image of the subject. A globe worked for a national election. For a different subject, find its equivalent. Go from the physical object to the evidence and then to a diagram that explains it.
- **Explanations.** Use a pale warm-to-cool background. Keep headings and labels dark (`#10151C`). The reference uses Helvetica Neue Bold for headings and Medium or Regular for supporting text. Use tabular figures for moving numbers. Violet (`#663AD8`) identifies a changing answer. Teal (`#006B65`) and gold (`#FFC147`) help distinguish comparisons. Keep meaning consistent and label it in words as well.
- **Motion.** Make the move brisk and the settled state readable. For a row swap, keep both labels fully visible and move them together on eased paths. Separate the paths enough to read through the crossing. A smooth ease of about 0.44 seconds is a useful first try for a small move. No fade through blank, spring recoil or idle wobble. A real action can be a cleaner cut than a decorative transition.
- **Scale.** For a network, start close on one dot. Travel through its neighbours into depth and keep the selected path identifiable. Use the actual connections. Distinguish the entire research record from the subset that contributed to the answer. Avoid a static cloud with a pulsing ring. For exhaustive results, show one legible case first. Keep the same encoding when the full array appears.
- **Reading.** Put a full question on screen from the start of its shot. A prominent noun alone can change the meaning. Replace codes with plain-language answers in the detail view. Include the old answer, new answer and comparison point. Highlight the row being discussed. Hold the final state. Remove blink-and-miss labels. Deliver captions as a separate track so they don't cover the diagrams.
- **Close.** Match the [homepage](../../../../docs/index.html) and [wordmark styles](../../../../docs/sky.css). Use the [light trails](../../../../docs/lights-5120.webp) around the centred FACTGRAPH wordmark in [Jost](../../../../docs/fonts/jost.woff2) weight 350, uppercase, tracking 0.21 em. Keep the picture and type moving as one. The reference scales about 6.4% over 15 seconds. Use glyph outlines or a supersampled transparent layer. Transform at fractional positions and downsample with antialiasing. Check adjacent frames for pixel judder.

## Sound

Keep the music instrumental and low. Let the speech and the action determine the edit. If using Suno, set the actual duration control and verify the resulting track length. Check the rights for the intended use. Let a real ambient sound or a small synchronised effect mark an action. Avoid comedy stings or a musical reveal for an ordinary result.

The following values describe the reference mix. Adjust to the source levels.

| Track | Starting point |
| --- | --- |
| Narration | Centre mono. High-pass at 63 Hz. Compression ratio 2.1 to 1, attack 7 ms, release 154 ms. Reference threshold 0.155 linear and gain +3.2 dB. |
| Score | Reference takes attenuated by 12.6–13.8 dB. Duck under speech at 1.75 to 1, threshold 0.032 linear, attack 43 ms, release 546 ms. Crossfade in musical phrases. |
| Master | 48 kHz stereo. The 5:48 export measured −17.6 LUFS integrated and −2.3 dB true peak. Compare by ear at matched loudness. |

## Before handing over a cut

- Watch the encoded file at normal speed. Check moving text, transitions, word timing and the quiet spaces. Check small-screen readability. Listen on headphones and a small speaker when available. Report which checks you actually performed.
- Recompute the key comparison from the displayed inputs. Test the obvious alternative explanation. Verify totals, ties, omitted answers and rounding. Check that a change from the baseline hasn't been described as a change from the previous step.
- Recheck the beginning and end of every replacement. Keep already approved sequences unchanged. Update chapter marks after the final mix. Verify the full file decodes and that audio and video end together.
- Keep one private export directory per film. Use `FactGraph-<topic>-v2.mp4`, `FactGraph-<topic>-transcript-v2.md` and `FactGraph-<topic>-sources-v2.md` together. Start with v1. Keep intermediates out of the review folder. Follow the agreed retention policy for superseded cuts. Preserve source assets and the last good master.
- Export H.264 with AAC stereo for review. Check every link and scan any QR code from the rendered frame. Credit sources and licensed assets. Keep account details, raw inputs and unpublished records out of public files.
