# 04-harmonize.R
# Standardize column names/types across 2020-2023, combine into one file.
# Output: data/clean/residues_combined.rds, .csv, and a validation log.

library(readxl)
library(data.table)

# -- Read each year --------------------------------------------------------

read_year <- function(yr) {
  f <- file.path("data/raw", paste0("residues_", yr, ".xlsx"))

  if (yr == 2023) {
    dt <- as.data.table(read_excel(f, skip = 1))
  } else {
    dt <- as.data.table(read_excel(f))
  }

  # Drop sentinel "End of Spreadsheet" row (shows up as NA in SAMPLE DATE)
  dt <- dt[!is.na(`SAMPLE DATE`)]

  # Recode "No Data" in PESTICIDE RESIDUE to "NON-DETECT" (2020-2022 only;
  # these have residue amount = 0 and represent non-detections)
  n_nodata <- dt[`PESTICIDE RESIDUE` == "No Data", .N]
  if (n_nodata > 0) cat("  recoding", n_nodata, "'No Data' rows to NON-DETECT\n")
  dt[`PESTICIDE RESIDUE` == "No Data", `PESTICIDE RESIDUE` := "NON-DETECT"]

  raw_nrow <- nrow(dt)
  cat(yr, ": read", raw_nrow, "rows,", ncol(dt), "columns\n")

  # Standardize column names to a common schema
  # Core columns present in all years (possibly with name variants):
  #   SAMPLE DATE, LABORATORY NUMBER, COMMODITY, PESTICIDE RESIDUE,
  #   RESIDUE AMOUNT (PPM), U.S. EPA TOLERANCE, REPORTING LIMIT / DETECT_LIMIT,
  #   ORGANIC, COLLECTION SITE TYPE, COLLECTION SITE, COLLECTION SITE CITY,
  #   STATE OR COUNTRY OF ORIGIN, GROWER CITY, county (various names)

  # Rename variants
  if ("COUNTY_NAME" %in% names(dt)) setnames(dt, "COUNTY_NAME", "COUNTY")
  if ("COUNTY NAME" %in% names(dt)) setnames(dt, "COUNTY NAME", "COUNTY")
  if ("COLLECTION SITE COUNTY" %in% names(dt)) {
    setnames(dt, "COLLECTION SITE COUNTY", "COUNTY")
  }
  if ("COLLECTION SITE -TYPE" %in% names(dt)) {
    setnames(dt, "COLLECTION SITE -TYPE", "COLLECTION SITE TYPE")
  }
  if ("DETECT_LIMIT" %in% names(dt)) {
    setnames(dt, "DETECT_LIMIT", "REPORTING LIMIT")
  }

  # Drop junk columns (2020 "No Data" columns)
  junk <- grep("^No Data", names(dt), value = TRUE)
  if (length(junk) > 0) dt[, (junk) := NULL]

  # Add year column
  dt[, year := as.integer(yr)]

  # Select and order common columns (keep extras as-is for now)
  core <- c("year", "SAMPLE DATE", "LABORATORY NUMBER", "COMMODITY",
            "PESTICIDE RESIDUE", "RESIDUE AMOUNT (PPM)", "U.S. EPA TOLERANCE",
            "REPORTING LIMIT", "ORGANIC", "COLLECTION SITE TYPE",
            "COLLECTION SITE", "COLLECTION SITE CITY", "COUNTY",
            "STATE OR COUNTRY OF ORIGIN")

  # Some columns may be missing in some years — add as NA
  for (col in core) {
    if (!col %in% names(dt)) dt[, (col) := NA_character_]
  }

  # Extra columns that exist in some years — keep if present, add as NA if not
  extras <- c("COLLECTION SITE ADDRESS", "GROWER CITY",
              "DISTRICT", "SAMPLE TYPE", "CASE NUMBER", "BRANDNAME",
              "COLLECTION SITE ZIP CODE", "HEALTH RISK")
  for (col in extras) {
    if (!col %in% names(dt)) dt[, (col) := NA_character_]
  }

  # Select only the columns we want, in order
  dt <- dt[, c(core, extras), with = FALSE]

  list(dt = dt, raw_nrow = raw_nrow)
}

years <- 2020:2023
results <- lapply(years, read_year)
names(results) <- years

raw_counts <- sapply(results, function(x) x$raw_nrow)
dts <- lapply(results, function(x) x$dt)

# -- Combine ---------------------------------------------------------------
combined <- rbindlist(dts, use.names = TRUE, fill = TRUE)
cat("\nCombined:", nrow(combined), "rows,", ncol(combined), "columns\n")

# -- Type coercion ---------------------------------------------------------
# SAMPLE DATE: should be Date
combined[, `SAMPLE DATE` := as.Date(`SAMPLE DATE`)]

# RESIDUE AMOUNT: should be numeric (some may be character from mixed types)
combined[, `RESIDUE AMOUNT (PPM)` := as.numeric(`RESIDUE AMOUNT (PPM)`)]

