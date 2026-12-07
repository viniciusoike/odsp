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

  Which tables to include. Defaults to `"all"`. See
  [`list_od_tables()`](https://viniciusoike.github.io/odsp/reference/list_od_tables.md)
  for the available table names.
  [`read_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/read_od_travel_table.md)
  honours this; `read_od_table()` returns the full cached zone table (a
  single wide frame that cannot be subset).

- refresh:

  If `TRUE`, ignore any cached copy and re-download.

## Value

Either a [tibble](https://tibble.tidyverse.org/reference/tibble.html) or
an `sf` object with one row per OD zone.

## Details

Note that these tables are *curated, derived* aggregations: the
underlying Metro-SP categories are collapsed into editorial groupings
(e.g. age into young/adult/elder, jobs into broad sectors). The exact
definitions are recorded in
[od_dictionary](https://viniciusoike.github.io/odsp/reference/od_dictionary.md).
For the original, unaggregated survey tables use the microdata via
[`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md).

Both survey years share the same columns, and shares (`share_*`) are
percentages in both. Some values are not comparable across years:

- Age shares (`share_young`, `share_adult`, `share_elder`): in 2017,
  each is the zone's population in that age group as a share of the
  whole region's population, so the three columns together sum to 100
  over all zones (about 20.0, 65.5, and 14.5 individually). In 2023 they
  are within-zone shares that sum to 100 in each zone. This is a known
  2017 bug. The age totals (`total_young`, ...) are comparable.

- Income has different price bases: 2017 income is the survey value
  multiplied by an IPC-FIPE factor of 1.1609; 2023 income is in nominal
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
