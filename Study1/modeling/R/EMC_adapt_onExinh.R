library(EMC2)   # development version of EMC2 (needed for the exp_decr_norm kernel)

source("R/prepare_data.R")

# ---- Model settings used in the paper ----------------------------------------------
# Threshold practice trend (Equation 4): exp_decr_norm kernel on B with covariate
# trialsfull (0 = start, 1 = end of the experiment):
#   B_t = B + B.w * (exp(-d * t) - exp(-d)) / (1 - exp(-d)),  d = exp(B.d_ed)
# B is the threshold at the end of the experiment and B.w the total drop.
# Bounds (natural scale; values outside are rejected by the likelihood):
#   learning rate alpha: [0.005, 0.995];  decay rate d: [0.25, 10]
bounds_minmax <- cbind(alpha = c(0.005, 0.995), B.d_ed = c(0.25, 10))


# Practice/fatigue trend on B; one delta-rule kernel learning automation reliability,
# feeding both excitation and inhibition (shared Q0 and alpha)
k_rel <- make_kernel("autorel", "delta")
dynamic <- make_trend(make_base("B", "lin", make_kernel("trialsfull", "exp_decr_norm")),
                      make_base("v_SlRex", "centered", k_rel),
                      make_base("v_SlRinh", "centered", k_rel),
                      shared = list(Q0 = "v_SlRex.q0",
                                    alpha = "v_SlRex.alpha"))

get_trend_pnames(dynamic)


design_adaptive <- design(model=LBA,
                          data=EMCdats,

                          functions=list(
                            SlR   = SlR,
                            svSlR = svSlR
                          ),

                          contrasts = list(
                            SlR=exinhcm,
                            svSlR=svexinhcm),

                          trend=dynamic,
                          matchfun=match_fun,

                          formula=list(
                            v~SlR,
                            B ~ lR*cond,
                            A ~ 1,
                            t0 ~ 1,
                            sv ~ lM + svSlR),

                          constants=c(sv=log(1),v=0, Q0=0.9,
                                      v_SlRex=0,v_SlRinh=0
                          ),
                          transform=list(func=c(B="identity", "B.w"= "exp",
                                                "v_SlRex.w" = "exp",
                                                "v_SlRinh.w" = "exp")
                          ),
                          bound = list(minmax = bounds_minmax)
)




p_vector <- sampled_pars(design_adaptive, doMap=FALSE)

p_vector["t0"] <- log(0.4)

p_vector["v_SlRMcC"] <- 1
p_vector["v_SlRMnN"] <- 1

p_vector["A"] <- log(2.5)

p_vector["B"] <- 2
p_vector["B.w"] <- 1
p_vector["alpha"] <- -1.5
p_vector["B.d_ed"] <- 0.5


p_vector["v_SlRex.w"] <- log(0.5)
p_vector["v_SlRinh.w"] <- log(0.5)

stopifnot(identical(names(p_vector), names(sampled_pars(design_adaptive, doMap=FALSE))))

# Prior SDs of the population means: 2 for the accumulation-rate terms (v_SlR...), 1 otherwise
psd <- setNames(rep(1, length(p_vector)), names(p_vector))
psd[grepl("^v_SlR[^.]*$", names(psd))] <- 2

# Scale of the half-t prior on the between-participant SDs: EMC2 default 0.3,
# and 0.1 for the weakly identified decay rate B.d_ed
prior_A <- setNames(rep(0.3, length(p_vector)), names(p_vector))
prior_A["B.d_ed"] <- 0.1

cbind(p_vector, psd, A = prior_A)


prior_adaptive <- prior(design_adaptive, pmean = p_vector, psd = psd, A = prior_A)
emc <- make_emc(EMCdats, design_adaptive, prior=prior_adaptive,
                compress=FALSE, rt_resolution = 1e-12, n_chains = 6)
save(emc,file="samples/sampler_adapt_onExinh.RData")
