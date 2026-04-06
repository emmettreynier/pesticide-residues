# Implementation Plan

## Overview

Linear pipeline to download, clean, and explore CDPR pesticide residue monitoring data (2020–2023). Each step is one R script. Raw data lands in `data/raw/`, cleaned data in `data/clean/`, and outputs in `output/figures/`, `output/tables/`, and `output/logs/`.

## Directory structure

```
pesticide-residues/
├── R/
│   ├── 01-discover.R
│   ├── 02-download.R
│   ├── 03-explore.R
│   ├── 04-harmonize.R
│   └── 05-analyze.R
├── data/
│   ├── raw/          # untouched downloaded files
│   └── clean/        # harmonized output
├── output/
│   ├── figures/
│   ├── tables/
│   └── logs/         # persistent .md logs from each step
├── slides/
│   └── process-slides.qmd
├── CLAUDE.md
├── plan.md
└── README.md
```

## Step 1: Discover (`R/01-discover.R`)

**Goal:** Programmatically confirm which years of residue data are available on the CDPR reports directory page.

- Scrape https://www.cdpr.ca.gov/reports-directory/ — the page is **paginated**, so iterate through all pages
- Search for links matching pesticide residue monitoring data
- Log the years found, their page titles, and their URLs
- Confirm our assumption that 2020–2023 are the available years

**Packages:** `httr2`, `rvest`

**Output:** `output/logs/01-discover-log.md` — list of discovered years and URLs

## Step 2: Download (`R/02-download.R`)

**Goal:** Download the raw data files for all discovered years.

- 2020–2022: each year has an intermediate page linking to an Excel file — navigate to those pages and extract the download URL
- 2023: the report page has a link to a separate raw data file (not the PDF report) — extract and download that
- Save all files to `data/raw/` with clear names (e.g., `residues_2020.xlsx`)
- Skip download if file already exists (idempotent)

**Validation:**
- Confirm each downloaded file is non-empty and readable (not an HTML error page)
- Log file names, sizes, and formats

**Packages:** `httr2`, `rvest`

**Output:** Raw files in `data/raw/`; log at `output/logs/02-download-log.md`

## Step 3: Explore (`R/03-explore.R`)

**Goal:** Read each raw file and document its structure so we know what harmonization is needed.

- Read each file from `data/raw/`
- For each file, report:
  - Dimensions (rows × columns)
  - Column names and types
  - Sample of first few rows
  - Missingness summary
  - Key variables: what identifies a sample, what identifies a pesticide, what are the outcome columns
- Check whether address/location data exists (relevant for mapping step later)
- Check whether tolerance/legal limit columns exist
- Check whether organic/conventional labels exist

**Validation:**
- Compare row counts from raw read to expected counts (file size sanity check)
- Flag any files with zero rows or unexpected formats

**Packages:** `readxl`, `data.table`

**Output:** `output/logs/03-explore-log.md` — full data dictionary and structure summary for each year

## Step 4: Harmonize (`R/04-harmonize.R`)

**Goal:** Standardize column names and types across years, then combine into one file.

- Map each year's column names to a common schema (exact mapping determined after Step 3)
- Coerce types as needed (dates, numeric concentrations, factors for categorical fields)
- Row-bind all years into a single `data.table`
- Add a `year` column if not already present
- Save to `data/clean/residues_combined.rds` (and `.csv` for portability)

**Validation:**
- Row count check: sum of rows across raw files must equal rows in combined file
- Log per-year row counts before and after harmonization
- Check for NAs introduced by type coercion (compare missingness before vs. after)
- Verify no duplicate sample IDs within a year

**Packages:** `readxl`, `data.table`, `collapse`

**Output:** `data/clean/residues_combined.rds`, `data/clean/residues_combined.csv`; log at `output/logs/04-harmonize-log.md`

## Step 5: Analyze (`R/05-analyze.R`)

**Goal:** Produce descriptive tables and figures across five themes.

### 5a. Foods sampled
- Table: counts by food type (commodity)
- Table or figure: origin geography (domestic vs. imported, country/state if available)

### 5b. Pesticide detections
- Table: detection rates (% of samples with any detection) by food type
- Figure: distribution of residue concentrations conditional on detection
- Table: top 10–20 most frequently detected pesticides
- If pesticide class info is available: aggregate detections by class
- If tolerance limits exist: exceedance rates overall and by food type

### 5c. Multi-residue patterns
- Figure: distribution of number of distinct pesticides detected per sample
- Flag samples with unusually high co-detection counts as potential data quality issues

### 5d. Sample locations
- Table: counts by store type
- **Conditional on Step 3 findings:** if usable address data exists, geocode store addresses and plot on a California map
- Geocoding approach TBD after exploring the data

### 5e. Time patterns
- Figure: seasonality — sample counts by month
- Figure: time series of total samples per year (or quarter)

### 5f. Data quality checks
- Duplicate sample IDs within and across years
- Outlier scan: histogram + quantile table of concentrations, flag negative or implausibly high values
- Cross-tabs: detection rates by food × year, food × origin — look for systematic gaps
- Organic vs. conventional detection rates (if labels exist)

**Packages:** `data.table`, `collapse`, `ggplot2`, `sf` (for map), geocoding package TBD

**Output:** Figures in `output/figures/`, tables in `output/tables/`

## Risks and contingencies

| Risk | Mitigation |
|------|------------|
| CDPR reports directory is paginated / JS-rendered | Iterate through pages; fall back to manual URL entry if needed |
| CDPR website blocks scraping | Fall back to hardcoded URLs |
| Column names differ wildly across years | Step 3 documents differences; harmonize with explicit per-year mappings |
| 2023 raw data format is unexpected (not Excel/CSV) | Inspect after download, adapt reader |
| Row count mismatch after harmonization | Log and investigate; do not proceed until resolved |
| No usable address data for mapping | Skip map, note in slides |
| Geocoding rate limits or cost | Use free geocoder (e.g., `tidygeocoder` with OSM/Nominatim), batch carefully |

## Slide deck updates

After each step, update `slides/process-slides.qmd` with:
- The prompt log entry for that step
- Key findings or outputs (tables, figures)
- Status tracker update
