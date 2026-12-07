## Prepare the data, contrast matrices and design helper functions
## (sourced by every model script)

library(dplyr)

load("img/exinhcm.RData")    # created by R/1-specify_contrasts.R
load("img/svexinhcm.RData")

load("data/EMCdats.RData")

# Automation correctness as the learning signal: 1 = correct advice ("nonf"), 0 = incorrect ("fail")
EMCdats$autorel <- as.numeric(EMCdats$failtrial=="nonf")

# No advice in manual blocks
EMCdats$autorel[EMCdats$cond=="MANUAL"] <- NA

# Study 2: one session, 2 blocks (one MANUAL, one AUTO, order counterbalanced) of
# 580 trials (PRE 220 / DROP 140 / POST 220); trialnum restarts each block.
# Put rows in chronological order explicitly, since trialsfull and the delta rule use row order.
EMCdats <- EMCdats %>% arrange(subjects, block, trialnum)

# trialsfull: trial position scaled to (0, 1] over the whole experiment, the covariate
# of the threshold practice trend. One curve spans both blocks
# (2 blocks of 580 trials).
EMCdats <-EMCdats %>% group_by(subjects) %>%
  mutate(trialsfull=(1:length(rt)/length(rt)))

# Exclude fast responses (< 0.2 s) and non-responses
EMCdats <- EMCdats[EMCdats$rt>0.2,]
EMCdats <- EMCdats[!is.na(EMCdats$rt),]

EMCdats$cond <- factor(EMCdats$cond, levels = c("MANUAL", "AUTO"))
EMCdats <- as.data.frame(EMCdats)

# Design helpers: the accumulator matching the stimulus, and the design cell of each
# accumulator for the accumulation-rate (SlR) and accumulation-rate variability (svSlR) contrasts
match_fun <- function(d)
  as.character(d$S) == tolower(
    as.character(d$lR)
  )

SlR <- function(d){
  lab <- ifelse(d$cond == "MANUAL",
                paste0(d$lR, d$S, "MANUAL"),
                paste0(d$lR, d$S, "AUTO", d$failtrial))
  factor(lab, levels = rownames(exinhcm))
}

svSlR <- function(d){
  lab <- ifelse(d$cond == "MANUAL",
                paste0(d$lR, d$S, "MANUAL"),
                paste0(d$lR, d$S, "AUTO", d$failtrial))
  factor(lab, levels = rownames(svexinhcm))
}

