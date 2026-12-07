# Codebook: Study 2 data

## `study2_raw_data.csv`

Trial-level data from the final sample of 96 participants in Study 2.
Each participant completed 2 blocks × 580 trials (1 manual, 1 automation) = 1,160 rows per participant.
Trial exclusions are applied in `../study2_behavioural_analyses.Rmd`.

Three tested participants were excluded before the data were compiled (two withdrew; one made
fast responses (< 0.2 s) on 51.47% of trials with near-chance accuracy). Their participant numbers
were reassigned to replacement participants to keep the eight counterbalancing cells balanced,
so their data are not included.

| Variable | Description |
|---|---|
| `ppt` | Participant ID (1–96). |
| `block` | Block position (1 = first, 2 = second); block order (manual or automation first) was counterbalanced. |
| `cond` | Block type: `MANUAL` = no advice; `AUTO` = decision-aid advice shown. |
| `trialnum` | Trial number within the block (1–580). |
| `stimulus` | Aircraft pair: `c` = conflict; `n` = non-conflict. |
| `relblock` | Decision-aid reliability: `HIGH` = 90%, `LOW` = 50% (large drop) or 70% (small drop), `MANUAL` = no advice. |
| `phase` | Reliability phase (by trial number): `PRE` = initial (1–220), `DROP` = drop (221–360), `POST` = recovery (361–580). Defined in both blocks. |
| `failtrial` | Advice correctness: `FALSE` = correct advice (always `FALSE` in manual blocks); `TRUE` = incorrect advice. |
| `R` | Participant's response: `C` = conflict; `N` = non-conflict; NA = no response within 7 s. |
| `RT` | Response time in seconds (NA = no response). |
| `drop_cond` | Between-subjects drop condition: `Large` = reliability dropped to 50%; `Small` = dropped to 70%. |
