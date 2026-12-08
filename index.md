# odsp

## Overview

Documentation: <https://viniciusoike.github.io/odsp/>

`odsp` provides tidy access to the **São Paulo Origin-Destination
Survey** (*Pesquisa Origem-Destino*), conducted by Metrô-SP. It exposes
three layers of data:

1.  **Aggregated tables** — curated, zone-level summaries (population,
    demographics, education, income, cars, jobs, and travel) via
    [`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
    and
    [`read_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/read_od_travel_table.md).
2.  **Spatial boundaries** — OD zones, districts, and municipalities as
    `sf` objects via
    [`read_od_zones()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
    [`read_od_districts()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
    [`read_od_municipalities()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md).
3.  **Microdata + survey designs** — read the household-travel microdata
    and build correctly weighted `survey` designs via
    [`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
    and
    [`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md).

The aggregated tables are *derived* (editorial groupings built on the
original Metrô-SP categories); their definitions are documented in
`od_dictionary`. For the original, unaggregated data, use the microdata.

Tabular data is downloaded on first use and cached on disk (see
[`od_cache_dir()`](https://viniciusoike.github.io/odsp/reference/od_cache_dir.md)),
so later calls are offline and fast.

Two survey years are available, 2017 and 2023. The 2023 wave has zone
tables and boundaries with the same columns as 2017; its travel tables
are not available yet.

## Installation

You can install odsp from R-universe:

``` r

# Enable repository
options(repos = c(
  viniciusoike = "https://viniciusoike.r-universe.dev",
  CRAN = "https://cloud.r-project.org"
))

# Install package
install.packages("odsp")
```

## Usage

``` r

library(odsp)

# Discover what's available
list_od_tables()
od_available_years()

# Aggregated zone-level tables (downloaded + cached on first use)
pod <- read_od_table()
pod_sf <- read_od_table(geo = TRUE)   # joined to zone geometry
pod_2023 <- read_od_table(year = 2023)

# Travel tables (trip motive, mode, origin-destination, time)
travel <- read_od_travel_table()

# Spatial boundaries
zones <- read_od_zones()
districts <- read_od_districts()
zones_2023 <- read_od_zones(2023)

# Variable dictionary for the aggregated tables
od_dictionary

# Microdata + survey design (downloaded from Metrô and cached on first use)
md <- read_od_microdata()
design <- od_survey_design(md, level = "person")
survey::svymean(~idade, design, na.rm = TRUE)
```

## Data source

The survey is published by Metrô-SP at
<https://www.metro.sp.gov.br/pesquisa-od/>. `odsp` serves the curated
aggregated tables and boundaries. The microdata comes straight from
Metrô’s open-data portal:
[`download_od_microdata()`](https://viniciusoike.github.io/odsp/reference/download_od_microdata.md)
fetches and caches it, and
[`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
calls it when you pass no `path`. To read a `.sav` you already have,
pass its path.

The tables come from the `data-2017` and `data-2023` releases of
[odsp-data](https://github.com/viniciusoike/odsp-data). To read them
from another location, such as a local odsp-data checkout, set
`options(odsp.data_url = "path/or/url")`;
[`?od_cache_dir`](https://viniciusoike.github.io/odsp/reference/od_cache_dir.md)
describes the option.