# U.S. EPA TOLERANCE: mixed (numeric + "Not Applicable" etc.)
combined[, `U.S. EPA TOLERANCE` := as.character(`U.S. EPA TOLERANCE`)]

# REPORTING LIMIT: mixed
combined[, `REPORTING LIMIT` := as.character(`REPORTING LIMIT`)]

# -- Clean categorical fields ----------------------------------------------
# ORGANIC: some years use YES/NO, others use 1/0
combined[, ORGANIC := toupper(trimws(as.character(ORGANIC)))]
combined[ORGANIC == "1", ORGANIC := "YES"]
combined[ORGANIC == "0", ORGANIC := "NO"]

# COLLECTION SITE TYPE: fix spelling variants and case
combined[, `COLLECTION SITE TYPE` := trimws(`COLLECTION SITE TYPE`)]
combined[grepl("^Chain Distrib", `COLLECTION SITE TYPE`, ignore.case = TRUE),
         `COLLECTION SITE TYPE` := "Chain Distributor"]
combined[`COLLECTION SITE TYPE` == "distributor",
         `COLLECTION SITE TYPE` := "Distributor"]

# -- Validation ------------------------------------------------------------
cat("\n=== Validation ===\n")

# Row count check
combined_by_year <- combined[, .N, by = year]
setorder(combined_by_year, year)

cat("\nRow counts by year:\n")
for (i in seq_along(years)) {
  yr <- years[i]
  raw_n <- raw_counts[i]
  comb_n <- combined_by_year[year == yr, N]
  match <- ifelse(raw_n == comb_n, "OK", "MISMATCH")
  cat(sprintf("  %d: raw=%d combined=%d [%s]\n", yr, raw_n, comb_n, match))
}
cat(sprintf("  Total: raw=%d combined=%d [%s]\n",
            sum(raw_counts), nrow(combined),
            ifelse(sum(raw_counts) == nrow(combined), "OK", "MISMATCH")))

# Check for NAs introduced by date coercion
na_dates <- combined[is.na(`SAMPLE DATE`), .N]
cat(sprintf("\nNAs in SAMPLE DATE after coercion: %d\n", na_dates))

# Check for duplicate lab numbers within year
dupes <- combined[, .(n = .N), by = .(year, `LABORATORY NUMBER`, `PESTICIDE RESIDUE`)]
dupes <- dupes[n > 1]
cat(sprintf("Duplicate (year + lab number + pesticide) rows: %d\n", nrow(dupes)))

# -- Save ------------------------------------------------------------------
dir.create("data/clean", recursive = TRUE, showWarnings = FALSE)
saveRDS(combined, "data/clean/residues_combined.rds")
fwrite(combined, "data/clean/residues_combined.csv")
cat("\nSaved to data/clean/residues_combined.rds and .csv\n")

# -- Write log -------------------------------------------------------------
dir.create("output/logs", recursive = TRUE, showWarnings = FALSE)

log_lines <- c(
  "# Step 4: Harmonize — Combined Dataset",
  "",
  paste("**Run date:**", Sys.Date()),
  "",
  "## Column mapping",
  "",
  "Key renames applied:",
  "- `COUNTY_NAME` / `COUNTY NAME` / `COLLECTION SITE COUNTY` → `COUNTY`",
  "- `COLLECTION SITE -TYPE` → `COLLECTION SITE TYPE`",
  "- `DETECT_LIMIT` → `REPORTING LIMIT`",
  "- 2020 `No Data` junk columns → dropped",
  "- 2023: read with `skip = 1` to get real headers (row 1 is a title)",
  "- All years: dropped sentinel 'End of Spreadsheet' row",
  "",
  "## Row counts",
  "",
  "| Year | Raw rows | Combined rows | Match? |",
  "|------|----------|---------------|--------|",
  sprintf("| %d | %d | %d | %s |", years, raw_counts,
          combined_by_year$N,
          ifelse(raw_counts == combined_by_year$N, "OK", "MISMATCH")),
  sprintf("| **Total** | **%d** | **%d** | **%s** |",
          sum(raw_counts), nrow(combined),
          ifelse(sum(raw_counts) == nrow(combined), "OK", "MISMATCH")),
  "",
  "## Validation checks",
  "",
  sprintf("- NAs in SAMPLE DATE after coercion: %d", na_dates),
  sprintf("- Duplicate (year + lab number + pesticide) rows: %d", nrow(dupes)),
  "",
  "## Final dataset",
  "",
  sprintf("- **Rows:** %d", nrow(combined)),
  sprintf("- **Columns:** %d", ncol(combined)),
  sprintf("- **Years:** %s", paste(sort(unique(combined$year)), collapse = ", ")),
  "",
  "### Columns in combined file",
  "",
  paste("-", names(combined))
)
writeLines(log_lines, "output/logs/04-harmonize-log.md")
cat("Log written to output/logs/04-harmonize-log.md\n")
