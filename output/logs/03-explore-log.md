# Step 3: Explore — Raw Data Structure

**Run date:** 2026-04-06

## 2020

**File:** `residues_2020.xlsx`
**Sheets:** 2020_Residue_Data
**Dimensions:** 9336 rows × 19 columns

### Columns

| # | Column | Type | NAs | NA% |
|---|--------|------|-----|-----|
| 1 | SAMPLE DATE | POSIXct | 1 | 0.0% |
| 2 | LABORATORY NUMBER | character | 1 | 0.0% |
| 3 | COMMODITY | character | 1 | 0.0% |
| 4 | PESTICIDE RESIDUE | character | 1 | 0.0% |
| 5 | RESIDUE AMOUNT (PPM) | character | 1 | 0.0% |
| 6 | U.S. EPA TOLERANCE | character | 1 | 0.0% |
| 7 | REPORTING LIMIT | character | 1 | 0.0% |
| 8 | ORGANIC | character | 1 | 0.0% |
| 9 | COLLECTION SITE TYPE | character | 1 | 0.0% |
| 10 | COLLECTION SITE | character | 1 | 0.0% |
| 11 | COLLECTION SITE ADDRESS | character | 1 | 0.0% |
| 12 | COLLECTION SITE CITY | character | 1 | 0.0% |
| 13 | COUNTY_NAME | character | 1 | 0.0% |
| 14 | STATE OR COUNTRY OF ORIGIN | character | 1 | 0.0% |
| 15 | GROWER CITY | character | 1 | 0.0% |
| 16 | No Data...16 | character | 1 | 0.0% |
| 17 | No Data...17 | character | 1 | 0.0% |
| 18 | No Data...18 | character | 1 | 0.0% |
| 19 | No Data...19 | character | 1 | 0.0% |

### Special columns

- **Address/location:** COLLECTION SITE ADDRESS, COLLECTION SITE CITY, GROWER CITY
- **Tolerance/limits:** U.S. EPA TOLERANCE, REPORTING LIMIT
- **Organic label:** ORGANIC

### First 5 rows

```
   SAMPLE DATE LABORATORY NUMBER COMMODITY  PESTICIDE RESIDUE
1:  2020-01-06         A20M00001  GAI CHOY       CYPERMETHRIN
2:  2020-01-06         A20M00001  GAI CHOY           METHOMYL
3:  2020-01-06         A20M00001  GAI CHOY       DIMETHOMORPH
4:  2020-01-06         A20M00001  GAI CHOY        ACETAMIPRID
5:  2020-01-06         A20M00002   SPINACH CHLORTHAL-DIMETHYL
    RESIDUE AMOUNT (PPM) U.S. EPA TOLERANCE REPORTING LIMIT ORGANIC
1: 4.9000000000000002E-2                  2            0.02      NO
2:                  0.15                  6            0.01      NO
3:                2.4E-2                  6            0.01      NO
4:                  0.21                1.2            0.01      NO
5: 2.1000000000000001E-2                NTE            0.01      NO
   COLLECTION SITE TYPE      COLLECTION SITE COLLECTION SITE ADDRESS
1:            Wholesale RC & LV PRODUCE INC.     1884 E. 22nd Street
2:            Wholesale RC & LV PRODUCE INC.     1884 E. 22nd Street
3:            Wholesale RC & LV PRODUCE INC.     1884 E. 22nd Street
4:            Wholesale RC & LV PRODUCE INC.     1884 E. 22nd Street
5:            Wholesale RC & LV PRODUCE INC.     1884 E. 22nd Street
   COLLECTION SITE CITY COUNTY_NAME STATE OR COUNTRY OF ORIGIN
1:     Vernon, CA 90058 Los Angeles                     Mexico
2:     Vernon, CA 90058 Los Angeles                     Mexico
3:     Vernon, CA 90058 Los Angeles                     Mexico
4:     Vernon, CA 90058 Los Angeles                     Mexico
5:     Vernon, CA 90058 Los Angeles                 California
             GROWER CITY No Data...16 No Data...17 No Data...18 No Data...19
1:     CULIACAN SIN. MEX      No Data      No Data      No Data      No Data
2:     CULIACAN SIN. MEX      No Data      No Data      No Data      No Data
3:     CULIACAN SIN. MEX      No Data      No Data      No Data      No Data
4:     CULIACAN SIN. MEX      No Data      No Data      No Data      No Data
5: Bakersfield, CA 93307      No Data      No Data      No Data      No Data
```

