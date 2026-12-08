# Read the São Paulo Origin-Destination survey tables

Imports the aggregated, zone-level POD tables (population, demographics,
education, income, cars, and jobs). The pre-built tables are downloaded
and cached on disk on first use (see
[`od_cache_dir()`](https://viniciusoike.github.io/odsp/reference/od_cache_dir.md));
pre-fetch them explicitly with
[`download_od_table()`](https://viniciusoike.github.io/odsp/reference/download_od_table.md).

## Usage

``` r
read_od_table(year = 2017, geo = FALSE, tables = "all", refresh = FALSE)
```

## Arguments

- year:

  Survey year. See
  [`od_available_years()`](https://viniciusoike.github.io/odsp/reference/od_available_years.md)
  for supported values.

- geo:

  If `TRUE`, returns an `sf` object joined to the OD zone geometry.

- tables:

  Travel tables to return: `"all"` (default) or names of travel tables
  from
  [`list_od_tables()`](https://viniciusoike.github.io/odsp/reference/list_od_tables.md).
  Ignored by `read_od_table()`, which always returns the full zone
  table.

- refresh:

  If `TRUE`, ignore any cached copy and re-download.

## Value

Either a [tibble](https://tibble.tidyverse.org/reference/tibble.html) or
an `sf` object with one row per OD zone.

## Details

These tables are derived: the underlying Metrô-SP categories are
collapsed into editorial groupings (e.g. age into young/adult/elder,
jobs into broad sectors). The exact definitions are recorded in
[od_dictionary](https://viniciusoike.github.io/odsp/reference/od_dictionary.md).
For the original, unaggregated survey tables use the microdata via
[`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md).

Both survey years share the same columns, and shares (`share_*`) are
percentages in both. Some values are not comparable across years:

- Age shares (`share_young`, `share_adult`, `share_elder`): in 2017,
  each is the zone's population in that age group as a share of the
  whole region's population, so the three columns together sum to 100
  over all zones (about 20.0, 65.5, and 14.5 individually). In 2023 they
  are within-zone shares that sum to 100 in each zone. Use the age
  totals (`total_young`, ...) to compare years.

- Income has different price bases. 2017 income is inflated by IPC-FIPE,
  FIPE's consumer price index for the city of São Paulo, from April 2018
  to January 2021 prices (a factor of 1.1609). 2023 income is in nominal
  reais of October 2023.

- Zones that Metrô did not survey (parks, airports, campuses, and other
  low-density zones) have `0` households, population, and income in 2017
  and `NA` in 2023.

- 2017 has 517 zones and 2023 has 527, so zone codes do not match across
  years.

The 2023 table is built from Metrô's revised site tables of 19 February
2025.

## Examples

``` r
if (FALSE) { # \dontrun{
read_od_table()
read_od_table(geo = TRUE)
} # }
```
