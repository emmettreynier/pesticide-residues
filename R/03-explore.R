# 03-explore.R
# Read each raw residue data file and document its structure.
# Output: output/logs/03-explore-log.md

library(readxl)
library(data.table)

raw_dir <- "data/raw"
files <- list.files(raw_dir, pattern = "\\.xlsx$", full.names = TRUE)
files <- sort(files)

cat("Found", length(files), "files to explore\n\n")

log_lines <- c(

  "# Step 3: Explore — Raw Data Structure",
  "",
  paste("**Run date:**", Sys.Date()),
  ""
)

all_colnames <- list()

for (f in files) {
  yr <- gsub(".*_(\\d{4})\\.xlsx$", "\\1", basename(f))
  cat("=== ", yr, " ===\n")

  # Check sheet names
  sheets <- excel_sheets(f)
  cat("  Sheets:", paste(sheets, collapse = ", "), "\n")

  # Read first sheet
  dt <- as.data.table(read_excel(f, sheet = 1))
  nr <- nrow(dt)
  nc <- ncol(dt)
  cat(sprintf("  Dimensions: %d rows × %d columns\n", nr, nc))

  # Column names and types
  cnames <- names(dt)
  ctypes <- sapply(dt, function(x) class(x)[1])
  all_colnames[[yr]] <- cnames

  # Missingness
  na_counts <- sapply(dt, function(x) sum(is.na(x)))
  na_pcts <- round(100 * na_counts / nr, 1)

  # First few rows as text
  head_txt <- capture.output(print(dt[1:min(5, nr)], class = FALSE))

  # Check for address/location columns
  addr_cols <- cnames[grepl("addr|street|city|zip|store|location|lat|lon|geo",
                            cnames, ignore.case = TRUE)]
  # Check for tolerance/limit columns
  tol_cols <- cnames[grepl("toler|limit|mrl|action.?level",
                           cnames, ignore.case = TRUE)]
  # Check for organic columns
  org_cols <- cnames[grepl("organic|conven|cert", cnames, ignore.case = TRUE)]

  cat("  Address/location columns:", ifelse(length(addr_cols) > 0,
      paste(addr_cols, collapse = ", "), "NONE"), "\n")
  cat("  Tolerance columns:", ifelse(length(tol_cols) > 0,
      paste(tol_cols, collapse = ", "), "NONE"), "\n")
  cat("  Organic columns:", ifelse(length(org_cols) > 0,
      paste(org_cols, collapse = ", "), "NONE"), "\n\n")

  # Build log section
  log_lines <- c(log_lines,
    paste0("## ", yr),
    "",
    sprintf("**File:** `%s`", basename(f)),
    sprintf("**Sheets:** %s", paste(sheets, collapse = ", ")),
    sprintf("**Dimensions:** %d rows × %d columns", nr, nc),
    "",
    "### Columns",
    "",
    "| # | Column | Type | NAs | NA% |",
    "|---|--------|------|-----|-----|",
    sprintf("| %d | %s | %s | %d | %.1f%% |",
            seq_along(cnames), cnames, ctypes, na_counts, na_pcts),
    "",
    "### Special columns",
    "",
    sprintf("- **Address/location:** %s",
            ifelse(length(addr_cols) > 0, paste(addr_cols, collapse = ", "),
                   "None found")),
    sprintf("- **Tolerance/limits:** %s",
            ifelse(length(tol_cols) > 0, paste(tol_cols, collapse = ", "),
                   "None found")),
    sprintf("- **Organic label:** %s",
            ifelse(length(org_cols) > 0, paste(org_cols, collapse = ", "),
                   "None found")),
    "",
    "### First 5 rows",
    "",
    "```",
    head_txt,
    "```",
    ""
  )
}

# Column comparison across years
cat("=== Column name comparison across years ===\n")
all_names <- unique(unlist(all_colnames))
comp_mat <- sapply(all_colnames, function(cn) all_names %in% cn)
rownames(comp_mat) <- all_names
print(comp_mat)

log_lines <- c(log_lines,
  "## Column comparison across years",
  "",
  "| Column | 2020 | 2021 | 2022 | 2023 |",
  "|--------|------|------|------|------|",
  sprintf("| %s | %s | %s | %s | %s |",
          all_names,
          ifelse(comp_mat[, "2020"], "Y", ""),
          ifelse(comp_mat[, "2021"], "Y", ""),
          ifelse(comp_mat[, "2022"], "Y", ""),
          ifelse(comp_mat[, "2023"], "Y", ""))
)

# Write log
dir.create("output/logs", recursive = TRUE, showWarnings = FALSE)
writeLines(log_lines, "output/logs/03-explore-log.md")
cat("\nLog written to output/logs/03-explore-log.md\n")