## 2021

**File:** `residues_2021.xlsx`
**Sheets:** 2021 Residue Data
**Dimensions:** 10943 rows × 14 columns

### Columns

| # | Column | Type | NAs | NA% |
|---|--------|------|-----|-----|
| 1 | SAMPLE DATE | POSIXct | 1 | 0.0% |
| 2 | LABORATORY NUMBER | character | 1 | 0.0% |
| 3 | COMMODITY | character | 1 | 0.0% |
| 4 | PESTICIDE RESIDUE | character | 1 | 0.0% |
| 5 | RESIDUE AMOUNT (PPM) | numeric | 1 | 0.0% |
| 6 | U.S. EPA TOLERANCE | character | 1 | 0.0% |
| 7 | REPORTING LIMIT | character | 1 | 0.0% |
| 8 | ORGANIC | numeric | 1 | 0.0% |
| 9 | COLLECTION SITE | character | 1 | 0.0% |
| 10 | COLLECTION SITE CITY | character | 1 | 0.0% |
| 11 | COLLECTION SITE TYPE | character | 1 | 0.0% |
| 12 | COUNTY NAME | character | 1 | 0.0% |
| 13 | STATE OR COUNTRY OF ORIGIN | character | 1 | 0.0% |
| 14 | GROWER CITY | character | 1 | 0.0% |

### Special columns

- **Address/location:** COLLECTION SITE CITY, GROWER CITY
- **Tolerance/limits:** U.S. EPA TOLERANCE, REPORTING LIMIT
- **Organic label:** ORGANIC

### First 5 rows

```
   SAMPLE DATE LABORATORY NUMBER COMMODITY PESTICIDE RESIDUE
1:  2021-01-04         A21M00009     APPLE           No Data
2:  2021-01-04         A21M00009     APPLE           No Data
3:  2021-01-04         A21M00020   AVOCADO           No Data
4:  2021-01-04         A21M00020   AVOCADO           No Data
5:  2021-01-04         R21M00007    BANANA           No Data
   RESIDUE AMOUNT (PPM) U.S. EPA TOLERANCE REPORTING LIMIT ORGANIC
1:                    0            No Data         No Data       1
2:                    0            No Data         No Data       1
3:                    0            No Data         No Data       0
4:                    0            No Data         No Data       0
5:                    0            No Data         No Data       0
      COLLECTION SITE COLLECTION SITE CITY COLLECTION SITE TYPE COUNTY NAME
1: Whole Foods Market        Irvine, 92618               Retail      Orange
2: Whole Foods Market        Irvine, 92618               Retail      Orange
3:    Sahuayito Lindo   Los Angeles, 90021            Wholesale Los Angeles
4:    Sahuayito Lindo   Los Angeles, 90021            Wholesale Los Angeles
5:        State Foods        Delano, 93215               Retail        Kern
   STATE OR COUNTRY OF ORIGIN GROWER CITY
1:              United States     No Data
2:              United States     No Data
3:                     Mexico     No Data
4:                     Mexico     No Data
5:                    Ecuador     No Data
```

## 2022

**File:** `residues_2022.xlsx`
**Sheets:** 12532 excel report
**Dimensions:** 10540 rows × 14 columns

### Columns

| # | Column | Type | NAs | NA% |
|---|--------|------|-----|-----|
| 1 | SAMPLE DATE | POSIXct | 1 | 0.0% |
| 2 | LABORATORY NUMBER | character | 1 | 0.0% |
| 3 | COMMODITY | character | 1 | 0.0% |
| 4 | PESTICIDE RESIDUE | character | 1 | 0.0% |
| 5 | RESIDUE AMOUNT (PPM) | character | 1 | 0.0% |
| 6 | U.S. EPA TOLERANCE | character | 1 | 0.0% |
| 7 | REPORTING LIMIT | character | 1 | 0.0% |
| 8 | ORGANIC | character | 1 | 0.0% |
| 9 | COLLECTION SITE | character | 1 | 0.0% |
| 10 | COLLECTION SITE CITY | character | 1 | 0.0% |
| 11 | COLLECTION SITE COUNTY | character | 1 | 0.0% |
| 12 | STATE OR COUNTRY OF ORIGIN | character | 1 | 0.0% |
| 13 | COLLECTION SITE -TYPE | character | 1 | 0.0% |
| 14 | GROWER CITY | character | 1 | 0.0% |

