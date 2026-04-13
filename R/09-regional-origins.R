# 09-regional-origins.R
# Define broad CA regions, validate with a map, and compute origin shares
# by region.

library(data.table)
library(collapse)
library(sf)
library(tigris)
library(ggplot2)

options(tigris_use_cache = TRUE)
dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)

# -- Load data ---------------------------------------------------------------
dt <- readRDS("data/clean/residues_combined.rds")

# -- Define regions ----------------------------------------------------------
socal <- c("Los Angeles", "Orange", "San Diego", "San Bernardino",
           "Riverside", "Ventura", "Imperial")
bayarea <- c("San Francisco", "Alameda", "San Mateo", "Santa Clara",
             "Contra Costa", "Marin", "Sonoma", "Napa", "Solano",
             "Santa Cruz", "Monterey")
valley <- c("Sacramento", "Fresno", "Stanislaus", "Kern", "Merced",
            "Tulare", "Placer", "San Joaquin", "Yolo", "Madera",
            "Kings", "Sutter", "Butte", "Colusa", "Yuba",
            "San Benito", "Amador", "Tuolumne", "Mariposa",
            "El Dorado", "Humboldt", "Nevada", "Calaveras")

# Normalize COUNTY to title case for matching
dt[, county_clean := tools::toTitleCase(tolower(COUNTY))]

dt[, region := fcase(
  county_clean %in% socal,   "Coastal SoCal",
  county_clean %in% bayarea, "Bay Area / NorCal",
  county_clean %in% valley,  "Central Valley",
  default = NA_character_
)]

cat("=== Region assignment ===\n")
print(dt[, .(n_samples = uniqueN(`LABORATORY NUMBER`)), by = region])
cat("\nUnassigned counties:\n")
print(unique(dt[is.na(region), county_clean]))

# -- Validation map ----------------------------------------------------------
ca_counties <- counties(state = "CA", year = 2020) |> st_as_sf()

# Build region lookup for map
county_region <- data.table(
  NAME = c(socal, bayarea, valley),
  region = c(rep("Coastal SoCal", length(socal)),
             rep("Bay Area / NorCal", length(bayarea)),
             rep("Central Valley", length(valley)))
)

ca_counties <- merge(ca_counties, county_region, by = "NAME", all.x = TRUE)
ca_counties$region[is.na(ca_counties$region)] <- "Other"

p_regions <- ggplot(ca_counties) +
  geom_sf(aes(fill = region), color = "white", linewidth = 0.2) +
  scale_fill_manual(values = c("Coastal SoCal" = "#E69F00",
                                "Bay Area / NorCal" = "#56B4E9",
                                "Central Valley" = "#009E73",
                                "Other" = "grey85"),
                    name = "Region") +
  coord_sf(xlim = c(-124.5, -114), ylim = c(32.5, 42)) +
  labs(title = "California sampling regions") +
  theme_minimal() +
  theme(axis.text = element_blank(), axis.ticks = element_blank(),
        panel.grid = element_blank())

ggsave("output/figures/region_map.png", p_regions,
       width = 6, height = 8, dpi = 200)
cat("Saved output/figures/region_map.png\n")

# -- Origin shares by region -------------------------------------------------
# Collapse to sample level
samples <- dt[!is.na(region),
              .(origin = `STATE OR COUNTRY OF ORIGIN`[1],
                region = region[1]),
              by = `LABORATORY NUMBER`]

# Overall origin shares (for ordering)
overall <- samples[, .(n = .N), by = origin]
overall[, share := n / sum(n)]
setorder(overall, -share)

# Keep top origins (covering ~95%+ of samples)
top_n <- 10
top_origins <- overall[1:top_n, origin]
samples[, origin_group := fifelse(origin %in% top_origins, origin, "Other")]

# Recalculate with "Other" grouped
overall2 <- samples[, .(n = .N), by = origin_group]
overall2[, share := n / sum(n)]
overall2[, region := "Overall"]

by_region <- samples[, .(n = .N), by = .(region, origin_group)]
by_region[, share := n / sum(n), by = region]

# Combine
plot_dt <- rbindlist(list(
  overall2[, .(origin_group, share, region)],
  by_region[, .(origin_group, share, region)]
))

# Order origins by overall share (descending), with "Other" last
origin_levels <- c(overall2[origin_group != "Other"][order(-share), origin_group],
                   "Other")
plot_dt[, origin_group := factor(origin_group, levels = rev(origin_levels))]
plot_dt[, region := factor(region, levels = c("Overall", "Coastal SoCal",
                                               "Bay Area / NorCal",
                                               "Central Valley"))]

p_shares <- ggplot(plot_dt, aes(x = origin_group, y = share, fill = region)) +
  geom_col(position = position_dodge(width = 0.75), width = 0.7) +
  coord_flip() +
  scale_y_continuous(labels = scales::percent_format()) +
  scale_fill_manual(values = c("Overall" = "grey40",
                                "Coastal SoCal" = "#E69F00",
                                "Bay Area / NorCal" = "#56B4E9",
                                "Central Valley" = "#009E73"),
                    name = NULL) +
  labs(x = NULL, y = "Share of samples",
       title = "Food origin composition by California region",
       subtitle = paste0("Top ", top_n, " origins + Other; ",
                         format(nrow(samples), big.mark = ","),
                         " total samples")) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom",
        plot.title = element_text(face = "bold"))

ggsave("output/figures/origin_shares_by_region.png", p_shares,
       width = 10, height = 6, dpi = 200)
cat("Saved output/figures/origin_shares_by_region.png\n")

# Print summary table
cat("\n=== Origin shares by region ===\n")
share_wide <- dcast(plot_dt, origin_group ~ region, value.var = "share")
print(share_wide[order(-Overall)])
