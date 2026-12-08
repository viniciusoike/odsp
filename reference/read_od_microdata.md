# Read the POD household-travel microdata

Reads the Origin-Destination survey microdata from the SPSS (`.sav`)
file distributed by Metrô-SP. The data is returned without aggregation.
Pass the result to
[`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md)
to build a weighted survey design.

## Usage

``` r
read_od_microdata(path = NULL, year = 2017, labelled = TRUE)
```

## Arguments

- path:

  Path to the POD microdata `.sav` file. If `NULL` (default), the file
  is downloaded and cached via
  [`download_od_microdata()`](https://viniciusoike.github.io/odsp/reference/download_od_microdata.md).

- year:

  Survey year. See
  [`od_available_years()`](https://viniciusoike.github.io/odsp/reference/od_available_years.md)
  for supported values. Only 2017 can be downloaded; for 2023, pass the
  `.sav` file with `path`.

- labelled:

  If `TRUE` (default), convert columns to factors with
  ASCII-transliterated labels. Identifier, weight, income, quantity,
  age, zone, and coordinate columns stay numeric.

## Value

A [tibble](https://tibble.tidyverse.org/reference/tibble.html) of
microdata, one row per trip record, with lower-case column names in
every survey year.

## Details

If `path` is `NULL` (default), the microdata is downloaded from Metrô-SP
and cached via
[`download_od_microdata()`](https://viniciusoike.github.io/odsp/reference/download_od_microdata.md).
Pass a `path` to read a `.sav` file you have already downloaded
yourself.

## Examples

``` r
if (FALSE) { # \dontrun{
md <- read_od_microdata()
design <- od_survey_design(md, level = "person")
} # }
```
