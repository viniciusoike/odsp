# Build a survey design from POD microdata

Wraps
[`survey::svydesign()`](https://rdrr.io/pkg/survey/man/svydesign.html)
with the expansion weights and strata of the requested analysis level.
The POD design is stratified by survey zone (`zona`). The person,
household, and family levels keep one record per unit (`id_pess`,
`id_dom`, `id_fam`), so a filtered subset still counts every unit it
contains. The trip level keeps every record with a positive trip weight,
which drops people who made no trips.

## Usage

``` r
od_survey_design(data, level = c("person", "household", "family", "trip"))
```

## Arguments

- data:

  POD microdata, as returned by
  [`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md).

- level:

  Analysis level. One of `"person"`, `"household"`, `"family"`, or
  `"trip"`. See
  [`od_microdata_levels()`](https://viniciusoike.github.io/odsp/reference/od_microdata_levels.md).

## Value

A [`survey::svydesign()`](https://rdrr.io/pkg/survey/man/svydesign.html)
object.

## Examples

``` r
if (FALSE) { # \dontrun{
md <- read_od_microdata(year = 2023)
design <- od_survey_design(md, level = "household")
survey::svymean(~idade, design, na.rm = TRUE)
} # }
```
