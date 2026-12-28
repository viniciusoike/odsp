# odsp

## Overview

Documentation: <https://viniciusoike.github.io/odsp/>

`odsp` provides tidy access to the **São Paulo Origin-Destination
Survey** (*Pesquisa Origem-Destino*, POD), conducted by Metrô-SP. It has
three layers of data.

1.  [`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
    and
    [`read_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/read_od_travel_table.md)
    return curated summaries by zone and by trip: population,
    demographics, education, income, cars, jobs, and travel.
2.  [`read_od_zones()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
    [`read_od_districts()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
    and
    [`read_od_municipalities()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md)
    return the survey boundaries as `sf` objects, and
    [`read_od_crosswalk()`](https://viniciusoike.github.io/odsp/reference/read_od_crosswalk.md)
    links the zones of 2007 to 2017 and of 2017 to 2023.
    [`read_od_harmonized_areas()`](https://viniciusoike.github.io/odsp/reference/read_od_harmonized_areas.md)
    compares 1997 with 2007 on larger areas.
3.  [`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
    reads the household-travel microdata, and
    [`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md)
    builds a `survey` design with the expansion weights and strata of
    each level.

The aggregated tables are *derived* (editorial groupings built on the
original Metrô-SP categories); their definitions are documented in
`od_dictionary`. For the original, unaggregated data, use the microdata.

Tables, the 2023 boundaries, and the microdata are downloaded on first
use and cached on disk (see
[`od_cache_dir()`](https://viniciusoike.github.io/odsp/reference/od_cache_dir.md)),
so later calls work offline.

Two survey years are available, 2017 and 2023. 2023 has zone tables,
travel tables, and boundaries with the same columns as 2017, plus
microdata.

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
travel_2023 <- read_od_travel_table(year = 2023)

# Spatial boundaries
zones <- read_od_zones()
districts <- read_od_districts()
zones_2023 <- read_od_zones(2023)

# Crosswalk between the 2017 and 2023 zones
xw <- read_od_crosswalk(from = 2017, to = 2023)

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
fetches and caches it (about 200 MB for 2023), and
[`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
calls it when you pass no `path`. To read a `.sav` you already have,
pass its path.

The tables come from the `data-2017` and `data-2023` releases of
[odsp-data](https://github.com/viniciusoike/odsp-data). To read them
from another location, such as a local odsp-data checkout, set
`options(odsp.data_url = "path/or/url")`;
[`?od_cache_dir`](https://viniciusoike.github.io/odsp/reference/od_cache_dir.md)
describes the option.

## Citation and terms of use

The survey data comes from the [Portal da Transparência do
Metrô](https://transparencia.metrosp.com.br/dataset/pesquisa-origem-e-destino).
Metrô’s [rules of
use](https://transparencia.metrosp.com.br/regras-de-utiliza%C3%A7%C3%A3o.html)
let anyone reuse it, on two conditions. Cite the portal as the original
source, and add Metrô’s statement to edited content. The tables and
boundaries in `odsp` are edited content, so include both when you
publish or share them.

> Fonte: Companhia do Metropolitano de São Paulo – Metrô, Pesquisa
> Origem e Destino. Dados acessados por meio do Portal da Transparência
> do Metrô.
>
> O Metrô-SP não garante a autenticidade, qualidade, integridade e
> atualidade dos dados após terem sido disponibilizados para uso
> secundário.

The package code is under the MIT licence. The tables and the 2023
boundaries are under the [data licence of
odsp-data](https://github.com/viniciusoike/odsp-data/blob/main/LICENSE-DATA.md).
