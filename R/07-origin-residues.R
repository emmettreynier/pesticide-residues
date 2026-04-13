# 07-origin-residues.R
# Detection rates and conditional concentrations by food origin.
# Produces a two-panel figure for the slide deck.

library(data.table)
library(collapse)
library(ggplot2)

dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)

# -- Load data ---------------------------------------------------------------
dt <- readRDS("data/clean/residues_combined.rds")
dt[, detected := `PESTICIDE RESIDUE` != "NON-DETECT" & !is.na(`PESTICIDE RESIDUE`)]
dt[, residue_ppm := as.numeric(`RESIDUE AMOUNT (PPM)`)]

# -- Filter to origins with >= 50 samples ------------------------------------
origin_n <- dt[, .(n_samples = uniqueN(`LABORATORY NUMBER`)),
               by = `STATE OR COUNTRY OF ORIGIN`]
keep_origins <- origin_n[n_samples >= 50, `STATE OR COUNTRY OF ORIGIN`]
dt_sub <- dt[`STATE OR COUNTRY OF ORIGIN` %in% keep_origins]

# -- Panel A: Detection rate by origin (sample level) ------------------------
sample_det <- dt_sub[, .(any_detect = any(detected)),
                     by = .(`STATE OR COUNTRY OF ORIGIN`, `LABORATORY NUMBER`)]

det_by_origin <- sample_det[, .(
  n_samples  = .N,
  n_detected = sum(any_detect),
  det_rate   = mean(any_detect)
), by = `STATE OR COUNTRY OF ORIGIN`]

# Wilson confidence interval for proportions
det_by_origin[, `:=`(
  ci_lo = (det_rate + qnorm(0.025)^2 / (2 * n_samples) +
           qnorm(0.025) * sqrt((det_rate * (1 - det_rate) +
           qnorm(0.025)^2 / (4 * n_samples)) / n_samples)) /
          (1 + qnorm(0.025)^2 / n_samples),
  ci_hi = (det_rate + qnorm(0.975)^2 / (2 * n_samples) +
           qnorm(0.975) * sqrt((det_rate * (1 - det_rate) +
           qnorm(0.975)^2 / (4 * n_samples)) / n_samples)) /
          (1 + qnorm(0.975)^2 / n_samples)
)]

setorder(det_by_origin, det_rate)
det_by_origin[, origin_f := factor(`STATE OR COUNTRY OF ORIGIN`,
                                    levels = `STATE OR COUNTRY OF ORIGIN`)]

p_det <- ggplot(det_by_origin, aes(x = origin_f, y = det_rate)) +
  geom_point(size = 2.5, color = "steelblue") +
  geom_errorbar(aes(ymin = ci_lo, ymax = ci_hi), width = 0.3,
                color = "steelblue", linewidth = 0.5) +
  geom_text(aes(label = paste0("n=", n_samples)), hjust = -0.3,
            size = 2.5, color = "grey40") +
  coord_flip() +
  scale_y_continuous(labels = scales::percent_format(), limits = c(0, 1.05)) +
  labs(x = NULL, y = "Detection rate",
       title = "A. Share of samples with any pesticide detected") +
  theme_minimal(base_size = 11) +
  theme(plot.title = element_text(face = "bold", size = 11))

# -- Panel B: Median concentration conditional on detection -------------------
cond_resid <- dt_sub[detected == TRUE & !is.na(residue_ppm) & residue_ppm > 0,
                     .(median_ppm    = fmedian(residue_ppm),
                       mean_ppm     = fmean(residue_ppm),
                       p25          = fquantile(residue_ppm, 0.25),
                       p75          = fquantile(residue_ppm, 0.75),
                       n_detections = .N),
                     by = `STATE OR COUNTRY OF ORIGIN`]

setorder(cond_resid, median_ppm)
cond_resid[, origin_f := factor(`STATE OR COUNTRY OF ORIGIN`,
                                 levels = `STATE OR COUNTRY OF ORIGIN`)]

p_conc <- ggplot(cond_resid, aes(x = origin_f, y = median_ppm)) +
  geom_point(size = 2.5, color = "darkorange") +
  geom_errorbar(aes(ymin = p25, ymax = p75), width = 0.3,
                color = "darkorange", linewidth = 0.5) +
  coord_flip() +
  scale_y_log10(labels = scales::comma_format()) +
  labs(x = NULL, y = "Residue (PPM, log scale)",
       title = "B. Concentration conditional on detection (median, IQR)") +
  theme_minimal(base_size = 11) +
  theme(plot.title = element_text(face = "bold", size = 11))

# -- Combine panels -----------------------------------------------------------
p_combined <- patchwork::wrap_plots(p_det, p_conc, ncol = 2)

ggsave("output/figures/origin_detection_and_concentration.png", p_combined,
       width = 14, height = 6, dpi = 200)

cat("Saved output/figures/origin_detection_and_concentration.png\n")

# -- Save table ---------------------------------------------------------------
out <- merge(det_by_origin[, .(origin = `STATE OR COUNTRY OF ORIGIN`,
                               n_samples, det_rate, ci_lo, ci_hi)],
             cond_resid[, .(origin = `STATE OR COUNTRY OF ORIGIN`,
                            median_ppm, mean_ppm, p25, p75, n_detections)],
             by = "origin", all = TRUE)
setorder(out, -n_samples)
fwrite(out, "output/tables/origin_detection_and_concentration.csv")
cat("Saved output/tables/origin_detection_and_concentration.csv\n")
