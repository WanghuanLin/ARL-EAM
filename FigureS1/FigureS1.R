# Figure S1: posterior predictions by automation status and stimulus type, Studies 1 and 2.
#
# Inputs (written by Study1/modeling/Modeling_analysis_study1.Rmd and Study2/modeling/Modeling_analysis_study2.Rmd):
#   FigureS1_data_study1.csv, FigureS1_data_study2.csv
#   Columns: measure (Accuracy / RT), Stimulus, auto_trial, postmn_stat, lower, upper
#   (posterior mean and 95% CI of the predicted value) and stat (observed value).
# Output: FigureS1.png (in this folder). Run this script from this folder.

library(dplyr)
library(ggplot2)
library(patchwork)

figS1_data <- bind_rows(
  "Study 1" = read.csv("FigureS1_data_study1.csv"),
  "Study 2" = read.csv("FigureS1_data_study2.csv"),
  .id = "study"
) %>%
  mutate(
    Stimulus   = factor(Stimulus, levels = c("Conflict", "Non-conflict")),
    auto_trial = factor(auto_trial, levels = c("Manual", "Correct Advice", "Incorrect Advice"))
  )

# One block of panels (rows: studies; columns: stimulus type) for one measure.
# Predicted data: black points with 95% CIs joined by a dashed line; observed data: white circles.
plot_measure <- function(measure_name, y_limits, y_breaks, y_accuracy) {
  figS1_data %>%
    filter(measure == measure_name) %>%
    ggplot(aes(auto_trial, postmn_stat)) +
    geom_line(aes(group = 1), colour = "grey65", linewidth = 0.6, linetype = "dashed") +
    geom_point(aes(shape = "Predicted Data"), size = 7, colour = "black") +
    geom_errorbar(aes(ymin = lower, ymax = upper), width = 0.5, linewidth = 1) +
    geom_point(aes(y = stat, shape = "Observed Data"), size = 7, stroke = 0.8,
               colour = "grey50", fill = "white") +
    scale_shape_manual(name = NULL,
                       values = c("Observed Data" = 21, "Predicted Data" = 16),
                       breaks = c("Observed Data", "Predicted Data")) +
    scale_x_discrete(labels = c("Manual" = "Manual",
                                "Correct Advice" = "Correct\nAdvice",
                                "Incorrect Advice" = "Incorrect\nAdvice")) +
    scale_y_continuous(breaks = y_breaks, labels = scales::label_number(accuracy = y_accuracy)) +
    coord_cartesian(ylim = y_limits) +
    facet_grid(study ~ Stimulus) +
    labs(x = "Automation Status", y = NULL) +
    theme_bw() +
    theme(
      text = element_text(size = 24),
      panel.grid = element_blank(),
      axis.text = element_text(size = 24),
      axis.text.x = element_text(size = 20, colour = "black"),
      strip.text.x = element_text(size = 28),
      strip.text.y = element_text(size = 20, angle = -90),
      strip.background.y = element_blank(),
      legend.position = "top",
      legend.text = element_text(size = 24)
    )
}

p_acc <- plot_measure("Accuracy",
                      y_limits = c(0.48, 0.93), y_breaks = seq(0.5, 0.9, 0.1), y_accuracy = 0.1)
p_rt  <- plot_measure("RT",
                      y_limits = c(1.97, 3.03), y_breaks = seq(2, 3, 0.25), y_accuracy = 0.01)

# Block titles, placed between the shared legend (top) and each block of panels
block_title <- function(label) wrap_elements(grid::textGrob(label, gp = grid::gpar(fontsize = 24)))

figure_S1 <- block_title("Accuracy") / p_acc / plot_spacer() /
  block_title("Mean RT (s) for correct responses") / p_rt +
  plot_layout(heights = c(0.09, 1, 0.08, 0.09, 1), guides = "collect") &
  theme(legend.position = "top")

ggsave("FigureS1.png", figure_S1, width = 12, height = 16, dpi = 600)
