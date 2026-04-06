# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This project downloads, cleans, and explores California Department of Pesticide Regulation (CDPR) pesticide residue monitoring data — food samples taken at retail locations statewide. The goal is descriptive analysis, not causal inference.

**Data source:** https://www.cdpr.ca.gov/reports-directory/
**Years in scope:** 2020–2023

Data format varies by year:
- 2020–2022: Excel files linked from pages titled "Annual Residue Data [YEAR]"
- 2023: PDF report + separate raw data file, titled "2023 California Pesticide Residue Monitoring Program Report"

## Planned Workflow

Scripts should follow this linear pipeline:

1. **Discover** — confirm available years from the CDPR reports directory
2. **Download** — fetch raw Excel/CSV files for all years
3. **Explore** — read raw files and document their structure (column names, types, coverage)
4. **Harmonize** — standardize column names/types across years, combine into one file
5. **Analyze** — descriptive tables and figures:
   - Foods sampled: food types and origin geography
   - Pesticide detections: counts, conditional means, pesticide class aggregations
   - Sample locations: store types and a map
   - Time: seasonality and time series of sample counts

## Stack and Style

R is the primary language. Follow the conventions in the user's global CLAUDE.md:
- Use `data.table` and `collapse` for data manipulation (not tidyverse)
- Use `ggplot2` for visualization
- **Before writing substantial R code in a new script, ask Emmett to point to an example script** so style can be matched

No Makefile or test framework is planned — this is an exploratory data project.

## Slide Deck

Maintain a Quarto reveal.js slide deck at `slides/process-slides.qmd` that documents the agentic coding process and results. Update the slides as new steps are completed — each major milestone (data download, exploration, harmonization, analysis) should be reflected in the deck. The audience is a research lab learning about agentic coding workflows, so include both the *process* (how we interacted with Claude Code) and the *results* (what the data show). Additionally, maintain a running **prompt log** in the slide deck: for each interaction, record a summary of the user's prompt and Claude's response/actions. This gives the audience a concrete sense of the back-and-forth.