### Special columns

- **Address/location:** COLLECTION SITE CITY, GROWER CITY
- **Tolerance/limits:** U.S. EPA TOLERANCE, REPORTING LIMIT
- **Organic label:** ORGANIC

### First 5 rows

```
   SAMPLE DATE LABORATORY NUMBER COMMODITY   PESTICIDE RESIDUE
1:  2022-01-03         A22M00001   SPINACH        IMIDACLOPRID
2:  2022-01-03         A22M00001   SPINACH          CYFLUTHRIN
3:  2022-01-03         A22M00001   SPINACH          FLONICAMID
4:  2022-01-03         A22M00001   SPINACH          SPINETORAM
5:  2022-01-03         A22M00001   SPINACH CHLORANTRANILIPROLE
    RESIDUE AMOUNT (PPM) U.S. EPA TOLERANCE REPORTING LIMIT ORGANIC
1: 4.9000000000000002E-2                3.5            0.01      No
2:                  0.12                  6            0.01      No
3: 1.7999999999999999E-2                  9            0.01      No
4: 3.4000000000000002E-2                 10            0.01      No
5: 3.3000000000000002E-2                 13            0.02      No
           COLLECTION SITE COLLECTION SITE CITY COLLECTION SITE COUNTY
1: Buy Fresh Produce, Inc.     Commerce,  90040            Los Angeles
2: Buy Fresh Produce, Inc.     Commerce,  90040            Los Angeles
3: Buy Fresh Produce, Inc.     Commerce,  90040            Los Angeles
4: Buy Fresh Produce, Inc.     Commerce,  90040            Los Angeles
5: Buy Fresh Produce, Inc.     Commerce,  90040            Los Angeles
   STATE OR COUNTRY OF ORIGIN COLLECTION SITE -TYPE GROWER CITY
1:                 California             Wholesale     No Data
2:                 California             Wholesale     No Data
3:                 California             Wholesale     No Data
4:                 California             Wholesale     No Data
5:                 California             Wholesale     No Data
```

## 2023

**File:** `residues_2023.xlsx`
**Sheets:** RESIDUE_SAMPLE_ANALYSIS 
**Dimensions:** 11232 rows × 20 columns

### Columns

| # | Column | Type | NAs | NA% |
|---|--------|------|-----|-----|
| 1 | Annual Residue Data 2023 | character | 0 | 0.0% |
| 2 | ...2 | character | 1 | 0.0% |
| 3 | ...3 | character | 1 | 0.0% |
| 4 | ...4 | character | 1 | 0.0% |
| 5 | ...5 | character | 1 | 0.0% |
| 6 | ...6 | character | 1 | 0.0% |
| 7 | ...7 | character | 1 | 0.0% |
| 8 | ...8 | character | 1 | 0.0% |
| 9 | ...9 | character | 1 | 0.0% |
| 10 | ...10 | character | 1 | 0.0% |
| 11 | ...11 | character | 1 | 0.0% |
| 12 | ...12 | character | 1 | 0.0% |
| 13 | ...13 | character | 64 | 0.6% |
| 14 | ...14 | character | 15 | 0.1% |
| 15 | ...15 | character | 6 | 0.1% |
| 16 | ...16 | character | 1 | 0.0% |
| 17 | ...17 | character | 1 | 0.0% |
| 18 | ...18 | character | 1 | 0.0% |
| 19 | ...19 | character | 1 | 0.0% |
| 20 | ...20 | character | 1 | 0.0% |

### Special columns

- **Address/location:** None found
- **Tolerance/limits:** None found
- **Organic label:** None found

### First 5 rows

