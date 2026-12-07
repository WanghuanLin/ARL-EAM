# Data and Code for "A Computational Model of How Humans Adaptively Use Automated Decision Aids"


## Project Description

This project examines how people adapt their use of an automated decision aid when its
reliability changes. In two studies using a simulated air-traffic-control
conflict-detection task, participants completed manual blocks (no decision aid) and
automation blocks in which decision-aid reliability was initially high (90%), then
dropped, and later recovered to 90%. In Study 1 (N = 48), reliability dropped to 60%
for 80 trials, with the onset of the drop varying randomly across blocks. In Study 2
(N = 96), the three phases had fixed lengths (220, 140, and 220 trials), and reliability
dropped to either 50% (large drop) or 70% (small drop), manipulated between participants.

Behaviour was analysed with mixed-effects models of accuracy and response times (RTs).
Decision processes were modelled with the automation-reliability-learning evidence
accumulation model (ARL-EAM), a linear ballistic accumulator model in which a
delta-rule estimate of decision-aid reliability drives the excitation and/or inhibition
effects of the advice. Four model variants (No-, Ex-, Inh-, and ExInh-learning) were
fitted with Bayesian hierarchical methods in a development version of the EMC2 R package
and compared with the DIC.

Table and figure numbers below refer to the article and its supplementary materials.

## Overview

### 1. Contents

**`EMC2_3.4.1.tar.gz`** — Source package of the development version of the EMC2 R
package (version 3.4.1) used to fit all models, built with `R CMD build`.

**`Study1/` and `Study2/`** — Each study folder has the same layout, with a
`behavioural/` and a `modeling/` folder.

**`FigureS1/`** — Figure S1 (posterior predictions by automation status and stimulus
type for both studies).

**`ExploringIndividualDifferences/`** — Participant-level model comparison and
subgroup analyses pooled across the two studies (Table S30, Figures S2–S3).

`StudyX/behavioural/`

- `data/` stores the trial-level data of the final sample before trial exclusions
  (`studyX_raw_data.csv`) and a codebook describing its variables (`codebook_studyX.md`).
  Data from excluded participants are not included; the exclusion criteria and the number
  of excluded participants are given in the codebook and the Participants section of
  each study.
- `studyX_behavioural_analyses.Rmd` applies the trial exclusions,
  computes descriptive statistics, fits the mixed-effects models of accuracy and RTs
  with follow-up contrasts, draws the behavioural figures, and writes the model input
  data to `../modeling/data/EMCdats.RData` (Study 1: Figures 4–5, Tables S1–S11;
  Study 2: Figures 11–12, Tables S13–S29).
- `figures/` stores the behavioural figures.

`StudyX/modeling/`

- `data/` stores the model input data (`EMCdats.RData`) and the trust questionnaire
  responses (`Trust.csv`).
- `img/` stores the contrast matrices used by the model designs (`exinhcm.RData` for
  the accumulation rates; `svexinhcm.RData` for their across-trial variability).
- `R/1-specify_contrasts.R` builds the contrast matrices saved in `img/`.
- `R/prepare_data.R` prepares the data for model fitting (learning signal,
  trial-progression covariate, exclusion of fast and missing responses) and defines
  the design functions; it is sourced by the four model scripts.
- `R/EMC_nolearning.R`, `R/EMC_adapt_onEx.R`, `R/EMC_adapt_onInh.R`, and
  `R/EMC_adapt_onExinh.R` specify the No-, Ex-, Inh-, and ExInh-learning models with
  their priors and parameter bounds, and save the initial (unfitted) samplers in
  `samples/`.
- `run_models.R` creates the four initial samplers (by running the model scripts in
  `R/`), fits them, and simulates their posterior predictives.
- `samples/` stores the fitted samplers (`sampler_<model>.RData`) and the posterior
  predictives (`pp_<model>_trialwisePar.RData`) created by `run_models.R`. These files
  are not included in the repository because of their size.
- `Modeling_analysis_studyX.Rmd` reads the fitted samplers and posterior predictives,
  checks convergence, compares the models, evaluates model fit, estimates the parameters and
  Bayes factors, plots the learning and adaptation dynamics, and estimates the
  correlations between trust and the automation-use effects (Study 1: Tables 3–4,
  Figures 6–9; Study 2: Tables 5–6, Figures 13–16).
- `figures/` stores the model-based figures.

`FigureS1/`

- `FigureS1_data_study1.csv` and `FigureS1_data_study2.csv` store the values plotted in
  Figure S1 (observed values and the posterior mean and 95% CI of the predicted values of
  accuracy and mean RT, by automation status and stimulus type). They are written by
  `Modeling_analysis_study1.Rmd` and `Modeling_analysis_study2.Rmd`.
- `FigureS1.R` combines the two files and draws `FigureS1.png`. Run it with
  `FigureS1/` as the working directory.

`ExploringIndividualDifferences/`

- `individual_differences.Rmd` computes the participant-level DICs of the four models
  in each study from the fitted samplers and assigns each participant to the model with
  the lowest DIC (Table S30). Participants from both studies are then pooled within each
  model subgroup, and their observed accuracy and RTs in the automation blocks (excluding
  the first 20 trials of each reliability phase) are compared with the posterior
  predictions of their best-fitting model (Figures S2–S3).
- `results/` (created when the R Markdown file is knitted) stores the participant-level DICs (`subject_DIC_study1.rds`,
  `subject_DIC_study2.rds`).
- `figures/` stores Figures S2 and S3.

### 2. Reproducing the Results

1. Install the development version of EMC2 from the repository root:

   ```r
   install.packages("EMC2_3.4.1.tar.gz", repos = NULL, type = "source")
   ```

   Installing from source requires a C++ compiler (Rtools on Windows; Xcode command
   line tools on macOS). The other R packages required are loaded at the top of each
   script.

2. **Behavioural analyses.** Knit `StudyX/behavioural/studyX_behavioural_analyses.Rmd`.
   This reproduces the behavioural results (as an HTML report) and creates
   `StudyX/modeling/data/EMCdats.RData`.

3. **Model fitting.** With `StudyX/modeling/` as the working directory, run
   `run_models.R`. It builds the contrast matrices, creates the four models with six
   chains each, fits them until R-hat is below 1.1 for all population-level and
   participant-level parameters with at least 5,000 draws per chain, and simulates
   200 posterior predictive data sets per model. The results are saved in
   `samples/`. Fitting takes several days per model.

4. **Model-based analyses.** Knit `StudyX/modeling/Modeling_analysis_studyX.Rmd`. It
   reads the files in `samples/` and reproduces the model-based results of that
   study. It also writes the data of Figure S1 to `FigureS1/`.

5. **Figure S1.** After step 4 for both studies, run `FigureS1/FigureS1.R` with
   `FigureS1/` as the working directory.

6. **Individual differences.** After step 3 for both studies, knit
   `ExploringIndividualDifferences/individual_differences.Rmd`. Computing the
   participant-level DICs takes several hours per study; the results are saved in
   `ExploringIndividualDifferences/results/` and reused in later runs.
