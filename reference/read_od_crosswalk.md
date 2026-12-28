# Read the zone crosswalk between two survey years

Returns the correspondence between the OD zones of two consecutive
surveys, 2007 and 2017 or 2017 and 2023, with weights to carry zone
totals from one survey year's zones to the other's. The pairs come from
Metrô's official correspondence tables. The crosswalk is downloaded on
first use from the release of the newer year and cached on disk (see
[`od_cache_dir()`](https://viniciusoike.github.io/odsp/reference/od_cache_dir.md)).

## Usage

``` r
read_od_crosswalk(from = 2017, to = 2023, refresh = FALSE)
```

## Arguments

- from, to:

  Survey years to translate zones from and to: 2007 and 2017, or 2017
  and 2023, in either order.

- refresh:

  If `TRUE`, ignore any cached copy and re-download.

## Value

A [tibble](https://tibble.tidyverse.org/reference/tibble.html) with one
row per pair of zones and the columns `year_from`, `year_to`,
`code_zone_from`, `code_zone_to`, `name_zone_from`, `name_zone_to`,
`relation` (`"unchanged"`, `"renumbered"`, or `"split"`), `weight_pop`,
and `weight_jobs`. Within each `code_zone_from`, each weight sums to 1.

## Details

Each newer zone has exactly one older zone in Metrô's tables.

- From 2007 to 2017, 63 zones kept their code, 349 were renumbered, and
  48 split into 105 zones.

- From 2017 to 2023, 298 zones kept their code, 211 were renumbered, and
  8 (299, 390, 413, 414, 415, 416, 453, and 475) split into 18 zones.

`relation` calls a zone that kept its code `"unchanged"`. Its boundary
can still have moved between 2007 and 2017, as described below.

odsp has no tables or microdata for 2007. Use the 2007 crosswalk with
your own copy of Metrô's 2007 data, which
[`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
reads through `path`. To go from 2007 to 2023, carry the totals to 2017
first.

There is no crosswalk for 1997.
[`read_od_harmonized_areas()`](https://viniciusoike.github.io/odsp/reference/read_od_harmonized_areas.md)
compares it with 2007 on larger areas.

## Weights

From a newer to an older year, every weight is 1: sum the newer zones
into their older zone. From an older to a newer year, the weights are 1
except in the rows of the split zones (`relation == "split"`), where
they share the older zone among its newer zones.

Each share divides the newer zone's value by the sum over all the newer
zones that Metrô assigns to the same older zone.

- `weight_pop` is the share of the population in the IBGE census: 2010
  for 2007 to 2017, and 2022 for 2017 to 2023. Census tracts are
  assigned to zones by a point on each tract. Use it for variables tied
  to where people live: households, population, families, cars, and
  income totals.

- `weight_jobs` is the share of the jobs in
  [`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
  for the newer year. Use it for variables tied to where people work:
  jobs and jobs by sector.

The shares of split zones are approximate. In the 48 zones split in
2017, `weight_pop` puts about 10% of the residents in a different zone
than the 2007 sample does, and sampling noise may explain part of that
gap. Prefer the newer to older direction, which needs no shares.

Weights apply to totals only. To move a mean or a share, crosswalk its
numerator and denominator separately and divide afterwards: for income
per capita, carry `income_pc * pop` and `pop`, then take the ratio.
Medians cannot be crosswalked from zone tables; recompute them from the
microdata (see
[`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)).

In 2023, 35 zones have `NA` for resident variables (households,
population, income) in
[`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md);
jobs are published for every zone. When you sum 2023 zones into 2017
zones, use `na.rm = TRUE` only if you accept treating those zones as 0.

## Boundaries that moved between 2007 and 2017

Some zone boundaries also moved between 2007 and 2017, and Metrô's table
does not list these moves. They affect about 0.1% of residents, 0.4% of
trips, and 0.6% of jobs in the region, measured with the coordinates of
the 2017 microdata. This leaves out overlaps under 1% of both zones,
which may be drawing noise; with them, the shares are 0.3%, 1.4%, and
2.1%. Single zones can be off by much more. On the 2007 zones, the 2017
trips of Centro Cultural (23) and CEASA (105) are about 39% too high,
and those of Bela Vista (27), Liberdade (24), Vila Cordeiro (71), and
Pires da Mota (22) are 13% to 17% too low. USP Leste II (174) and Parque
do Carmo (212) get no residents, although a few thousand live inside
their 2007 boundaries. Sum these zones with their neighbors before you
compare them. The
[analysis](https://github.com/viniciusoike/odsp-data/tree/main/analysis/crosswalk-1997-2017)
in odsp-data lists every zone.

## Split zones in the 2023 tables

The 2023 tables seem to count residents of some split zones differently.
In 299, 414, 415, 416, and 475, the 2023 zone with most residents holds
about the whole 2017 zone's population. In 390, 413, and 453, its
population matches the census population of that 2023 zone alone, so the
2023 tables seem to omit the residents of the other 2023 zones. Metrô
does not document this; the pattern comes from comparing the 2023 tables
with the 2022 census. In all eight split zones, the 2023 tables publish
no resident figures for the other 2023 zones, only jobs. Compare
residents of these areas at the 2017-zone level (crosswalk 2023 into
2017) rather than zone by zone in 2023. Even then, the 2023 totals for
390, 413, and 453 likely miss the residents of the other 2023 zones, so
growth computed for these three zones understates the change.

## Examples

``` r
if (FALSE) { # \dontrun{
xw <- read_od_crosswalk(from = 2017, to = 2023)

# 2017 totals on the 2023 zones
read_od_table(2017) |>
  dplyr::select(code_zone, hh, pop, jobs) |>
  dplyr::inner_join(xw, by = c(code_zone = "code_zone_from")) |>
  dplyr::group_by(code_zone_to) |>
  dplyr::summarise(
    hh = sum(hh * weight_pop),
    pop = sum(pop * weight_pop),
    jobs = sum(jobs * weight_jobs),
    .groups = "drop"
  )
} # }
```
