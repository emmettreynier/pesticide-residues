# 06-map.R
# Map of pesticide residue sampling intensity by ZIP code (ZCTA),
# normalized by population.

library(data.table)
library(sf)
library(tigris)
library(ggplot2)
library(jsonlite)

options(tigris_use_cache = TRUE)

dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)

# -- Load residue data and extract ZIP codes -------------------------------
dt <- readRDS("data/clean/residues_combined.rds")

# 2023 has a native ZIP column; 2020-2022 have ZIPs embedded in city names
dt[, zip := as.character(`COLLECTION SITE ZIP CODE`)]

# Extract 5-digit ZIPs from city name where zip is missing
needs_zip <- is.na(dt$zip) | dt$zip == ""
city_vals <- dt$`COLLECTION SITE CITY`[needs_zip]
m <- regexpr("[0-9]{5}", city_vals)
extracted <- rep(NA_character_, length(city_vals))
extracted[m > 0] <- regmatches(city_vals, m)
dt[needs_zip, zip := extracted]

# Pad to 5 digits if needed
dt[!is.na(zip), zip := sprintf("%05s", zip)]

cat("ZIP code coverage:\n")
print(dt[, .(n_samples = uniqueN(`LABORATORY NUMBER`),
             n_with_zip = uniqueN(`LABORATORY NUMBER`[!is.na(zip)])),
         by = year])

# Count unique samples per ZIP
zip_samples <- dt[!is.na(zip),
                  .(n_samples = uniqueN(`LABORATORY NUMBER`)),
                  by = zip]
cat("\nUnique ZIPs with samples:", nrow(zip_samples), "\n")

# -- Load ZCTA population from Census API ---------------------------------
pop_raw <- fromJSON("data/raw/zcta_population.json")
pop_dt <- as.data.table(pop_raw[-1, ])  # drop header row
setnames(pop_dt, c("population", "name", "zcta"))
pop_dt[, population := as.integer(population)]

# -- Get California ZCTA boundaries from tigris ----------------------------
# State-level filtering not available for 2020 ZCTAs; download all, then filter
all_zctas <- zctas(year = 2020)
all_zctas <- st_as_sf(all_zctas)

# Get CA state boundary to filter ZCTAs
ca_state <- states(year = 2020) |> st_as_sf()
ca_state <- ca_state[ca_state$STATEFP == "06", ]

# Keep ZCTAs whose centroid falls in California
zcta_centroids <- st_centroid(all_zctas)
in_ca <- st_intersects(zcta_centroids, ca_state, sparse = FALSE)[, 1]
ca_zctas <- all_zctas[in_ca, ]

# Filter population to CA ZCTAs
ca_zips <- ca_zctas$ZCTA5CE20
pop_ca <- pop_dt[zcta %in% ca_zips]
cat("CA ZCTAs with population data:", nrow(pop_ca), "\n")

# -- Join everything -------------------------------------------------------
ca_zctas <- merge(ca_zctas, pop_ca[, .(ZCTA5CE20 = zcta, population)],
                  by = "ZCTA5CE20", all.x = TRUE)
ca_zctas <- merge(ca_zctas, zip_samples[, .(ZCTA5CE20 = zip, n_samples)],
                  by = "ZCTA5CE20", all.x = TRUE)

ca_zctas$n_samples[is.na(ca_zctas$n_samples)] <- 0

# Samples per 10,000 population
ca_zctas$samples_per_10k <- ifelse(
  ca_zctas$population > 0,
  ca_zctas$n_samples / ca_zctas$population * 10000,
  NA
)

cat("\nSummary of samples per 10k population (ZCTAs with any samples):\n")
print(summary(ca_zctas$samples_per_10k[ca_zctas$n_samples > 0]))

# -- Map -------------------------------------------------------------------
# Clip to mainland CA bounding box (drop distant islands)
ca_bbox <- st_bbox(c(xmin = -124.5, ymin = 32.5, xmax = -114, ymax = 42),
                   crs = 4269)

# Cap the color scale for readability
ca_zctas$samples_per_10k_capped <- pmin(ca_zctas$samples_per_10k, 50,
                                         na.rm = TRUE)

p_map <- ggplot(ca_zctas) +
  geom_sf(aes(fill = samples_per_10k_capped), color = NA, linewidth = 0) +
  scale_fill_viridis_c(
    name = "Samples per\n10k pop.",
    na.value = "grey90",
    option = "inferno",
    direction = 1,
    breaks = c(0, 10, 20, 30, 40, 50),
    labels = c("0", "10", "20", "30", "40", "50+")
  ) +
  coord_sf(xlim = c(-124.5, -114), ylim = c(32.5, 42)) +
  labs(title = "Pesticide Residue Sampling Intensity by ZIP Code",
       subtitle = "Samples per 10,000 population, 2020-2023") +
  theme_minimal() +
  theme(
    axis.text = element_blank(),
    axis.ticks = element_blank(),
    panel.grid = element_blank()
  )

ggsave("output/figures/sampling_map.png", p_map,
       width = 8, height = 10, dpi = 200)
cat("\nMap saved to output/figures/sampling_map.png\n")

# -- Also make a simple count map -----------------------------------------
ca_zctas$n_samples_capped <- pmin(ca_zctas$n_samples, 100)

p_count <- ggplot(ca_zctas) +
  geom_sf(aes(fill = n_samples_capped), color = NA, linewidth = 0) +
  scale_fill_viridis_c(
    name = "Sample\ncount",
    na.value = "grey90",
    option = "viridis",
    breaks = c(0, 25, 50, 75, 100),
    labels = c("0", "25", "50", "75", "100+")
  ) +
  coord_sf(xlim = c(-124.5, -114), ylim = c(32.5, 42)) +
  labs(title = "Pesticide Residue Sample Counts by ZIP Code",
       subtitle = "2020-2023 combined") +
  theme_minimal() +
  theme(
    axis.text = element_blank(),
    axis.ticks = element_blank(),
    panel.grid = element_blank()
  )

ggsave("output/figures/sampling_count_map.png", p_count,
       width = 8, height = 10, dpi = 200)
cat("Count map saved to output/figures/sampling_count_map.png\n")
