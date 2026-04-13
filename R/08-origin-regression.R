# 08-origin-regression.R
# Linear probability model: detection ~ origin + progressively richer FEs.
# Shows how much origin variation survives after controlling for food type,
# year, and organic status.

library(data.table)
library(collapse)
library(fixest)
library(ggplot2)

dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)

# -- Load and prep sample-level data -----------------------------------------
dt <- readRDS("data/clean/residues_combined.rds")
dt[, detected := `PESTICIDE RESIDUE` != "NON-DETECT" & !is.na(`PESTICIDE RESIDUE`)]

# Collapse to sample level (one row per LABORATORY NUMBER)
samples <- dt[, .(
  any_detect = as.integer(any(detected)),
  origin     = `STATE OR COUNTRY OF ORIGIN`[1],
  commodity  = COMMODITY[1],
  year       = year[1],
  organic    = fifelse(ORGANIC[1] == "YES", 1L, 0L, na = 0L)
), by = `LABORATORY NUMBER`]

# Filter to origins with >= 50 samples
origin_n <- samples[, .N, by = origin]
keep_origins <- origin_n[N >= 50, origin]
samples <- samples[origin %in% keep_origins & !is.na(origin)]

cat("Sample-level data:", nrow(samples), "observations,",
    uniqueN(samples$origin), "origins,",
    uniqueN(samples$commodity), "commodities\n")

# -- Regressions -------------------------------------------------------------
# Model 1: origin only
m1 <- feols(any_detect ~ i(origin, ref = "United States"), data = samples)

# Model 2: origin + commodity FEs
m2 <- feols(any_detect ~ i(origin, ref = "United States") | commodity,
            data = samples)

# Model 3: origin + commodity + year FEs
m3 <- feols(any_detect ~ i(origin, ref = "United States") | commodity + year,
            data = samples)

# Model 4: origin + commodity + year FEs + organic control
m4 <- feols(any_detect ~ i(origin, ref = "United States") + organic |
              commodity + year, data = samples)

cat("\n=== Model comparison ===\n")
etable(m1, m2, m3, m4,
       headers = c("Origin only", "+ Commodity", "+ Year", "+ Organic"))

# -- Extract origin coefficients ---------------------------------------------
extract_origin_coefs <- function(model, label) {
  ct <- as.data.table(coeftable(model), keep.rownames = "term")
  setnames(ct, c("term", "estimate", "se", "tval", "pval"))
  ct <- ct[grepl("^origin::", term)]
  ct[, origin := gsub("^origin::", "", term)]
  ct[, `:=`(ci_lo = estimate - 1.96 * se,
            ci_hi = estimate + 1.96 * se,
            model = label)]
  ct
}

coefs_m1 <- extract_origin_coefs(m1, "(1) Origin only")
coefs_m2 <- extract_origin_coefs(m2, "(2) + Commodity FE")
coefs_m3 <- extract_origin_coefs(m3, "(3) + Year FE")
coefs_m4 <- extract_origin_coefs(m4, "(4) + Organic")

coefs_all <- rbindlist(list(coefs_m1, coefs_m2, coefs_m3, coefs_m4))

# -- Plot origin coefficients ------------------------------------------------
coefs_all[, model := factor(model, levels = c("(1) Origin only",
                                               "(2) + Commodity FE",
                                               "(3) + Year FE",
                                               "(4) + Organic"))]

# Order by unconditional estimate
origin_order <- coefs_m1[order(estimate), origin]
coefs_all[, origin := factor(origin, levels = origin_order)]

p_origin <- ggplot(coefs_all, aes(x = origin, y = estimate,
                                   color = model, shape = model)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey50") +
  geom_point(position = position_dodge(width = 0.6), size = 2.2) +
  geom_errorbar(aes(ymin = ci_lo, ymax = ci_hi),
                position = position_dodge(width = 0.6), width = 0.3,
                linewidth = 0.4) +
  coord_flip() +
  scale_color_manual(values = c("steelblue", "darkorange",
                                 "forestgreen", "firebrick")) +
  scale_shape_manual(values = c(16, 17, 15, 18)) +
  scale_y_continuous(labels = scales::percent_format()) +
  labs(x = NULL,
       y = "PP difference in detection rate (ref: United States)",
       title = "Origin effects on pesticide detection",
       subtitle = "Progressive controls: commodity, year, and organic status",
       color = NULL, shape = NULL) +
  theme_minimal(base_size = 11) +
  theme(legend.position = "bottom",
        plot.title = element_text(face = "bold"))

ggsave("output/figures/origin_regression_coefs.png", p_origin,
       width = 10, height = 6, dpi = 200)
cat("\nSaved output/figures/origin_regression_coefs.png\n")

# -- Save regression table ---------------------------------------------------
etable(m1, m2, m3, m4,
       headers = c("Origin only", "+ Commodity", "+ Year", "+ Organic"),
       file = "output/tables/origin_regression.tex", replace = TRUE)
cat("Saved output/tables/origin_regression.tex\n")
