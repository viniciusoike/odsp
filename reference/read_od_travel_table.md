# Read the São Paulo Origin-Destination travel tables

Imports the travel-level POD tables: trip motive, transport mode,
origin-destination flows, and travel time. Both survey years have travel
tables with the same structure. 2023 covers 527 zones and 2017 covers
517.

## Usage

``` r
read_od_travel_table(year = 2017, geo = FALSE, tables = "all", refresh = FALSE)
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
  Ignored by
  [`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md),
  which always returns the full zone table.

- refresh:

  If `TRUE`, ignore any cached copy and re-download.

## Value

A named `list` of
[tibble](https://tibble.tidyverse.org/reference/tibble.html)s. With
`geo = TRUE`, `travel_time` is an `sf` object.

## Details

Travel time (`travel_time`) is the trip-weighted mean trip duration, in
minutes, by origin zone and trip type (`transport_mode`). A zone with no
trips of a type has `0`.

## Examples

``` r
if (FALSE) { # \dontrun{
travel <- read_od_travel_table()
names(travel)
} # }
```
