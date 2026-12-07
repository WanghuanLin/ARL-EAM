# Codebook: Study 1 data

## `study1_raw_data.csv`

Trial-level data from the final sample of 48 participants in Study 1.
Each participant completed 4 blocks × 300 trials (2 manual, 2 automation) = 1,200 rows per participant.
Trial exclusions are applied in `../study1_behavioural_analyses.Rmd`.

Five of the 53 recruited participants were excluded before the data were compiled, and their data
are not included: two because of computer errors during data collection (participants 32 and 46),
and three for accuracy below 60% in at least one block (participants 3, 29, and 52).

| Variable | Description |
|---|---|
| `ppt` | Participant ID (1–51 and 56, excluding 3, 29, 32, and 46). |
| `sess` | Session (1, 2); each session contains one manual and one automation block. |
| `block` | Position of the block within the session (1 = first, 2 = second). |
| `cond` | Block type: `MANUAL` = no advice; `AUTO` = decision-aid advice shown. |
| `trialnum` | Trial number within the block (1–300). |
| `stimulus` | Aircraft pair: `c` = conflict; `n` = non-conflict. |
| `relblock` | Decision-aid reliability: `HIGH` = 90%, `LOW` = 60%, `MANUAL` = no advice. |
| `failtrial` | Advice correctness: `FALSE` = correct advice (always `FALSE` in manual blocks); `TRUE` = incorrect advice. |
| `R` | Participant's response: `C` = conflict; `N` = non-conflict; NA = no response within 7 s. |
| `RT` | Response time in seconds (NA = no response). |
| `blockorder` | Counterbalanced block order, named by the first block: `MANUAL` = manual–automation–manual–automation; `AUTO` = automation–manual–automation–manual. |
