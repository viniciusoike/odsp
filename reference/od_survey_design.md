# Build a survey design from POD microdata

Wraps
[`survey::svydesign()`](https://rdrr.io/pkg/survey/man/svydesign.html)
with the correct expansion weights and strata for the requested analysis
level. The POD design is stratified by survey zone (`zona`); person,
household, and family levels are de-duplicated to one record per unit
before weighting, while the trip level keeps every trip record.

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
md <- read_od_microdata("OD_2017_v1.sav")
design <- od_survey_design(md, level = "household")
survey::svymean(~idade, design, na.rm = TRUE)
} # }
```