```
   Annual Residue Data 2023     ...2                   ...3              ...4
1:              SAMPLE DATE DISTRICT COLLECTION SITE COUNTY LABORATORY NUMBER
2:                    44929      SRO            Los Angeles         A23M00001
3:                    44929      SRO            Los Angeles         A23M00001
4:                    44929      SRO            Los Angeles         A23M00001
5:                    44929      SRO            Los Angeles         A23M00002
                        ...5            ...6                 ...7
1:                 COMMODITY     SAMPLE TYPE COLLECTION SITE TYPE
2:                 TANGERINE Original Sample            Wholesale
3:                 TANGERINE Original Sample            Wholesale
4:                 TANGERINE Original Sample            Wholesale
5: PEPPERS (BELL, NON-CHILI) Original Sample            Wholesale
                         ...8    ...9       ...10             ...11
1: STATE OR COUNTRY OF ORIGIN ORGANIC CASE NUMBER PESTICIDE RESIDUE
2:                 California      No        None          IMAZALIL
3:                 California      No        None     THIABENDAZOLE
4:                 California      No        None        NON-DETECT
5:                     Mexico      No        None   FLUPYRADIFURONE
                  ...12              ...13          ...14      ...15
1: RESIDUE AMOUNT (PPM) U.S. EPA TOLERANCE   DETECT_LIMIT  BRANDNAME
2:   2.2000000000000002                 10           0.01    Buddy's
3:                  1.9                 10           0.01    Buddy's
4:                    0     Not Applicable Not Applicable    Buddy's
5:               1.2E-2                1.5           0.01 Prime Time
             ...16                   ...17                ...18
1: COLLECTION SITE COLLECTION SITE ADDRESS COLLECTION SITE CITY
2: Fregetables LLC     4223 District Blvd.               Vernon
3: Fregetables LLC     4223 District Blvd.               Vernon
4: Fregetables LLC     4223 District Blvd.               Vernon
5: Fregetables LLC     4223 District Blvd.               Vernon
                      ...19       ...20
1: COLLECTION SITE ZIP CODE HEALTH RISK
2:                    90058          No
3:                    90058          No
4:                    90058          No
5:                    90058          No
```

## Column comparison across years

| Column | 2020 | 2021 | 2022 | 2023 |
|--------|------|------|------|------|
| SAMPLE DATE | Y | Y | Y |  |
| LABORATORY NUMBER | Y | Y | Y |  |
| COMMODITY | Y | Y | Y |  |
| PESTICIDE RESIDUE | Y | Y | Y |  |
| RESIDUE AMOUNT (PPM) | Y | Y | Y |  |
| U.S. EPA TOLERANCE | Y | Y | Y |  |
| REPORTING LIMIT | Y | Y | Y |  |
| ORGANIC | Y | Y | Y |  |
| COLLECTION SITE TYPE | Y | Y |  |  |
| COLLECTION SITE | Y | Y | Y |  |
| COLLECTION SITE ADDRESS | Y |  |  |  |
| COLLECTION SITE CITY | Y | Y | Y |  |
| COUNTY_NAME | Y |  |  |  |
| STATE OR COUNTRY OF ORIGIN | Y | Y | Y |  |
| GROWER CITY | Y | Y | Y |  |
| No Data...16 | Y |  |  |  |
| No Data...17 | Y |  |  |  |
| No Data...18 | Y |  |  |  |
| No Data...19 | Y |  |  |  |
| COUNTY NAME |  | Y |  |  |
| COLLECTION SITE COUNTY |  |  | Y |  |
| COLLECTION SITE -TYPE |  |  | Y |  |
| Annual Residue Data 2023 |  |  |  | Y |
| ...2 |  |  |  | Y |
| ...3 |  |  |  | Y |
| ...4 |  |  |  | Y |
| ...5 |  |  |  | Y |
| ...6 |  |  |  | Y |
| ...7 |  |  |  | Y |
| ...8 |  |  |  | Y |
| ...9 |  |  |  | Y |
| ...10 |  |  |  | Y |
| ...11 |  |  |  | Y |
| ...12 |  |  |  | Y |
| ...13 |  |  |  | Y |
| ...14 |  |  |  | Y |
| ...15 |  |  |  | Y |
| ...16 |  |  |  | Y |
| ...17 |  |  |  | Y |
| ...18 |  |  |  | Y |
| ...19 |  |  |  | Y |
| ...20 |  |  |  | Y |
