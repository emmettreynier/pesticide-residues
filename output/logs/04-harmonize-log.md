# Step 4: Harmonize — Combined Dataset

**Run date:** 2026-04-06

## Column mapping

Key renames applied:
- `COUNTY_NAME` / `COUNTY NAME` / `COLLECTION SITE COUNTY` → `COUNTY`
- `COLLECTION SITE -TYPE` → `COLLECTION SITE TYPE`
- `DETECT_LIMIT` → `REPORTING LIMIT`
- 2020 `No Data` junk columns → dropped
- 2023: read with `skip = 1` to get real headers (row 1 is a title)
- All years: dropped sentinel 'End of Spreadsheet' row

## Row counts

| Year | Raw rows | Combined rows | Match? |
|------|----------|---------------|--------|
| 2020 | 9335 | 9335 | OK |
| 2021 | 10942 | 10942 | OK |
| 2022 | 10539 | 10539 | OK |
| 2023 | 11230 | 11230 | OK |
| **Total** | **42046** | **42046** | **OK** |

## Validation checks

- NAs in SAMPLE DATE after coercion: 0
- Duplicate (year + lab number + pesticide) rows: 4916

## Final dataset

- **Rows:** 42046
- **Columns:** 22
- **Years:** 2020, 2021, 2022, 2023

### Columns in combined file

- year
- SAMPLE DATE
- LABORATORY NUMBER
- COMMODITY
- PESTICIDE RESIDUE
- RESIDUE AMOUNT (PPM)
- U.S. EPA TOLERANCE
- REPORTING LIMIT
- ORGANIC
- COLLECTION SITE TYPE
- COLLECTION SITE
- COLLECTION SITE CITY
- COUNTY
- STATE OR COUNTRY OF ORIGIN
- COLLECTION SITE ADDRESS
- GROWER CITY
- DISTRICT
- SAMPLE TYPE
- CASE NUMBER
- BRANDNAME
- COLLECTION SITE ZIP CODE
- HEALTH RISK
