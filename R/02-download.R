# 02-download.R
# Download raw pesticide residue data files from CDPR for 2020-2023.
# Each year's report page contains a link to an .xlsx file.

library(httr2)
library(rvest)

# -- Known data URLs (discovered in Step 1) -------------------------------
# Each points directly to an Excel file with the raw residue data.
data_urls <- c(
  "2020" = "https://www.cdpr.ca.gov/wp-content/uploads/2025/04/resi2020.xlsx",
  "2021" = "https://www.cdpr.ca.gov/wp-content/uploads/2025/04/residue_2021.xlsx",
  "2022" = "https://www.cdpr.ca.gov/wp-content/uploads/2025/04/residue_2022.xlsx",
  "2023" = "https://www.cdpr.ca.gov/wp-content/uploads/2025/07/annual_residue_data_2023.xlsx"
)

# -- Download each file ---------------------------------------------------
dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)

log_entries <- character()

for (yr in names(data_urls)) {
  dest <- file.path("data/raw", paste0("residues_", yr, ".xlsx"))

  if (file.exists(dest)) {
    cat(yr, "— already exists, skipping:", dest, "\n")
    fsize <- file.size(dest)
  } else {
    cat(yr, "— downloading from", data_urls[[yr]], "\n")
    resp <- request(data_urls[[yr]]) |>
      req_perform()
    writeBin(resp_body_raw(resp), dest)
    fsize <- file.size(dest)
    cat("  saved to", dest, sprintf("(%.1f KB)\n", fsize / 1024))
  }

  # Validate: file exists, non-empty, and starts with xlsx magic bytes
  stopifnot(file.exists(dest))
  stopifnot(fsize > 1000)  # xlsx should be well over 1 KB
  raw_bytes <- readBin(dest, "raw", n = 4)
  is_zip <- identical(raw_bytes, as.raw(c(0x50, 0x4b, 0x03, 0x04)))
  if (!is_zip) warning(yr, ": file does not look like a valid xlsx (ZIP) file")

  log_entries <- c(log_entries,
    sprintf("| %s | residues_%s.xlsx | %.1f KB | %s |",
            yr, yr, fsize / 1024,
            ifelse(is_zip, "Valid xlsx", "WARNING: not xlsx")))
}

# -- Write persistent log ------------------------------------------------
dir.create("output/logs", recursive = TRUE, showWarnings = FALSE)

log_lines <- c(
  "# Step 2: Download — Raw Data Files",
  "",
  paste("**Run date:**", Sys.Date()),
  "",
  "## Downloaded files",
  "",
  "| Year | File | Size | Validation |",
  "|------|------|------|------------|",
  log_entries,
  "",
  "All files saved to `data/raw/`."
)
writeLines(log_lines, "output/logs/02-download-log.md")
cat("\nLog written to output/logs/02-download-log.md\n")
