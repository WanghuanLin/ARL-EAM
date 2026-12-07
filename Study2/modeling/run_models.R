## Study 2: create, fit and simulate from the four models.
##
## Run with Study2/modeling/ as the working directory, before knitting
## Modeling_analysis_study2.Rmd. Fitting takes several days per model.
##
## Outputs (in samples/):
##   sampler_<model>.RData           fitted sampler of each model
##   pp_<model>_trialwisePar.RData   posterior predictives (pp, with the trialwise
##                                   parameters as an attribute) and observed data (dat)

library(EMC2)   # development version of EMC2 (EMC2_3.4.1.tar.gz in the repository root)

dir.create("samples", showWarnings = FALSE)

# Model scripts in R/ and the file names of their samplers
models <- c(NoL   = "nolearning",
            Ex    = "adapt_onEx",
            Inh   = "adapt_onInh",
            ExInh = "adapt_onExinh")
sampler_file <- function(m) file.path("samples", paste0("sampler_", models[[m]], ".RData"))

# ---- 1. Contrast matrices ---------------------------------------------------------
# Saved in img/ (already included in the repository)
source("R/1-specify_contrasts.R", local = new.env())

# ---- 2. Initial samplers ----------------------------------------------------------
# Each model script prepares the data (R/prepare_data.R), specifies the model and
# priors, and saves an initial sampler with six chains as samples/sampler_<model>.RData
for (m in names(models)) {
  source(file.path("R", paste0("EMC_", models[[m]], ".R")), local = new.env())
}

# ---- 3. Model fitting -------------------------------------------------------------
# Warm-up stages (preburn, burn, adapt) run until the chains converge. Participants
# whose chains settle in two separate posterior modes are detected from the warm-up
# draws and given a mode-jumping proposal (done automatically by this version of
# EMC2); the proposal distribution is then fixed for the sample stage, and all
# warm-up draws are discarded. The sample stage continues until R-hat < 1.1 for all
# population means (mu), population variances (sigma2) and participant-level
# parameters (alpha), with at least 5,000 draws per chain. Each fitted sampler
# overwrites its initial sampler.
for (m in names(models)) {
  emc <- fit(
    sampler_file(m),
    fileName = sampler_file(m),
    stop_criteria = list(
      sample = list(
        iter      = 5000,
        max_gd    = 1.1,
        selection = c("mu", "sigma2", "alpha")
      )
    )
  )
  rm(emc)
  invisible(gc())
}

# ---- 4. Posterior predictives -----------------------------------------------------
# 200 data sets simulated from the posterior of each model, with the trialwise
# parameters (learned reliability, accumulation rates and thresholds) returned as the
# attribute "trialwise_parameters"
n_post <- 200

for (m in names(models)) {
  emc <- get(load(sampler_file(m)))
  dat <- get_data(emc)

  pp <- predict(emc, n_post = n_post, n_cores = 1,
                return_trialwise_parameters = TRUE)

  save(pp, dat, file = file.path("samples", paste0("pp_", m, "_trialwisePar.RData")))
  rm(emc, pp, dat)
  invisible(gc())
}
