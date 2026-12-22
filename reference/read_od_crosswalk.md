# Read the 2017-2023 zone crosswalk

Returns the correspondence between the 2017 and 2023 OD zones, with
weights to carry zone totals from one survey year's zones to the
other's. The pairs come from Metrô's official correspondence table
(`Corresp2017_2023`, revision of 19 February 2025). The crosswalk is
downloaded on first use from the `data-2023` release and cached on disk
(see
[`od_cache_dir()`](https://viniciusoike.github.io/odsp/reference/od_cache_dir.md)).

## Usage

``` r
read_od_crosswalk(from = 2017, to = 2023, refresh = FALSE)
```

## Arguments

- from, to:

  Survey years to translate zones from and to. See
  [`od_available_years()`](https://viniciusoike.github.io/odsp/reference/od_available_years.md);
  they must differ.

- refresh:

  If `TRUE`, ignore any cached copy and re-download.

## Value

A [tibble](https://tibble.tidyverse.org/reference/tibble.html) with one
row per pair of zones and the columns `year_from`, `year_to`,
`code_zone_from`, `code_zone_to`, `name_zone_from`, `name_zone_to`,
`relation` (`"unchanged"`, `"renumbered"`, or `"split"`), `weight_pop`,
and `weight_jobs`. Within each `code_zone_from`, each weight sums to 1.

## Details

Metrô kept 298 zones unchanged, renumbered 211, and split 8 of the 2017
zones (299, 390, 413, 414, 415, 416, 453, and 475) into 18 zones in
2023. Every 2023 zone lies inside exactly one 2017 zone.

## Weights

From 2023 to 2017, every weight is 1: sum the 2023 zones into their 2017
zone. From 2017 to 2023, the weights are 1 except in the 18 rows of the
split zones (`relation == "split"`), where they share the 2017 zone
among its 2023 zones.

- `weight_pop` is the 2023 zone's share of the 2017 zone's population in
  the IBGE 2022 census, with census tracts assigned to 2023 zones by a
  point on each tract. Use it for variables tied to where people live:
  households, population, families, cars, and income totals.

- `weight_jobs` is the 2023 zone's share of the 2017 zone's jobs in
  [`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
  for 2023. Use it for variables tied to where people work: jobs and
  jobs by sector.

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
