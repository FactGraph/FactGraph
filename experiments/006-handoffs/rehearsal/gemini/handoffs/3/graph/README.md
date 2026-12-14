# Lot-42 logical exercise

All four labels hold and all four jobs are closed under the supplied fictional rules. K01 alone covers release_controls. K02 and K03 are the two standing originals. K08 and K09 both quote K02. No third original exists.

East needs K05 and either K02 or a transfer from K03. Central needs K06 and either K03 or a transfer from K02. Those transfers need W_band_dry. West requires K07 and either original through W_band_humid. K04 supplies context. The category for West also appears in K07. I treat each location's prerequisite as local. A transferred result cannot be a new donor.

Run `cargo run -q --release --locked --example rehearsal_gm3` in the project root. To remove rows or warrants, append `--` and their IDs separated by spaces. I tested the original, K02 removed, and W_band_humid removed. The rules are hand-transcribed from this input version. Changes to actual field values require rereading the source. An open label means its matching task opens. This only evaluates the puzzle.
