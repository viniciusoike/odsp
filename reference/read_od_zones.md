# Read POD spatial boundaries

Returns the Origin-Destination survey boundaries as `sf` objects: OD
zones, districts, or municipalities. The 2017 boundaries are bundled
with the package as
[zones](https://viniciusoike.github.io/odsp/reference/zones.md),
[districts](https://viniciusoike.github.io/odsp/reference/districts.md),
and [cities](https://viniciusoike.github.io/odsp/reference/cities.md).
The 2023 boundaries are downloaded on first use from the `data-2023`
release and cached on disk (see
[`od_cache_dir()`](https://viniciusoike.github.io/odsp/reference/od_cache_dir.md)).

## Usage

``` r
read_od_zones(year = 2017)

read_od_districts(year = 2017)

read_od_municipalities(year = 2017)
```

## Arguments

- year:

  Survey year. See
  [`od_available_years()`](https://viniciusoike.github.io/odsp/reference/od_available_years.md)
  for supported values.

## Value

An `sf` object.

## Details

The 2023 boundaries have the columns of the 2017 ones. Zone codes are
not comparable across years: Metrô redrew the zones for 2023 (527 zones,
against 517 in 2017).

## Examples

``` r
if (FALSE) { # \dontrun{
zones <- read_od_zones()
zones_2023 <- read_od_zones(2023)
plot(sf::st_geometry(zones))
} # }
```
