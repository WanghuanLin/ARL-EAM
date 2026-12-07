library(stringr)

S        <- c("n", "c")
cond     <- c("MANUAL", "AUTO")
failtrial <- c("nonf", "fail")
Rlevels  <- c("N","C")

# Contrast matrices for the accumulation rates (exinhcm) and accumulation-rate variability (svexinhcm).
# Rows: design cells (response accumulator x stimulus x block type x advice correctness).
Manual_RowNames <- as.vector(
  outer(
    outer(Rlevels, S, paste0),
    "MANUAL", paste0
  )
)  

Auto_RowNames <- as.vector(
  outer(
    outer(
      outer(Rlevels, S, paste0),
      "AUTO", paste0
    ),
    failtrial, paste0
  )
) 

AutoV_RowNames <- c(Manual_RowNames, Auto_RowNames) 

# Columns: four manual match/mismatch rates, automation excitation and inhibition
exinhcm <- matrix(0, nrow = length(AutoV_RowNames), ncol = 6,
                  dimnames = list(AutoV_RowNames,
                                  c("McC","McN","MnN","MnC","ex","inh")))

# Manual rates: column "M<stimulus><response>" applies to every cell with that
# stimulus and response accumulator
Mans <- colnames(exinhcm)[
  grepl("M", colnames(exinhcm))
]

for(i in Mans){
  stimi <- str_sub(i, start=2, end=2)
  ri <- str_sub(i, start=3, end=3)
  
  for (j in rownames(exinhcm)){
    stimj <- str_sub(j, start=2, end=2)
    Rj <- str_sub(j, start=1, end=1)
    
    
    if (stimi==stimj & ri==Rj) {
      exinhcm[j,i] <- 1
    }
    
  }
  
}

# Automation: the accumulator favoured by the advice is excited, the other is inhibited
for (j in rownames(exinhcm)){
  stimj <- str_sub(j, start=2, end=2)
  Rj <- str_sub(j, start=1, end=1)
  condj <- str_sub(j, start=3, end=6)
  failj <- str_sub(j, start=-4, end=-1)
  
  # Correct accumulator, correct advice: excitation
  if (stimj==tolower(Rj) & condj=="AUTO" & failj=="nonf") {
    exinhcm[j,"ex"] <- 1
  }
  
  # Correct accumulator, incorrect advice: inhibition
  if (stimj==tolower(Rj) & condj=="AUTO" & failj=="fail") {
    exinhcm[j,"inh"] <- -1
  }
  
  # Incorrect accumulator, correct advice: inhibition
  if (stimj!=tolower(Rj) & condj=="AUTO"& failj=="nonf") {
    exinhcm[j,"inh"] <- -1
  }
  
  # Incorrect accumulator, incorrect advice: excitation
  if (stimj!=tolower(Rj) & condj=="AUTO"& failj=="fail") {
    exinhcm[j,"ex"] <- 1
  }
  
}

save(exinhcm, file="img/exinhcm.RData")

# Accumulation-rate variability: same excitation/inhibition cells, inhibition coded positively
svexinhcm <- exinhcm
svexinhcm[,"inh"] <- svexinhcm[,"inh"]*-1
svexinhcm <- svexinhcm[,c("ex", "inh")]
svexinhcm

save(svexinhcm, file="img/svexinhcm.RData")
