# Stablecoin Stability and Decentralized Finance Risk

## Research overview

Twelve selected historical observations describe the March 2023 banking stress and May 2022 TerraUSD collapse. Four explicitly hypothetical price and exposure scenarios illustrate valuation sensitivity.

## Data sources and dictionary

The [source register](Data/Source%20Register.csv) identifies the sources and records their provenance. The evidence files contain selected extracts, not full provider datasets. `NA` denotes an unavailable value; zero retains its numeric meaning.

### [Historical Event Evidence.csv](Data/Raw/Historical%20Event%20Evidence.csv)

12 records.

| Field | Definition |
|---|---|
| event | Historical episode |
| asset | Stablecoin ticker |
| metric | Reported metric |
| value | Reported value |
| unit | Unit |
| source id | Source identifier |

### [Stress Scenarios.csv](Data/Raw/Stress%20Scenarios.csv)

4 records.

| Field | Definition |
|---|---|
| scenario | Scenario label |
| assumed exposure usd | Assumed exposure in USD |
| assumed peg price | Assumed price in USD per token |

## Analytical methodology

Match starting market capitalization and reported change by asset; divide change by starting capitalization to obtain percentage change. Calculate conditional valuation loss as exposure multiplied by one minus the assumed price. Repeat for alternative fixed exposures.

## Replication

Run from the repository root with R 4.2 or later. The analysis uses base R and reads the included data without network requests.

```sh
Rscript "Run Analysis.R"
```

The script checks source identifiers and data structure, writes processed extracts, and generates tables, figures, and session information. [Arithmetic Check.csv](Results/Tables/Arithmetic%20Check.csv) records direct calculations and counts separately from R-generated output. R execution is not independently verified in this release.

## Research limitations

Rounded aggregate observations do not identify investor flows or contagion. Scenario losses are hypothetical valuation changes without leverage, hedging, liquidation or recovery; they are not realized or expected losses.

## Attribution and reuse

See [CITATION.cff](CITATION.cff) for repository citation metadata and [References.bib](References.bib) for the manuscript bibliography and additional evidence sources. Research materials were developed with AI-assisted drafting and coding. Third-party data and source materials remain subject to their original terms. This package does not grant a new license; any existing repository license applies according to its stated scope.
