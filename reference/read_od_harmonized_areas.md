# Read the areas that compare the 1997 and 2007 zones

Returns the area of each OD zone of 1997 and 2007. Sum the zones of each
year into the areas to compare the two surveys. The file is downloaded
on first use and cached on disk (see
[`od_cache_dir()`](https://viniciusoike.github.io/odsp/reference/od_cache_dir.md)).

## Usage

``` r
read_od_harmonized_areas(refresh = FALSE)
```

## Arguments

- refresh:

  If `TRUE`, ignore any cached copy and re-download.

## Value

A [tibble](https://tibble.tidyverse.org/reference/tibble.html) with one
row per zone and year and the columns `year` (1997 or 2007),
`code_zone`, `name_zone`, `code_area`, and `is_merged`. `code_area` is
the smallest 1997 zone code in the area. `is_merged` is `TRUE` when the
area joins more than one zone of 1997.

## Details

Between 1997 and 2007, zones split and some of their boundaries moved.
Metrô's official correspondence lists the splits and leaves out the
moves. With the official table alone, 61 of the 389 zones of 1997 are
off by more than 5% in residents. The areas join the 1997 zones that
exchanged at least 5% of the residents, trips, or jobs of either zone.
Zones that only split keep their 1997 boundaries.

odsp has no tables or microdata for 1997 and 2007, so use the areas with
your own copy of Metrô's data. Match `code_zone` to Metrô's numeric zone
codes of the same year, because the two years number the zones
differently. To add 2017, first carry its totals to the 2007 zones with
[`read_od_crosswalk()`](https://viniciusoike.github.io/odsp/reference/read_od_crosswalk.md).

## Limits

- **Lost detail.** 165 of the 389 zones of 1997 are merged into 63 areas
  and lose their own detail. The other 224 stay alone, which gives 287
  areas. Merged areas hold 49% of the 2007 residents. Eight of them
  cross a municipal border, so the areas do not add up to
  municipalities.

- **Remaining error.** In the 2000 and 2010 censuses, 20 to 23 of the
  287 areas are off by more than 5% in residents. The net error of the
  area totals is about 0.5% of residents, and slightly more, 0.5% to
  0.6%, are in another area, because opposite moves cancel in the
  totals. This leaves out overlaps under 1% of both zones, which may be
  drawing noise. With them, the figures are 24 to 27 areas, 0.6%, and
  0.8%.

- **No test on the 1997 data.** The 1997 microdata has no coordinates,
  so the method cannot be tested on it. The groups come from the 2007
  microdata, and the error above comes from the censuses.

The
[analysis](https://github.com/viniciusoike/odsp-data/tree/main/analysis/crosswalk-1997-2017)
in odsp-data compares this method with the alternatives and lists the
areas that are still off.

## See also

[`read_od_crosswalk()`](https://viniciusoike.github.io/odsp/reference/read_od_crosswalk.md)
for 2007, 2017, and 2023.

## Examples

``` r
if (FALSE) { # \dontrun{
areas <- read_od_harmonized_areas()

# `pop_1997` is your table of 1997 residents, by `code_zone`. The join fails
# if a zone of yours is not in the areas, instead of dropping its residents.
pop_1997 |>
  dplyr::inner_join(
    dplyr::filter(areas, year == 1997),
    by = "code_zone",
    unmatched = c("error", "drop")
  ) |>
  dplyr::summarise(pop = sum(pop), .by = code_area)
} # }
```
