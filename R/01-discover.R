# 01-discover.R
# Scrape the CDPR reports directory to confirm which years of
# pesticide residue monitoring data are available.

library(httr2)
library(rvest)

# -- Scrape the reports directory ----------------------------------------
url <- "https://www.cdpr.ca.gov/reports-directory/"
page <- read_html(url)

# Pull all links whose text mentions "residue" (case-insensitive)
links <- page |> html_elements("a")
texts <- links |> html_text2()
hrefs <- links |> html_attr("href")

idx <- grep("residue", texts, ignore.case = TRUE)
res_texts <- texts[idx]
res_hrefs <- hrefs[idx]

# Keep only food-residue monitoring data (drop well-water reports)
keep <- !grepl("well water", res_texts, ignore.case = TRUE)
res_texts <- res_texts[keep]
res_hrefs <- res_hrefs[keep]

# Keep only links that contain a 4-digit year
has_year <- grepl("\\d{4}", res_texts)
res_texts <- res_texts[has_year]
res_hrefs <- res_hrefs[has_year]

# Extract years from link text
years <- as.integer(regmatches(res_texts, regexpr("\\d{4}", res_texts)))

# De-duplicate by year, preferring "Annual Residue Data" pages (have .xlsx)
# over program report pages (which may only have PDFs)
df <- data.frame(year = years, title = res_texts, url = res_hrefs,
                 stringsAsFactors = FALSE)
df <- df[order(df$year, grepl("Annual Residue Data", df$title,
                               ignore.case = TRUE), decreasing = TRUE), ]
df <- df[!duplicated(df$year), ]
df <- df[order(df$year), ]

cat("Discovered", nrow(df), "years of residue data:\n\n")
print(df, right = FALSE)

# -- Write persistent log ------------------------------------------------
dir.create("output/logs", recursive = TRUE, showWarnings = FALSE)

log_lines <- c(
  "# Step 1: Discover — CDPR Residue Data Availability",
  "",
  paste("**Run date:**", Sys.Date()),
  paste("**Source:**", url),
  "",
  "## Discovered datasets",
  "",
  "| Year | Title | URL |",
  "|------|-------|-----|",
  sprintf("| %d | %s | %s |", df$year, df$title, df$url),
  "",
  sprintf("**Total years found:** %d (%s)",
          nrow(df), paste(df$year, collapse = ", "))
)
writeLines(log_lines, "output/logs/01-discover-log.md")
cat("\nLog written to output/logs/01-discover-log.md\n")
