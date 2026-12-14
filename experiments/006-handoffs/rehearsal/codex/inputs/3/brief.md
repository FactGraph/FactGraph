# Which prediction won?

A fictional station runs a contest for tomorrow's ferry. A and B submit the probability of a late arrival on each of three dates. Use the most recently **written** prediction for each forecaster and date, with no cutoff for this initial editorial comparison. Nobody writes twice at the same instant for a given day. Give the selected row IDs and each mean squared error. The lower score wins. All three days must count. List any missing inputs that would prevent scoring.

The event is 1 if late and 0 otherwise. A forecaster's score is the arithmetic mean of (probability minus event) squared. Keep fractions or at least six decimals until the end. All times are UTC. The forecaster's clock is reliable. The forecast can reach the public board later. The board is the sole source of public information. The outcomes file is complete. All historical rows have been retained, including superseded submissions. Use only the supplied files.
