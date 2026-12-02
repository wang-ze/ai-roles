# ==============================================================================
# Box 1: Self-Contained R Tutorial for Diagnostic Gates and Human-Anchored
#        Calibration
#
# Companion to:
#   Wang, Z. (2026). Evaluating, Isolating, and Calibrating Artificial
#   Intelligence Roles in Psychological Research: A Practical Diagnostic
#   Framework.
#
# Requirements:
#   Standard R installation only (loads pre-installed packages `stats` and `MASS`).
#   Run with: Rscript code/box1_simulated_tutorial.R
#
# AI Code Disclosure:
#   The author used Google Gemini (Gemini 4 Carbon) and Anthropic Claude Code
#   (Claude Opus 5.5) to generate and refactor this R tutorial script, and
#   executed and verified all calculations and outputs.
# ==============================================================================

library(stats)
library(MASS)

set.seed(101)

# Step 1: Simulate a small study (N = 300 participants; n_anchor = 100 human-graded)
N_total   <- 300
n_anchor  <- 100
is_anchor <- sample(c(rep(TRUE, n_anchor), rep(FALSE, N_total - n_anchor)))
x_cond    <- rbinom(N_total, size = 1, prob = 0.5)              # 0 = control, 1 = treatment
y_true    <- 0.40 * x_cond + rnorm(N_total, sd = 1.0)           # True condition difference = 0.40
y_ai      <- y_true + 0.35 * x_cond + rnorm(N_total, sd = 0.55) # AI grader biased by condition
y_human   <- ifelse(is_anchor, y_true, NA_real_)                # Human grades on anchor subset

# Step 2 (Gate 1): Check verbatim overlap between new items and documented training items
clean_text   <- function(x) gsub("[^a-z0-9 ]", "", tolower(trimws(x)))
study_items  <- c("I enjoy lively social gatherings.", "I often feel overwhelmed by tasks.")
corpus_items <- c("I am the life of the party.", "I get chores done right away.")
cat("Gate 1 verbatim overlap proportion:",
    mean(clean_text(study_items) %in% clean_text(corpus_items)), "\n")

# Step 3 (Gate 2): Paired equivalence test (TOST) and human-anchored calibration
diff_scores <- y_ai[is_anchor] - y_human[is_anchor]
eq_bound    <- 0.20 * sd(y_human[is_anchor])
p_tost <- max(t.test(diff_scores, mu = -eq_bound, alternative = "greater")$p.value,
              t.test(diff_scores, mu =  eq_bound, alternative = "less")$p.value)
ci_90  <- t.test(diff_scores, conf.level = 0.90)$conf.int   # equivalence holds if this CI lies within the bounds
cat("Gate 2 TOST p-value:", round(p_tost, 3), "| Mean AI - human:", round(mean(diff_scores), 2),
    "| 90% CI:", round(ci_90, 2), "| Bounds (0.20 SD): +/-", round(eq_bound, 2), "\n")

cal_group_mean <- function(g) {
  a <- is_anchor & (x_cond == g); u <- (!is_anchor) & (x_cond == g)
  w_g <- sum(u) / (sum(a) + sum(u))
  lam <- w_g * cov(y_human[a], y_ai[a]) / var(y_ai[a])
  mean(y_human[a]) - lam * (mean(y_ai[a]) - mean(y_ai[u]))
}
true_est   <- mean(y_true[x_cond == 1]) - mean(y_true[x_cond == 0])
naive_est  <- mean(y_ai[x_cond == 1]) - mean(y_ai[x_cond == 0])
anchor_est <- cal_group_mean(1) - cal_group_mean(0)
w_share    <- (N_total - n_anchor) / N_total
r_anchor   <- cor(y_human[is_anchor], y_ai[is_anchor])
delta_neff <- n_anchor * (w_share * r_anchor^2) / (1 - w_share * r_anchor^2)
cat("Full-sample human effect:", round(true_est, 2),
    "| Unadjusted AI effect:", round(naive_est, 2),
    "| Anchored effect:", round(anchor_est, 2),
    "| Respondent equivalents gained:", round(delta_neff, 1), "\n")

# Step 4 (Gate 3): Synthetic-to-human variance ratios and cross-validated classifier AUC
Sigma_5 <- matrix(0.40, nrow = 5, ncol = 5); diag(Sigma_5) <- 1.0
Y_hum   <- mvrnorm(n = 120, mu = rep(3.0, 5), Sigma = Sigma_5)
Y_syn   <- mvrnorm(n = 120, mu = rep(3.2, 5), Sigma = 0.35 * Sigma_5)

var_ratios <- round(apply(Y_syn, 2, var) / apply(Y_hum, 2, var), 2)
X_all <- data.frame(rbind(Y_hum, Y_syn)); z_is_syn <- c(rep(0, 120), rep(1, 120))
folds <- sample(rep(1:5, length.out = length(z_is_syn))); p_syn <- numeric(length(z_is_syn))
for (k in 1:5) {
  qda_fit <- qda(X_all[folds != k, ], grouping = z_is_syn[folds != k])
  p_syn[folds == k] <- predict(qda_fit, newdata = X_all[folds == k, ])$posterior[, "1"]
}
auc_c2st <- (sum(rank(p_syn)[z_is_syn == 1]) - 120 * 121 / 2) / (120 * 120)
cat("Gate 3 variance ratios:", var_ratios,
    "| Cross-validated classifier AUC:", round(auc_c2st, 2), "\n")

# Step 5: Compare item-correlation priors against statistical shrinkage without AI
F1 <- c(1, 1, 1, -1, -1, 0, 0, 0, 0, 0); F2 <- c(0, 0, 0, 0, 0, 1, 1, 1, -1, -1)
Sigma_10   <- 0.45 * (outer(F1, F1) + outer(F2, F2)); diag(Sigma_10) <- 1.0
R_pilot    <- cor(mvrnorm(n = 25, mu = rep(3, 10), Sigma = Sigma_10))
T_unsigned <- matrix(0.55, nrow = 10, ncol = 10); diag(T_unsigned) <- 1.0
T_signed   <- 0.35 * (outer(F1, F1) + outer(F2, F2)); diag(T_signed) <- 1.0

R_unsigned <- 0.75 * R_pilot + 0.25 * T_unsigned
R_no_ai    <- 0.75 * R_pilot + 0.25 * diag(10)
R_signed   <- 0.75 * R_pilot + 0.25 * T_signed

off  <- upper.tri(Sigma_10)
rmse <- function(M) round(sqrt(mean((M[off] - Sigma_10[off])^2)), 3)
cat("Off-diagonal RMSE | Unsigned AI:", rmse(R_unsigned), "| Raw pilot:", rmse(R_pilot),
    "| No-AI shrinkage:", rmse(R_no_ai), "| Signed AI:", rmse(R_signed), "\n")
