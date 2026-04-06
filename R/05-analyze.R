# 05-analyze.R
# Descriptive analysis of the harmonized CDPR pesticide residue data.
# Produces tables and figures across six themes.

library(data.table)
library(collapse)
library(ggplot2)

dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)
dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)

# -- Load data -------------------------------------------------------------
dt <- readRDS("data/clean/residues_combined.rds")
cat("Loaded", nrow(dt), "rows,", ncol(dt), "columns\n\n")

# Derived columns
dt[, detected := `PESTICIDE RESIDUE` != "NON-DETECT" &
     !is.na(`PESTICIDE RESIDUE`)]
dt[, residue_ppm := as.numeric(`RESIDUE AMOUNT (PPM)`)]
dt[, sample_month := as.integer(format(`SAMPLE DATE`, "%m"))]
dt[, sample_year := year]

# =========================================================================
# 5a. Foods sampled
# =========================================================================
cat("=== 5a. Foods sampled ===\n")

# Counts by commodity
food_counts <- dt[, .(n_records = .N,
                      n_samples = uniqueN(`LABORATORY NUMBER`)),
                  by = COMMODITY]
setorder(food_counts, -n_samples)

fwrite(food_counts, "output/tables/food_counts.csv")
cat("Top 10 commodities by sample count:\n")
print(head(food_counts, 10))

# Origin geography
origin_counts <- dt[, .(n_records = .N,
                        n_samples = uniqueN(`LABORATORY NUMBER`)),
                    by = `STATE OR COUNTRY OF ORIGIN`]
setorder(origin_counts, -n_samples)
fwrite(origin_counts, "output/tables/origin_counts.csv")

# Classify domestic vs imported
dt[, domestic := fifelse(
  grepl("California|United States|USA|U\\.S\\.", `STATE OR COUNTRY OF ORIGIN`,
        ignore.case = TRUE) |
  `STATE OR COUNTRY OF ORIGIN` %in% state.name,
  "Domestic", "Imported")]
dt[is.na(`STATE OR COUNTRY OF ORIGIN`), domestic := NA_character_]

dom_summary <- dt[!is.na(domestic),
                  .(n_samples = uniqueN(`LABORATORY NUMBER`)),
                  by = .(year, domestic)]
fwrite(dom_summary, "output/tables/domestic_vs_imported.csv")

p_origin <- ggplot(dom_summary, aes(x = factor(year), y = n_samples,
                                     fill = domestic)) +
  geom_col(position = "dodge") +
  labs(x = "Year", y = "Number of samples", fill = "Origin",
       title = "Sample counts: domestic vs. imported") +
  theme_minimal()
ggsave("output/figures/domestic_vs_imported.png", p_origin,
       width = 7, height = 4, dpi = 200)

# =========================================================================
# 5b. Pesticide detections
# =========================================================================
cat("\n=== 5b. Pesticide detections ===\n")

# Detection rate by commodity (at sample level)
sample_det <- dt[, .(any_detect = any(detected)), by = .(year, COMMODITY,
                                                          `LABORATORY NUMBER`)]
det_rate <- sample_det[, .(n_samples = .N,
                           n_detected = sum(any_detect),
                           det_rate = mean(any_detect)),
                       by = COMMODITY]
setorder(det_rate, -n_samples)
fwrite(det_rate, "output/tables/detection_rate_by_commodity.csv")
cat("Detection rates (top 10 commodities):\n")
print(head(det_rate, 10))

# Residue concentration distribution (conditional on detection)
det_only <- dt[detected == TRUE & !is.na(residue_ppm) & residue_ppm > 0]

p_resid <- ggplot(det_only, aes(x = residue_ppm)) +
  geom_histogram(bins = 50, fill = "steelblue", color = "white") +
  scale_x_log10() +
  labs(x = "Residue amount (PPM, log scale)", y = "Count",
       title = "Distribution of detected residue concentrations") +
  theme_minimal()
ggsave("output/figures/residue_distribution.png", p_resid,
       width = 7, height = 4, dpi = 200)

# Top pesticides
top_pest <- dt[detected == TRUE, .(n_detections = .N), by = `PESTICIDE RESIDUE`]
setorder(top_pest, -n_detections)
fwrite(top_pest, "output/tables/top_pesticides.csv")

p_top <- ggplot(head(top_pest, 20),
                aes(x = reorder(`PESTICIDE RESIDUE`, n_detections),
                    y = n_detections)) +
  geom_col(fill = "steelblue") +
  coord_flip() +
  labs(x = NULL, y = "Number of detections",
       title = "Top 20 most frequently detected pesticides") +
  theme_minimal()
ggsave("output/figures/top_pesticides.png", p_top,
       width = 8, height = 6, dpi = 200)

# Exceedance: where tolerance is numeric, check if residue > tolerance
dt[, tolerance_num := suppressWarnings(as.numeric(`U.S. EPA TOLERANCE`))]
exceed <- dt[!is.na(tolerance_num) & !is.na(residue_ppm) & detected == TRUE,
             .(n = .N,
               n_exceed = sum(residue_ppm > tolerance_num),
               pct_exceed = round(100 * mean(residue_ppm > tolerance_num), 2))]
cat("\nExceedance summary (where tolerance is numeric):\n")
print(exceed)
fwrite(exceed, "output/tables/exceedance_summary.csv")

# =========================================================================
# 5c. Multi-residue patterns
# =========================================================================
cat("\n=== 5c. Multi-residue patterns ===\n")

n_pest_per_sample <- dt[detected == TRUE,
                        .(n_pesticides = uniqueN(`PESTICIDE RESIDUE`)),
                        by = .(`LABORATORY NUMBER`, year)]

cat("Distribution of pesticides per sample (among samples with any detection):\n")
print(n_pest_per_sample[, .(min = min(n_pesticides),
                            median = fmedian(n_pesticides),
                            mean = round(fmean(n_pesticides), 1),
                            max = max(n_pesticides),
                            n_samples = .N)])

p_multi <- ggplot(n_pest_per_sample, aes(x = n_pesticides)) +
  geom_histogram(binwidth = 1, fill = "darkorange", color = "white") +
  labs(x = "Number of distinct pesticides detected per sample",
       y = "Count of samples",
       title = "Multi-residue co-detections per sample") +
  theme_minimal()
ggsave("output/figures/multi_residue.png", p_multi,
       width = 7, height = 4, dpi = 200)

# Flag high co-detection outliers
high_codet <- n_pest_per_sample[n_pesticides >= 10]
if (nrow(high_codet) > 0) {
  cat(sprintf("\nSamples with 10+ pesticides detected: %d\n", nrow(high_codet)))
  fwrite(high_codet, "output/tables/high_codetection_samples.csv")
}

# =========================================================================
# 5d. Sample locations
# =========================================================================
cat("\n=== 5d. Sample locations ===\n")

# Store type counts
site_type <- dt[, .(n_samples = uniqueN(`LABORATORY NUMBER`)),
                by = `COLLECTION SITE TYPE`]
setorder(site_type, -n_samples)
fwrite(site_type, "output/tables/site_type_counts.csv")
cat("Collection site types:\n")
print(site_type)

# City counts
city_counts <- dt[!is.na(`COLLECTION SITE CITY`) & `COLLECTION SITE CITY` != "",
                  .(n_samples = uniqueN(`LABORATORY NUMBER`)),
                  by = `COLLECTION SITE CITY`]
setorder(city_counts, -n_samples)
fwrite(city_counts, "output/tables/city_counts.csv")
cat("\nTop 10 cities:\n")
print(head(city_counts, 10))

# =========================================================================
# 5e. Time patterns
# =========================================================================
cat("\n=== 5e. Time patterns ===\n")

# Samples per month (seasonality)
monthly <- dt[, .(n_samples = uniqueN(`LABORATORY NUMBER`)),
              by = .(year, sample_month)]

p_season <- ggplot(monthly, aes(x = sample_month, y = n_samples,
                                color = factor(year))) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 1.5) +
  scale_x_continuous(breaks = 1:12, labels = month.abb) +
  labs(x = "Month", y = "Number of samples", color = "Year",
       title = "Seasonality of sampling") +
  theme_minimal()
ggsave("output/figures/seasonality.png", p_season,
       width = 8, height = 4, dpi = 200)

# Yearly totals
yearly <- dt[, .(n_samples = uniqueN(`LABORATORY NUMBER`),
                 n_records = .N),
             by = year]
cat("\nYearly totals:\n")
print(yearly)
fwrite(yearly, "output/tables/yearly_totals.csv")

# =========================================================================
# 5f. Data quality checks
# =========================================================================
cat("\n=== 5f. Data quality checks ===\n")

# Negative or implausible residue values
neg_resid <- dt[!is.na(residue_ppm) & residue_ppm < 0, .N]
cat(sprintf("Negative residue values: %d\n", neg_resid))

high_resid <- dt[!is.na(residue_ppm) & residue_ppm > 1000, .N]
cat(sprintf("Residue values > 1000 PPM: %d\n", high_resid))

# Concentration quantiles
cat("\nResidue amount quantiles (detected only):\n")
qs <- quantile(det_only$residue_ppm, probs = c(0, 0.25, 0.5, 0.75, 0.9,
                                                 0.95, 0.99, 1), na.rm = TRUE)
print(round(qs, 4))

# Detection rate by food × year cross-tab
det_food_year <- sample_det[, .(det_rate = round(mean(any_detect), 3)),
                            by = .(COMMODITY, year)]
det_food_year_wide <- dcast(det_food_year, COMMODITY ~ year,
                            value.var = "det_rate")
# Keep commodities with at least 50 samples total
big_commodities <- food_counts[n_samples >= 50, COMMODITY]
det_food_year_wide <- det_food_year_wide[COMMODITY %in% big_commodities]
fwrite(det_food_year_wide, "output/tables/detection_rate_food_x_year.csv")

# Organic vs conventional
org_det <- dt[!is.na(ORGANIC) & ORGANIC != "",
              .(any_detect = any(detected)),
              by = .(ORGANIC, `LABORATORY NUMBER`)]
org_summary <- org_det[, .(n_samples = .N,
                           det_rate = round(mean(any_detect), 3)),
                       by = ORGANIC]
cat("\nDetection rate by organic status:\n")
print(org_summary)
fwrite(org_summary, "output/tables/organic_detection_rate.csv")

cat("\n=== Analysis complete ===\n")
cat("Figures saved to output/figures/\n")
cat("Tables saved to output/tables/\n")
